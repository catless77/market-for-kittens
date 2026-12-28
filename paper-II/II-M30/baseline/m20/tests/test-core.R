options(warn=2)
source("R/design20.R")
a<-list(w=0,E=0,U=.5,upper=.5)
b<-list(w=1,E=.2,U=.3,upper=.2)
z<-interval20(a,b)
stopifnot(abs(z$gap-.1)<1e-12,abs(z$at-.5)<1e-12)
# The convex upper chord is conservative for an entire continuum of weights.
w<-seq(0,1,length.out=1001)
stopifnot(all(.5-.3*w>=pmax(.5-.5*w,.3-.1*w)-1e-12))
g<-list(W=2L,env=c("a","b"))
s<-spec20(g,.4,.1,.07,c(.5,.4))
stopifnot(identical(s$rows,c("sum","cap:a","cap:b","regret_cap:a","regret_cap:b","E:a","E:b","U:a","U:b")),
          all(abs(s$b[4:5]-c(-.43,-.33))<1e-12),
          all(s$index[4:5]==1:2),all(s$sgn[4:5]==-1),
          all(colSums(s$aux)==2),all(s$obj==c(.4,.6)))
for(w in c(0,1)){
 s<-spec20(g,w,0,Inf,c(.5,.4));stopifnot(ncol(s$aux)==1,nrow(s$aux)==5,s$obj==1)
}
# Ex ante mixing: lower guarantees are concave and upper guarantees convex.
A<-cbind(E=c(.1,.3),U=c(.6,.4),D=c(0,.1))
B<-cbind(E=c(.5,.2),U=c(.2,.7),D=c(.2,0))
O<-c(.8,.9)
for(t in seq(0,1,length.out=21)){
 C<-(1-t)*A+t*B
 stopifnot(min(C[,"E"])+1e-12>=(1-t)*min(A[,"E"])+t*min(B[,"E"]),
 min(C[,"U"])+1e-12>=(1-t)*min(A[,"U"])+t*min(B[,"U"]),
 max(C[,"D"])<=(1-t)*max(A[,"D"])+t*max(B[,"D"])+1e-12,
 max(O-C[,"U"])<=(1-t)*max(O-A[,"U"])+t*max(O-B[,"U"])+1e-12)
}
cat("II-M20 core: weighted support interval, sparse cap rows and auxiliary normalization, pure endpoints, and ex-ante lottery guarantees PASS\n")
