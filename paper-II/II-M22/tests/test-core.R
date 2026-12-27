options(warn=2)
source("R/threshold22.R")
# Construct two exact feasible utility/employment lines: stop S=.5 and
# active U=.2,E=.2. A(lambda)=max(0,.2*lambda-.3); material threshold 1.505.
S<-.5;d<-.001
q<-function(a){
 w<-ifelse(is.infinite(a),1,a/(1+a));active<-w*.2+(1-w)*.2>(1-w)*S
 h<-pmax(w*.2+(1-w)*.2,(1-w)*S)
 data.frame(lambda=a,w=w,E=ifelse(active,.2,0),U=ifelse(active,.2,S),lower=h,upper=h)
}
x<-q(c(0,1,3,6,12,Inf));z<-threshold22(x,S,d)
stopifnot(z["lower"]<=1.505+1e-12,z["upper"]>=1.505-1e-12,abs(z["upper"]-1.505)<1e-12)
# Additional certified anchors and duplicate endpoint certificates must
# tighten, not widen; the slope cap makes the threshold sharp.
y<-rbind(x,q(c(1.5,Inf)));zz<-threshold22(y,S,d)
stopifnot(zz["lower"]>=z["lower"],zz["upper"]<=z["upper"],max(abs(zz[1:2]-1.505))<1e-12)
# Better utility at zero employment weight yields threshold zero.
ix<-(1-x$w)*.6>x$upper;x$U[ix]<-.6;x$E[ix]<-0;x$lower[ix]<-x$upper[ix]<-(1-x$w[ix])*.6
stopifnot(threshold22(x,S,d)["upper"]==0)
# Relative utility monotonicity in r: any latter outside occupancy slope
# below stop occupancy (including zero) yields nonincreasing advantage.
B<-sum(.85^(1:3));r<-seq(0,.36,length.out=50)
a<-pmax(0,.4-B*r,.1-.2*r)
stopifnot(all(diff(a)<=1e-12),all(-diff(a)<=B*diff(r)+1e-12))
cat("II-M22 threshold, support augmentation, zero threshold, and relative outside-reward Lipschitz tests PASS\n")
