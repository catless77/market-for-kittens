options(warn=2)
source("R/design28.R")
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected"
D<-rd11(dest,"design");Q<-rd11(dest,"queries");A<-rd11(dest,"anchors");F<-rd11(dest,"first_actions");old<-rd11("baseline/m27/expected","queries")
Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
for(i in seq_len(nrow(D))){
 ca<-D[i,];id<-ca$context_id;q<-Q[Q$context_id==id,];orig<-old[old$context_id==id,]
 gate9(identical(q$preference_id,PREF28)&&nrow(orig)==9,"M28_REPORT_SCOPE")
 for(j in seq_len(nrow(q))){
  t<-q[j,];b<-target28(id,t$preference_id,A);g<-unlist(t[metrics27]);r<-regret28(g,b);z<-loss28(g,b)
  gate9(abs(r["upper"]-t$upper)<=1e-9&&r["lower"]<=t$upper+1e-9,"M28_REPORT_WITNESS")
  for(k in seq_len(nrow(b)))put("vertex_sacrifice",data.frame(context_id=id,preference_id=t$preference_id,witness_run=t$witness_run,vertex=b$objective_id[k],score=unname(z$score[k]),loss_lower=max(0,z$lower[k]),loss_upper=max(0,z$upper[k])))
  fa<-F[F$run_id==t$witness_run,];root<-paste(sprintf("%s=%.10f",fa$action[fa$probability>1e-10],fa$probability[fa$probability>1e-10]),collapse="|")
  pool<-if(t$preference_id=="p01")orig[orig$lambda==6,]else orig
  vals<-lapply(seq_len(nrow(pool)),function(k){
   v<-pool[k,];r<-regret28(unlist(v[metrics27]),b)
   data.frame(context_id=id,preference_id=t$preference_id,candidate=v$objective_id,candidate_run=v$witness_run,loss_lower=unname(r["lower"]),loss_upper=unname(r["upper"]))
  });vals<-bind9(vals);put("finite_candidates",vals)
  l<-min(vals$loss_lower);u<-min(vals$loss_upper);bal<-vals[vals$candidate=="o09",]
  gate9(t$lower<=u+2e-7,"M28_GLOBAL_DOMINANCE")
  put("outcomes",cbind(ca[c("context_id","panel","H","tail","rho","cash","support")],t[c("preference_id","lower","upper",metrics27,"witness_run","status")],data.frame(worst_vertex_lower=b$objective_id[which.max(z$lower)],worst_vertex_upper=b$objective_id[which.max(z$upper)],best_finite_lower=l,best_finite_upper=u,finite_gain_lower=max(0,l-t$upper),finite_gain_upper=max(0,u-t$lower),balanced_lower=bal$loss_lower,balanced_upper=bal$loss_upper,balanced_gain_lower=max(0,bal$loss_lower-t$upper),balanced_gain_upper=max(0,bal$loss_upper-t$lower),witness_root=root)))
  for(k in seq_len(nrow(q))){
   v<-q[k,];r<-regret28(unlist(v[metrics27]),b)
   put("cross_preference",data.frame(context_id=id,preference_id=t$preference_id,policy_preference=v$preference_id,witness_run=v$witness_run,loss_lower=unname(r["lower"]),loss_upper=unname(r["upper"]),excess_lower=max(0,r["lower"]-t$upper),excess_upper=max(0,r["upper"]-t$lower)))
  }
 }
 gate9(q$lower[1]<=q$upper[2]+2e-7,"M28_NESTED")
 put("preference_expansion",cbind(ca[c("context_id","panel","H","rho","cash","support")],data.frame(p01_lower=q$lower[1],p01_upper=q$upper[1],p02_lower=q$lower[2],p02_upper=q$upper[2],premium_lower=max(0,q$lower[2]-q$upper[1]),premium_upper=max(0,q$upper[2]-q$lower[1]))))
}
for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M28 reports: full vertex losses, finite comparators, preference expansion, cross-policy sacrifice\n")
