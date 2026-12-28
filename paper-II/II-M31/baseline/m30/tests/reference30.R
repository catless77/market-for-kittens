source("baseline/m29/tests/reference29.R")
ref_lp30<-function(g,n,sup,du,b,values,realcap){
 check(nrow(sup)>0&&!anyDuplicated(sup$policy_id)&&all(sup$policy_id%in%names(values))&&all(sup$lambda>0)&&abs(sum(sup$lambda)-1)<1e-10,"REF30_NODE_SUPPORT")
 check(n$cap==realcap,"REF30_CAP_RELAXATION")
 v<-Reduce("+",Map(function(k,l)values[[k]]*l,sup$policy_id,sup$lambda));G<-ref_ext27(mat_ref(v,g$W))
 a<-as.matrix(b[paste0("weight_",ra28)]);sh<-c(0,0,0,0,-20);lo<-5-max(b$lower-as.vector(a%*%G[ra28]))
 check(G["D"]<=n$cap+1e-8&&all(G[ra28]>=sh-1e-8)&&near_ref(lo,n$payoff_primal,1e-8),"REF30_PRIMAL")
 W<-g$W;rows<-c("sum",paste0("cap:",g$env));rhs<-c(1,rep(n$cap,W))
 for(k in ra28){rows<-c(rows,paste0(k,":",g$env));rhs<-c(rhs,rep(if(k=="U")20 else 0,W))}
 rows<-c(rows,paste0("pref:",b$objective_id));rhs<-c(rhs,5-b$lower+as.vector(a%*%sh))
 check(nrow(du)==length(rows)&&!anyDuplicated(du$row)&&setequal(rows,du$row),"REF30_DUAL_ROWS")
 du<-du[match(rows,du$row),];y<-du$multiplier
 check(near_ref(du$rhs,rhs,1e-12)&&all(is.finite(y))&&all(y[-1]>=-1e-10),"REF30_DUAL_DOMAIN")
 yp<-tail(y,nrow(b));check(sum(yp)>=1-1e-10,"REF30_DUAL_TARGET")
 need<-as.vector(crossprod(yp,a));w<-numeric(length(v));off<-1L
 w[(match("D",MET)-1L)*W+seq_len(W)]<- -y[off+seq_len(W)];off<-off+W
 for(j in seq_along(ra28)){
  k<-ra28[j];ix<-(match(k,MET)-1L)*W+seq_len(W);yy<-y[off+seq_len(W)];off<-off+W
  check(sum(yy)>=need[j]-1e-10,"REF30_DUAL_AUX");w[ix]<-w[ix]+yy
 }
 price<-ref_price29(g,w,list());ub<-sum(y*rhs)
 check(near_ref(price,n$price,2e-8)&&y[1]+1e-8>=price&&near_ref(ub,n$payoff_upper,1e-8)&&near_ref(ub-lo,n$pricing_gap,1e-8)&&ub-lo>=-1.1e-7,"REF30_GLOBAL_PRICE")
 check(n$phase_status%in%c("CLOSED","DUPLICATE_BOUND","PRICE_LIMIT_BOUND")&&n$iterations>=1&&n$iterations<=60&&(if(n$phase_status=="CLOSED")ub-lo<=1.1e-7 else ub-lo>=.9e-7)&&(n$phase_status!="PRICE_LIMIT_BOUND"||n$iterations==60),"REF30_PRICE_STATUS")
 check(near_ref(as.numeric(n[RMET27]),G,1e-8),"REF30_RESTRICTED_METRICS")
 invisible(TRUE)
}
# Derive vertices directly in rational units of 1/14, not production midpoint code.
ref_vertices30<-function(){
 W<-rbind(cbind(diag(12,4),2),cbind(diag(14,4),0),c(6,6,0,0,2),c(0,0,6,6,2),c(7,7,0,0,0),c(0,0,7,7,0),cbind(diag(13,4),1))/14
 colnames(W)<-paste0("weight_",ra28);data.frame(objective_id=c(sprintf("o%02d",1:8),sprintf("m%02d",1:8)),w=rowSums(W[,1:4]),W)
}
ref_cells30<-function(){
 z<-list();V<-ref_vertices30()
 for(pid in c("p01","p02"))for(q in if(pid=="p01")1:2 else 1:3)for(ans in c("Y","N")){
  a<-switch(as.character(q), "1"=c(1,2,3,4,9,5,6,7,8,11),"2"=c(1,2,3,4,10,5,6,7,8,12),"3"=c(1:8,13:16))
  if(pid=="p01")a<-a[1:5]
  v<-V[a,];h<-switch(as.character(q),"1"=v$weight_E-v$weight_J,"2"=v$weight_C-v$weight_T,"3"=v$w-13/14)
  a<-v$objective_id[if(ans=="Y")h>=-1e-12 else h<=1e-12]
  z[[length(z)+1]]<-data.frame(preference_id=pid,question_id=sprintf("q%02d",q),answer=ans,cell_id=paste(pid,sprintf("q%02d",q),ans,sep=":"),objective_id=a)
 }
 do.call(rbind,z)
}
ref_mix30<-function(s,values)Reduce("+",Map(function(k,l)values[[k]]*l,s$policy_id,s$lambda))
ref_best30<-function(G,b,eligible){
 v<-t(vapply(G[eligible],ref_loss28,numeric(2),b=b));list(id=eligible[which.min(v[,"upper"])],l=min(v[,"lower"]),u=min(v[,"upper"]))
}
