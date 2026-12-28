source("baseline/m27/R/design27.R")
source("baseline/m27/R/solve27.R")
PREF28<-c("p01","p02")
K28<-5
pref28<-function()data.frame(preference_id=PREF28,description=c("fixed_total_career_weight","career_weight_at_least_six_sevenths"),vertices=c(4L,8L),career_weight_min=6/7,career_weight_max=c(6/7,1))
vertices28<-function(pid)objectives27()[seq_len(if(pid=="p01")4L else if(pid=="p02")8L else stop("M28_PREF")),]
anchors28<-function(){Q<-rd11("baseline/m27/expected","queries");Q[Q$objective_id!="o09",c("context_id","query_id","objective_id","objective","lambda","w",paste0("weight_",min27),"lower","upper","gap","witness_run","upper_run","status")]}
target28<-function(id,pid,A=anchors28()){z<-A[A$context_id==id&A$objective_id%in%vertices28(pid)$objective_id,];gate9(identical(z$objective_id,vertices28(pid)$objective_id)&&all(z$status=="CLOSED_NUMERIC")&&all(z$upper>=z$lower-1e-10),"M28_ANCHORS");z}
weightmat28<-function(z){a<-as.matrix(z[paste0("weight_",min27)]);colnames(a)<-min27;rownames(a)<-z$objective_id;a}
loss28<-function(G,b){v<-as.numeric(weightmat28(b)%*%G[min27]);names(v)<-b$objective_id;list(score=v,lower=b$lower-v,upper=b$upper-v)}
regret28<-function(G,b){z<-loss28(G,b);c(lower=max(0,z$lower),upper=max(0,z$upper))}
spec28<-function(g,b,cap){
 w<-weightmat28(b);W<-g$W;i<-seq_len(W);sh<-setNames(c(rep(0,4),LOW11),min27)
 rows<-c("sum",paste0("cap:",g$env));idx<-c(1L,(match("D",MET11)-1L)*W+i);sgn<-c(0,rep(1,W));rhs<-c(1,rep(cap,W));aux<-matrix(0,length(rows),6)
 for(k in min27){
  rows<-c(rows,paste0(k,":",g$env));idx<-c(idx,(match(k,MET11)-1L)*W+i);sgn<-c(sgn,rep(-1,W));rhs<-c(rhs,rep(-sh[k],W));z<-matrix(0,W,6);z[,match(k,min27)]<-1;aux<-rbind(aux,z)
 }
 n<-nrow(b);rows<-c(rows,paste0("pref:",b$objective_id));idx<-c(idx,rep(1L,n));sgn<-c(sgn,rep(0,n));rhs<-c(rhs,K28-b$lower+as.numeric(w%*%sh));aux<-rbind(aux,cbind(-w,1))
 list(rows=rows,index=idx,sgn=sgn,b=rhs,aux=aux,obj=c(rep(0,5),1),weights=w,anchors=b,cap=cap)
}
warm28<-function(p,r){
 ch<-lapply(seq_len(p$g$H),function(t){
   n<-p$g$N[[t]];z<-p$g$G[[t]];q<-r[r$t==t,];idx<-match(q$path,n$path);j<-match(q$action,ACTION11)
   gate9(!anyNA(idx)&&!anyNA(j)&&all(z$lookup[cbind(idx,j)]>0),"M28_WARM_RULE")
   v<-rep(NA_integer_,nrow(n));v[idx]<-z$lookup[cbind(idx,j)];v
 })
 q<-eval11(p$g,ch,p$menu)
 gate9(identical(paste(q$rules$t,q$rules$path,q$rules$action),paste(r$t,r$path,r$action)),"M28_WARM_REPLAY")
 if(nrow(p$V)&&any(rowSums(abs(sweep(p$V,2,q$v,"-"))>1e-12)==0))return(invisible(FALSE))
 id<-sprintf("c%04d",nrow(p$V)+1L);p$V<-rbind(p$V,q$v);rownames(p$V)<-sprintf("c%04d",seq_len(nrow(p$V)));p$F[[id]]<-q$first;p$rules[[id]]<-q$rules;invisible(TRUE)
}
# Unlike M27, a preference row bounds t only if all coupled q coordinates
# are bounded too. Seed every hypograph family and EVERY preference vertex.
lp28<-function(A,b,c,s){
 active<-sort(unique(c(1L,2L,match(paste0(min27,":",sub("^cap:","",s$rows[2])),s$rows),which(startsWith(s$rows,"pref:")))))
 gate9(!anyNA(active),"M28_LP_SEED")
 for(it in seq_len(nrow(A))){
  AA<-A[active,,drop=FALSE];bb<-b[active]
  z<-tryCatch(lp27_dense_primary(AA,bb,c),error=function(e){
   if(!grepl("singular|M06_SIMPLEX_(PRIMAL|UNBOUNDED|ITERATION)",conditionMessage(e)))stop(e)
   cat("M28_CHECKED_PIVOT_RETRY",conditionMessage(e),"\n");flush.console();lp27_dense(AA,bb,c)
  })
  gate9(z$status=="OPTIMAL","M28_LP_RELAXATION")
  r<-as.vector(A%*%z$x)-b;bad<-setdiff(which(r>1e-10),active)
  if(length(bad)){active<-sort(union(active,head(bad[order(-r[bad],bad)],4)));next}
  y<-numeric(nrow(A));y[active]<-z$y
  gate9(abs(r[1])<=1e-7&&all(r[-1]<=1e-7)&&all(y[-1]>=-1e-7)&&all(z$x>=-1e-7)&&max(c-as.vector(crossprod(y,A)))<=1e-7&&abs(sum(y*b)-sum(c*z$x))<=1e-7,"M28_LP_CERTIFICATE")
  z$y<-y;return(z)
 }
 stop("M28_LP_ROW_LIMIT",call.=FALSE)
}
phase28<-function(p,s){
 for(it in seq_len(200)){
  n<-nrow(p$V);A<-t(p$V[,s$index,drop=FALSE])*s$sgn;A[1,]<-1
  z<-lp28(cbind(A,s$aux),s$b,c(rep(0,n),s$obj),s);gate9(z$status=="OPTIMAL","M28_MASTER")
  y<-z$y;y[-1]<-pmax(0,y[-1]);ix<-which(startsWith(s$rows,"pref:"))
  gap<-1-sum(y[ix]);if(gap>0)y[ix[1]]<-y[ix[1]]+gap
  for(j in seq_along(min27)){ii<-which(s$aux[,j]>0);gap<-sum(-s$aux[ix,j]*y[ix])-sum(y[ii]);if(gap>0)y[ii[1]]<-y[ii[1]]+gap}
  ww<-dualw15(s,y,ncol(p$V));q<-price11(p$g,ww,p$menu);y[1]<-q$value+1e-9*(1+abs(q$value))
  upper<-sum(y*s$b);lam<-z$x[seq_len(n)];v<-as.numeric(crossprod(lam,p$V));G<-bounds27(matrix11(v,p$g));loss<-loss28(G,s$anchors);lower<-K28-max(loss$lower);gap<-upper-lower
  gate9(abs(lower-z$value)<=1e-7&&abs(sum(lam)-1)<1e-8&&min(lam)>=-1e-10&&G["D"]<=s$cap+EPS20,"M28_PRIMAL")
  if(gap>TOL11){gate9(add11(p,ww,q),"M28_DUPLICATE_PRICE");next}
  gate9(gap>=-TOL11,"M28_GAP")
  ix<-which(lam>1e-12);ids<-rownames(p$V)[ix];first<-Reduce("+",lapply(ix,function(i)lam[i]*p$F[[rownames(p$V)[i]]]))
  return(list(lower=lower,upper=upper,gap=gap,price=q$value,y=y,lambda=lam[ix],ids=ids,v=v,first=first,iterations=it,columns=n,spec=s,G=G))
 };stop("M28_PRICE_LIMIT",call.=FALSE)
}
