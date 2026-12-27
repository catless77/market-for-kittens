spec8<-function(P,emin,dmax,phase){
  k<-nrow(P);Z<-matrix(0,k,4)
  W<-rbind(rep(0,24),cbind(Z,-P,Z,Z,Z,Z),cbind(Z,Z,P,Z,Z,Z))
  b<-c(1,rep(-emin,k),rep(dmax,k));aux<-c(0,rep(-1,2*k));obj<- -1
  rn<-c("sum",paste0("E:",rownames(P)),paste0("D:",rownames(P)))
  if(phase==2){W<-rbind(W,cbind(-P,Z,Z,Z,Z,Z));b<-c(b,rep(-LOW8,k));aux<-c(rep(0,1+2*k),rep(1,k));obj<-1;rn<-c(rn,paste0("U:",rownames(P)))}
  list(W=W,b=b,aux=aux,obj=obj,shift=if(phase==2)LOW8 else 0,rows=rn,k=k)
}
extrema8<-function(v,P){
  q<-P%*%matrix(v,4,6)
  c(min(q[,1]),min(q[,2]),max(q[,3]),max(q[,4]),min(q[,5]),max(q[,5]),min(q[,6]),max(q[,6]))
}
pool8<-function(g,set,stopflag,fee){
  e<-new.env(parent=emptyenv());e$M<-matrix(numeric(),0,24,dimnames=list(NULL,MET8));e$rules<-list();e$g<-g;e$set<-set;e$stop<-stopflag;e$fee<-fee;e
}
add8<-function(pool,w,p=NULL){
  if(is.null(p))p<-price8(pool$g,w,pool$set,pool$stop,pool$fee)
  z<-eval8(pool$g,p$choice,pool$fee);v<-z$v
  gate(close(sum(w*v),p$value),"M08_PRICE_REPLAY")
  if(nrow(pool$M)&&any(rowSums(abs(sweep(pool$M,2,v,"-"))>1e-12)==0))return(FALSE)
  id<-sprintf("g%04d",nrow(pool$M)+1L);pool$M<-rbind(pool$M,v);rownames(pool$M)<-sprintf("g%04d",seq_len(nrow(pool$M)))
  pool$rules[[id]]<-cbind(data.frame(column=id),z$rules);TRUE
}
seed8<-function(g,set,stopflag,fee){
  p<-pool8(g,set,stopflag,fee)
  for(j in 1:3){w<-numeric(24);w[(j-1)*4+1:4]<-if(j==3)-.25 else .25;add8(p,w)}
  p
}
phase8<-function(pool,s,phase){
  for(it in 1:150){
    n<-nrow(pool$M);A<-s$W%*%t(pool$M);A[1,]<-1
    sol<-small_lp(cbind(A,s$aux),s$b,c(rep(0,n),s$obj));gate(sol$status=="OPTIMAL","M08_MASTER")
    y<-sol$y;y[-1]<-pmax(0,y[-1])
    if(phase==1){q<-sum(y[-1]);if(q>1)y[-1]<-y[-1]/q}
    else {ui<-seq.int(2+2*s$k,1+3*s$k);q<-sum(y[ui]);if(q<1)y[ui[1]]<-y[ui[1]]+1-q}
    w<- -as.numeric(crossprod(y,s$W));p<-price8(pool$g,w,pool$set,pool$stop,pool$fee);y[1]<-p$value+1e-9*(1+abs(p$value))
    upper<-sum(y*s$b)+s$shift;primal<-sol$value+s$shift;gap<-upper-primal
    if(gap>TOL8){gate(add8(pool,w,p),"M08_DUPLICATE_PRICE");next}
    lam<-sol$x[seq_len(n)];v<-as.numeric(crossprod(lam,pool$M))
    gate(gap>=-TOL8&&close(sum(lam),1),"M08_GAP")
    return(list(primal=primal,upper=upper,gap=gap,aux=sol$x[n+1],price=p$value,y=y,lambda=lam,v=v,ids=rownames(pool$M),iterations=it,columns=n))
  }
  stop("M08_PRICE_LIMIT",call.=FALSE)
}
solve8<-function(pool,P,emin,dmax){
  a<-phase8(pool,spec8(P,emin,dmax,1),1);e<-extrema8(a$v,P);s<-max(0,emin-e[2],e[3]-dmax)
  gate(close(a$aux,s)&&close(a$primal,-s),"M08_SLACK")
  if(s>TOL8){gate(a$upper< -TOL8,"M08_UNRESOLVED");return(list(status="INFEASIBLE_CERTIFIED",a=a,b=NULL,v=rep(NA_real_,24),e=rep(NA_real_,8),slack=s))}
  b<-phase8(pool,spec8(P,emin,dmax,2),2);e<-extrema8(b$v,P)
  gate(e[2]+TOL8>=emin&&e[3]<=dmax+TOL8&&close(e[1],b$primal),"M08_FEASIBLE")
  list(status="OPTIMAL_CERTIFIED",a=a,b=b,v=b$v,e=e,slack=s)
}
runway8<-function(s){
  grp<-split(seq_len(nrow(s)),key(s,c("context","set","stop","information","ambiguity","mandate")))
  bind(lapply(grp,function(ix){
    x<-s[ix,];x<-x[order(x$cash),];ok<-x$status=="OPTIMAL_CERTIFIED"
    data.frame(x[1,c("context","set","stop","information","ambiguity","mandate")],cash_min=min(x$cash),cash_max=max(x$cash),
      exhaustive=identical(as.integer(x$cash),seq.int(0,max(x$cash))),
      first_feasible=if(any(ok))min(x$cash[ok])else NA_integer_,feasible_count=sum(ok),tested_cash=paste(x$cash,collapse=";"),
      feasible_cash=paste(x$cash[ok],collapse=";"))
  }))
}
# Pairwise changes in independently optimized robust solutions. A difference
# is defined only for two feasible cases; infeasibility rescue is separate.
compare8<-function(s){
  K<-c("context","cash","set","stop","ambiguity","mandate")
  row<-function(a,b,axis,low,high){
    cs<-if(axis=="information")K else c(setdiff(K,"stop"),"information")
    b<-b[match(key(a,cs),key(b,cs)),]
    data.frame(a[cs],axis=axis,from=low,to=high,from_status=a$status,to_status=b$status,
      value_gain=ifelse(!is.na(a$lower)&!is.na(b$lower),b$lower-a$lower,NA_real_),
      violation_reduction=a$min_violation-b$min_violation,
      rescued=a$status!="OPTIMAL_CERTIFIED"&b$status=="OPTIMAL_CERTIFIED")
  }
  cmp<-lapply(seq_len(length(MODES8)-1L),function(i)row(s[s$information==MODES8[i],],s[s$information==MODES8[i+1L],],"information",MODES8[i],MODES8[i+1L]))
  cmp[[length(cmp)+1L]]<-row(s[s$information=="none",],s[s$information=="free",],"information","none","free")
  cmp[[length(cmp)+1L]]<-row(s[s$information=="none",],s[s$information=="perfect",],"information","none","perfect")
  z<-bind(cmp);z$information<-""
  b<-row(s[s$stop=="off",],s[s$stop=="on",],"stop","off","on");b$stop<-""
  bind(list(z[names(b)],b))
}
attach8<-function(k,x){k<-k[rep(1L,nrow(x)),,drop=FALSE];rownames(k)<-NULL;rownames(x)<-NULL;cbind(k,x)}
generate8<-function(d,only=NULL){
  G<-C<-R<-S0<-Q<-D0<-L0<-list()
  for(i in seq_len(nrow(d$cases))){
    ca<-d$cases[i,];if(!is.null(only)&&!paste(ca$context,ca$cash,sep=":")%in%only)next
    ctx<-d$ctx[d$ctx$context==ca$context,];base<-ca
    for(fam in c("none","probe","free","perfect")){
      g<-graph8(d,ctx,ca$cash,fam)
      G[[length(G)+1L]]<-cbind(base,data.frame(family=fam,nodes=sum(vapply(g$N,nrow,1L)),actions=sum(vapply(g$L,function(x)nrow(x$a),1L)),edges=sum(vapply(g$L,function(x)nrow(x$e),1L)),terminal=nrow(g$F),roots=nrow(g$R)))
      modes<-if(fam=="probe")c("probe_fee","probe")else fam
      for(info in modes)for(stopflag in STOP8)for(set in SETS8){
        fee<-if(info=="probe_fee")d$info$probe_utility_fee else 0
        pool<-seed8(g,set,stopflag,fee);prefix<-cbind(base,data.frame(set=set,stop=stopflag,information=info))
        for(ambiguity in unique(d$pri$ambiguity)){
          pri<-d$pri[d$pri$ambiguity==ambiguity,];P<-as.matrix(pri[W8]);rownames(P)<-pri$vertex
          for(j in seq_len(nrow(d$mand))){
            m<-d$mand[j,];k<-cbind(prefix,data.frame(ambiguity=ambiguity,mandate=m$mandate));s<-solve8(pool,P,m$min_employment,m$max_distress);b<-s$b
            S0[[length(S0)+1L]]<-cbind(k,data.frame(status=s$status,min_violation=s$slack,
              lower=if(is.null(b))NA_real_ else b$primal,upper=if(is.null(b))NA_real_ else b$upper,gap=if(is.null(b))NA_real_ else b$gap,
              as.list(setNames(s$v,MET8)),as.list(setNames(s$e,EN8))))
            for(phase in if(is.null(b))1 else 1:2){
              a<-if(phase==1)s$a else b;sp<-spec8(P,m$min_employment,m$max_distress,phase);k1<-cbind(k,phase=phase)
              Q[[length(Q)+1L]]<-cbind(k1,data.frame(primal=a$primal,upper=a$upper,gap=a$gap,aux=a$aux,price=a$price,iterations=a$iterations,columns=a$columns))
              D0[[length(D0)+1L]]<-attach8(k1,data.frame(row=sp$rows,rhs=sp$b,multiplier=a$y))
              keep<-a$lambda>1e-12;L0[[length(L0)+1L]]<-attach8(k1,data.frame(column=a$ids[keep],lambda=a$lambda[keep]))
            }
          }
        }
        C[[length(C)+1L]]<-attach8(prefix,data.frame(column=rownames(pool$M),as.data.frame(pool$M)))
        R[[length(R)+1L]]<-attach8(prefix,bind(pool$rules))
      }
      cat("solved",ca$context,ca$cash,fam,"nodes",tail(G,1)[[1]]$nodes,"\n");flush.console();rm(g,pool);invisible(gc(FALSE))
    }
  }
  s<-bind(S0);sig<-cbind(data.frame(signal=rownames(d$Q)),as.data.frame(d$Q),setNames(as.data.frame(lapply(as.data.frame(d$Q),function(p)sprintf("%a",p))),paste0("hex_",W8)))
  list(signals=sig,graphs=bind(G),columns=bind(C),rules=bind(R),solutions=s,certificates=bind(Q),dual=bind(D0),support=bind(L0),runway=runway8(s),comparison=compare8(s))
}
