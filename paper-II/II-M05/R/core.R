# II-M05. Two persistent latent worlds, observable branch, cash-constrained
# career policy, exact finite reachable-history recursion (double precision).
gate<-function(ok,code)if(!isTRUE(ok))stop(code,call.=FALSE)
pv<-function(x)is.numeric(x)&&all(is.finite(x))&&all(x>=0&x<=1)
nn<-function(x)is.numeric(x)&&all(is.finite(x))&&all(x>=0)
integers<-function(x)nn(x)&&all(x==trunc(x))
bind<-function(x){d<-do.call(rbind,x);rownames(d)<-NULL;d}
key<-function(d,cs)do.call(paste,c(lapply(d[cs],as.character),sep="|"))
close<-function(a,b,tol=1e-9)all(abs(a-b)<=tol*pmax(1,abs(b)))
S<-c("U0","U1","E0_00","E0_01","E0_10","E0_11","E1_00","E1_01","E1_10","E1_11","X")
A<-c("wait","learn","search","search_more","evidence_search","inaccurate_search","work","default","distress")
MET<-c("utility","employment","distress","training","search","inaccurate","cash_end","competent")
# Prior left probability p; zero likelihood under both worlds is impossible.
# Equal likelihood leaves the prior exactly unchanged (including canonical key).
bayes<-function(p,l,r){
  gate(length(p)==1&&pv(p)&&length(l)==1&&pv(l)&&length(r)==1&&pv(r),"M05_BAYES_DOMAIN")
  mix<-p*l+(1-p)*r
  if(mix==0)return(c(prob=0,posterior=NA_real_))
  z<-if(l==r||p==0||p==1)p else if(l==0)0 else if(r==0)1 else p*l/mix
  c(prob=mix,posterior=min(1,max(0,z)))
}
# Exact (in floating arithmetic) cache key: no posterior rounding/grid.
belief_key<-function(p)sprintf("%.17g",p)
# Flags with strict improvement in at least one of three objectives.
nondominated<-function(u,e,x,tol=1e-10){
  gate(length(u)==length(e)&&length(e)==length(x)&&all(is.finite(u))&&pv(e)&&pv(x),"M05_FRONTIER_DOMAIN")
  z<-cbind(u,e,-x)
  vapply(seq_len(nrow(z)),function(i){
    better<-sweep(z,2,z[i,],"-")
    !any(rowSums(better>=-tol)==3 & rowSums(better>tol)>0)
  },logical(1))
}
