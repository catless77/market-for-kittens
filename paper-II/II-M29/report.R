options(warn=2)
source("R/design29.R")
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected"
rd<-function(n)rd11(dest,n);D<-rd("design");Q<-rd("queries");A<-rd("anchors");old<-rd11("baseline/m28/expected","queries");R<-rd11("baseline/m28/expected","rules");F<-rd11("baseline/m28/expected","first_actions")
O<-merge(D[c("context_id","panel","H","tail","rho","cash","support")],Q,by="context_id",sort=FALSE);O<-O[match(Q$query_id,O$query_id),]
Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
put("outcomes",O)
for(pid in PREF28)for(sp in c("all","joint","nominal")){
 q<-O[O$preference_id==pid&(sp=="all"|O$support==sp),]
 put("summary",data.frame(preference_id=pid,support=sp,contexts=nrow(q),closed=sum(q$status=="CLOSED_NUMERIC"),bounded=sum(q$status=="BOUNDED"),positive_cost=sum(q$randomization_cost_lower>MARGIN29),within_material_margin=sum(q$randomization_cost_upper<=MARGIN29),unresolved_cost=sum(q$randomization_cost_lower<=MARGIN29&q$randomization_cost_upper>MARGIN29),improved_finite=sum(q$finite_gain_lower>MARGIN29),finite_closed=sum(q$finite_gap<=TOL24),median_cost_lower=median(q$randomization_cost_lower),median_cost_upper=median(q$randomization_cost_upper),max_gap=max(q$det_gap),nodes=sum(q$nodes_processed)))
}
for(id in D$context_id){
 q<-Q[Q$context_id==id,];ca<-D[D$context_id==id,];gate9(identical(q$preference_id,PREF28)&&q$det_lower[1]<=q$det_upper[2]+TOL24,"M29_NESTED")
 put("preference_expansion",cbind(ca[c("context_id","panel","H","rho","cash","support")],data.frame(p01_lower=q$det_lower[1],p01_upper=q$det_upper[1],p02_lower=q$det_lower[2],p02_upper=q$det_upper[2],premium_lower=max(0,q$det_lower[2]-q$det_upper[1]),premium_upper=max(0,q$det_upper[2]-q$det_lower[1]))))
 for(j in seq_len(nrow(q))){
  t<-q[j,];b<-target28(id,t$preference_id,A);p<-old[old$query_id==t$query_id,];r<-R[R$run_id==p$witness_run,];fa<-F[F$run_id==p$witness_run,]
  put("complexity",data.frame(context_id=id,query_id=t$query_id,mixed_columns=t$mixed_support,mixed_rule_entries=nrow(r),mixed_distinct_histories=length(unique(r$path)),mixed_root_actions=sum(fa$probability>1e-10),det_rule_entries=t$rule_count,det_first_action=t$first_action,det_first_in_mixed_root=t$first_action%in%fa$action[fa$probability>1e-10]))
  for(k in seq_len(nrow(q))){
   w<-q[k,];r0<-regret28(unlist(w[metrics27]),b)
   put("cross_preference",data.frame(context_id=id,preference_id=t$preference_id,policy_preference=w$preference_id,witness_policy=w$witness_policy,loss_lower=unname(r0["lower"]),loss_upper=unname(r0["upper"]),excess_lower=max(0,r0["lower"]-t$det_upper),excess_upper=max(0,r0["upper"]-t$det_lower)))
  }
 }
}
for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M29 cost interval, finite-pool, complexity and cross-preference reports\n")
