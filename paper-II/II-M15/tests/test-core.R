options(warn=2)
source("R/design15.R");source("R/solve15.R")
X<-read15();n<-0L;assert<-function(a){stopifnot(isTRUE(a));n<<-n+1L}
# Sparse row descriptors give the same coefficient matrix, RHS, objective
# and full dual price vector as the prior dense finite-world program.
g<-list(W=3,env=c("a","b","c"));or<-c(.1,.8,1.3);K<-g$W*length(MET11)
for(cap in c(0,.1,1))for(floor in c(0,.15))for(obj in c("employment","utility","regret")){
  x<-read14();sp<-spec15(g,cap,floor,obj,or);dense<-spec14(g,cap,floor,weight14(x$weights,obj),or)
  A<-matrix(0,length(sp$rows),K);A[cbind(seq_len(nrow(A)),sp$index)]<-sp$sgn
  assert(identical(as.numeric(A),as.numeric(dense$A)));assert(near9(sp$b,dense$b));assert(near9(sp$aux,as.vector(dense$aux)));assert(sp$shift==dense$shift)
  y<-seq_len(nrow(A))/nrow(A);assert(near9(dualw15(sp,y,K),-as.vector(crossprod(y,A))))
}
p<-c("root/basic:hire/work:stay/work:stay/work:stay","root/bridge:bridge/build:ready/evidence:hire/work:stay","root/train:success@J1/bridge:bridge@J2/bridge:bridge@J1/basic:hire","root/build:ready/wait:wait/stop:exit/outside:outside")
a<-extra15(p)
assert(identical(as.numeric(a[1,]),c(1,0,0,0,0,0,0,0)))
assert(identical(as.numeric(a[2,]),c(0,0,1,0,0,1,0,1)))
assert(identical(as.numeric(a[3,]),c(0,0,0,1,0,1,1,0)))
assert(identical(as.numeric(a[4,]),c(0,0,0,0,1,0,0,0)))
assert(identical(as.numeric(rowSums(a[,1:5])),rep(1,4)))
root<-c("wait","basic","train","build","bridge","stop")
m<-c("enter_now","prepare_first","bridge_first","wait_first","exit_first")
assert(all(rowSums(sapply(m,function(k)allowed15(root,k,1)))==1))
for(k in m)assert(all(allowed15(root,k,2)))
assert(!allowed15("bridge","legacy",2)&&!allowed15("stop","no_exit",2))
for(k in 1:3){
  J<-pmax(0,k+as.matrix(X$paths[-1]));dim(J)<-c(5,4)
  assert(all(J[,1]==k)&&all(J>=0))
  assert(identical(sort(J[4,]),sort(J[5,])))
  assert(J[4,1]==J[5,1]&&J[4,4]==J[5,4]&&!identical(J[4,],J[5,]))
}
cat("II-M15 analytic core:",n,"assertions PASS\n")
