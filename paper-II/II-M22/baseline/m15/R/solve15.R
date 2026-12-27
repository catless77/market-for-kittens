# Sparse row descriptors: each per-world inequality involves precisely one
# policy metric. Avoid materializing the huge rows x world-metrics matrix.
spec15<-function(g,cap,floor,objective,oracle){
  W<-g$W;i<-seq_len(W);m<-switch(objective,employment="E",utility="U",regret="U")
  shift<-switch(objective,employment=0,utility=LOW11,regret=2*LOW11)
  rows<-c("sum",paste0("cap:",g$env),paste0("floor:",g$env),paste0("target:",g$env))
  index<-c(1L,2*W+i,W+i,(match(m,MET11)-1)*W+i);sgn<-c(0,rep(1,W),rep(-1,2*W))
  rhs<-c(1,rep(cap,W),rep(-floor,W),rep(-shift,W)-if(objective=="regret")oracle else 0)
  list(rows=rows,index=index,sgn=sgn,b=rhs,aux=c(rep(0,1+2*W),rep(1,W)),shift=shift,cap=cap,floor=floor,objective=objective)
}
# w is minus the weighted sum of row coefficients, grouped by index.
dualw15<-function(s,y,K){
  w<-numeric(K);z<-rowsum(-y*s$sgn,s$index,reorder=TRUE);w[as.integer(rownames(z))]<-as.numeric(z);w
}
phase15<-function(p,s,oracle){
  for(it in seq_len(200)){
    n<-nrow(p$V);A<-t(p$V[,s$index,drop=FALSE])*s$sgn;A[1,]<-1
    z<-small_lp(cbind(A,s$aux),s$b,c(rep(0,n),1));gate9(z$status=="OPTIMAL","M15_MASTER")
    y<-z$y;y[-1]<-pmax(0,y[-1]);ix<-which(s$aux==1);delta<-1-sum(y[ix]);if(delta>0)y[ix[1]]<-y[ix[1]]+delta
    w<-dualw15(s,y,ncol(p$V));q<-price11(p$g,w,p$menu);y[1]<-q$value+1e-9*(1+abs(q$value))
    upper<-sum(y*s$b)+s$shift;lam<-z$x[seq_len(n)];v<-as.numeric(crossprod(lam,p$V));G<-guar14(v,p$g,oracle)
    lower<-unname(G[switch(s$objective,employment="E",utility="U",regret="R")]);gap<-upper-lower
    gate9(abs(lower-(z$value+s$shift))<=1e-7&&abs(sum(lam)-1)<1e-8&&min(lam)>=-1e-10&&G["E"]>=s$floor-1e-8&&G["safe"]>=-s$cap-1e-8,"M15_PRIMAL")
    if(gap>TOL11){gate9(add11(p,w,q),"M15_DUPLICATE_PRICE");next}
    gate9(gap>=-TOL11,"M15_GAP")
    ix<-which(lam>1e-12);ids<-rownames(p$V)[ix];p$used<-union(p$used,ids);first<-Reduce("+",lapply(ix,function(i)lam[i]*p$F[[rownames(p$V)[i]]]))
    return(list(lower=lower,upper=upper,gap=gap,price=q$value,y=y,lambda=lam[ix],ids=ids,v=v,first=first,iterations=it,columns=n,spec=s,G=G))
  };stop("M15_PRICE_LIMIT",call.=FALSE)
}
problems15<-function(){data.frame(objective=c("employment_zero","employment_ten","utility","regret","mandate"),target=c("employment","employment","utility","regret","utility"),cap=c(0,.1,1,1,.1),floor=c(0,0,0,0,.15))}
metrics15<-function(g,v,oracle){
  m<-matrix11(v,g);r<-list()
  for(path in unique(g$worlds$path_id)){
    i<-which(g$worlds$path_id==path);M<-m[i,,drop=FALSE]
    q<-c(employment=min(M[,"E"]),distress=max(M[,"D"]),utility=min(M[,"U"]),regret=max(oracle[i]-M[,"U"]))
    for(k in c("apply1","apply2","apply3","apply4","never_apply","bridge_ever","train_before","build_before","O","H","V"))q<-c(q,setNames(range(M[,k]),paste0(c("min_","max_"),k)))
    r[[length(r)+1]]<-data.frame(path_id=path,as.list(q))
  };bind9(r)
}
# Static policy transfer. No filling unreachable/off-support histories.
# Flat is included in the union; all its reached rules must match exactly.
transfer15<-function(g,r,menu){
  gate9(!anyDuplicated(key9(r,c("t","path"))),"M15_TRANSFER_DUP")
  active<-seq_len(nrow(g$N[[1]]));ch<-vector("list",g$H)
  for(t in seq_len(g$H)){
    z<-g$G[[t]];n<-g$N[[t]];q<-r[r$t==t,];idx<-match(n$path[active],q$path)
    if(anyNA(idx)||!setequal(n$path[active],q$path))return(NULL)
    q<-q[idx,,drop=FALSE];state<-n[active,];names(state)[names(state)=="cash"]<-"node_cash"
    gate9(all(vapply(names(state),function(k)all(state[[k]]==q[[k]]),logical(1))),"M15_TRANSFER_STATE")
    a<-z$lookup[cbind(active,match(q$action,ACTION11))];gate9(!anyNA(a)&&all(a>0)&&all(allowed15(q$action,menu,t)),"M15_TRANSFER_ACTION")
    ch[[t]]<-integer(nrow(n));ch[[t]][active]<-a;active<-z$e$target[z$e$a%in%a]
  };eval11(g,ch,menu)
}
