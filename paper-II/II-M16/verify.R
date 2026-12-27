options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference16.R")
X<-ref_design16();D<-X$D;P<-X$P;d<-read_ref11("baseline/m11/config");B<-ref_bank12(d);A<-ref_bank16(d,B,P,X$paths,unique(D$scenario))
N<-c("demand","worlds","kernels","trace","oracle","pools","solutions","certificates","dual","support","path_metrics","rule_metrics","first_actions","columns","rules","transfers","transfer_path_metrics")
T<-setNames(lapply(N,function(n)readt(dir,n)),N)
for(n in N)check(!anyDuplicated(names(T[[n]])),paste("M16_DUP_HEADER",n))
compare(T$demand,A$demand,c("scenario","path_id","t"),"M16 demand")
compare(T$worlds,A$worlds,c("scenario","environment"),"M16 worlds")
compare(T$kernels,A$kernels,c("scenario","environment","t","skill","action"),"M16 independent kernel")
compare(T$trace,A$trace,c("scenario","environment","t"),"M16 independent ordered adjustment")
# All frozen, pre-shock and flat rows must reproduce predecessor's kernel.
old<-readt("baseline/m15/expected","kernels");w<-merge(A$worlds,A$trace[c("scenario","environment","t","activated")],by=c("scenario","environment"));k<-merge(A$kernels,w[!w$activated,c("scenario","environment","t","base_environment")],by=c("scenario","environment","t"))
key<-c("scenario","base_environment","vacancies","skill","action");ix<-match(keys(k,key),keys(old,key));check(!anyNA(ix),"M16 frozen predecessor key")
for(n in setdiff(names(old),key))check(near_ref(k[[n]],old[[n]][ix],1e-8),paste("M16 frozen predecessor",n))
pools<-bnd(lapply(seq_len(nrow(D)),function(i)data.frame(context_id=D$context_id[i],information="hidden",group=c(FB_REF,"joint"),menu="flex")))
compare(T$pools[names(pools)],pools,PK15,"M16 pool design")
core<-setdiff(N,c("demand","worlds","kernels","trace","oracle","transfers","transfer_path_metrics"))
for(n in core)check(all(keys(T[[n]],PK15)%in%keys(pools,PK15)),paste("M16_POOL_DOMAIN",n))
for(n in c("oracle","transfers","transfer_path_metrics"))check(setequal(T[[n]]$context_id,D$context_id),paste("M16_CONTEXT_DOMAIN",n))
oldsol<-readt("baseline/m15/expected","solutions");oldO<-readt("baseline/m15/expected","oracle");cols<-nodes<-overlap<-0L
for(i in seq_len(nrow(D))){
  ca<-D[i,];or<-numeric()
  for(f in FB_REF)for(path in PATHS15_REF){
    g<-ref_graph15(d,ref_subset16(A,f,path),ca,path,"hidden")
    v<-vapply(seq_len(g$W),function(j){w<-numeric(g$W*length(MET));w[j]<-1;ref_price15(g,w,"flex")},0.0);or<-c(or,setNames(v,g$env))
  }
  rm(g);invisible(gc())
  h<-ref_graph15(d,ref_subset16(A,FB_REF),ca,PATHS15_REF,"hidden");or<-or[h$env]
  sub<-lapply(T[setdiff(N,c("demand","worlds","kernels","trace"))],function(t)t[t$context_id==ca$context_id,,drop=FALSE])
  expected<-data.frame(environment=h$env,path_id=h$worlds$path_id,feedback_id=h$worlds$feedback_id,known_world_optimum=unname(or))
  compare(sub$oracle[names(expected)],expected,"environment","M16 independent oracle")
  oo<-oldO[oldO$context_id==ca$context_id,c("environment","known_world_optimum")];zz<-expected[expected$feedback_id=="frozen",c("environment","known_world_optimum")];zz$environment<-sub("^frozen:","",zz$environment)
  compare(zz,oo,"environment","M16 predecessor oracle")
  for(f in c(FB_REF,"joint")){
    g<-if(f=="joint")h else ref_graph15(d,ref_subset16(A,f),ca,PATHS15_REF,"hidden")
    a<-lapply(sub[core],function(z)z[z$group==f,,drop=FALSE]);oracle<-unname(or[g$env])
    check(nrow(a$pools)==1&&a$pools$worlds==g$W&&a$pools$nodes==sum(vapply(g$S,nrow,1L))&&a$pools$actions==sum(vapply(g$G,function(z)length(z$action),1L))&&a$pools$edges==sum(vapply(g$G,function(z)length(z$aidx),1L)),"M16_REF_GRAPH")
    z<-ref_audit_pool15(g,"flex",oracle,a);cols<-cols+z$n;nodes<-nodes+a$pools$nodes
    # Rule-stratified metrics independently reduce the verified mixtures.
    rr<-list()
    for(j in which(a$solutions$status=="OPTIMAL_CERTIFIED")){
      s<-a$solutions[j,];sup<-a$support[a$support$objective==s$objective,]
      v<-Reduce("+",Map(function(id,l)ref_replay15(g,a$rules[a$rules$column==id,],"flex")$v*l,sup$column,sup$lambda))
      m<-mat_ref(v,g$W)
      for(fb in unique(g$worlds$feedback_id)){
        ix<-which(g$worlds$feedback_id==fb);rr[[length(rr)+1]]<-data.frame(objective=s$objective,feedback_id=fb,as.list(ref_guarantees15(m[ix,,drop=FALSE],oracle[ix])))
      }
    }
    cols16<-c("objective","feedback_id","employment","distress","utility","regret")
    compare(a$rule_metrics[cols16],bnd(rr),c("objective","feedback_id"),"M16 rule metrics")
    if(f=="frozen"){
      flat<-a;fg<-g
      old<-oldsol[oldsol$context_id==ca$context_id&oldsol$information=="hidden"&oldsol$group=="all"&oldsol$menu=="flex",]
      for(j in seq_len(nrow(a$solutions))){
        s<-a$solutions[j,];b<-old[old$objective==s$objective,]
        check(nrow(b)==1&&s$status==b$status,"M16 predecessor status")
        if(s$status=="OPTIMAL_CERTIFIED")check(s$lower<=b$upper+1e-6&&s$upper>=b$lower-1e-6,"M16 predecessor endpoint")
        overlap<-overlap+1
      }
    }
  }
  ref_transfer_audit15(h,fg,unname(or[h$env]),sub,flat)
  cat("verified",ca$context_id,"\n");flush.console();rm(h,g,fg);invisible(gc())
}
cat("II-M16 independent verification:",nrow(D),"contexts;",nrow(pools),"pools;",nodes,"pool history nodes;",nrow(T$certificates),"global pricing certificates;",cols,"deterministic policy witnesses;",overlap,"M15 endpoint checks;",nrow(k),"pre-shock/frozen kernel rows\n")
