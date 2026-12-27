options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference15.R")
X<-ref_design15();D<-X$D;P<-X$P;d<-read_ref11("baseline/m11/config");B<-ref_bank12(d);A<-ref_bank15(d,B,P,X$paths,unique(D$scenario));A13<-ref_augment13(B,P)
if(length(args)>1)D<-D[D$context_id%in%args[-1],]
check(nrow(D)>0,"M15_REF_NO_CASE")
names15<-c("demand","kernels","worlds","oracle","pools","solutions","certificates","dual","support","path_metrics","first_actions","columns","rules","transfers","transfer_path_metrics")
T<-setNames(lapply(names15,function(n)readt(dir,n)),names15)
for(n in names15)check(!anyDuplicated(names(T[[n]])),paste("M15_DUP_HEADER",n))
compare(T$demand,A$demand,c("scenario","path_id","t"),"M15 demand")
compare(T$worlds,A$worlds,c("scenario","environment"),"M15 worlds")
compare(T$kernels,A$kernels,c("scenario","base_environment","vacancies","skill","action"),"M15 demand kernels")
# Initial vacancy level is precisely M13's stressed queue; no silent change.
z<-merge(A$kernels,d$sc[c("scenario","vacancies")],by=c("scenario","vacancies"));old<-A13$kernels[A13$kernels$scenario%in%unique(A$worlds$scenario),]
x<-z[setdiff(names(z),"vacancies")];names(x)[names(x)=="base_environment"]<-"environment"
compare(x,old[names(x)],c("scenario","environment","skill","action"),"M15 initial queue M13")
pools<-ref_pools15(D);compare(T$pools[names(pools)],pools,PK15,"M15 pool design")
core<-setdiff(names15,c("demand","kernels","worlds","oracle","transfers","transfer_path_metrics"))
for(n in core)check(all(keys(T[[n]],PK15)%in%keys(pools,PK15)),paste("M15_POOL_DOMAIN",n))
for(n in c("oracle","transfers","transfer_path_metrics"))check(setequal(T[[n]]$context_id,D$context_id),paste("M15_CONTEXT_DOMAIN",n))
old14<-readt("baseline/m14/expected","solutions");oldO<-readt("baseline/m14/expected","oracle");oldF<-readt("baseline/m14/expected","feasibility")
nodes<-cols<-overlap<-oracles<-0L
for(i in seq_len(nrow(D))){
  ca<-D[i,];h<-ref_graph15(d,A,ca,PATHS15_REF,"hidden");cur<-ref_graph15(d,A,ca,PATHS15_REF,"current")
  gb<-setNames(lapply(PATHS15_REF,function(k)ref_graph15(d,A,ca,k,"hidden")),PATHS15_REF)
  nodes<-nodes+sum(vapply(c(list(h,cur),gb),function(g)sum(vapply(g$S,nrow,1L)),0.0))
  or<-unlist(lapply(gb,function(g)setNames(vapply(seq_len(g$W),function(j){w<-numeric(g$W*length(MET));w[j]<-1;ref_price15(g,w,"flex")},0.0),g$env)),use.names=FALSE);names(or)<-unlist(lapply(gb,function(g)g$env),use.names=FALSE)
  oldg<-gb$flat;legacy<-vapply(seq_len(oldg$W),function(j){w<-numeric(oldg$W*length(MET));w[j]<-1;ref_price15(oldg,w,"legacy")},0.0)
  sub<-lapply(T[setdiff(names15,c("demand","kernels","worlds"))],function(t)t[t$context_id==ca$context_id,,drop=FALSE])
  expected<-data.frame(environment=h$env,path_id=h$worlds$path_id,known_world_optimum=unname(or[h$env]),legacy_flat_optimum=ifelse(h$worlds$path_id=="flat",legacy[match(h$env,oldg$env)],NA_real_))
  compare(sub$oracle[names(expected)],expected,"environment","M15 independent oracle")
  pp<-pools[pools$context_id==ca$context_id,];flat<-NULL
  for(j in seq_len(nrow(pp))){
    q<-pp[j,];g<-if(q$information=="hidden")h else if(q$information=="current")cur else gb[[q$group]]
    a<-lapply(sub[core],function(z)z[z$information==q$information&z$group==q$group&z$menu==q$menu,,drop=FALSE])
    check(nrow(a$pools)==1&&a$pools$worlds==g$W&&a$pools$nodes==sum(vapply(g$S,nrow,1L))&&a$pools$actions==sum(vapply(g$G,function(z)length(z$action),1L))&&a$pools$edges==sum(vapply(g$G,function(z)length(z$aidx),1L)),"M15_REF_GRAPH")
    z<-ref_audit_pool15(g,q$menu,unname(or[g$env]),a);cols<-cols+z$n
    if(q$information=="revealed"&&q$group=="flat"&&q$menu=="flex")flat<-a
    if(q$information=="revealed"&&q$group=="flat"&&q$menu=="legacy"&&ca$panel=="base"&&ca$cash%in%c(4,6)){
      id<-X$old$context_id[X$old$panel=="central"&X$old$scenario==ca$scenario&X$old$cash==ca$cash];check(length(id)==1,"M15_OVERLAP_ID")
      oo<-oldO[oldO$context_id==id,c("environment","known_world_optimum")];compare(data.frame(environment=sub("^flat:","",oldg$env),known_world_optimum=legacy),oo,"environment","M15 M14 legacy oracle")
      oracles<-oracles+nrow(oo)
      for(obj in c("employment_zero","employment_ten","mandate")){
        s<-a$solutions[a$solutions$objective==obj,];b<-old14[old14$context_id==id&old14$group=="hidden"&old14$menu=="full"&old14$cap==s$cap&old14$floor==s$floor&old14$objective==(if(obj=="mandate")"utility"else"employment"),]
        if(obj=="mandate"){
          f<-oldF[oldF$context_id==id&oldF$group=="hidden"&oldF$menu=="full"&oldF$cap==.1&oldF$floor==.15,];check(nrow(f)==1&&(s$status=="OPTIMAL_CERTIFIED")== (f$status=="FEASIBLE_WITNESS"),"M15 M14 status")
        }
        if(s$status=="OPTIMAL_CERTIFIED")check(nrow(b)==1&&s$lower<=b$upper+1e-6&&s$upper>=b$lower-1e-6,"M15 M14 value");overlap<-overlap+1
      }
    }
  }
  ref_transfer_audit15(h,gb$flat,unname(or[h$env]),sub,flat)
  cat("verified",ca$context_id,"\n");flush.console();rm(h,cur,gb);invisible(gc())
}
cat("II-M15 independent verification:",nrow(D),"contexts;",nrow(pools),"pools;",nodes,"unique-context/mode history nodes;",nrow(T$certificates),"global pricing certificates;",cols,"deterministic policy replays;",overlap,"M14 endpoint checks;",oracles,"legacy oracle rows\n")
