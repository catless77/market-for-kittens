# The certified threshold for material improvement over immediate stop:
# inf{lambda>=0: max_pi(U(pi)+lambda*E(pi))-S > delta}.
threshold22<-function(q,S,delta=.001){
 finite<-q[is.finite(q$lambda),];finite<-finite[order(finite$lambda),];a<-finite$lambda
 u<-pmax(0,finite$upper*(1+a)-S);Emax<-min(q$upper[is.infinite(q$lambda)])
 stopifnot(is.finite(Emax),Emax>0)
 lo<-0
 for(i in which(u<=delta))lo<-max(lo,a[i]+(delta-u[i])/Emax)
 for(i in seq_len(length(a)-1L))for(j in (i+1L):length(a)){
  if(u[i]<=delta){
   if(u[j]<=delta)lo<-max(lo,a[j])else lo<-max(lo,a[i]+(a[j]-a[i])*(delta-u[i])/(u[j]-u[i]))
  }
 }
 hi<-Inf
 for(i in seq_len(nrow(q))){
  if(q$U[i]-S>delta)hi<-0
  if(q$E[i]>1e-12)hi<-min(hi,max(0,(delta+S-q$U[i])/q$E[i]))
 }
 stopifnot(lo<=hi+1e-7)
 c(lower=lo,upper=hi,gap=hi-lo)
}
