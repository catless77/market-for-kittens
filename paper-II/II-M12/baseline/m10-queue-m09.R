# Exact finite queue in floating arithmetic: weighted sampling of distinct
# candidates, stop after J hires, B evaluations, or no remaining applicants.
queue9<-function(weight,pass){
  cache<-new.env(hash=TRUE,parent=emptyenv());zero<-numeric(12)
  eval<-function(n,J,B){
    if(J<=0||B<=0||sum(n)==0)return(zero)
    B<-min(B,sum(n));J<-min(J,B);k<-paste(c(n,J,B),collapse=",")
    ans<-get0(k,cache,inherits=FALSE);if(!is.null(ans))return(ans)
    ans<-zero;den<-sum(n*weight)
    for(i in which(n>0)){
      prob<-n[i]*weight[i]/den
      n1<-n;n1[i]<-n1[i]-1
      z<-zero;z[i]<-1;z[i+6L]<-pass[i]
      if(pass[i]>0)z<-z+pass[i]*eval(n1,J-1L,B-1L)
      if(pass[i]<1)z<-z+(1-pass[i])*eval(n1,J,B-1L)
      ans<-ans+prob*z
    }
    assign(k,ans,cache);ans
  }
  list(eval=eval,cache=cache)
}
OUT9<-c("participants","applications","intake_tokens","screen_slots","expected_screened","expected_hires","expected_retained","expected_flags","expected_false_flags",
  "expected_inaccurate_hires","expected_high_hires","vacancy_fill","expected_screen_tokens","intake_cost","screen_cost","applicant_payoff","firm_payoff","welfare",
  "inaccurate_count","inaccurate_share","enhanced_count","enhanced_accuracy","enhanced_high_skill",
  paste0("screen_",AC9),paste0("hire_",AC9),paste0("pay_",CAT9))
outcome9<-function(n,J,budget,reg,t,p,queue){
  x<-n[ACTIVE9];N<-sum(x);T<-sum(x*t$tickets);intake<-p$intake_tokens*T
  slots<-max(0,floor((budget-intake)/reg$eval_tokens))
  q<-queue(x,J,slots);S<-q[1:6];H<-q[7:12];F<-S*t$flag;R<-H*t$retain
  gate9(all(S>=-TOL9&S<=x+TOL9)&&all(H>=-TOL9&H<=S+TOL9)&&sum(S)<=min(N,slots)+TOL9&&sum(H)<=J+TOL9&&
    near9(H,S*t$pass)&&intake+reg$eval_tokens*sum(S)<=budget+TOL9,"M09_QUEUE_ACCOUNTING")
  pay<-rep(NA_real_,8);pay[c(1,5)]<-0
  pp<-ifelse(x>0,(H*t$private_hire-F*p$worker_flag)/pmax(x,1)-t$effort,NA_real_)
  pay[ACTIVE9]<-pp
  # Absent category payoffs are undefined (including alternatives at this
  # profile); a deviation uses its actual payoff in the neighboring profile.
  Ap<-sum(x*ifelse(is.na(pp),0,pp));Ic<-p$intake_cost*T;Sc<-reg$eval_cost*sum(S)
  Fi<-sum(H*t$firm_hire-F*t$flagcost)-Ic-Sc
  bad<-c(3,6);truth<-setdiff(1:6,bad);enh<-c(2,3,5,6);high<-4:6;ic<-sum(x[bad]);ec<-sum(x[enh])
  v<-c(N,T,intake,slots,sum(S),sum(H),sum(R),sum(F),sum(F[truth]),sum(H[bad]),sum(H[high]),if(J>0)sum(H)/J else NA_real_,
    reg$eval_tokens*sum(S),Ic,Sc,Ap,Fi,Ap+Fi,ic,if(N>0)ic/N else NA_real_,ec,
    if(ec>0)sum(x[c(2,5)])/ec else NA_real_,if(ec>0)sum(x[c(5,6)])/ec else NA_real_,S,H,pay)
  setNames(v,OUT9)
}
