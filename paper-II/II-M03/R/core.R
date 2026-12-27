# II-M03: one-shot Bayesian screening; deterministic divisible masses.
# States: (K,D)=(0,0),(0,1),(1,0),(1,1). Observations are conditional
# independent given the joint state, not independent unconditionally.
m03_gate <- function(ok,code) if(!isTRUE(ok))stop(code,call.=FALSE)
pv <- function(x) is.numeric(x)&&all(is.finite(x))&&all(x>=0&x<=1)
post <- function(m) {
  m03_gate(is.numeric(m)&&length(m)==4&&all(is.finite(m))&&all(m>=0),"M03_MASS")
  if(sum(m)==0)return(rep(NA_real_,4))
  m/sum(m)
}
test_likelihood <- function(K,D,t) {
  m03_gate(length(K)==4&&length(D)==4&&all(K%in%0:1)&&all(D%in%0:1)&&length(t)==4&&pv(t),"M03_TEST")
  p<-ifelse(K==1,t[1],1-t[2]); f<-ifelse(D==1,t[3],1-t[4])
  L<-cbind(pass_clear=p*(1-f),pass_flag=p*f,fail_clear=(1-p)*(1-f),fail_flag=(1-p)*f)
  m03_gate(all(abs(rowSums(L)-1)<1e-12),"M03_LIKELIHOOD")
  L
}
screen_policy <- function(pi,L,uA,uR,cost) {
  m03_gate(length(pi)==4&&pv(pi)&&abs(sum(pi)-1)<1e-12&&
    identical(dim(L),c(4L,4L))&&pv(L)&&all(abs(rowSums(L)-1)<1e-12)&&
    length(uA)==4&&length(uR)==4&&all(is.finite(c(uA,uR)))&&length(cost)==1&&
    is.finite(cost)&&cost>=0,"M03_POLICY_INPUT")
  A<-sum(pi*uA); R<-sum(pi*uR)
  aa<-colSums(L*(pi*uA)); rr<-colSums(L*(pi*uR))
  gg<-sum(pmax(aa,rr)); best<-max(A,R); eps<-1e-12
  a_branch<-aa>rr+eps
  if(gg-cost>best+eps) {
    policy<-"test"; alpha<-rowSums(L[,a_branch,drop=FALSE]); net<-gg-cost; tested<-1
  } else if(A>R+eps) {
    policy<-"accept"; alpha<-rep(1,4); net<-A; tested<-0
  } else {
    policy<-"reject"; alpha<-rep(0,4); net<-R; tested<-0
  }
  # Report executable, tie-broken policy's exact expectation.
  net<-sum(pi*(alpha*uA+(1-alpha)*uR))-tested*cost
  list(policy=policy,alpha=pmin(1,pmax(0,alpha)),test=tested,
       branch=ifelse(colSums(L*pi)==0,"unreachable",ifelse(a_branch,"accept","reject")),
       A=A,R=R,gross=gg,evsi=max(0,gg-best),net=net,
       weight=1+max(0,net-R))
}
