# Exact block-vectorized polynomial evaluation of a fixed lottery. In each
# monomial, trajectory-specific application probabilities are multiplied
# by training, retention and other factors already in poly18 coefficients.
# All metrics are kept aligned by actual fixed-world id.
eval23<-function(outer,bank,r,rules,sup){
 p<-poly18(outer,rules,sup);N<-length(bank$ids);out<-matrix(0,N,4,dimnames=list(NULL,c("mass","E","D","U")))
 gate9(p$completed==0,"M23_POLICY_COVERAGE")
 for(a in seq.int(1L,N,by=20000L)){
  i<-a:min(a+19999L,N);g<-bank$group[i]
  for(k in seq_len(nrow(p$pat))){
   prob<-rep(1,length(i))
   for(t in which(p$pat[k,]>0)){
    c<-p$pat[k,t];h<-bank$H[[t]]
    v<-h[i,c]
    if(c<=4)v<-v*r$screen else if(c>=9)v<-v+(1-r$screen)*h[i,c-8L]
    prob<-prob*v
   }
   out[i,]<-out[i,]+cbind(p$mass[k,g],p$E[k,g],p$D[k,g],p$U[k,g])*prob
  }
 }
 err<-max(abs(out[,"mass"]-1));gate9(err<1e-10&&all(out[,c("E","D")]>=-1e-10&out[,c("E","D")]<=1+1e-10),"M23_EXACT_MASS")
 list(v=out[,c("E","D","U"),drop=FALSE],error=err)
}
ext23<-function(v){
 ix<-c(which.min(v[,"E"]),which.max(v[,"D"]),which.min(v[,"U"]))
 list(ix=ix,ex=setNames(v[cbind(ix,1:3)],c("E","D","U")))
}
