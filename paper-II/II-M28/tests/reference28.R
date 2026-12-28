source("baseline/m27/tests/reference27.R")
# Independent payoff and sacrifice arithmetic; no production LP descriptors.
ra28<-c(ROUT27,"U")
ref_loss28<-function(G,b){
 a<-as.matrix(b[paste0("weight_",ra28)]);scores<-as.vector(a%*%G[ra28])
 c(lower=max(0,b$lower-scores),upper=max(0,b$upper-scores))
}
ref_master28<-function(g,s,sup,rule,du,first,b){
 check(nrow(sup)>0&&!anyDuplicated(sup$column)&&all(sup$lambda>0)&&abs(sum(sup$lambda)-1)<1e-10&&setequal(rule$column,sup$column),"REF28_SUPPORT")
 z<-lapply(sup$column,function(c)ref_replay15(g,rule[rule$column==c,],"flex"))
 v<-Reduce("+",Map(function(a,l)a$v*l,z,sup$lambda));m<-mat_ref(v,g$W)
 f<-Reduce("+",Map(function(a,l)a$first*l,z,sup$lambda))
 check(nrow(first)==length(ACTIONS)&&setequal(first$action,ACTIONS)&&near_ref(first$probability,as.numeric(f[1,match(paste0("first_",first$action),colnames(f))]),1e-9),"REF28_FIRST")
 G<-ref_ext27(m);check(near_ref(as.numeric(s[paste0("restricted_",RMET27)]),G,1e-8)&&G["D"]<=s$cap+1e-8,"REF28_RESTRICTED_PRIMAL")
 a<-as.matrix(b[paste0("weight_",ra28)]);sh<-c(0,0,0,0,-20);lo<-5-max(b$lower-as.vector(a%*%G[ra28]))
 check(near_ref(lo,s$payoff_lower,1e-8)&&all(G[ra28]>=sh-1e-8),"REF28_SCORE")
 W<-g$W;rows<-c("sum",paste0("cap:",g$env));rhs<-c(1,rep(s$cap,W))
 for(k in ra28){rows<-c(rows,paste0(k,":",g$env));rhs<-c(rhs,rep(if(k=="U")20 else 0,W))}
 rows<-c(rows,paste0("pref:",b$objective_id));rhs<-c(rhs,5-b$lower+as.vector(a%*%sh))
 check(nrow(du)==length(rows)&&!anyDuplicated(du$row)&&setequal(rows,du$row),"REF28_DUAL_ROWS")
 du<-du[match(rows,du$row),];y<-du$multiplier
 check(near_ref(du$rhs,rhs,1e-12)&&all(is.finite(y))&&all(y[-1]>=-1e-10),"REF28_DUAL_DOMAIN")
 yp<-tail(y,nrow(b));check(sum(yp)>=1-1e-10,"REF28_DUAL_TARGET")
 need<-as.vector(crossprod(yp,a))
 w<-numeric(length(v));off<-1L
 w[(match("D",MET)-1L)*W+seq_len(W)]<- -y[off+seq_len(W)];off<-off+W
 for(j in seq_along(ra28)){
  k<-ra28[j];ix<-(match(k,MET)-1L)*W+seq_len(W);yy<-y[off+seq_len(W)];off<-off+W
  check(sum(yy)>=need[j]-1e-10,"REF28_DUAL_AUX")
  w[ix]<-w[ix]+yy
 }
 price<-ref_price15(g,w,"flex");ub<-sum(y*rhs)
 check(near_ref(price,s$price,2e-8)&&y[1]+1e-8>=price&&near_ref(ub,s$payoff_upper,1e-8)&&ub-lo>=-1e-7&&ub-lo<=1.1e-7&&near_ref(max(0,5-ub),s$round_regret_lower,1e-9),"REF28_GLOBAL_PRICE")
 m
}
