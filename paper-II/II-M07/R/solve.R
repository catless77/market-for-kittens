# LP master: constraints for each vertex of the prior polytope.
spec7<-function(P,emin,dmax,phase){
  k<-nrow(P);Z<-matrix(0,k,4)
  W<-rbind(rep(0,16),cbind(Z,-P,Z,Z),cbind(Z,Z,P,Z))
  b<-c(1,rep(-emin,k),rep(dmax,k));aux<-c(0,rep(-1,2*k));obj<- -1
  rn<-c("sum",paste0("E:",rownames(P)),paste0("D:",rownames(P)))
  if(phase==2){W<-rbind(W,cbind(-P,Z,Z,Z));b<-c(b,rep(-LOW7,k));aux<-c(rep(0,1+2*k),rep(1,k));obj<-1;rn<-c(rn,paste0("U:",rownames(P)))}
  list(W=W,b=b,aux=aux,obj=obj,shift=if(phase==2)LOW7 else 0,rows=rn,k=k)
}
extrema7<-function(v,P){
  m<-matrix(v,4,4);s<-P%*%m
  c(worst_utility=min(s[,1]),worst_employment=min(s[,2]),worst_ever_distress=max(s[,3]),worst_terminal_distress=max(s[,4]),
    min_recovered=min(s[,3]-s[,4]),max_recovered=max(s[,3]-s[,4]))
}
pool7<-function(g,set,recovery){
  e<-new.env(parent=emptyenv());e$M<-matrix(numeric(),0,16,dimnames=list(NULL,MET7));e$rules<-list();e$g<-g;e$set<-set;e$recovery<-recovery;e
}
add7<-function(pool,w,p=NULL){
  if(is.null(p))p<-price7(pool$g,w,pool$set,pool$recovery)
  z<-eval7(pool$g,p$choice);v<-z$v
  gate(close(sum(w*v),p$value),"M07_PRICE_REPLAY")
  if(nrow(pool$M)&&any(rowSums(abs(sweep(pool$M,2,v,"-"))>1e-12)==0))return(FALSE)
  id<-sprintf("g%04d",nrow(pool$M)+1L);pool$M<-rbind(pool$M,v);rownames(pool$M)<-sprintf("g%04d",seq_len(nrow(pool$M)))
  pool$rules[[id]]<-cbind(data.frame(column=id),z$rules);TRUE
}
seed7<-function(g,set,recovery){
  p<-pool7(g,set,recovery)
  # Uniform utility, max terminal employment, and minimal ever distress;
  # include the fixed-world extreme policies as needed in pricing (not a menu).
  for(j in c(1,2,3)){
    w<-numeric(16);w[(j-1)*4+1:4]<-if(j==3)-.25 else .25;add7(p,w)
  }
  p
}
phase7<-function(pool,s,phase){
  for(it in 1:150){
    n<-nrow(pool$M);A<-s$W%*%t(pool$M);A[1,]<-1
    sol<-small_lp(cbind(A,s$aux),s$b,c(rep(0,n),s$obj))
    gate(sol$status=="OPTIMAL","M07_MASTER")
    y<-sol$y;y[-1]<-pmax(0,y[-1])
    if(phase==1){q<-sum(y[-1]);if(q>1)y[-1]<-y[-1]/q}
    else {ui<-seq.int(2+2*s$k,1+3*s$k);q<-sum(y[ui]);if(q<1)y[ui[1]]<-y[ui[1]]+1-q}
    w<- -as.numeric(crossprod(y,s$W));p<-price7(pool$g,w,pool$set,pool$recovery);y[1]<-p$value+1e-9*(1+abs(p$value))
    upper<-sum(y*s$b)+s$shift;primal<-sol$value+s$shift;gap<-upper-primal
    if(gap>tol7){gate(add7(pool,w,p),"M07_DUPLICATE_PRICE");next}
    lam<-sol$x[seq_len(n)];v<-as.numeric(crossprod(lam,pool$M))
    gate(gap>=-tol7&&close(sum(lam),1),"M07_GAP")
    return(list(primal=primal,upper=upper,gap=gap,aux=sol$x[n+1],price=p$value,y=y,lambda=lam,v=v,ids=rownames(pool$M),iterations=it,columns=n))
  }
  stop("M07_PRICE_LIMIT",call.=FALSE)
}
solve7<-function(pool,P,emin,dmax){
  a<-phase7(pool,spec7(P,emin,dmax,1),1)
  e<-extrema7(a$v,P);s<-max(0,emin-e[2],e[3]-dmax)
  gate(close(a$aux,s)&&close(a$primal,-s),"M07_SLACK")
  if(s>tol7){gate(a$upper< -tol7,"M07_FEASIBILITY_UNRESOLVED");return(list(status="INFEASIBLE_CERTIFIED",a=a,b=NULL,v=rep(NA_real_,16),e=rep(NA_real_,6),slack=s))}
  b<-phase7(pool,spec7(P,emin,dmax,2),2);e<-extrema7(b$v,P)
  gate(e[2]+tol7>=emin&&e[3]<=dmax+tol7&&close(e[1],b$primal),"M07_FEASIBLE")
  list(status="OPTIMAL_CERTIFIED",a=a,b=b,v=b$v,e=e,slack=s)
}
EN7<-c("worst_utility","worst_employment","worst_ever_distress","worst_terminal_distress","min_recovered","max_recovered")
runway7<-function(sol){
  grp<-split(seq_len(nrow(sol)),key(sol,c("context","set","recovery","ambiguity","mandate")))
  bind(lapply(grp,function(ix){
    x<-sol[ix,];x<-x[order(x$cash),];ok<-x$status=="OPTIMAL_CERTIFIED"
    data.frame(x[1,c("context","set","recovery","ambiguity","mandate")],cash_max=max(x$cash),
      first_feasible=if(any(ok))min(x$cash[ok])else NA_integer_,feasible_count=sum(ok),
      feasibility_reversals=sum(head(ok,-1)&!tail(ok,-1)),
      feasible_cash=paste(x$cash[ok],collapse=";"))
  }))
}
generate7<-function(d,only=NULL){
  G<-C<-R<-S0<-Q<-D0<-L0<-E0<-list()
  for(i in seq_len(nrow(d$contexts))){
    ctx<-d$contexts[i,];z<-transform_events(d,ctx);E0[[i]]<-cbind(z,setNames(as.data.frame(lapply(z[WORLDS],function(p)sprintf("%a",p))),paste0("hex_",WORLDS)))
    for(cash in 0:ctx$cash_max){
      if(!is.null(only)&&!paste(ctx$context,cash,sep=":")%in%only)next
      g<-graph7(d,ctx,z,cash);base<-data.frame(context=ctx$context,cash=cash)
      G[[length(G)+1L]]<-cbind(base,data.frame(nodes=sum(vapply(g$N,nrow,1L)),actions=sum(vapply(g$L,function(x)nrow(x$a),1L)),edges=sum(vapply(g$L,function(x)nrow(x$e),1L)),terminal=nrow(g$F)))
      for(recovery in AB)for(set in SETS){
        pool<-seed7(g,set,recovery);prefix<-cbind(base,data.frame(set=set,recovery=recovery))
        for(ambiguity in unique(d$pri$ambiguity)){
          pri<-d$pri[d$pri$ambiguity==ambiguity,];P<-as.matrix(pri[WORLDS]);rownames(P)<-pri$vertex
          for(j in seq_len(nrow(d$mand))){
            m<-d$mand[j,];k<-cbind(prefix,data.frame(ambiguity=ambiguity,mandate=m$mandate))
            s<-solve7(pool,P,m$min_employment,m$max_distress)
            b<-s$b
            S0[[length(S0)+1L]]<-cbind(k,data.frame(status=s$status,min_violation=s$slack,
              lower=if(is.null(b))NA_real_ else b$primal,upper=if(is.null(b))NA_real_ else b$upper,gap=if(is.null(b))NA_real_ else b$gap,
              as.list(setNames(s$v,MET7)),as.list(setNames(s$e,EN7))))
            for(phase in if(is.null(b))1 else 1:2){
              a<-if(phase==1)s$a else b;sp<-spec7(P,m$min_employment,m$max_distress,phase);k1<-cbind(k,phase=phase)
              Q[[length(Q)+1L]]<-cbind(k1,data.frame(primal=a$primal,upper=a$upper,gap=a$gap,aux=a$aux,price=a$price,iterations=a$iterations,columns=a$columns))
              D0[[length(D0)+1L]]<-cbind(k1,data.frame(row=sp$rows,rhs=sp$b,multiplier=a$y))
              keep<-a$lambda>1e-12
              L0[[length(L0)+1L]]<-cbind(k1,data.frame(column=a$ids[keep],lambda=a$lambda[keep]))
            }
          }
        }
        C[[length(C)+1L]]<-cbind(prefix,data.frame(column=rownames(pool$M),as.data.frame(pool$M)))
        R[[length(R)+1L]]<-cbind(prefix,bind(pool$rules))
      }
      cat("solved",ctx$context,cash,"nodes",tail(G,1)[[1]]$nodes,"\n");flush.console()
    }
  }
  s<-bind(S0)
  list(events=bind(E0),graphs=bind(G),columns=bind(C),rules=bind(R),solutions=s,certificates=bind(Q),dual=bind(D0),support=bind(L0),runway=runway7(s))
}
