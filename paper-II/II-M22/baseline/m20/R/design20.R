source("baseline/m19/R/design19.R")
source("baseline/m19/R/oracle19.R")
EPS20<-1e-8;GAP20<-2e-7
RES20<-2e-4;MAXQ20<-14L;LIMIT20<-12L
SC20<-c("low_heavy_J1_B20","low_heavy_J3_B26")
read20<-function(){
 X<-read17();n<-c("worlds","kernels","demand","reach","reach_states","layers","marginal","panel_selection","full_bounds","trajectory_summary")
 A<-setNames(lapply(n,function(k)rd11("baseline/m17/expected",k)),n)
 old<-rd11("baseline/m19/expected","full_frontiers");r<-rd11("baseline/m19/expected","refined");o<-rd11("baseline/m19/expected","initial_oracle")
 warm<-rd11("baseline/m18/expected","separation");warm<-warm[warm$added,]
 ids<-c("k001","k007","k003","k009")
 design<-bind9(lapply(ids,function(id){
  ca<-X$D[X$D$context_id==id,]
  if(ca$scenario==SC20[1])data.frame(context_id=id,slice="d10",cap=.1,regret_cap=Inf)else
   data.frame(context_id=id,slice=c("d00","d10","d10_r025"),cap=c(0,.1,.1),regret_cap=c(Inf,Inf,r$upper[r$context_id==id]+.025))
 }))
 gate9(nrow(old)==30&&nrow(design)==8&&sum(is.finite(design$regret_cap))==2,"M20_DESIGN")
 list(X=X,A=A,old=old,refined=r,oracle=o,warm=warm,design=design)
}
# Sparse two-auxiliary robust support master. Each world row is one
# coefficient of a policy metric; no dense world x world-metrics matrix.
spec20<-function(g,w,cap,rc,oracle){
 W<-g$W;i<-seq_len(W);use<-c(E=w,U=1-w);use<-use[use>0];sh<-c(E=0,U=LOW11)
 rows<-c("sum",paste0("cap:",g$env));idx<-c(1L,2*W+i);sgn<-c(0,rep(1,W));rhs<-c(1,rep(cap,W))
 aux<-matrix(0,length(rows),length(use))
 if(is.finite(rc)){
  rows<-c(rows,paste0("regret_cap:",g$env));idx<-c(idx,i);sgn<-c(sgn,rep(-1,W));rhs<-c(rhs,rc-oracle)
  aux<-rbind(aux,matrix(0,W,length(use)))
 }
 for(k in names(use)){
  rows<-c(rows,paste0(k,":",g$env));idx<-c(idx,(match(k,MET11)-1L)*W+i);sgn<-c(sgn,rep(-1,W));rhs<-c(rhs,rep(-sh[k],W))
  z<-matrix(0,W,length(use));z[,match(k,names(use))]<-1;aux<-rbind(aux,z)
 }
 list(rows=rows,index=idx,sgn=sgn,b=rhs,aux=aux,obj=unname(use),shift=sum(use*sh[names(use)]),w=w,cap=cap,rc=rc)
}
phase20<-function(p,s,oracle){
 for(it in seq_len(200)){
  n<-nrow(p$V);A<-t(p$V[,s$index,drop=FALSE])*s$sgn;A[1,]<-1
  z<-small_lp(cbind(A,s$aux),s$b,c(rep(0,n),s$obj));gate9(z$status=="OPTIMAL","M20_MASTER")
  y<-z$y;y[-1]<-pmax(0,y[-1])
  for(j in seq_along(s$obj)){
   ix<-which(s$aux[,j]>0);gap<-s$obj[j]-sum(y[ix]);if(gap>0)y[ix[1]]<-y[ix[1]]+gap
  }
  ww<-dualw15(s,y,ncol(p$V));q<-price11(p$g,ww,p$menu);y[1]<-q$value+1e-9*(1+abs(q$value))
  upper<-sum(y*s$b)+s$shift;lam<-z$x[seq_len(n)];v<-as.numeric(crossprod(lam,p$V));G<-guar14(v,p$g,oracle)
  lower<-unname(s$w*G["E"]+(1-s$w)*G["U"]);gap<-upper-lower
  gate9(abs(lower-(z$value+s$shift))<=1e-7&&abs(sum(lam)-1)<1e-8&&min(lam)>=-1e-10&&-G["safe"]<=s$cap+EPS20&&-G["R"]<=s$rc+EPS20,"M20_PRIMAL")
  if(gap>TOL11){gate9(add11(p,ww,q),"M20_DUPLICATE_PRICE");next}
  gate9(gap>=-TOL11,"M20_GAP")
  ix<-which(lam>1e-12);ids<-rownames(p$V)[ix];first<-Reduce("+",lapply(ix,function(i)lam[i]*p$F[[rownames(p$V)[i]]]))
  return(list(lower=lower,upper=upper,gap=gap,price=q$value,y=y,lambda=lam[ix],ids=ids,v=v,first=first,iterations=it,columns=n,spec=s,G=G))
 };stop("M20_PRICE_LIMIT",call.=FALSE)
}
# Global support function is convex in preference weight. Upper chord from
# two certified supports; feasible lines from the two actual witnesses.
# Their maximum gap is attained at an endpoint or pairwise crossing.
interval20<-function(a,b){
 gate9(a$w<b$w&&all(is.finite(c(a$E,a$U,b$E,b$U,a$upper,b$upper))),"M20_INTERVAL_DOMAIN")
 slope1<-a$E-a$U;slope2<-b$E-b$U
 cross<-if(abs(slope1-slope2)>1e-15)(b$U-a$U)/(slope1-slope2)else NA_real_
 x<-c(a$w,b$w);if(is.finite(cross)&&cross>a$w&&cross<b$w)x<-c(x,cross)
 hi<-a$upper+(b$upper-a$upper)*(x-a$w)/(b$w-a$w)
 lo<-pmax(a$U+slope1*x,b$U+slope2*x)
 j<-which.max(hi-lo);gate9(min(hi-lo)>-1e-8,"M20_INTERVAL_ORDER")
 list(gap=max(0,hi[j]-lo[j]),at=x[j],cross=cross)
}
