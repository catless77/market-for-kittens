source("baseline/m24/tests/reference24.R")
REFCL25<-c(REFCL24,"flex")
ref_risk25<-function(g,r,menu){
 if(menu!="flex")return(ref_risk24(g,r,menu))
 paths<-g$paths[[g$H+1]]
 lo<-min(g$F[,3]);active<-1L
 for(t in seq_len(g$H)){
  z<-g$G[[t]];u<-r[r$t==t,];idx<-match(g$paths[[t]][active],u$path)
  check(length(active)==nrow(u)&&!anyNA(idx)&&all(allowed_ref15(u$action[idx],menu,t)),"REF25_RISK_POLICY")
  chosen<-z$lookup[cbind(active,match(u$action[idx],ACTIONS))];check(all(chosen>0),"REF25_RISK_ACTION");active<-which(z$aidx%in%chosen)
 }
 hi<-max(g$F[active,3]);v<-ref_replay15(g,r,menu);m<-mat_ref(v$v,g$W)
 check(lo==hi&&near_ref(m[,"D"],rep(hi,g$W),1e-12),"REF25_RISK_PATH_PROOF")
 c(lower=lo,upper=hi,terminal_paths=length(paths),witness_leaves=length(active))
}
