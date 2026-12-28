options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected"
source("tests/reference27.R")
rd<-function(n)readt(dest,n);D<-rd("design");Q<-rd("queries");FA<-rd("first_actions");O<-rd("outcomes")
dyn<-readt("baseline/m11/config","dynamics")
# No production report functions invoked. Reconstruct from admitted numerical
# receipts, independently keyed to the prescribed design.
out<-list()
for(i in seq_len(nrow(Q))){
 q<-Q[i,];c<-D[D$context_id==q$context_id,];H<-c$H;lam<-q$lambda
 s<-dyn$stop_reward+sum(c$outside_reward*dyn$discount^(seq_len(H-1)))+dyn$terminal_outside*dyn$discount^H
 al<-if(is.finite(lam))q$lower*(lam+1)-s else NA_real_;au<-if(is.finite(lam))q$upper*(lam+1)-s else NA_real_
 f<-FA[FA$run_id==q$witness_run&FA$probability>1e-10,]
 root<-paste(paste0(f$action,"=",formatC(f$probability,digits=10,format="f")),collapse="|")
 state<-if(is.infinite(lam))"CAREER_ONLY"else if(al>.001)"MATERIAL"else if(au<=.001)"WITHIN_TOL"else"UNRESOLVED"
 out[[i]]<-cbind(c[c("context_id","panel","H","tail","rho","cash","support")],q[c("query_id","objective_id","objective","lambda","w","lower","upper",RMET27)],data.frame(advantage_lower=al,advantage_upper=au,material=state,stop_value=s,worst_censored_first=1+H*(1-q$T),guaranteed_career_periods=H*q$C,witness_root=root))
}
same<-function(obs,expected,key,label){
 compare(obs,expected,key,label)
 # inherited generic compare tolerates infinite mismatches; explicitly
 # require both finite/NA/infinite pattern and infinity sign.
 m<-match(keys(expected,key),keys(obs,key))
 for(k in names(expected))if(is.numeric(expected[[k]])){
  a<-obs[[k]][m];b<-expected[[k]]
  check(identical(is.infinite(a),is.infinite(b))&&all(a[is.infinite(b)]==b[is.infinite(b)]),paste(label,"infinity",k))
 }
}
same(O,bnd(out),"query_id","REF27_OUTCOMES")
CM<-rd("career_maxima");CC<-rd("cross_objective");CT<-rd("candidate_tradeoffs")
out<-cross<-trade<-list()
for(i in seq_len(nrow(D))){
 c<-D[i,];H<-c$H;q<-Q[Q$context_id==c$context_id,];z<-q[is.infinite(q$lambda),];z<-z[match(ROUT27,z$objective),]
 check(nrow(z)==4&&z$lower[z$objective=="E"]<=z$upper[z$objective=="J"]+2e-7&&z$lower[z$objective=="C"]<=z$upper[z$objective=="T"]+2e-7&&z$lower[z$objective=="T"]<=z$upper[z$objective=="J"]+2e-7,"REF27_MAXIMUM_ORDER")
 r<-c[c("context_id","panel","H","rho","cash","support")]
 for(k in ROUT27){r[[paste0(k,"_lower")]]<-z$lower[z$objective==k];r[[paste0(k,"_upper")]]<-z$upper[z$objective==k]}
 r$best_worst_censored_first_lower<-1+H*(1-r$T_upper);r$best_worst_censored_first_upper<-1+H*(1-r$T_lower)
 r$best_guaranteed_career_periods_lower<-H*r$C_lower;r$best_guaranteed_career_periods_upper<-H*r$C_upper
 out[[i]]<-r
 q<-q[q$lambda==6,];a<-matrix(0,nrow(q),nrow(q));b<-a
 for(j in seq_len(nrow(q)))for(k in seq_len(nrow(q))){
  obj<-q$objective[k];v<-if(obj=="balanced")mean(as.numeric(q[j,ROUT27]))else q[[obj]][j]
  s<-(6*v+q$U[j])/7
  a[j,k]<-max(0,q$lower[k]-s);b[j,k]<-max(0,q$upper[k]-s)
  check(s<=q$upper[k]+2e-7,"REF27_CROSS_BOUND")
  cross[[length(cross)+1L]]<-data.frame(context_id=c$context_id,candidate=q$objective[j],target=obj,candidate_run=q$witness_run[j],target_query=q$query_id[k],candidate_score=s,loss_lower=a[j,k],loss_upper=b[j,k])
 }
 lo<-apply(a,1,max);hi<-apply(b,1,max)
 trade[[i]]<-data.frame(context_id=c$context_id,candidate=q$objective,candidate_run=q$witness_run,worst_loss_lower=lo,worst_loss_upper=hi,eligible_among_candidates=lo<=min(hi)+1e-6,certified_unique_among_candidates=vapply(seq_along(lo),function(j)hi[j]+1e-6<min(lo[-j]),TRUE))
}
same(CM,bnd(out),"context_id","REF27_MAXIMA")
same(CC,bnd(cross),c("context_id","candidate","target"),"REF27_CROSS_OBJECTIVE")
same(CT,bnd(trade),c("context_id","candidate"),"REF27_TRADEOFF")
out<-list();for(p in unique(D$panel))for(sp in c("joint","nominal"))for(k in c(ROUT27,"balanced")){
 z<-O[O$panel==p&O$support==sp&O$objective==k&O$lambda==6,];z<-z[order(z$cash),]
 i<-which(z$advantage_upper>.001);j<-which(z$advantage_lower>.001)
 out[[length(out)+1L]]<-data.frame(panel=p,support=sp,objective=k,lambda=6,tested_cash=paste(z$cash,collapse="|"),first_possible_material=if(length(i))z$cash[i[1]]else NA_integer_,first_certified_material=if(length(j))z$cash[j[1]]else NA_integer_,states=paste(z$material,collapse="|"))
}
same(rd("liquidity_cutoffs"),bnd(out),c("panel","support","objective"),"REF27_CUTOFFS")
pairs<-list(H4_minus_H3=c("prefix3","base4"),H5_hold_minus_H4=c("base4","hold5"),H5_rebound_minus_H4=c("base4","rebound5"),rebound_minus_hold_H5=c("hold5","rebound5"),duration_minus_hold_H5=c("hold5","hold5_duration"),duration_minus_rebound_H5=c("rebound5","rebound5_duration"))
out<-list()
for(k in names(pairs)){
 a<-O[O$panel==pairs[[k]][1],];b<-O[O$panel==pairs[[k]][2],];b<-b[match(keys(a,c("cash","support","objective_id")),keys(b,c("cash","support","objective_id"))),]
 for(j in seq_len(nrow(a))){
  fin<-is.finite(a$lambda[j]);lo<-if(fin)b$advantage_lower[j]-a$advantage_upper[j]else b$lower[j]-a$upper[j];hi<-if(fin)b$advantage_upper[j]-a$advantage_lower[j]else b$upper[j]-a$lower[j]
  state<-if(lo>1e-6)"POSITIVE"else if(hi< -1e-6)"NEGATIVE"else if(max(abs(c(lo,hi)))<=1e-6)"WITHIN_MARGIN"else"UNRESOLVED"
  out[[length(out)+1L]]<-data.frame(contrast=k,cash=a$cash[j],support=a$support[j],objective=a$objective[j],lambda=a$lambda[j],quantity=if(fin)"unscaled_advantage_over_own_stop"else"max_guaranteed_normalized_endpoint",lower=lo,upper=hi,status=state,A_material=a$material[j],B_material=b$material[j])
 }
}
same(rd("contrasts"),bnd(out),c("contrast","cash","support","objective","lambda"),"REF27_CONTRAST")
prior<-readt("baseline/m26/expected","outcomes")
a<-O[O$rho==1&O$objective=="E",];b<-prior[match(keys(a,c("panel","cash","support","lambda")),keys(prior,c("panel","cash","support","lambda"))),]
check(nrow(a)==48&&!anyNA(b$context_id)&&all(a$lower<=b$upper+2e-7&b$lower<=a$upper+2e-7),"REF27_PRIOR_OVERLAP")
same(rd("prior_correspondence"),data.frame(context_id=a$context_id,prior_context_id=b$context_id,panel=a$panel,cash=a$cash,support=a$support,lambda=a$lambda,M26_lower=b$lower,M26_upper=b$upper,M27_lower=a$lower,M27_upper=a$upper,overlap_with_tolerance=TRUE),c("context_id","lambda"),"REF27_PRIOR")
z<-expand.grid(completed_noncareer_periods=0:4,rho=c(1,.85));z$hire_multiplier<-vapply(seq_len(nrow(z)),function(i)prod(rep(z$rho[i],z$completed_noncareer_periods[i])),0.0);z$reallocated_hire_fraction<-1-z$hire_multiplier;z$flag_multiplier<-1
same(rd("duration_audit"),z,c("rho","completed_noncareer_periods"),"REF27_DURATION_AUDIT")
cat("II-M27 independent report replay PASS: 324 outcomes, 36 maxima, 900 cross-objective losses, 180 candidate rows, 60 cutoffs, 324 contrasts, 48 prior matches, 10 duration rows\n")
