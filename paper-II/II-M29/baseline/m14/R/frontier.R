source("baseline/m13/R/design.R")
EPS14<-1e-6 # reporting/decision tolerance; solver bound follows M11
read14<-function(){
  X<-read13();C<-read.csv("config/caps.csv");F<-read.csv("config/floors.csv");A<-read.csv("config/weights.csv")
  gate9(identical(C$cap,c(0,.025,.05,.1,.25,1))&&identical(C$mandates,c(TRUE,FALSE,FALSE,TRUE,TRUE,FALSE))&&identical(F$floor,c(0,.05,.15,.25))&&identical(names(A),c("objective","E","safe","U","R"))&&identical(A$objective,c("employment","utility","regret","balanced"))&&all(as.matrix(A[-1])==rbind(c(1,0,0,0),c(0,0,1,0),c(0,0,0,1),c(1,1,.25,.25))),"M14_DESIGN")
  c(X,list(C=C,F=F,weights=A))
}
# Guarantees: E = min employment, safe = -max ever-distress,
# U = min utility, R = min (utility - full-menu known-world oracle).
# A score is a positive weighted sum of these jointly attained guarantees.
MET14<-c("E","safe","U","R")
shift14<-c(E=0,safe=-1,U=LOW11,R=2*LOW11)
guar14<-function(v,g,oracle){
  m<-matrix11(v,g)
  setNames(c(min(m[,"E"]),-max(m[,"D"]),min(m[,"U"]),min(m[,"U"]-oracle)),MET14)
}
spec14<-function(g,cap,floor,weights,oracle){
  W<-g$W;K<-W*length(MET11)
  E<-matrix(0,W,K);E[,W+seq_len(W)]<-diag(W)
  D<-matrix(0,W,K);D[,2*W+seq_len(W)]<-diag(W)
  U<-matrix(0,W,K);U[,seq_len(W)]<-diag(W)
  Q<-list(E=E,safe=-D,U=U,R=U);offset<-list(E=rep(0,W),safe=rep(0,W),U=rep(0,W),R=-oracle)
  use<-names(weights)[weights>0];obj<-weights[use]
  A<-rbind(matrix(0,1,K),D,-E);b<-c(1,rep(cap,W),rep(-floor,W))
  row<-c("sum",paste0("cap:",g$env),paste0("floor:",g$env));aux<-matrix(0,nrow(A),length(use),dimnames=list(NULL,use))
  for(k in use){
    A<-rbind(A,-Q[[k]]);b<-c(b,offset[[k]]-shift14[[k]]);row<-c(row,paste0(k,":",g$env))
    z<-matrix(0,W,length(use));z[,match(k,use)]<-1;aux<-rbind(aux,z)
  }
  list(A=A,b=b,rows=row,aux=aux,obj=obj,shift=sum(obj*shift14[use]),cap=cap,floor=floor,weights=weights)
}
# Full-column pricing, arbitrary positive objectives and per-world
# constraints. Every active auxiliary receives a dual mass >= its weight.
phase14<-function(p,s,oracle){
  for(it in seq_len(200)){
    n<-nrow(p$V);A<-s$A%*%t(p$V);A[1,]<-1
    z<-small_lp(cbind(A,s$aux),s$b,c(rep(0,n),s$obj));gate9(z$status=="OPTIMAL","M14_MASTER")
    y<-z$y;y[-1]<-pmax(0,y[-1])
    for(j in seq_along(s$obj)){
      ix<-which(s$aux[,j]>0);gap<-s$obj[j]-sum(y[ix]);if(gap>0)y[ix[1]]<-y[ix[1]]+gap
    }
    w<- -as.numeric(crossprod(y,s$A));q<-price11(p$g,w,p$menu)
    y[1]<-q$value+1e-9*(1+abs(q$value))
    upper<-sum(y*s$b)+s$shift
    lam<-z$x[seq_len(n)];v<-as.numeric(crossprod(lam,p$V));G<-guar14(v,p$g,oracle)
    lower<-sum(s$weights*G);gap<-upper-lower
    gate9(abs(lower-(z$value+s$shift))<=1e-7&&abs(sum(lam)-1)<1e-8&&min(lam)>=-1e-10&&G["E"]>=s$floor-1e-8&&G["safe"]>=-s$cap-1e-8,"M14_PRIMAL")
    if(gap>TOL11){gate9(add11(p,w,q),"M14_DUPLICATE_PRICE");next}
    gate9(gap>=-TOL11,"M14_GAP")
    ix<-which(lam>1e-12);ids<-rownames(p$V)[ix];p$used<-union(p$used,ids);first<-Reduce("+",lapply(ix,function(i)lam[i]*p$F[[rownames(p$V)[i]]]))
    return(list(lower=lower,upper=upper,gap=gap,price=q$value,y=y,lambda=lam[ix],ids=ids,v=v,first=first,iterations=it,columns=n,spec=s,G=G))
  }
  stop("M14_PRICE_LIMIT",call.=FALSE)
}
poolset14<-function(ca,P){
  central<-ca$panel=="central"
  z<-data.frame(group="hidden",menu=MENUS11,mandates=central|MENUS11=="full",stringsAsFactors=FALSE)
  if(central)z<-rbind(z,data.frame(group=paste0("both_",P$parameter_id),menu="full",mandates=TRUE))
  z
}
weight14<-function(A,obj)setNames(as.numeric(A[A$objective==obj,MET14]),MET14)
decision14<-function(low,up,floor){
  if(low>=floor-1e-10)return("FEASIBLE_WITNESS")
  if(up<floor-EPS14)return("INFEASIBLE_CERTIFIED")
  "BOUNDARY_UNRESOLVED"
}
