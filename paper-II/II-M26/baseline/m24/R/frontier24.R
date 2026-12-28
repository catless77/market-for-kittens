# Convex support envelope: affine feasible witness lines lower-bound the
# value, chords of adjacent certified supports upper-bound it.
line24<-function(z,w)z$U+(z$E-z$U)*w
lower24<-function(z,w)max(line24(z,w))
chord24<-function(z,j,w){a<-z[j,];b<-z[j+1L,];a$upper+(b$upper-a$upper)*(w-a$w)/(b$w-a$w)}
gap24<-function(z,j){
 a<-z$w[j];b<-z$w[j+1L];x<-c(a,b)
 if(nrow(z)>1)for(i in 1:(nrow(z)-1L))for(k in (i+1L):nrow(z)){
  den<-(z$E[i]-z$U[i])-(z$E[k]-z$U[k])
  if(abs(den)>1e-15){v<-(z$U[k]-z$U[i])/den;if(v>a&&v<b)x<-c(x,v)}
 }
 x<-sort(unique(x));g<-vapply(x,function(v)chord24(z,j,v)-lower24(z,v),0.0)
 gate9(min(g)> -1e-7,"M24_ENVELOPE_NESTING")
 i<-which.max(g);c(max_gap=max(0,g[i]),at=x[i])
}
# Open intervals on which some attainable line A lies strictly above
# the certified chord for B by more than the chosen margin. Exact
# affine crossings (up to floating point), not a sampled grid.
superior24<-function(A,B,j,margin=MARGIN24){
 l<-B$w[j];r<-B$w[j+1L];parts<-list()
 for(i in seq_len(nrow(A))){
  dl<-line24(A[i,],l)-chord24(B,j,l)-margin
  dr<-line24(A[i,],r)-chord24(B,j,r)-margin
  if(dl<=0&&dr<=0)next
  if(dl>0&&dr>0)z<-c(l,r)else{
   cross<-l+(r-l)*(-dl)/(dr-dl);cross<-min(r,max(l,cross))
   z<-if(dl>0)c(l,cross)else c(cross,r)
  }
  if(diff(z)>1e-13)parts[[length(parts)+1L]]<-z
 }
 if(!length(parts))return(data.frame(left=numeric(),right=numeric()))
 p<-do.call(rbind,parts);p<-p[order(p[,1],p[,2]),,drop=FALSE]
 out<-list();x<-p[1,]
 if(nrow(p)>1)for(i in 2:nrow(p)){
  if(p[i,1]<x[2])x[2]<-max(x[2],p[i,2])else{out[[length(out)+1L]]<-x;x<-p[i,]}
 }
 out[[length(out)+1L]]<-x
 m<-do.call(rbind,out);data.frame(left=m[,1],right=m[,2])
}
threshold24<-function(z,S,delta=.001){
 e<-z$upper[is.infinite(z$lambda)];f<-z[is.finite(z$lambda),];A<-(1+f$lambda)*f$upper-S
 if(e==0&&f$upper[1]<=S+delta)return(c(lower=Inf,upper=Inf))
 lo<-0;hi<-Inf
 for(j in seq_len(nrow(f)))if(A[j]<=delta&&e>0)lo<-max(lo,f$lambda[j]+(delta-A[j])/e)
 for(j in 1:(nrow(f)-1L)){
  if(A[j]<=delta){
   if(A[j+1L]<=delta)lo<-max(lo,f$lambda[j+1L])else lo<-max(lo,f$lambda[j]+(f$lambda[j+1L]-f$lambda[j])*(delta-A[j])/(A[j+1L]-A[j]))
  }
 }
 for(j in seq_len(nrow(z))){
  a<-z$U[j]-S
  if(a>delta)hi<-0 else if(z$E[j]>0)hi<-min(hi,(delta-a)/z$E[j])
 }
 gate9(lo<=hi+1e-7,"M24_THRESHOLD_ORDER")
 c(lower=lo,upper=hi)
}
