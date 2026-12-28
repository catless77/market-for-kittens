options(warn=2)
source("R/design33.R")
# Degenerate duplicated hypograph rows with known optimum.
# x1+x2=1; u1<=x1, u1<=x2, u2<=x1, u2<=x2;
# maximize .5*u1+.5*u2; both auxiliaries equal .5.
A<-rbind(c(1,1,0,0),c(-1,0,1,0),c(0,-1,1,0),c(-1,0,0,1),c(0,-1,0,1),c(-1,0,1,0))
b<-c(1,0,0,0,0,0);c0<-c(0,0,.5,.5)
audit<-function(A,b,c,z){
 r<-as.vector(A%*%z$x)-b;rc<-c-as.vector(crossprod(z$y,A));gate9(z$status=="OPTIMAL"&&abs(r[1])<1e-7&&all(r[-1]<=1e-7)&&all(z$x>=-1e-7)&&all(z$y[-1]>=-1e-7)&&all(rc<=1e-7)&&abs(sum(b*z$y)-sum(c*z$x))<=1e-7,"M27_LP_TEST_CERT")
}
z<-lp27_dense(A,b,c0);audit(A,b,c0,z);gate9(abs(z$value-.5)<1e-10,"M27_LP_TEST_KNOWN")
# Exercise captured actual restricted-master failures with original inputs.
fixtures<-list.files("tests",pattern="^lp-failure-.*\\.dput$",full.names=TRUE)
gate9(length(fixtures)==2,"M27_LP_FIXTURE_SCOPE")
for(f in fixtures){
 q<-dget(f);z<-lp27(q$A,q$b,q$c);audit(q$A,q$b,q$c,z);cat("captured LP certified",basename(f),"value",sprintf("%.12g",z$value),"\n")
}
cat("II-M27 checked-pivot degenerate master test PASS;",length(fixtures),"captured failure fixtures\n")
