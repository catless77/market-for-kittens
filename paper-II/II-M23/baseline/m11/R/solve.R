# Full-simplex ambiguity: the hidden environment is fixed, no prior used.
# Policy mixes drawn once ex ante; deterministic history-contingent columns.
pool11<-function(g,menu){
  p<-new.env(parent=emptyenv());p$g<-g;p$menu<-menu;p$V<-matrix(numeric(),0,g$W*length(MET11));p$F<-p$rules<-list();p$used<-character();p
}
add11<-function(p,w,z=NULL){
  if(is.null(z))z<-price11(p$g,w,p$menu)
  q<-eval11(p$g,z$choice,p$menu)
  gate9(near9(sum(w*q$v),z$value,1e-8),"M11_PRICE_REPLAY")
  if(nrow(p$V)&&any(rowSums(abs(sweep(p$V,2,q$v,"-"))>1e-12)==0))return(FALSE)
  id<-sprintf("c%04d",nrow(p$V)+1L);p$V<-rbind(p$V,q$v);rownames(p$V)<-sprintf("c%04d",seq_len(nrow(p$V)));p$F[[id]]<-q$first;p$rules[[id]]<-q$rules;TRUE
}
seed11<-function(g,menu){
  p<-pool11(g,menu);W<-g$W
  for(k in 1:3){w<-numeric(W*length(MET11));w[(k-1)*W+seq_len(W)]<-if(k==3)-1/W else 1/W;add11(p,w)}
  p
}
spec11<-function(g,objective,phase,mandate,oracle){
  W<-g$W;K<-W*length(MET11)
  A<-matrix(0,1,K);b<-1;aux<-0;rows<-"sum"
  if(objective=="mandate"){
    z<-matrix(0,W,K);z[,W+seq_len(W)]<- -diag(W);A<-rbind(A,z);b<-c(b,rep(-mandate$min_employment,W));rows<-c(rows,paste0("E:",g$env))
    z<-matrix(0,W,K);z[,2*W+seq_len(W)]<-diag(W);A<-rbind(A,z);b<-c(b,rep(mandate$max_distress,W));rows<-c(rows,paste0("D:",g$env))
    aux<-c(aux,rep(if(phase=="feasibility")-1 else 0,2*W))
  }
  shift<-0;obj<- -1
  if(phase=="value"){
    z<-matrix(0,W,K);z[,seq_len(W)]<- -diag(W);A<-rbind(A,z)
    reference<-if(objective=="minimax_regret")oracle else rep(0,W)
    b<-c(b,-LOW11-reference);rows<-c(rows,paste0("U:",g$env));aux<-c(aux,rep(1,W));obj<-1;shift<-LOW11
  }
  list(A=A,b=b,aux=aux,obj=obj,shift=shift,rows=rows)
}
phase11<-function(p,s,phase){
  for(it in seq_len(200)){
    n<-nrow(p$V);A<-s$A%*%t(p$V);A[1,]<-1
    z<-small_lp(cbind(A,s$aux),s$b,c(rep(0,n),s$obj));gate9(z$status=="OPTIMAL","M11_MASTER")
    y<-z$y;y[-1]<-pmax(0,y[-1])
    if(phase=="feasibility"){r<-sum(y[-1]);if(r>1)y[-1]<-y[-1]/r}
    else{ix<-which(startsWith(s$rows,"U:"));r<-sum(y[ix]);if(r<1)y[ix[1]]<-y[ix[1]]+1-r}
    w<- -as.numeric(crossprod(y,s$A));q<-price11(p$g,w,p$menu)
    y[1]<-q$value+1e-9*(1+abs(q$value))
    upper<-sum(y*s$b)+s$shift;lower<-z$value+s$shift;gap<-upper-lower
    if(gap>TOL11){gate9(add11(p,w,q),"M11_DUPLICATE_PRICE");next}
    lam<-z$x[seq_len(n)];v<-as.numeric(crossprod(lam,p$V));gate9(gap>=-TOL11&&near9(sum(lam),1,1e-8)&&all(lam>=-1e-10),"M11_LP_GAP")
    ix<-which(lam>1e-12);ids<-rownames(p$V)[ix];p$used<-union(p$used,ids)
    first<-Reduce("+",lapply(ix,function(i)lam[i]*p$F[[rownames(p$V)[i]]]))
    return(list(lower=lower,upper=upper,gap=gap,aux=z$x[n+1],price=q$value,y=y,lambda=lam[ix],ids=ids,v=v,first=first,iterations=it,columns=n,spec=s))
  }
  stop("M11_PRICE_LIMIT",call.=FALSE)
}
matrix11<-function(v,g){x<-matrix(v,g$W,length(MET11));colnames(x)<-MET11;x}
solve11<-function(p,obj,m,oracle){
  a<-b<-NULL;violation<-0;g<-p$g
  if(obj=="mandate"){
    a<-phase11(p,spec11(g,obj,"feasibility",m,oracle),"feasibility");v<-matrix11(a$v,g)
    violation<-max(0,m$min_employment-min(v[,"E"]),max(v[,"D"])-m$max_distress)
    gate9(near9(a$aux,violation,1e-7)&&near9(a$lower,-violation,1e-7),"M11_SLACK")
    if(violation>TOL11){gate9(a$upper< -TOL11,"M11_INFEASIBLE_UNRESOLVED");return(list(status="INFEASIBLE_CERTIFIED",a=a,b=NULL,violation=violation))}
  }
  b<-phase11(p,spec11(g,obj,"value",m,oracle),"value");v<-matrix11(b$v,g)
  if(obj=="mandate")gate9(min(v[,"E"])+TOL11>=m$min_employment&&max(v[,"D"])<=m$max_distress+TOL11,"M11_MANDATE")
  v0<-min(v[,"U"]-if(obj=="minimax_regret")oracle else 0)
  gate9(near9(v0,b$lower,1e-7)&&all(v[,"U"]<=oracle+TOL11),"M11_VALUE")
  list(status="OPTIMAL_CERTIFIED",a=a,b=b,violation=violation)
}
summary11<-function(g,s,oracle){
  if(is.null(s$b))return(data.frame(status=s$status,min_violation=s$violation,lower=NA_real_,upper=NA_real_,gap=NA_real_,
    worst_utility=NA_real_,worst_employment=NA_real_,worst_distress=NA_real_,max_regret=NA_real_,min_outside=NA_real_,max_outside=NA_real_,min_skill=NA_real_,max_skill=NA_real_,
    min_evidence=NA_real_,max_evidence=NA_real_,min_probe=NA_real_,max_probe=NA_real_,min_recovery=NA_real_,max_recovery=NA_real_))
  b<-s$b;v<-matrix11(b$v,g)
  data.frame(status=s$status,min_violation=s$violation,lower=b$lower,upper=b$upper,gap=b$gap,
    worst_utility=min(v[,"U"]),worst_employment=min(v[,"E"]),worst_distress=max(v[,"D"]),max_regret=max(oracle-v[,"U"]),
    min_outside=min(v[,"O"]),max_outside=max(v[,"O"]),min_skill=min(v[,"H"]),max_skill=max(v[,"H"]),
    min_evidence=min(v[,"V"]),max_evidence=max(v[,"V"]),min_probe=min(v[,"P"]),max_probe=max(v[,"P"]),min_recovery=min(v[,"R"]),max_recovery=max(v[,"R"]))
}
# Comparison records distinguish feasibility rescue from a value gain.
comparisons11<-function(s){
  z<-list()
  pairs<-list(c("menu","basic","evidence","none"),c("menu","evidence","full","none"))
  for(menu in c("full","full_no_exit"))for(p in list(c("none","probe"),c("probe","free"),c("none","free"),c("none","probe_relative"),c("probe_relative","free_relative"),c("none","free_relative")))pairs[[length(pairs)+1L]]<-c("information",p,menu)
  for(mode in MODES11)pairs[[length(pairs)+1L]]<-c("outside","full_no_exit","full",mode)
  for(cmp in pairs){
    axis<-cmp[1];change<-if(axis=="information")"information"else"menu";fixed<-if(change=="menu")"information"else"menu"
    a<-s[s[[change]]==cmp[2]&s[[fixed]]==cmp[4],];b<-s[s[[change]]==cmp[3]&s[[fixed]]==cmp[4],]
    if(axis=="outside"){a<-a[a$objective!="minimax_regret",];b<-b[b$objective!="minimax_regret",]}
    key<-c("scenario","cash","objective",fixed)
    a<-a[key9(a,key)%in%key9(b,key),];b<-b[match(key9(a,key),key9(b,key)),]
    x<-data.frame(a[c("scenario","cash","objective")],axis=axis,from=cmp[2],to=cmp[3],fixed=cmp[4],
      from_status=a$status,to_status=b$status,value_gain=ifelse(!is.na(a$lower)&!is.na(b$lower),b$lower-a$lower,NA_real_),
      violation_reduction=a$min_violation-b$min_violation,rescued=a$status!="OPTIMAL_CERTIFIED"&b$status=="OPTIMAL_CERTIFIED")
    gate9(all(x$value_gain>=-TOL11, na.rm=TRUE)&&all(x$violation_reduction>=-TOL11),"M11_NESTING")
    z[[length(z)+1L]]<-x
  }
  bind9(z)
}
runway11<-function(s){
  a<-s[s$objective=="mandate",];g<-split(seq_len(nrow(a)),key9(a,c("scenario","menu","information")))
  bind9(lapply(g,function(i){t<-a[i,];t<-t[order(t$cash),];ok<-t$status=="OPTIMAL_CERTIFIED"
    data.frame(t[1,c("scenario","menu","information")],tested=paste(t$cash,collapse=";"),feasible=paste(t$cash[ok],collapse=";"),
      first_tested=if(any(ok))min(t$cash[ok])else NA_integer_,exhaustive=identical(as.integer(t$cash),seq.int(0,max(t$cash))))}))
}
