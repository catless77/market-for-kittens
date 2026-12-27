# II-M04: finite-horizon career MDP, with a rectangular finite ambiguity set.
gate<-function(ok,code)if(!isTRUE(ok))stop(code,call.=FALSE)
pv<-function(x)is.numeric(x)&&all(is.finite(x))&&all(x>=0&x<=1)
nn<-function(x)is.numeric(x)&&all(is.finite(x))&&all(x>=0)
bind<-function(x){d<-do.call(rbind,x);rownames(d)<-NULL;d}
key<-function(d,cs)do.call(paste,c(lapply(d[cs],as.character),sep="|"))
CS<-c("F","belief","cost","mode","J")
G<-c("plain","documented","claim")
S<-c("U0","U1","E0_00","E0_01","E0_10","E0_11","E1_00","E1_01","E1_10","E1_11")
A<-c("wait","learn","search","search_more","evidence_search","inaccurate_search","work")
K<-c(0,1,0,0,1,1,0,0,1,1); D<-c(0,0,0,1,0,1,0,1,0,1)
E<-c(FALSE,FALSE,rep(TRUE,8));TIER<-c(NA,NA,rep(0,4),rep(1,4))
state_u<-function(k)paste0("U",k)
state_e<-function(k,d,tier)paste0("E",tier,"_",k,d)
actions_for<-function(s,set)if(!E[match(s,S)])if(set=="truthful")A[1:5] else A[1:6] else "work"
close<-function(a,b,tol=1e-9)all(abs(a-b)<=tol*pmax(1,abs(b)))
# Marginal candidate under an M03 market slice: no endogenous applicant response.
# alpha is conditional acceptance of one screened latent state; screening fraction
# is signal-specific, so even an absent cohort can be evaluated as an infinitesimal probe.
funnel<-function(p,sigma,fraction,alpha,rho){
  gate(length(p)==1&&pv(p)&&length(sigma)==3&&pv(sigma)&&abs(sum(sigma)-1)<1e-12&&
    length(fraction)==3&&pv(fraction)&&length(alpha)==3&&pv(alpha)&&length(rho)==1&&pv(rho),"M04_FUNNEL_DOMAIN")
  screened<-p*sum(sigma*fraction)
  started<-p*sum(sigma*fraction*alpha)
  retained<-started*rho
  ans<-c(none=1-screened,rejected=screened-started,early_exit=started-retained,retained=retained)
  gate(all(ans>=-1e-12)&&abs(sum(ans)-1)<1e-12,"M04_FUNNEL_MASS")
  pmax(ans,0)
}
# Pure Bellman step using a state-action x world kernel. Nature chooses a whole
# reward/transition row independently for each time/state/action, not each component.
# The action order defines numerical ties (within 1e-12); store the achieved value.
bellman<-function(rows,v,gamma,worlds,allowed) {
  gate(length(v)==length(S)&&all(is.finite(v))&&length(gamma)==1&&pv(gamma)&&length(worlds)>0&&!anyDuplicated(worlds)&&length(allowed)>0,"M04_BELLMAN_DOMAIN")
  r<-rows[rows$world%in%worlds&rows$action%in%allowed,,drop=FALSE]
  gate(all(is.finite(r$reward))&&pv(as.matrix(r[S]))&&all(abs(rowSums(r[S])-1)<1e-10)&&!anyDuplicated(allowed),"M04_BELLMAN_ROWS")
  q<-r$reward+gamma*as.numeric(as.matrix(r[S])%*%v)
  lower<-upper<-numeric(length(allowed));worst<-character(length(allowed))
  for(i in seq_along(allowed)) {
    j<-which(r$action==allowed[i])
    gate(length(j)==length(worlds)&&setequal(r$world[j],worlds),"M04_BELLMAN_KEY")
    lower[i]<-min(q[j]);upper[i]<-max(q[j])
    worst[i]<-paste(r$world[j][abs(q[j]-lower[i])<=1e-12],collapse=";")
  }
  selected<-which(lower>=max(lower)-1e-12)[1]
  list(action=allowed[selected],value=lower[selected],best=abs(lower-max(lower))<=1e-12,
       lower=lower,upper=upper,worst=worst,
       margin=if(length(lower)>1)sort(lower,decreasing=TRUE)[1]-sort(lower,decreasing=TRUE)[2] else NA_real_)
}
