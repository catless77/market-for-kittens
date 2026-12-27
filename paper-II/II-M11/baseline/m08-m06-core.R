# II-M06. Reference-belief occupancy and robust column-generation master.
gate<-function(ok,code)if(!isTRUE(ok))stop(code,call.=FALSE)
pv<-function(x)is.numeric(x)&&all(is.finite(x))&&all(x>=0&x<=1)
nn<-function(x)is.numeric(x)&&all(is.finite(x))&&all(x>=0)
integers<-function(x)nn(x)&&all(x==trunc(x))
bind<-function(x){d<-do.call(rbind,x);rownames(d)<-NULL;d}
key<-function(d,cs)do.call(paste,c(lapply(d[cs],as.character),sep="|"))
close<-function(a,b,tol=1e-8)all(abs(a-b)<=tol*pmax(1,abs(b)))
S<-c("U0","U1","E0_00","E0_01","E0_10","E0_11","E1_00","E1_01","E1_10","E1_11","X")
A<-c("wait","learn","search","search_more","evidence_search","inaccurate_search","work","default","distress")
MET<-c("UL","UR","EL","ER","XL","XR")
TOL<-1e-9
CERT_TOL<-1e-7
LOWER<- -10
bayes<-function(p,l,r){
  gate(length(p)==1&&pv(p)&&length(l)==1&&pv(l)&&length(r)==1&&pv(r),"M06_BAYES")
  q<-p*l+(1-p)*r
  if(q==0)return(c(prob=0,posterior=NA_real_))
  z<-if(l==r||p==0||p==1)p else if(l==0)0 else if(r==0)1 else min(1,max(0,p*l/q))
  c(prob=q,posterior=z)
}
belief_key<-function(p)paste0("p",sprintf("%.17g",p))
# Small-row revised simplex for equality form, x>=0. Bland pricing/ratio tie
# order. Every master pivot is re-solved by base R's dense linear algebra.
simplex_basis<-function(M,b,c,basis,enterable=seq_len(ncol(M)),tol=1e-10,maxiter=10000){
  for(iter in seq_len(maxiter)){
    B<-M[,basis,drop=FALSE]
    xB<-as.numeric(solve(B,b))
    gate(all(is.finite(xB))&&all(xB>=-CERT_TOL),"M06_SIMPLEX_PRIMAL")
    xB[abs(xB)<tol]<-0
    y<-as.numeric(solve(t(B),c[basis]))
    rc<-c-as.numeric(crossprod(y,M));rc[basis]<-0
    eligible<-setdiff(enterable,basis)
    entering<-eligible[rc[eligible]>tol]
    if(!length(entering)){
      x<-numeric(ncol(M));x[basis]<-pmax(0,xB)
      return(list(x=x,y=y,basis=basis,objective=sum(c*x),iterations=iter,rc=rc))
    }
    j<-min(entering)
    dir<-as.numeric(solve(B,M[,j]))
    eligible<-which(dir>tol)
    gate(length(eligible)>0,"M06_SIMPLEX_UNBOUNDED")
    rat<-xB[eligible]/dir[eligible]
    ties<-eligible[rat<=min(rat)+tol*max(1,abs(min(rat)))]
    pos<-ties[which.min(basis[ties])]
    basis[pos]<-j
  }
  stop("M06_SIMPLEX_ITERATION_LIMIT",call.=FALSE)
}
# max c'x, first row equality, other rows <=, x>=0.
# Artificial phase I only for starting basis; remove any artificial basic
# columns at zero using non-artificial pivots (slack columns ensure full row rank).
small_lp<-function(A0,b0,c0){
  gate(is.matrix(A0)&&nrow(A0)==length(b0)&&ncol(A0)==length(c0)&&
    all(is.finite(A0))&&all(is.finite(c(b0,c0)))&&nrow(A0)>=1,"M06_LP_DOMAIN")
  m<-nrow(A0);n<-ncol(A0);sgn<-ifelse(b0<0,-1,1)
  A<-A0*sgn;b<-b0*sgn
  slack<-matrix(0,m,max(0,m-1));if(m>1)for(i in 2:m)slack[i,i-1]<-sgn[i]
  natural<-cbind(A,slack);N<-ncol(natural)
  artificial_rows<-c(1,which(sgn[-1]<0)+1L)
  art<-diag(m)[,artificial_rows,drop=FALSE]
  M<-cbind(natural,art)
  basis<-integer(m)
  if(m>1)for(i in 2:m)if(sgn[i]>0)basis[i]<-n+i-1L
  basis[artificial_rows]<-N+seq_along(artificial_rows)
  phase<-simplex_basis(M,b,c(rep(0,N),rep(-1,ncol(art))),basis)
  if(phase$objective< -CERT_TOL)return(list(status="INFEASIBLE_RESTRICTED"))
  basis<-phase$basis
  for(i in which(basis>N)){
    B<-M[,basis,drop=FALSE]
    transformed<-solve(B,natural)
    avail<-setdiff(seq_len(N),basis)
    hit<-avail[abs(transformed[i,avail])>1e-10]
    gate(length(hit)>0,"M06_SIMPLEX_ARTIFICIAL_REMAINS")
    basis[i]<-min(hit)
  }
  result<-simplex_basis(natural,b,c(c0,rep(0,ncol(slack))),basis)
  x<-result$x[seq_len(n)];y<-result$y*sgn
  residual<-as.numeric(A0%*%x)-b0
  rc<-c0-as.numeric(crossprod(y,A0))
  gap<-sum(b0*y)-sum(c0*x)
  gate(abs(residual[1])<=CERT_TOL&&all(residual[-1]<=CERT_TOL)&&all(x>=-CERT_TOL)&&all(y[-1]>=-CERT_TOL)&&
    max(rc)<=CERT_TOL&&abs(gap)<=CERT_TOL,"M06_LP_CERTIFICATE")
  list(status="OPTIMAL",x=x,y=y,value=sum(c0*x),dual=sum(b0*y),iterations=phase$iterations+result$iterations,
    max_primal=max(c(abs(residual[1]),residual[-1],0)),max_rc=max(rc),gap=gap)
}
# Constraint rows are kept in a natural sign convention. All policy columns
# have coefficient one in normalization and zero direct objective.
# Feasibility phase: minimize a common nonnegative violation of the mandatory
# E and X endpoints (maximize -s). Optimization phase: maximize v-L, v<=U ends.
master_spec<-function(lo,hi,emin,xmax,phase){
  gate(pv(c(lo,hi,emin,xmax))&&lo<=hi&&phase%in%c(1,2),"M06_MASTER_DOMAIN")
  W<-rbind(sum=rep(0,6),E_lo=c(0,0,-lo,-(1-lo),0,0),E_hi=c(0,0,-hi,-(1-hi),0,0),
    X_lo=c(0,0,0,0,lo,1-lo),X_hi=c(0,0,0,0,hi,1-hi))
  b<-c(1,-emin,-emin,xmax,xmax)
  aux<-c(0,-1,-1,-1,-1);caux<- -1
  if(phase==2){
    W<-rbind(W,U_lo=c(-lo,-(1-lo),0,0,0,0),U_hi=c(-hi,-(1-hi),0,0,0,0))
    b<-c(b,-LOWER,-LOWER);aux<-c(0,0,0,0,0,1,1);caux<-1
  }
  names(b)<-rownames(W)
  list(W=W,b=b,aux=aux,caux=caux,constant=if(phase==2)LOWER else 0)
}
master<-function(M,spec){
  AA<-spec$W%*%t(M);AA[1,]<-1
  AA<-cbind(AA,spec$aux)
  small_lp(AA,spec$b,c(rep(0,nrow(M)),spec$caux))
}
endpoint_metrics<-function(v,lo,hi){
  u<-c(lo*v[1]+(1-lo)*v[2],hi*v[1]+(1-hi)*v[2])
  e<-c(lo*v[3]+(1-lo)*v[4],hi*v[3]+(1-hi)*v[4])
  x<-c(lo*v[5]+(1-lo)*v[6],hi*v[5]+(1-hi)*v[6])
  c(worst_utility=min(u),worst_employment=min(e),worst_distress=max(x),U_lo=u[1],U_hi=u[2],E_lo=e[1],E_hi=e[2],X_lo=x[1],X_hi=x[2])
}
