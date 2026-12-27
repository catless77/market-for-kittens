options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference17.R")
X<-ref_design17();D<-X$D;P<-X$P;d<-read_ref11("baseline/m11/config");B<-ref_bank12(d)
raw<-c("demand","worlds","kernels","trace","closure_trace","reach","reach_states","layers","marginal","panel_selection","stage_graphs","stage_states","stage_edges")
N<-c(raw,"oracle","pools","solutions","certificates","dual","support","path_metrics","rule_metrics","first_actions","columns","rules","transfers","transfer_path_metrics")
T<-setNames(lapply(N,function(n)readt(dir,n)),N)
for(n in N)check(!anyDuplicated(names(T[[n]])),paste("M17_DUP_HEADER",n))
A<-ref_bank17(d,B,P,X$paths,unique(D$scenario),T)
compare(T$demand,A$demand,c("scenario","path_id","t"),"M17 demand")
compare(T$worlds,A$worlds,c("scenario","environment"),"M17 complete world correspondence")
compare(T$kernels,A$kernels,c("scenario","environment","t","skill","action"),"M17 independent application kernels")
compare(T$trace,A$trace,c("scenario","environment","t"),"M17 independent finite adjustment")
compare(T$closure_trace,A$closure_trace,c("scenario","environment","t"),"M17 closure trace")
compare(T$reach,A$reach,c("scenario","base_environment","path_id","t","graph_id","start"),"M17 independent reachability")
compare(T$reach_states,A$reach_states,c("graph_id","start","end"),"M17 full reach correspondence")
compare(T$layers,A$layers,c("scenario","base_environment","path_id","t"),"M17 layered counts")
compare(T$marginal,A$marginal,c("scenario","base_environment","path_id","t","state","skill","action"),"M17 full marginal kernels")
compare(T$panel_selection,A$panel_selection,c("scenario","base_environment","path_id","selector"),"M17 selector panel")
compare(T$stage_graphs,A$stage_graphs,"graph_id","M17 stage graph summary")
for(n in c("demand","worlds","kernels","trace")){
 old<-readt("baseline/m16/expected",n);now<-T[[n]]
 if(n=="worlds")now<-now[now$feedback_id!="closure",]
 if(n=="kernels")now<-now[!startsWith(now$environment,"closure:"),]
 key<-switch(n,demand=c("scenario","path_id","t"),worlds=c("scenario","environment"),kernels=c("scenario","environment","t","skill","action"),trace=c("scenario","environment","t"))
 compare(now,old,key,paste("M17 predecessor",n))
}
pools<-bnd(lapply(seq_len(nrow(D)),function(i)data.frame(context_id=D$context_id[i],information="hidden",group=c(F17_REF,"finite_joint","joint"),menu="flex")))
compare(T$pools[names(pools)],pools,PK15,"M16 pool design")
core<-setdiff(N,c(raw,"oracle","transfers","transfer_path_metrics"))
for(n in core)check(all(keys(T[[n]],PK15)%in%keys(pools,PK15)),paste("M16_POOL_DOMAIN",n))
for(n in c("oracle","transfers","transfer_path_metrics"))check(setequal(T[[n]]$context_id,D$context_id),paste("M16_CONTEXT_DOMAIN",n))
oldsol<-readt("baseline/m16/expected","solutions");oldO<-readt("baseline/m16/expected","oracle");cols<-nodes<-overlap<-0L
for(i in seq_len(nrow(D))){
  ca<-D[i,];or<-numeric()
  for(f in F17_REF)for(path in PATHS15_REF){
    g<-ref_graph15(d,ref_subset16(A,f,path),ca,path,"hidden")
    v<-vapply(seq_len(g$W),function(j){w<-numeric(g$W*length(MET));w[j]<-1;ref_price15(g,w,"flex")},0.0);or<-c(or,setNames(v,g$env))
  }
  rm(g);invisible(gc())
  h<-ref_graph15(d,ref_subset16(A,F17_REF),ca,PATHS15_REF,"hidden");or<-or[h$env]
  sub<-lapply(T[setdiff(N,raw)],function(t)t[t$context_id==ca$context_id,,drop=FALSE])
  expected<-data.frame(environment=h$env,path_id=h$worlds$path_id,feedback_id=h$worlds$feedback_id,known_world_optimum=unname(or))
  compare(sub$oracle[names(expected)],expected,"environment","M16 independent oracle")
  oo<-oldO[oldO$context_id==ca$context_id,c("environment","known_world_optimum")];zz<-expected[expected$feedback_id!="closure",c("environment","known_world_optimum")]
  compare(zz,oo,"environment","M16 predecessor oracle")
  for(f in c(F17_REF,"finite_joint","joint")){
    g<-if(f=="joint")h else ref_graph15(d,ref_subset16(A,if(f=="finite_joint")FB_REF else f),ca,PATHS15_REF,"hidden")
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
    if(f%in%c(FB_REF,"finite_joint")){
      old<-oldsol[oldsol$context_id==ca$context_id&oldsol$information=="hidden"&oldsol$group==(if(f=="finite_joint")"joint"else f),]
      for(j in seq_len(nrow(a$solutions))){
        s<-a$solutions[j,];b<-old[old$objective==s$objective,]
        check(nrow(b)==1&&s$status==b$status,"M16 predecessor status")
        if(s$status=="OPTIMAL_CERTIFIED")check(s$lower<=b$upper+1e-6&&s$upper>=b$lower-1e-6,"M16 predecessor endpoint")
        overlap<-overlap+1
      }
    }
    if(f%in%c("frozen","finite_joint")){
      ss<-sub;for(n in c("transfers","transfer_path_metrics")){z<-ss[[n]];ss[[n]]<-z[z$source_group==f,setdiff(names(z),"source_group"),drop=FALSE]};ref_transfer_audit15(h,g,unname(or[h$env]),ss,a)
    }
  }
  cat("verified",ca$context_id,"\n");flush.console();rm(h,g);invisible(gc())
}
cat("II-M17 independent verification:",nrow(D),"contexts;",nrow(pools),"pools;",nodes,"pool history nodes;",nrow(T$certificates),"global pricing certificates;",cols,"deterministic policy witnesses;",overlap,"M16 endpoint checks;",nrow(T$stage_states),"stage states;",nrow(T$stage_edges),"edges\n")
