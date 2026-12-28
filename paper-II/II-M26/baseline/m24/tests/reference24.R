source("baseline/m23/tests/reference23.R")
REFCL24<-c("basic","train","build","bridge","wait","stop")
ref_allowed_base24<-allowed_ref15
allowed_ref15<-function(ac,menu,t){
 if(startsWith(menu,"root_")){
  k<-substring(menu,6);check(k%in%REFCL24,"REF24_MENU")
  return(if(t==1)ac==k else rep(TRUE,length(ac)))
 }
 ref_allowed_base24(ac,menu,t)
}
# Complete the independent dual certificate with an explicit root class
# mask. Scatter each multiplier into the independently indexed metrics;
# normalized-history price must maximize over that entire class.
ref_master24<-function(g,s,sup,rule,du,first,menu){
 check(nrow(sup)>0&&!anyDuplicated(sup$column)&&all(sup$lambda>0)&&abs(sum(sup$lambda)-1)<1e-10,"REF24_SUPPORT")
 z<-lapply(sup$column,function(c)ref_replay15(g,rule[rule$column==c,],menu))
 v<-Reduce("+",Map(function(a,l)a$v*l,z,sup$lambda));m<-mat_ref(v,g$W)
 f<-Reduce("+",Map(function(a,l)a$first*l,z,sup$lambda))
 check(setequal(first$action,ACTIONS)&&near_ref(first$probability,as.numeric(f[1,match(paste0("first_",first$action),colnames(f))]),1e-9),"REF24_FIRST")
 check(near_ref(first$probability,as.numeric(first$action==substring(menu,6)),1e-9),"REF24_CLASS_ROOT")
 G<-c(E=min(m[,"E"]),D=max(m[,"D"]),U=min(m[,"U"]))
 check(near_ref(as.numeric(s[c("restricted_E","restricted_D","restricted_U")]),G,1e-8)&&G["D"]<=s$cap+1e-8,"REF24_RESTRICTED_PRIMAL")
 lo<-s$w*G["E"]+(1-s$w)*G["U"];check(near_ref(lo,s$restricted_lower,1e-8),"REF24_SCORE")
 W<-g$W;rows<-c("sum",paste0("cap:",g$env));rhs<-c(1,rep(s$cap,W))
 use<-c(E=s$w,U=1-s$w);use<-use[use>0];sh<-c(E=0,U=-20);shift<-sum(use*sh[names(use)])
 for(k in names(use)){rows<-c(rows,paste0(k,":",g$env));rhs<-c(rhs,rep(-sh[k],W))}
 check(nrow(du)==length(rows)&&!anyDuplicated(du$row)&&setequal(rows,du$row),"REF24_DUAL_ROWS")
 du<-du[match(rows,du$row),];y<-du$multiplier
 check(near_ref(du$rhs,rhs,1e-12)&&all(is.finite(y))&&all(y[-1]>=-1e-10),"REF24_DUAL_DOMAIN")
 w<-numeric(length(v));off<-1L
 w[2*W+seq_len(W)]<- -y[off+seq_len(W)];off<-off+W
 for(k in names(use)){
  j<-(match(k,MET)-1L)*W+seq_len(W);yy<-y[off+seq_len(W)];off<-off+W
  check(sum(yy)>=use[k]-1e-10,"REF24_DUAL_AUX")
  w[j]<-w[j]+yy
 }
 price<-ref_price15(g,w,menu);ub<-sum(y*rhs)+shift
 check(near_ref(price,s$price,2e-8)&&y[1]+1e-8>=price&&near_ref(ub,s$restricted_upper,1e-8)&&ub-lo>=-1e-7&&ub-lo<=1.1e-7,"REF24_GLOBAL_CLASS_PRICE")
 m
}
# Independent path proof: enumerate terminal histories after a particular
# root and traverse the actual witness rules on the normalized tree.
ref_risk24<-function(g,r,menu){
 k<-substring(menu,6);paths<-g$paths[[g$H+1]]
 q<-startsWith(paths,paste0("root/",k,":"));check(any(q),"REF24_CLASS_DOMAIN")
 lo<-min(g$F[q,3]);active<-1L
 for(t in seq_len(g$H)){
  z<-g$G[[t]];u<-r[r$t==t,];idx<-match(g$paths[[t]][active],u$path)
  check(length(active)==nrow(u)&&!anyNA(idx)&&all(allowed_ref15(u$action[idx],menu,t)),"REF24_RISK_POLICY")
  chosen<-z$lookup[cbind(active,match(u$action[idx],ACTIONS))];check(all(chosen>0),"REF24_RISK_ACTION");active<-which(z$aidx%in%chosen)
 }
 hi<-max(g$F[active,3])
 v<-ref_replay15(g,r,menu);m<-mat_ref(v$v,g$W)
 check(lo==hi&&near_ref(m[,"D"],rep(hi,g$W),1e-12),"REF24_RISK_PATH_PROOF")
 c(lower=lo,upper=hi,terminal_paths=sum(q),witness_leaves=length(active))
}
