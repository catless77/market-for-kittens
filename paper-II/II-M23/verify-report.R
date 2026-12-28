options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
summary_only<-length(args)>1&&args[2]=="--summary-only"
source("tests/reference23.R")
nms<-c("design","regimes","queries","support","rules","first_actions","transfer","paired","union_transfer","dominance","information","thresholds","nominal_correspondence","witness_first_actions")
T<-setNames(lapply(nms,function(n)readt(dir,n)),nms);D<-T$design;Q<-T$queries;tr<-T$transfer;P<-T$paired
reg<-ref_reg23();lams<-c(3,6,Inf);pol<-c("nominal","corner","joint")
pairs<-data.frame(A=c("joint","joint","corner"),B=c("nominal","corner","nominal"))
eq<-function(a,b,tol=1e-9){
 a<-as.numeric(a);b<-as.numeric(b)
 check(length(a)==length(b)&&identical(is.na(a),is.na(b))&&identical(is.infinite(a),is.infinite(b))&&all(a[is.infinite(a)]==b[is.infinite(b)])&&near_ref(a[is.finite(a)],b[is.finite(b)],tol),"REF23_REPORT_NUMBER")
}
unique_scope<-function(a,b,k,label){check(nrow(a)==nrow(b)&&!anyDuplicated(keys(a,k))&&setequal(keys(a,k),keys(b,k)),label)}
unique_scope(tr,expand.grid(cash=c(2,6),lambda=lams,policy=pol,regime=reg$regime),c("cash","lambda","policy","regime"),"REF23_TRANSFER_SCOPE")
grid<-merge(expand.grid(cash=c(2,6),lambda=lams,regime=reg$regime),pairs,by=NULL)
unique_scope(P,grid,c("cash","lambda","regime","A","B"),"REF23_PAIR_SCOPE")
unique_scope(T$union_transfer,expand.grid(cash=c(2,6),lambda=lams,policy=pol),c("cash","lambda","policy"),"REF23_UNION_SCOPE")
unique_scope(T$dominance,merge(expand.grid(cash=c(2,6),lambda=lams),pairs,by=NULL),c("cash","lambda","A","B"),"REF23_DOMINANCE_SCOPE")
unique_scope(T$information,expand.grid(cash=c(2,6),lambda=lams),c("cash","lambda"),"REF23_INFORMATION_SCOPE")
unique_scope(T$thresholds,expand.grid(cash=c(2,6),support=pol),c("cash","support"),"REF23_THRESHOLD_SCOPE")
unique_scope(T$nominal_correspondence,expand.grid(cash=c(2,6),lambda=lams),c("cash","lambda"),"REF23_NOMINAL_SCOPE")
check(nrow(T$witness_first_actions)==18*length(ACTIONS)&&!anyDuplicated(keys(T$witness_first_actions,c("query_id","action"))),"REF23_FIRST_SCOPE")
if(!summary_only){
 x<-ref_input22(read_ref19(),"low_heavy_J3_B26","full");b<-ref_bank23(x$A,x$B);d<-read_ref11("baseline/m11/config")
 for(j in seq_len(nrow(reg))){
  rr<-reg[j,];bank<-ref_shockbank23(b,rr)
  for(cash in c(2,6)){
   ca<-D[D$cash==cash,][1,];g<-ref_graph15(d,ref_transform23(x$B,rr),ca,x$ids,"hidden")
   for(lam in lams){
    rows<-tr[tr$cash==cash&tr$lambda==lam&tr$regime==rr$regime,];w<-if(is.infinite(lam))1 else lam/(1+lam)
    v<-list()
    for(i in seq_len(nrow(rows))){
     z<-rows[i,];q<-Q[Q$query_id==z$query_id,];check(nrow(q)==1&&q$lambda==lam&&D$cash[match(q$context_id,D$context_id)]==cash&&D$support[match(q$context_id,D$context_id)]==z$policy,"REF23_TRANSFER_ID")
     p<-T$support[T$support$run_id==q$witness_run,];r<-T$rules[T$rules$run_id==q$witness_run,]
     v[[z$policy]]<-ref_full23(g,bank,r,p);a<-ref_ext23(v[[z$policy]])
     eq(as.numeric(z[c("E","D","U","score","joint_min")]),c(a,w*a["E"]+(1-w)*a["U"],min(w*v[[z$policy]][,"E"]+(1-w)*v[[z$policy]][,"U"])))
     check(z$feasible==(a["D"]<=.1+1e-8),"REF23_TRANSFER_FEASIBLE")
    }
    for(i in 1:3){
     a<-pairs$A[i];bb<-pairs$B[i];v0<-v[[a]];v1<-v[[bb]]
     V<-list(v0[,"E"]-v1[,"E"],v1[,"D"]-v0[,"D"],v0[,"U"]-v1[,"U"],w*(v0[,"E"]-v1[,"E"])+(1-w)*(v0[,"U"]-v1[,"U"]))
     z<-P[P$cash==cash&P$lambda==lam&P$regime==rr$regime&P$A==a&P$B==bb,]
     eq(as.numeric(z[c("min_E","max_E","min_D_improvement","max_D_improvement","min_U","max_U","min_weighted","max_weighted")]),unlist(lapply(V,range)))
    }
   }
   rm(g);invisible(gc())
  }
  cat("independent transfer",rr$regime,"all 18 policies\n");flush.console()
 }
}
# Independently recompute aggregate conclusions from exact transfer receipts.
dyn<-readt("baseline/m11/config","dynamics")
S<-dyn$stop_reward+sum(.18*dyn$discount^(1:3))+dyn$terminal_outside*dyn$discount^4
old<-readt("baseline/m22/expected","queries")
for(cash in c(2,6))for(lam in lams){
 w<-if(is.infinite(lam))1 else lam/(1+lam)
 q<-Q[Q$context_id%in%D$context_id[D$cash==cash]&Q$lambda==lam,];q$policy<-D$support[match(q$context_id,D$context_id)]
 q<-q[match(pol,q$policy),];check(nrow(q)==3&&!anyNA(q$query_id),"REF23_QUERY_POLICY")
 j<-q[3,];n<-q[1,];k<-q[2,]
 base<-old[old$context_id==(if(cash==2)"s007"else"s009")&old$lambda==lam,]
 z<-T$nominal_correspondence[T$nominal_correspondence$cash==cash&T$nominal_correspondence$lambda==lam,]
 eq(as.numeric(z[c("m22_lower","m22_upper","m23_lower","m23_upper")]),c(base$lower,base$upper,n$lower,n$upper))
 check(n$lower<=base$upper+1e-8&&base$lower<=n$upper+1e-8,"REF23_BASELINE")
 z<-T$information[T$information$cash==cash&T$information$lambda==lam,]
 eq(as.numeric(z[c("nominal_lower","nominal_upper","corner_lower","corner_upper","joint_lower","joint_upper","corner_gap_lower","corner_gap_upper","nominal_gap_lower","nominal_gap_upper","exit_score")]),c(n$lower,n$upper,k$lower,k$upper,j$lower,j$upper,max(0,k$lower-j$upper),max(0,k$upper-j$lower),max(0,n$lower-j$upper),max(0,n$upper-j$lower),if(is.infinite(lam))NA_real_ else (1-w)*S))
 check(j$lower<=min(n$upper,k$upper)+1e-8,"REF23_SUPPORT_ORDER")
 for(i in 1:3){
  a<-q[i,];z<-tr[tr$cash==cash&tr$lambda==lam&tr$policy==a$policy,];check(all(z$query_id==a$query_id),"REF23_TRANSFER_QUERY")
  eq(z$score,w*z$E+(1-w)*z$U);check(all(z$joint_min>=z$score-1e-9)&&all(z$feasible==(z$D<=.1+1e-8)),"REF23_TRANSFER_SCORE")
  e<-min(z$E);dd<-max(z$D);u<-min(z$U);score<-w*e+(1-w)*u;ok<-dd<=.1+1e-8
  z0<-T$union_transfer[T$union_transfer$cash==cash&T$union_transfer$lambda==lam&T$union_transfer$policy==a$policy,]
  eq(as.numeric(z0[c("E","D","U","score","score_shortfall_lower","score_shortfall_upper","exit_advantage")]),c(e,dd,u,score,if(ok)max(0,j$lower-score)else NA_real_,if(ok)max(0,j$upper-score)else NA_real_,if(is.infinite(lam))NA_real_ else u+lam*e-S))
  check(z0$feasible==ok,"REF23_UNION_FEASIBLE")
  home<-if(a$policy=="joint")c(e,dd,u)else as.numeric(z[z$regime==if(a$policy=="nominal")"r000"else"r111",c("E","D","U")])
  eq(home,as.numeric(a[c("E","D","U")]))
  ff<-T$witness_first_actions[T$witness_first_actions$query_id==a$query_id,];f<-T$first_actions[T$first_actions$run_id==a$witness_run,]
  check(all(ff$cash==cash&ff$lambda==lam&ff$support==a$policy),"REF23_FIRST_ID")
  compare(ff[c("action","probability")],f[c("action","probability")],"action","REF23 first action")
 }
 for(i in 1:3){
  a<-pairs$A[i];b<-pairs$B[i];z<-P[P$cash==cash&P$lambda==lam&P$A==a&P$B==b,];out<-T$dominance[T$dominance$cash==cash&T$dominance$lambda==lam&T$dominance$A==a&T$dominance$B==b,]
  cols<-c("min_E","max_E","min_D_improvement","max_D_improvement","min_U","max_U","min_weighted","max_weighted")
  vals<-vapply(seq_along(cols),function(j)if(j%%2)min(z[[cols[j]]])else max(z[[cols[j]]]),0.0)
  eq(as.numeric(out[cols]),vals)
  check(all(vals[seq(1,7,2)]<=vals[seq(2,8,2)]+1e-9),"REF23_PAIR_RANGE")
  lo<-vals[c(1,3,5)];hi<-vals[c(2,4,6)]
  lab<-if(all(abs(c(lo,hi))<=1e-9))"EQUIVALENT_METRICS"else if(min(lo)>= -1e-9&&max(hi)>1e-9)"A_PARETO_DOMINATES"else if(max(hi)<=1e-9&&min(lo)< -1e-9)"B_PARETO_DOMINATES"else"NO_PARETO_DOMINANCE"
  wl<-vals[7];wh<-vals[8];wl0<-if(abs(wl)<=1e-9&&abs(wh)<=1e-9)"EQUIVALENT_SCORE"else if(wl>= -1e-9)"A_WEAKLY_BETTER"else if(wh<=1e-9)"B_WEAKLY_BETTER"else"RANK_REVERSAL"
  check(out$pareto==lab&&out$pointwise_score==wl0,"REF23_DOMINANCE_LABEL")
 }
}
for(i in seq_len(nrow(D))){
 ca<-D[i,];z<-Q[Q$context_id==ca$context_id,];f<-z[is.finite(z$lambda),];e<-z$upper[is.infinite(z$lambda)]
 a<-(1+f$lambda)*f$upper-S;ix<-which(a<=.001)
 low<-max(c(0,f$lambda[ix]+(.001-a[ix])/e))
 high<-if(any(z$U-S>.001))0 else min(c(Inf,(.001+S-z$U[z$E>0])/z$E[z$E>0]))
 o<-T$thresholds[T$thresholds$cash==ca$cash&T$thresholds$support==ca$support,]
 eq(as.numeric(o[c("lower","upper","width","delta")]),c(low,high,high-low,.001))
 check(low<=high+1e-7,"REF23_THRESHOLD")
}
cat("II-M23 independent",if(summary_only)"summary only"else"full transfer and paired world replay","PASS\n")
