options(warn=2)
source("R/design27.R")
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected"
rd<-function(n)rd11(dest,n);D<-rd("design");Q<-rd("queries");FA<-rd("first_actions");d<-read20()$X$d
Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
delta<-.001;margin<-1e-6
contrast_status<-function(l,u)if(l>margin)"POSITIVE"else if(u< -margin)"NEGATIVE"else if(l>= -margin&&u<=margin)"WITHIN_MARGIN"else"UNRESOLVED"
for(i in seq_len(nrow(Q))){
 q<-Q[i,];ca<-D[match(q$context_id,D$context_id),];S<-stop26(d,ca);lam<-q$lambda
 al<-if(is.finite(lam))(1+lam)*q$lower-S else NA_real_;au<-if(is.finite(lam))(1+lam)*q$upper-S else NA_real_
 g<-FA[FA$run_id==q$witness_run,];root<-paste(sprintf("%s=%.10f",g$action[g$probability>1e-10],g$probability[g$probability>1e-10]),collapse="|")
 state<-if(!is.finite(lam))"CAREER_ONLY"else if(al>delta)"MATERIAL"else if(au<=delta)"WITHIN_TOL"else"UNRESOLVED"
 put("outcomes",cbind(ca[c("context_id","panel","H","tail","rho","cash","support")],q[c("query_id","objective_id","objective","lambda","w","lower","upper",metrics27)],data.frame(advantage_lower=al,advantage_upper=au,material=state,stop_value=S,worst_censored_first=ca$H+1-ca$H*q$T,guaranteed_career_periods=ca$H*q$C,witness_root=root)))
}
O<-bind9(Z$outcomes)
for(i in seq_len(nrow(D))){
 ca<-D[i,];id<-ca$context_id;qs<-Q[Q$context_id==id,];z<-qs[is.infinite(qs$lambda),];z<-z[match(OUT27,z$objective),]
 gate9(nrow(z)==4&&z$lower[1]<=z$upper[2]+2e-7&&z$lower[3]<=z$upper[4]+2e-7&&z$lower[4]<=z$upper[2]+2e-7,"M27_OPTIMAL_ENDPOINT_ORDER")
 put("career_maxima",cbind(ca[c("context_id","panel","H","rho","cash","support")],as.data.frame(setNames(as.list(z$lower),paste0(OUT27,"_lower"))),as.data.frame(setNames(as.list(z$upper),paste0(OUT27,"_upper"))),data.frame(best_worst_censored_first_lower=ca$H+1-ca$H*z$upper[4],best_worst_censored_first_upper=ca$H+1-ca$H*z$lower[4],best_guaranteed_career_periods_lower=ca$H*z$lower[3],best_guaranteed_career_periods_upper=ca$H*z$upper[3])))
 z<-qs[qs$lambda==6,]
 for(j in seq_len(nrow(z))){
  candidate<-z[j,];loss<-list()
  for(k in seq_len(nrow(z))){
   target<-z[k,];score<-score27(unlist(candidate[metrics27]),weights27(target))
   gate9(score<=target$upper+2e-7,"M27_CROSS_OBJECTIVE_BOUND")
   l<-max(0,target$lower-score);u<-max(0,target$upper-score)
   r<-data.frame(context_id=id,candidate=candidate$objective,target=target$objective,candidate_run=candidate$witness_run,target_query=target$query_id,candidate_score=score,loss_lower=l,loss_upper=u)
   put("cross_objective",r);loss[[k]]<-r
  }
  r<-bind9(loss);put("candidate_tradeoffs",data.frame(context_id=id,candidate=candidate$objective,candidate_run=candidate$witness_run,worst_loss_lower=max(r$loss_lower),worst_loss_upper=max(r$loss_upper)))
 }
}
A<-bind9(Z$candidate_tradeoffs);Z$candidate_tradeoffs<-list()
for(id in D$context_id){
 z<-A[A$context_id==id,];z$eligible_among_candidates<-z$worst_loss_lower<=min(z$worst_loss_upper)+margin
 z$certified_unique_among_candidates<-vapply(seq_len(nrow(z)),function(i)all(z$worst_loss_upper[i]+margin<z$worst_loss_lower[-i]),TRUE)
 put("candidate_tradeoffs",z)
}
for(panel in unique(D$panel))for(sp in c("joint","nominal"))for(k in c(OUT27,"balanced")){
 q<-O[O$panel==panel&O$support==sp&O$objective==k&O$lambda==6,];q<-q[order(q$cash),];first<-function(ok)if(any(ok))min(q$cash[ok])else NA_integer_
 put("liquidity_cutoffs",data.frame(panel=panel,support=sp,objective=k,lambda=6,tested_cash=paste(q$cash,collapse="|"),first_possible_material=first(q$material%in%c("UNRESOLVED","MATERIAL")),first_certified_material=first(q$material=="MATERIAL"),states=paste(q$material,collapse="|")))
}
pairs<-data.frame(A=c("prefix3","base4","base4","hold5","hold5","rebound5"),B=c("base4","hold5","rebound5","rebound5","hold5_duration","rebound5_duration"),contrast=c("H4_minus_H3","H5_hold_minus_H4","H5_rebound_minus_H4","rebound_minus_hold_H5","duration_minus_hold_H5","duration_minus_rebound_H5"))
for(j in seq_len(nrow(pairs)))for(sp in c("joint","nominal"))for(cash in if(sp=="joint")2:6 else 3L)for(oid in objectives27()$objective_id){
 a<-O[O$panel==pairs$A[j]&O$cash==cash&O$support==sp&O$objective_id==oid,];b<-O[O$panel==pairs$B[j]&O$cash==cash&O$support==sp&O$objective_id==oid,]
 gate9(nrow(a)==1&&nrow(b)==1,"M27_CONTRAST_SCOPE")
 lam<-a$lambda;lo<-if(is.infinite(lam))b$lower-a$upper else b$advantage_lower-a$advantage_upper
 hi<-if(is.infinite(lam))b$upper-a$lower else b$advantage_upper-a$advantage_lower
 put("contrasts",data.frame(contrast=pairs$contrast[j],cash=cash,support=sp,objective=a$objective,lambda=lam,quantity=if(is.infinite(lam))"max_guaranteed_normalized_endpoint"else"unscaled_advantage_over_own_stop",lower=lo,upper=hi,status=contrast_status(lo,hi),A_material=a$material,B_material=b$material))
}
prior<-rd11("baseline/m26/expected","outcomes")
for(i in seq_len(nrow(O))){
 a<-O[i,];if(a$rho!=1||a$objective!="E")next
 b<-prior[prior$panel==a$panel&prior$support==a$support&prior$cash==a$cash&prior$lambda==a$lambda,]
 gate9(nrow(b)==1&&a$lower<=b$upper+2e-7&&b$lower<=a$upper+2e-7,"M27_M26_CORRESPONDENCE")
 put("prior_correspondence",data.frame(context_id=a$context_id,prior_context_id=b$context_id,panel=a$panel,cash=a$cash,support=a$support,lambda=a$lambda,M26_lower=b$lower,M26_upper=b$upper,M27_lower=a$lower,M27_upper=a$upper,overlap_with_tolerance=TRUE))
}
for(rho in c(1,.85))for(spell in 0:4)put("duration_audit",data.frame(rho=rho,completed_noncareer_periods=spell,hire_multiplier=rho^spell,reallocated_hire_fraction=1-rho^spell,flag_multiplier=1))
for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M27 reports: outcomes, maxima, cutoffs, contrasts, cross-objective losses, candidate tradeoffs, prior correspondence, duration audit\n")
