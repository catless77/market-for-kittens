options(warn=2)
source("R/frontier.R")
X<-read14();n<-0L
assert<-function(x){stopifnot(isTRUE(x));n<<-n+1L}
# Analytic two-hidden-world problem with three deterministic columns.
# A=(0,0), B=(E .3, D 0), C=(E .4, D .4), at worst world.
g<-list(W=2,env=c("a","b"));o<-c(2,2)
make<-function(U,E,D){v<-numeric(g$W*length(MET11));v[1:6]<-c(U,E,D);v}
V<-rbind(make(c(1,1),c(0,0),c(0,0)),make(c(.5,.5),c(.3,.3),c(0,0)),make(c(2,0),c(.8,.4),c(.1,.4)))
opt<-function(cap,floor,obj){
  sp<-spec14(g,cap,floor,weight14(X$weights,obj),o);A<-sp$A%*%t(V);A[1,]<-1
  z<-small_lp(cbind(A,sp$aux),sp$b,c(rep(0,nrow(V)),sp$obj))
  assert(z$status=="OPTIMAL");m<-guar14(as.vector(crossprod(z$x[1:nrow(V)],V)),g,o)
  assert(abs(z$value+sp$shift-sum(m*sp$weights))<1e-8);m
}
for(cap in c(0,.05,.1,.2,.4,1)){
  m<-opt(cap,0,"employment");assert(abs(m["E"]-(.3+.1*min(1,cap/.4)))<1e-8);assert(m["safe"]>=-cap-1e-8)
}
m<-opt(0,.15,"utility");assert(abs(m["U"]-.75)<1e-8);assert(abs(m["E"]-.15)<1e-8)
m<-opt(0,.15,"regret");assert(abs(m["R"]+1.25)<1e-8)
m<-opt(0,.15,"balanced");assert(abs(m["E"]-.3)<1e-8)
assert(decision14(.15,.15000001,.15)=="FEASIBLE_WITNESS")
assert(decision14(.1,.10000001,.15)=="INFEASIBLE_CERTIFIED")
assert(decision14(.1499995,.1500005,.15)=="BOUNDARY_UNRESOLVED")
assert(nrow(X$D)==30&&nrow(X$P)==6)
assert(nrow(poolset14(X$D[1,],X$P))==4)
assert(nrow(poolset14(X$D[30,],X$P))==10)
cat("II-M14 analytic core:",n,"assertions PASS\n")
