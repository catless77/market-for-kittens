options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected"
source("tests/reference26.R")
nms<-c("design","focus_design","queries","feasibility","first_actions","anchors","frontiers","adaptive","refinement","pure_focus","outcomes","horizon_summary","contrasts","recovery_comparison","liquidity_cutoffs","focus_summary","tail_audit")
T<-setNames(lapply(nms,function(n)readt(dest,n)),nms);D<-T$design;F<-T$frontiers;Q<-T$queries;A<-T$anchors;O<-T$outcomes;P<-T$pure_focus;W<-c(0,.75,6/7,1);LAMS<-c(0,3,6,Inf)
dyn<-readt("baseline/m11/config","dynamics");delta<-.001;margin<-1e-6
eq<-function(a,b,tol=1e-9){
 a<-as.numeric(a);b<-as.numeric(b)
 check(length(a)==length(b)&&identical(is.na(a),is.na(b))&&identical(is.infinite(a),is.infinite(b))&&all(a[is.infinite(a)]==b[is.infinite(b)])&&near_ref(a[is.finite(a)],b[is.finite(b)],tol),"REF26_REPORT_NUMBER")
}
scope<-function(a,b,k,label)check(nrow(a)==nrow(b)&&!anyDuplicated(keys(a,k))&&setequal(keys(a,k),keys(b,k)),label)
same<-function(a,b,fields)for(n in fields)eq(a[[n]],b[[n]])
fields<-c("lambda","w","E","D","U","X","R","lower","upper")
basefields<-setdiff(fields,c("X","R"))
lower<-function(z,w)max(z$U+(z$E-z$U)*w)
# Independent slope/intercept formulation of the maximum envelope gap.
gap<-function(z){
 z<-z[order(z$w),];m<-z$E-z$U;a<-z$U;dm<-outer(m,m,"-");da<-outer(a,a,"-")
 rr<-(-da/dm)[upper.tri(dm)&abs(dm)>1e-15];out<--Inf
 for(j in seq_len(nrow(z)-1L)){
  w0<-z$w[j];w1<-z$w[j+1];sl<-(z$upper[j+1]-z$upper[j])/(w1-w0);pts<-c(w0,w1,rr[rr>w0&rr<w1]);out<-max(out,max(vapply(pts,function(t)z$upper[j]+sl*(t-w0)-lower(z,t),0.0)))
 }
 max(0,out)
}
threshold<-function(z,S){
 z<-z[order(z$w),];e<-tail(z$upper,1);f<-z[is.finite(z$lambda),];v<-(1+f$lambda)*f$upper-S
 if(e==0&&f$upper[1]<=S+delta)return(c(Inf,Inf))
 lo<-0
 if(e>0){ix<-which(v<=delta);lo<-max(c(0,f$lambda[ix]+(delta-v[ix])/e))}
 for(i in seq_len(nrow(f)-1L))if(v[i]<=delta){
  lim<-if(v[i+1]<=delta)f$lambda[i+1]else{m<-(v[i+1]-v[i])/(f$lambda[i+1]-f$lambda[i]);(delta-(v[i]-m*f$lambda[i]))/m}
  lo<-max(lo,lim)
 }
 hi<-if(any(z$U-S>delta))0 else min(c(Inf,(S+delta-z$U[z$E>0])/z$E[z$E>0]))
 c(lo,hi)
}
oldF<-readt("baseline/m25/expected","frontiers");oldT<-readt("baseline/m25/expected","refinement");oldB<-readt("baseline/m25/expected","best_pure")
baseScope<-merge(D["context_id"],data.frame(lambda=LAMS),by=NULL)
scope(A,baseScope,c("context_id","lambda"),"REF26_ANCHOR_SCOPE")
scope(O,baseScope,c("context_id","lambda"),"REF26_OUTCOME_SCOPE")
scope(T$refinement,D,"context_id","REF26_REFINEMENT_SCOPE")
scope(T$horizon_summary,D,"context_id","REF26_SUMMARY_SCOPE")
scope(P,T$focus_design,c("context_id","class","lambda"),"REF26_PURE_SCOPE")
check(!anyDuplicated(keys(F,c("context_id","w")))&&setequal(F$context_id,D$context_id)&&!anyDuplicated(T$adaptive$query_id)&&setequal(Q$query_id,c(F$query_id[F$origin%in%c("M26_base","M26_threshold")],P$query_id[P$origin=="M26_focus"])),"REF26_FRONTIER_SCOPE")
# Exact anchor and adaptive correspondence, with prior base4 certificates.
for(i in seq_len(nrow(D))){
 ca<-D[i,];id<-ca$context_id;S<-dyn$stop_reward+sum(ca$outside_reward*dyn$discount^seq_len(ca$H-1))+dyn$terminal_outside*dyn$discount^ca$H
 a<-A[A$context_id==id,];z<-F[F$context_id==id,];r<-T$refinement[T$refinement$context_id==id,];h<-T$horizon_summary[T$horizon_summary$context_id==id,]
 eq(a$w,W);eq(a$lambda,LAMS);eq(r$stop_value,S)
 check(all(z$class=="flex")&&all(z$D<=.1+1e-8&z$lower<=z$upper+1e-8)&&near_ref(z$lower,z$w*z$E+(1-z$w)*z$U,1e-9),"REF26_FRONTIER_FEASIBLE")
 if(ca$panel=="base4"){
  q<-oldF[oldF$cash==ca$cash&oldF$support==ca$support&oldF$class=="flex",]
  check(identical(z$query_id,q$query_id)&&identical(z$status,q$status)&&all(z$origin=="M25_INHERITED"&is.na(z$X)&is.na(z$R)),"REF26_INHERITED_ID")
  same(z,q,basefields);k<-vapply(W,function(w)which.min(abs(z$w-w)),1L)
  same(a,z[k,],fields);check(identical(a$query_id,z$query_id[k])&&all(a$origin=="M25_INHERITED"),"REF26_INHERITED_ANCHOR")
  p<-oldT[oldT$cash==ca$cash&oldT$support==ca$support,];th<-c(p$threshold_final_lower,p$threshold_final_upper);g<-gap(z)
  eq(as.numeric(r[c("initial_lower","initial_upper","final_lower","final_upper","steps","initial_gap","final_gap")]),c(th,th,0,g,g))
  check(r$status=="M25_INHERITED"&&!any(T$adaptive$context_id==id),"REF26_INHERITED_REFINEMENT")
 }else{
  q<-Q[match(a$query_id,Q$query_id),]
  check(all(a$origin=="M26_base"&q$context_id==id&q$class=="flex"&q$phase=="base"&q$seq==1:4&a$status==q$status),"REF26_BASE_ID")
  same(a,q,fields);check(all(z$X<=z$D+1e-9&z$R<=z$D+1e-9&z$R>=-1e-9&z$X>=-1e-9),"REF26_DISTRESS_DIAGNOSTICS")
  if(ca$recovery=="disabled")check(all(z$R==0),"REF26_RECOVERY_DISABLED")
  th0<-threshold(a,S);g0<-gap(a);x<-a
  ad<-T$adaptive[T$adaptive$context_id==id,];check(nrow(ad)<=2&&identical(ad$step,seq_len(nrow(ad))),"REF26_ADAPTIVE_BUDGET")
  for(j in seq_len(nrow(ad))){
   v<-ad[j,];th<-threshold(x,S);check(all(is.finite(th))&&diff(th)>.10,"REF26_ADAPTIVE_CHOICE")
   lam<-mean(th);eq(c(v$lambda,v$w,v$pre_lower,v$pre_upper),c(lam,lam/(1+lam),th))
   b<-z[z$query_id==v$query_id,];q<-Q[Q$query_id==v$query_id,]
   check(nrow(b)==1&&nrow(q)==1&&q$context_id==id&&q$class=="flex"&&q$phase=="threshold"&&q$seq==j&&b$origin=="M26_threshold"&&b$status==q$status&&!any(abs(x$w-v$w)<1e-12),"REF26_ADAPTIVE_ID")
   same(b,q,fields);eq(b$w,v$w);x<-rbind(x,b);eq(c(v$post_lower,v$post_upper),threshold(x,S))
  }
  th<-threshold(x,S);g<-gap(x);check(identical(x$query_id,z$query_id),"REF26_FINAL_ROWS");same(x,z,fields)
  check(nrow(ad)==2||diff(th)<=.10||!all(is.finite(th)),"REF26_ADAPTIVE_TERMINATION")
  eq(as.numeric(r[c("initial_lower","initial_upper","final_lower","final_upper","steps","initial_gap","final_gap")]),c(th0,th,nrow(ad),g0,g))
  check(r$status==(if(diff(th)<=.10)"TARGET_MET"else if(nrow(ad)==2)"BUDGET_BOUNDED"else"UNBOUNDED"),"REF26_REFINEMENT_STATUS")
 }
 eq(as.numeric(h[c("employment_lower","employment_upper","threshold_lower","threshold_upper","frontier_gap","stop_value")]),c(lower(z,1),a$upper[4],th,g,S))
 check(h$panel==ca$panel&&h$H==ca$H&&h$cash==ca$cash&&h$support==ca$support&&h$threshold_status==r$status,"REF26_SUMMARY_ID")
 for(j in 1:4){
  b<-a[j,];v<-O[O$context_id==id&abs(O$w-b$w)<1e-12,];lo<-lower(z,b$w);hi<-b$upper;lam<-b$lambda
  al<-if(is.finite(lam))(1+lam)*lo-S else NA_real_;au<-if(is.finite(lam))(1+lam)*hi-S else NA_real_
  eq(as.numeric(v[c("lower","upper","advantage_lower","advantage_upper","witness_E","witness_D","witness_U","witness_X","witness_recovery")]),c(lo,hi,al,au,as.numeric(b[c("E","D","U","X","R")])))
  eq(v$lambda,lam)
  check(v$panel==ca$panel&&v$cash==ca$cash&&v$support==ca$support&&v$H==ca$H&&v$material==(if(!is.finite(lam))"EMPLOYMENT_ONLY"else if(al>delta)"MATERIAL"else if(au<=delta)"WITHIN_TOL"else"UNRESOLVED"),"REF26_OUTCOME_STATE")
  if(ca$panel=="base4")check(is.na(v$witness_root),"REF26_INHERITED_WITNESS")else{
   q<-Q[Q$query_id==b$query_id,];f<-T$first_actions[T$first_actions$run_id==q$witness_run,];root<-paste(sprintf("%s=%.10f",f$action[f$probability>1e-10],f$probability[f$probability>1e-10]),collapse="|")
   check(v$witness_root==root,"REF26_ROOT_WITNESS")
  }
 }
 if(ca$support=="joint"){
  nom<-O[O$panel==ca$panel&O$cash==ca$cash&O$support=="nominal",];joint<-O[O$context_id==id,]
  check(all(joint$lower<=nom$upper[match(joint$w,nom$w)]+1e-8),"REF26_SUPPORT_NESTING")
 }
}
# Independently enumerate contrasts and nested action-removal comparisons.
pairs<-list(H4_minus_H3=c("prefix3","base4"),H5_hold_minus_H4=c("base4","hold5"),H5_rebound_minus_H4=c("base4","rebound5"),rebound_minus_hold_H5=c("hold5","rebound5"),recovery_enabled_minus_disabled_H5=c("hold5_no_recovery","hold5"))
n<-0L;nr<-0L
for(k in names(pairs))for(sp in c("nominal","joint"))for(cash in 2:6)for(w in W){
 p<-pairs[[k]];a<-O[O$panel==p[1]&O$cash==cash&O$support==sp&abs(O$w-w)<1e-12,];b<-O[O$panel==p[2]&O$cash==cash&O$support==sp&abs(O$w-w)<1e-12,];if(!nrow(a)||!nrow(b))next
 lam<-a$lambda;finite<-is.finite(lam);lo<-if(finite)b$advantage_lower-a$advantage_upper else b$lower-a$upper;hi<-if(finite)b$advantage_upper-a$advantage_lower else b$upper-a$lower
 nested<-k=="recovery_enabled_minus_disabled_H5"
 if(nested){check(hi>=-1e-8,"REF26_RECOVERY_NESTING");lo<-max(0,lo);hi<-max(0,hi)}
 z<-T$contrasts[T$contrasts$contrast==k&T$contrasts$cash==cash&T$contrasts$support==sp&((is.infinite(T$contrasts$lambda)&!finite)|(finite&abs(T$contrasts$lambda-lam)<1e-12)),]
 check(nrow(z)==1&&z$quantity==(if(finite)"unscaled_advantage_over_own_stop"else"terminal_E")&&z$A_material==a$material&&z$B_material==b$material,"REF26_CONTRAST_ID");eq(c(z$lower,z$upper),c(lo,hi))
 check(z$status==(if(lo>margin)"POSITIVE"else if(hi< -margin)"NEGATIVE"else if(lo>=-margin&&hi<=margin)"WITHIN_MARGIN"else"UNRESOLVED"),"REF26_CONTRAST_STATUS");n<-n+1L
 if(nested){
  q<-T$recovery_comparison[T$recovery_comparison$cash==cash&T$recovery_comparison$support==sp&((is.infinite(T$recovery_comparison$lambda)&!finite)|(finite&abs(T$recovery_comparison$lambda-lam)<1e-12)),]
  check(nrow(q)==1,"REF26_RECOVERY_SCOPE");eq(as.numeric(q[c("gain_lower","gain_upper","enabled_witness_D","enabled_witness_X","enabled_witness_recovery","disabled_witness_D","disabled_witness_X","disabled_witness_recovery")]),c(lo,hi,b$witness_D,b$witness_X,b$witness_recovery,a$witness_D,a$witness_X,a$witness_recovery));nr<-nr+1L
 }
}
check(nrow(T$contrasts)==n&&nrow(T$recovery_comparison)==nr,"REF26_CONTRAST_SCOPE")
scope(T$liquidity_cutoffs,expand.grid(panel=unique(D$panel),support=c("nominal","joint"),lambda=c(0,3,6)),c("panel","support","lambda"),"REF26_CUTOFF_SCOPE")
for(i in seq_len(nrow(T$liquidity_cutoffs))){
 z<-T$liquidity_cutoffs[i,];q<-O[O$panel==z$panel&O$support==z$support&abs(O$lambda-z$lambda)<1e-12,];q<-q[order(q$cash),];first<-function(ok)if(any(ok))min(q$cash[ok])else NA_integer_
 eq(c(z$first_possible_material,z$first_certified_material),c(first(q$material%in%c("UNRESOLVED","MATERIAL")),first(q$material=="MATERIAL")))
 check(z$tested_cash==paste(q$cash,collapse="|")&&z$states==paste(q$material,collapse="|"),"REF26_CUTOFF_STATE")
}
# Focused entire-class comparisons and analytic stop.
for(i in seq_len(nrow(P))){
 z<-P[i,];ca<-D[D$context_id==z$context_id,];f<-T$feasibility[T$feasibility$context_id==z$context_id&T$feasibility$class==z$class,];check(nrow(f)==1,"REF26_FOCUS_RISK")
 if(f$status!="FEASIBLE")check(z$status=="INFEASIBLE_PROVED"&&all(is.na(z[c("E","D","U","X","R","lower","upper","query_id")])),"REF26_FOCUS_INFEASIBLE")else if(z$class=="stop"){
  S<-dyn$stop_reward+sum(ca$outside_reward*dyn$discount^seq_len(ca$H-1))+dyn$terminal_outside*dyn$discount^ca$H
  check(z$status=="ANALYTIC_STOP"&&z$origin=="M26_STOP"&&is.na(z$query_id),"REF26_FOCUS_STOP")
  eq(as.numeric(z[c("E","D","U","X","R","lower","upper")]),c(0,0,S,0,0,(1-z$w)*S,(1-z$w)*S))
 }else{
  q<-Q[Q$query_id==z$query_id,];check(nrow(q)==1&&q$context_id==z$context_id&&q$class==z$class&&q$phase=="focus"&&z$status==q$status&&z$origin=="M26_focus","REF26_FOCUS_ID");same(z,q,fields)
 }
}
C<-D[D$panel%in%c("prefix3","base4","hold5","rebound5")&((D$cash==3&D$support=="nominal")|(D$cash==4&D$support=="joint")),]
scope(T$focus_summary,C,"context_id","REF26_FOCUS_SUMMARY_SCOPE")
for(i in seq_len(nrow(C))){
 ca<-C[i,];id<-ca$context_id;lam<-if(ca$cash==3)3 else 6
 z<-T$focus_summary[T$focus_summary$context_id==id,];a<-O[O$context_id==id&abs(O$lambda-lam)<1e-12,]
 if(ca$panel=="base4"){q<-oldB[oldB$cash==ca$cash&oldB$support==ca$support&abs(oldB$lambda-lam)<1e-12,];lo<-q$pure_lower;hi<-q$pure_upper;elig<-q$eligible;origin<-"M25_INHERITED"}else{q<-P[P$context_id==id&P$status!="INFEASIBLE_PROVED",];lo<-max(q$lower);hi<-max(q$upper);elig<-paste(q$class[q$upper>=lo-margin],collapse="|");origin<-"M26_CLASS"}
 ml<-max(0,a$lower-hi);mu<-max(0,a$upper-lo)
 eq(as.numeric(z[c("lambda","pure_lower","pure_upper","flex_lower","flex_upper","mixing_gap_lower","mixing_gap_upper")]),c(lam,lo,hi,a$lower,a$upper,ml,mu))
 check(z$eligible==elig&&z$strict_mixing_advantage==(ml>margin)&&z$origin==origin&&z$panel==ca$panel&&z$cash==ca$cash&&z$support==ca$support,"REF26_FOCUS_SUMMARY")
}
# Independent full-bank reconstruction for tail-reset domain.
x<-ref_input22(read_ref19(),"low_heavy_J3_B26","full");b<-ref_bank23(x$A,x$B)
check(nrow(T$tail_audit)==4,"REF26_TAIL_SCOPE")
for(sk in c("L","H"))for(ac in c("basic","evidence")){
 z<-T$tail_audit[T$tail_audit$skill==sk&T$tail_audit$action==ac,];k<-paste(sk,ac,"hire");v<-b$P[[1]][[k]]-b$P[[4]][[k]]
 check(nrow(z)==1,"REF26_TAIL_KEY");eq(as.numeric(z[c("lower","equal","higher","min_change","max_change")]),c(sum(v< -1e-12),sum(abs(v)<=1e-12),sum(v>1e-12),min(v),max(v)))
}
cat("II-M26 independent anchor lineage, adaptive thresholds, horizon/recovery contrasts, focus rankings and tail audit PASS\n")
