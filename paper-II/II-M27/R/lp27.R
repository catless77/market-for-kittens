# The inherited revised simplex can choose an exactly singular basis in a
# degenerate multi-auxiliary master. Retain it as the primary route, and
# permit a deterministic checked-pivot retry ONLY on a diagnosed numerical
# basis failure. No constraint, objective, or certificate is relaxed.
lp27_primary<-small_lp
lp27_dense_primary<-small_lp_dense13
lp27_basis<-function(M,b,c,basis,tol=1e-10,maxiter=10000){
 solve_checked<-function(B,rhs)tryCatch(solve(B,rhs),error=function(e)NULL)
 seen<-new.env(hash=TRUE,parent=emptyenv())
 for(iter in seq_len(maxiter)){
  B<-M[,basis,drop=FALSE];xB<-solve_checked(B,b);y<-solve_checked(t(B),c[basis])
  gate9(!is.null(xB)&&!is.null(y)&&all(is.finite(xB))&&all(xB>=-1e-8),"M27_RETRY_BASIS")
  xB<-as.numeric(xB);xB[abs(xB)<tol]<-0;y<-as.numeric(y)
  rc<-c-as.numeric(crossprod(y,M));rc[basis]<-0
  entering<-setdiff(which(rc>tol),basis)
  if(!length(entering)){x<-numeric(ncol(M));x[basis]<-pmax(0,xB);return(list(x=x,y=y,basis=basis,objective=sum(c*x),iterations=iter,rc=rc))}
  mark<-paste(sort(basis),collapse=",");repeat_basis<-exists(mark,seen,inherits=FALSE);assign(mark,TRUE,seen)
  if(repeat_basis)entering<-entering[order(-rc[entering],entering)]
  found<-FALSE
  for(j in entering){
   dir<-as.numeric(solve(B,M[,j]));ix<-which(dir>tol);gate9(length(ix)>0,"M27_RETRY_UNBOUNDED")
   rat<-pmax(0,xB[ix])/dir[ix];rmin<-min(rat)
   # Examine numerically tied leaving positions in deterministic order;
   # accept only a genuine nonsingular primal-feasible replacement basis.
   candidates<-ix[rat<=rmin+tol*max(1,abs(rmin))]
   candidates<-candidates[order(-abs(dir[candidates]),basis[candidates])]
   for(pos in candidates){
    nb<-basis;nb[pos]<-j;NB<-M[,nb,drop=FALSE]
    trial<-solve_checked(NB,b)
    if(!is.null(trial)&&all(is.finite(trial))&&all(trial>=-1e-8)&&rcond(NB)>1e-14){
     basis<-nb;found<-TRUE;break
    }
   }
   if(found)break
  }
  gate9(found,"M27_RETRY_NO_STABLE_PIVOT")
 }
 stop("M27_RETRY_ITERATION_LIMIT",call.=FALSE)
}
lp27_dense<-function(A0,b0,c0){
 m<-nrow(A0);n<-ncol(A0);sgn<-ifelse(b0<0,-1,1);A<-A0*sgn;b<-b0*sgn
 slack<-matrix(0,m,max(0,m-1));if(m>1)for(i in 2:m)slack[i,i-1]<-sgn[i]
 natural<-cbind(A,slack);N<-ncol(natural);ar<-c(1,which(sgn[-1]<0)+1L);art<-diag(m)[,ar,drop=FALSE]
 M<-cbind(natural,art);basis<-integer(m);if(m>1)for(i in 2:m)if(sgn[i]>0)basis[i]<-n+i-1L
 basis[ar]<-N+seq_along(ar)
 p<-lp27_basis(M,b,c(rep(0,N),rep(-1,ncol(art))),basis)
 if(p$objective< -1e-7)return(list(status="INFEASIBLE_RESTRICTED"))
 basis<-p$basis
 for(i in which(basis>N)){
  B<-M[,basis,drop=FALSE];v<-solve(B,natural);av<-setdiff(seq_len(N),basis)
  av<-av[abs(v[i,av])>1e-10];av<-av[order(-abs(v[i,av]),av)]
  ok<-FALSE
  for(j in av){
   nb<-basis;nb[i]<-j;NB<-M[,nb,drop=FALSE];trial<-tryCatch(solve(NB,b),error=function(e)NULL)
   if(!is.null(trial)&&all(is.finite(trial))&&all(trial>=-1e-8)&&rcond(NB)>1e-14){basis<-nb;ok<-TRUE;break}
  }
  gate9(ok,"M27_RETRY_ARTIFICIAL")
 }
 z<-lp27_basis(natural,b,c(c0,rep(0,ncol(slack))),basis)
 x<-z$x[seq_len(n)];y<-z$y*sgn;r<-as.numeric(A0%*%x)-b0;rc<-c0-as.numeric(crossprod(y,A0));gap<-sum(b0*y)-sum(c0*x)
 gate9(abs(r[1])<=1e-7&&all(r[-1]<=1e-7)&&all(x>=-1e-7)&&all(y[-1]>=-1e-7)&&max(rc)<=1e-7&&abs(gap)<=1e-7,"M27_RETRY_CERTIFICATE")
 list(status="OPTIMAL",x=x,y=y,value=sum(c0*x),dual=sum(b0*y),iterations=p$iterations+z$iterations,max_primal=max(c(abs(r[1]),r[-1],0)),max_rc=max(rc),gap=gap)
}
lp27<-function(A,b,c){
 tryCatch(lp27_primary(A,b,c),error=function(e){
  msg<-conditionMessage(e)
  if(!grepl("singular|M06_SIMPLEX_PRIMAL",msg))stop(e)
  cat("M27_LP_CHECKED_PIVOT_RETRY:",msg,"\n");flush.console()
  fixture<-Sys.getenv("M27_CAPTURE_LP_FAILURE","")
  if(nzchar(fixture)&&!file.exists(fixture))dput(list(A=A,b=b,c=c),file=fixture,control=c("keepNA","keepInteger","showAttributes","hexNumeric"))
  # Same inherited row-generation procedure, retrying dense relaxations
  # with checked pivots. Restore the original global binding unconditionally.
  assign("small_lp_dense13",lp27_dense,envir=.GlobalEnv)
  on.exit(assign("small_lp_dense13",lp27_dense_primary,envir=.GlobalEnv),add=TRUE)
  lp27_primary(A,b,c)
 })
}
