options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference14.R")
X<-ref_design13();D<-X$D;P<-X$P;d<-read_ref11("baseline/m11/config");B<-ref_bank12(d);A<-ref_augment13(B,P)
if(length(args)>1)D<-D[D$context_id%in%args[-1],]
check(nrow(D)>0,"M14_NO_REFERENCE_CASE")
T<-setNames(lapply(c("oracle","pools","solutions","certificates","dual","support","feasibility","columns","rules"),function(n)readt(dir,n)),c("oracle","pools","solutions","certificates","dual","support","feasibility","columns","rules"))
for(n in names(T))check(!anyDuplicated(names(T[[n]])),paste("M14_DUP_HEADER",n))
pools<-ref_pools14(D,P)
compare(T$pools[names(pools)],pools,pk14,"M14 pool design")
for(n in setdiff(names(T),"oracle"))check(all(keys(T[[n]],pk14)%in%keys(pools,pk14)),paste("M14_POOL_DOMAIN",n))
old<-readt("baseline/m13/expected","solutions")
old<-old[old$information=="none"&old$objective=="mandate",]
oldor<-readt("baseline/m13/expected","oracle");oldor<-oldor[oldor$benchmark=="full"&oldor$context_id%in%D$context_id,c("context_id","environment","known_world_optimum")]
compare(T$oracle,oldor,c("context_id","environment"),"M14 M13 common oracle")
checks<-nodes<-cols<-0
for(i in seq_len(nrow(D))){
  ca<-D[i,];h<-ref_graph13(d,A,ca,P$parameter_id,"none")
  or<-setNames(vapply(seq_len(h$W),function(j){w<-numeric(h$W*length(MET));w[j]<-1;ref_price11(h,w,"full")},0.0),h$env)
  compare(T$oracle[T$oracle$context_id==ca$context_id,c("environment","known_world_optimum")],data.frame(environment=h$env,known_world_optimum=unname(or)),"environment","M14 independent full-known oracle")
  pp<-pools[pools$context_id==ca$context_id,];sub<-lapply(T,function(t)t[t$context_id==ca$context_id,,drop=FALSE])
  for(group in unique(pp$group)){
    g<-if(group=="hidden")h else ref_graph13(d,A,ca,sub("both_","",group),"none")
    n<-sum(vapply(g$S,nrow,1L));nodes<-nodes+n
    for(menu in pp$menu[pp$group==group]){
      pool<-pp[pp$group==group&pp$menu==menu,]
      q<-lapply(sub[setdiff(names(sub),"oracle")],function(t)t[t$group==group&t$menu==menu,,drop=FALSE])
      check(nrow(q$pools)==1&&q$pools$nodes==n&&q$pools$worlds==g$W,"M14_REF_GRAPH")
      cols<-cols+ref_audit_pool14(g,menu,unname(or[g$env]),q,pool,ca$panel=="central")
      # At M13's exact 15%/10% mandate, feasibility must agree for all
      # matching menus/groups; utility optimization must match if executed.
      u<-old[old$context_id==ca$context_id&old$group==group&old$menu==menu,]
      if(nrow(u)){
        f<-q$feasibility[q$feasibility$cap==.1&q$feasibility$floor==.15,];check(nrow(u)==1&&nrow(f)==1&&(u$status=="OPTIMAL_CERTIFIED")== (f$status=="FEASIBLE_WITNESS")&&f$status!="BOUNDARY_UNRESOLVED","M14_M13_MANDATE_STATUS")
        s<-q$solutions[q$solutions$cap==.1&q$solutions$floor==.15&q$solutions$objective=="utility",]
        if(nrow(s))check(s$lower<=u$upper+EP14&&s$upper>=u$lower-EP14,"M14_M13_MANDATE_VALUE")
        checks<-checks+1
      }
    }
  }
  cat("verified",ca$context_id,"\n");flush.console()
}
cat("II-M14 independent verification:",nrow(D),"contexts;",nrow(pools),"pools;",nodes,"unique-context/group history nodes;",nrow(T$solutions),"global pricing certificates;",cols,"deterministic policy replays;",checks,"M13 mandate overlap checks\n")
