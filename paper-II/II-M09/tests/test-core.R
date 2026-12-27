options(warn=2)
source("R/design.R");source("R/queue.R");source("R/game.R")
checks<-0L
assert<-function(x,msg){gate9(x,msg);checks<<-checks+1L}
# Explicit labeled-person traversal, branch on every success/failure outcome.
# Does not memoize category-count states. Test tiny queues with asymmetric
# weights, degenerate pass probabilities and caps.
brute<-function(labels,w,p,J,B){
  ret<-numeric(12)
  if(length(labels)==0||J==0||B==0)return(ret)
  den<-sum(w[labels]);for(i in seq_along(labels)){
    c<-labels[i];r<-numeric(12);r[c]<-1;r[c+6]<-p[c]
    if(p[c]>0)r<-r+p[c]*brute(labels[-i],w,p,J-1,B-1)
    if(p[c]<1)r<-r+(1-p[c])*brute(labels[-i],w,p,J,B-1)
    ret<-ret+w[c]/den*r
  };ret
}
for(w in list(rep(1,6),c(1,2,2,1,3,3)))for(p in list(c(0,.3,1,.6,.8,.2),rep(0,6),rep(1,6),rep(.5,6))){
  q<-queue9(w,p)$eval
  for(n in list(rep(0,6),c(2,0,1,0,0,1),c(0,1,0,2,1,0),c(1,1,1,1,1,1))){
    for(J in 0:3)for(B in c(0,1,3,6,9)){
      z<-q(n,J,B);b<-brute(rep(1:6,n),w,p,J,B)
      assert(near9(z,b), "LABELED_ORACLE")
      assert(sum(z[7:12])<=J+1e-10&&sum(z[1:6])<=B+1e-10&&near9(z[7:12],z[1:6]*p),"CAPS")
    }
  }
}
d<-read9();g<-d$g[1,];t<-terms9(d,g);q<-queue9(t$weight,t$pass)$eval
assert(t$weight[2]==t$weight[3]&&t$weight[5]==t$weight[6],"OBSERVABLE_PARITY")
n<-c(0,5,0,0,0,3,0,0);a<-outcome9(n,3,20,g,t,d$p,q)
n<-c(0,0,5,0,0,0,3,0);b<-outcome9(n,3,20,g,t,d$p,q)
assert(a["screen_slots"]==6&&b["screen_slots"]==2,"INTAKE_CONGESTION")
assert(a["applications"]==8&&b["applications"]==16,"TICKETS")
assert(is.na(a["enhanced_accuracy"])&&b["enhanced_accuracy"]==1,"MISSING_SHARE")
assert(near9(b["applicant_payoff"]+b["firm_payoff"],b["welfare"]),"ACCOUNTING")
assert(all(is.na(b[c("pay_L_basic","pay_H_basic","pay_L_inaccurate","pay_H_inaccurate")])),"ABSENT_PAY")
assert(near9(b[c("pay_L_out","pay_H_out")],c(0,0)),"OUTSIDE_OPTION")
assert(all(comps9(5)>=0)&&nrow(comps9(5))==choose(8,3),"COMPOSITIONS")
cat("II-M09 core:",checks,"checks\n")
