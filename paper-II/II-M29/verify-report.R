options(warn=2)
source("tests/reference29.R")
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected";rd<-function(n)readt(dest,n)
D<-rd("design");Q<-rd("queries");A<-rd("anchors");O<-rd("outcomes");S<-rd("summary");P<-rd("preference_expansion");C<-rd("complexity");X<-rd("cross_preference")
old<-readt("baseline/m28/expected","queries");R<-readt("baseline/m28/expected","rules");F<-readt("baseline/m28/expected","first_actions")
check(nrow(O)==72&&nrow(S)==6&&nrow(P)==36&&nrow(C)==72&&nrow(X)==144,"REF29_REPORT_CARDINALITY")
check(identical(O$query_id,Q$query_id)&&identical(C$query_id,Q$query_id)&&identical(P$context_id,D$context_id)&&!anyDuplicated(keys(X,c("context_id","preference_id","policy_preference")))&&!anyDuplicated(keys(S,c("preference_id","support"))),"REF29_REPORT_KEYS")
qcol<-names(Q);dc<-c("context_id","panel","H","tail","rho","cash","support")
q0<-O[qcol];rownames(q0)<-NULL;check(identical(q0,Q),"REF29_OUTCOMES_QUERY")
d0<-D[match(O$context_id,D$context_id),dc];rownames(d0)<-NULL;check(identical(O[dc],d0),"REF29_OUTCOMES_DESIGN")
for(pid in c("p01","p02"))for(sp in c("all","joint","nominal")){
 q<-O[O$preference_id==pid&(sp=="all"|O$support==sp),];s<-S[S$preference_id==pid&S$support==sp,]
 n<-nrow(q);pos<-q$randomization_cost_lower>1e-6;small<-q$randomization_cost_upper<=1e-6
 vals<-c(n,sum(q$status=="CLOSED_NUMERIC"),sum(q$status=="BOUNDED"),sum(pos),sum(small),sum(!pos&!small),sum(q$finite_gain_lower>1e-6),sum(q$finite_gap<=2e-7),median(q$randomization_cost_lower),median(q$randomization_cost_upper),max(q$det_gap),sum(q$nodes_processed))
 check(nrow(s)==1&&near_ref(as.numeric(s[setdiff(names(s),c("preference_id","support"))]),vals,1e-9),"REF29_SUMMARY")
}
for(i in seq_len(nrow(D))){
 d<-D[i,];id<-d$context_id;q<-Q[Q$context_id==id,];p<-P[P$context_id==id,];check(nrow(q)==2&&identical(q$preference_id,c("p01","p02"))&&q$det_lower[1]<=q$det_upper[2]+2e-7,"REF29_PREF_NESTING")
 check(near_ref(as.numeric(p[c("p01_lower","p01_upper","p02_lower","p02_upper","premium_lower","premium_upper")]),c(q$det_lower[1],q$det_upper[1],q$det_lower[2],q$det_upper[2],max(0,q$det_lower[2]-q$det_upper[1]),max(0,q$det_upper[2]-q$det_lower[1])),1e-9)&&identical(keys(p,c("context_id","panel","H","rho","cash","support")),keys(d,c("context_id","panel","H","rho","cash","support"))),"REF29_PREMIUM")
 for(j in 1:2){
  t<-q[j,];pid<-t$preference_id;c<-C[C$query_id==t$query_id,];prior<-old[old$query_id==t$query_id,];r<-R[R$run_id==prior$witness_run,];f<-F[F$run_id==prior$witness_run,]
  check(nrow(c)==1&&c$context_id==id&&c$mixed_columns==length(unique(r$column))&&c$mixed_rule_entries==nrow(r)&&c$mixed_distinct_histories==length(unique(r$path))&&c$mixed_root_actions==sum(f$probability>1e-10)&&c$det_rule_entries==t$rule_count&&c$det_first_action==t$first_action&&c$det_first_in_mixed_root==(t$first_action%in%f$action[f$probability>1e-10]),"REF29_COMPLEXITY")
  b<-A[A$context_id==id,][seq_len(4*j),];x<-X[X$context_id==id&X$preference_id==pid,]
  check(identical(x$policy_preference,q$preference_id)&&identical(x$witness_policy,q$witness_policy),"REF29_CROSS_SCOPE")
  for(k in 1:2){z<-ref_loss28(unlist(q[k,ra28]),b);check(near_ref(as.numeric(x[k,c("loss_lower","loss_upper","excess_lower","excess_upper")]),c(z,max(0,z[1]-t$det_upper),max(0,z[2]-t$det_lower)),1e-9),"REF29_CROSS")}
 }
}
cat("II-M29 independent report and cost/complexity arithmetic PASS\n")
