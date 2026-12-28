options(warn=2)
source("tests/reference28.R")
argv<-commandArgs(TRUE);dest<-if(length(argv))argv[1]else"expected"
rd<-function(n)readt(dest,n);D<-rd("design");Q<-rd("queries");B<-rd("anchors");F<-rd("first_actions");old<-readt("baseline/m27/expected","queries")
O<-rd("outcomes");V<-rd("vertex_sacrifice");C<-rd("finite_candidates");X<-rd("cross_preference");P<-rd("preference_expansion")
check(nrow(O)==72&&nrow(V)==432&&nrow(C)==504&&nrow(X)==144&&nrow(P)==36,"REF28_REPORT_CARDINALITY")
check(!anyDuplicated(keys(O,c("context_id","preference_id")))&&!anyDuplicated(keys(V,c("context_id","preference_id","vertex")))&&!anyDuplicated(keys(C,c("context_id","preference_id","candidate")))&&!anyDuplicated(keys(X,c("context_id","preference_id","policy_preference")))&&!anyDuplicated(P$context_id),"REF28_REPORT_KEYS")
for(i in seq_len(nrow(D))){
 d<-D[i,];id<-d$context_id;q<-Q[Q$context_id==id,];prior<-old[old$context_id==id,];p<-P[P$context_id==id,]
 check(nrow(q)==2&&identical(q$preference_id,c("p01","p02"))&&nrow(p)==1&&q$lower[1]<=q$upper[2]+2e-7,"REF28_NESTED")
 check(near_ref(as.numeric(p[c("p01_lower","p01_upper","p02_lower","p02_upper","premium_lower","premium_upper")]),c(q$lower[1],q$upper[1],q$lower[2],q$upper[2],max(0,q$lower[2]-q$upper[1]),max(0,q$upper[2]-q$lower[1])),1e-9),"REF28_PREMIUM")
 for(j in 1:2){
  t<-q[j,];pid<-t$preference_id;b<-B[B$context_id==id,][seq_len(4*j),];a<-as.matrix(b[paste0("weight_",ra28)]);scores<-as.vector(a%*%as.numeric(t[ra28]));l<-pmax(0,b$lower-scores);u<-pmax(0,b$upper-scores)
  v<-V[V$context_id==id&V$preference_id==pid,];check(identical(v$vertex,b$objective_id)&&all(v$witness_run==t$witness_run)&&near_ref(v$score,scores,1e-9)&&near_ref(v$loss_lower,l,1e-9)&&near_ref(v$loss_upper,u,1e-9)&&near_ref(max(u),t$upper,1e-9),"REF28_VERTEX_REPORT")
  c0<-C[C$context_id==id&C$preference_id==pid,];p0<-if(j==1)prior[prior$lambda==6,]else prior
  check(identical(c0$candidate,p0$objective_id)&&identical(c0$candidate_run,p0$witness_run),"REF28_CANDIDATE_SCOPE")
  losses<-t(vapply(seq_len(nrow(p0)),function(k)ref_loss28(unlist(p0[k,ra28]),b),numeric(2)))
  check(near_ref(c0$loss_lower,losses[,1],1e-9)&&near_ref(c0$loss_upper,losses[,2],1e-9),"REF28_CANDIDATE_LOSSES")
  fl<-min(losses[,1]);fu<-min(losses[,2]);bl<-losses[nrow(p0),1];bu<-losses[nrow(p0),2]
  o<-O[O$context_id==id&O$preference_id==pid,];fa<-F[F$run_id==t$witness_run,];root<-paste(sprintf("%s=%.10f",fa$action[fa$probability>1e-10],fa$probability[fa$probability>1e-10]),collapse="|")
  check(nrow(o)==1&&identical(keys(o,c("context_id","panel","H","tail","rho","cash","support")),keys(d,c("context_id","panel","H","tail","rho","cash","support")))&&o$witness_run==t$witness_run&&o$status==t$status&&o$witness_root==root&&o$worst_vertex_lower==b$objective_id[which.max(b$lower-scores)]&&o$worst_vertex_upper==b$objective_id[which.max(b$upper-scores)],"REF28_OUTCOME_KEYS")
  check(near_ref(as.numeric(o[c("lower","upper",RMET27)]),as.numeric(t[c("lower","upper",RMET27)]),1e-9)&&near_ref(as.numeric(o[c("best_finite_lower","best_finite_upper","finite_gain_lower","finite_gain_upper","balanced_lower","balanced_upper","balanced_gain_lower","balanced_gain_upper")]),c(fl,fu,max(0,fl-t$upper),max(0,fu-t$lower),bl,bu,max(0,bl-t$upper),max(0,bu-t$lower)),1e-9)&&t$lower<=fu+2e-7,"REF28_OUTCOME_INTERVALS")
  x<-X[X$context_id==id&X$preference_id==pid,];check(identical(x$policy_preference,q$preference_id)&&identical(x$witness_run,q$witness_run),"REF28_CROSS_SCOPE")
  for(k in 1:2){r<-ref_loss28(unlist(q[k,ra28]),b);check(near_ref(as.numeric(x[k,c("loss_lower","loss_upper","excess_lower","excess_upper")]),c(r,max(0,r[1]-t$upper),max(0,r[2]-t$lower)),1e-9),"REF28_CROSS_INTERVALS")}
 }
}
cat("II-M28 independent finite-policy, vertex, nested-set and cross-preference reporting PASS\n")
