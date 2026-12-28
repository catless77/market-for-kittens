options(warn=2)
source("R/design26.R")
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected"
rd<-function(n)rd11(dest,n);D<-rd("design");F<-rd("frontiers");A<-rd("anchors");R<-rd("refinement");Q<-rd("queries");P<-rd("pure_focus");FA<-rd("first_actions")
oldB<-rd11("baseline/m25/expected","best_pure")
Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
for(di in seq_len(nrow(D))){
 ca<-D[di,];id<-ca$context_id;a<-A[A$context_id==id,];f<-F[F$context_id==id,];r<-R[R$context_id==id,]
 gate9(nrow(a)==4&&near9(a$w,W26,1e-12),"M26_REPORT_ANCHORS")
 for(i in seq_len(nrow(a))){
  z<-a[i,];w<-z$w;lam<-z$lambda;lo<-lower24(f,w);hi<-z$upper;S<-r$stop_value
  al<-if(is.finite(lam))(1+lam)*lo-S else NA_real_;au<-if(is.finite(lam))(1+lam)*hi-S else NA_real_
  state<-if(!is.finite(lam))"EMPLOYMENT_ONLY"else if(al>DELTA25)"MATERIAL"else if(au<=DELTA25)"WITHIN_TOL"else"UNRESOLVED"
  # Witness metrics (E,D,U,X,R) are the anchor policy's, not separately
  # extremized over optimal policies. Lower envelope can use other lines.
  q<-Q[Q$query_id==z$query_id&Q$context_id==id,];root<-NA_character_
  if(nrow(q)){g<-FA[FA$run_id==q$witness_run,];root<-paste(sprintf("%s=%.10f",g$action[g$probability>1e-10],g$probability[g$probability>1e-10]),collapse="|")}
  put("outcomes",data.frame(context_id=id,panel=ca$panel,H=ca$H,cash=ca$cash,support=ca$support,lambda=lam,w=w,lower=lo,upper=hi,advantage_lower=al,advantage_upper=au,material=state,witness_E=z$E,witness_D=z$D,witness_U=z$U,witness_X=z$X,witness_recovery=z$R,witness_root=root))
 }
 z<-a[nrow(a),];put("horizon_summary",data.frame(context_id=id,panel=ca$panel,H=ca$H,cash=ca$cash,support=ca$support,employment_lower=lower24(f,1),employment_upper=z$upper,threshold_lower=r$final_lower,threshold_upper=r$final_upper,threshold_status=r$status,frontier_gap=r$final_gap,stop_value=r$stop_value))
}
O<-bind9(Z$outcomes)
# Within-support contrasts at matched cash; horizon changes compare
# terminal employment at different dates, NOT a common terminal event.
pairs<-data.frame(A=c("prefix3","base4","base4","hold5","hold5_no_recovery"),B=c("base4","hold5","rebound5","rebound5","hold5"),contrast=c("H4_minus_H3","H5_hold_minus_H4","H5_rebound_minus_H4","rebound_minus_hold_H5","recovery_enabled_minus_disabled_H5"))
for(j in seq_len(nrow(pairs)))for(sp in c("nominal","joint"))for(cash in 2:6)for(w in W26){
 a<-O[O$panel==pairs$A[j]&O$cash==cash&O$support==sp&abs(O$w-w)<1e-12,];b<-O[O$panel==pairs$B[j]&O$cash==cash&O$support==sp&abs(O$w-w)<1e-12,];if(!nrow(a)||!nrow(b))next
 lam<-a$lambda;lo<-if(is.infinite(lam))b$lower-a$upper else b$advantage_lower-a$advantage_upper
 hi<-if(is.infinite(lam))b$upper-a$lower else b$advantage_upper-a$advantage_lower
 nested<-pairs$contrast[j]=="recovery_enabled_minus_disabled_H5"
 if(nested){gate9(hi>=-1e-8,"M26_RECOVERY_NESTING");lo<-max(0,lo);hi<-max(0,hi)}
 put("contrasts",data.frame(contrast=pairs$contrast[j],cash=cash,support=sp,lambda=lam,quantity=if(is.infinite(lam))"terminal_E"else"unscaled_advantage_over_own_stop",lower=lo,upper=hi,status=if(lo>1e-6)"POSITIVE"else if(hi< -1e-6)"NEGATIVE"else if(lo>=-1e-6&&hi<=1e-6)"WITHIN_MARGIN"else"UNRESOLVED",A_material=a$material,B_material=b$material))
 if(nested)put("recovery_comparison",data.frame(cash=cash,support=sp,lambda=lam,gain_lower=lo,gain_upper=hi,enabled_witness_D=b$witness_D,enabled_witness_X=b$witness_X,enabled_witness_recovery=b$witness_recovery,disabled_witness_D=a$witness_D,disabled_witness_X=a$witness_X,disabled_witness_recovery=a$witness_recovery))
}
for(panel in unique(D$panel))for(sp in c("nominal","joint"))for(lam in c(0,3,6)){
 q<-O[O$panel==panel&O$support==sp&abs(O$lambda-lam)<1e-12,];q<-q[order(q$cash),];first<-function(ok)if(any(ok))min(q$cash[ok])else NA_integer_
 put("liquidity_cutoffs",data.frame(panel=panel,support=sp,lambda=lam,tested_cash=paste(q$cash,collapse="|"),first_possible_material=first(q$material%in%c("UNRESOLVED","MATERIAL")),first_certified_material=first(q$material=="MATERIAL"),states=paste(q$material,collapse="|")))
}
# Focus comparisons include the matching M25 baseline pure-root results.
for(i in seq_len(nrow(D))){
 ca<-D[i,];id<-ca$context_id
 if(!((ca$cash==3&&ca$support=="nominal")||(ca$cash==4&&ca$support=="joint"))||!ca$panel%in%c("prefix3","base4","hold5","rebound5"))next
 lam<-if(ca$cash==3)3 else 6
 z<-O[O$context_id==id&abs(O$lambda-lam)<1e-12,]
 if(ca$panel=="base4"){
  q<-oldB[oldB$cash==ca$cash&oldB$support==ca$support&abs(oldB$lambda-lam)<1e-12,];lo<-q$pure_lower;hi<-q$pure_upper;elig<-q$eligible;origin<-"M25_INHERITED"
 }else{
  q<-P[P$context_id==id&P$status!="INFEASIBLE_PROVED",];gate9(nrow(q)>0,"M26_FOCUS");lo<-max(q$lower);hi<-max(q$upper);elig<-paste(q$class[q$upper>=lo-MARGIN24],collapse="|");origin<-"M26_CLASS"
 }
 ml<-max(0,z$lower-hi);mu<-max(0,z$upper-lo);gate9(z$upper>=lo-1e-8,"M26_FLEX_NESTING")
 put("focus_summary",data.frame(context_id=id,panel=ca$panel,cash=ca$cash,support=ca$support,lambda=lam,pure_lower=lo,pure_upper=hi,eligible=elig,flex_lower=z$lower,flex_upper=z$upper,mixing_gap_lower=ml,mixing_gap_upper=mu,strict_mixing_advantage=ml>MARGIN24,origin=origin))
}
# Return-to-initial-kernel is not guaranteed to improve all hire
# probabilities: audit actual matched worlds (counts, not probabilities).
x<-read20();y<-subset22(x,SC23,"full");bank<-bank23(y)
for(j in 1:4){
 d<-bank$H[[1]][,j]-bank$H[[4]][,j]
 put("tail_audit",data.frame(skill=c("L","L","H","H")[j],action=rep(c("basic","evidence"),2)[j],lower=sum(d< -1e-12),equal=sum(abs(d)<=1e-12),higher=sum(d>1e-12),min_change=min(d),max_change=max(d)))
}
for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M26 horizon and recovery contrasts, threshold cutoffs and focused class report PASS\n")
