# II-M02: deterministic divisible-mass capacity allocation.
# No stochastic expectation or equilibrium claim is made.
m02_gate <- function(ok,code,detail="") {
  if(!isTRUE(ok))stop(paste0(code,": ",detail),call.=FALSE)
  invisible(TRUE)
}
is_vec <- function(x,n,lo=-Inf,hi=Inf,strict_lo=FALSE)
  is.numeric(x)&&length(x)==n&&all(is.finite(x))&&
  all(if(strict_lo)x>lo else x>=lo)&&all(x<=hi)
m02_input <- function(N,p,q,r,w,J,mode) {
  n<-length(N)
  m02_gate(n>0&&is_vec(N,n,0)&&is_vec(p,n,0,1)&&is_vec(q,n,0,1)&&is_vec(r,n,0,1)&&
    is_vec(w,n,0,strict_lo=TRUE)&&is_vec(J,1L,0)&&length(mode)==1L&&
    mode%in%c("no_refill","refill"),"M02_DOMAIN")
  m02_gate(all(is.finite(N*p))&&is.finite(sum(N))&&all(is.finite(1/w)),"M02_NUMERIC_DOMAIN")
}
at_lambda <- function(E,w,lambda) E*pmin(1,w*lambda)
# A weighted, capped screening schedule. gamma=1 charges a reserved slot per
# screening; gamma=1-q charges an expected start. The minimum attaining lambda
# is chosen when J is attained, including when some gamma are zero.
allocate_screen <- function(E,w,gamma,J) {
  n<-length(E)
  m02_gate(n>0&&is_vec(E,n,0)&&is_vec(w,n,0,strict_lo=TRUE)&&is_vec(gamma,n,0,1)&&
    is_vec(J,1L,0)&&is.finite(sum(E))&&all(is.finite(1/w)),"M02_ALLOCATION_DOMAIN")
  total<-sum(E*gamma)
  if(J==0||sum(E)==0)return(rep(0,n))
  if(J>total)return(E)
  # If J equals total, distinguish a zero-cost tail from a positive-cost endpoint.
  knots<-sort(unique(c(0,1/w[E>0])))
  for(i in seq_len(length(knots)-1L)) {
    lo<-knots[i]; hi<-knots[i+1L]
    a<-at_lambda(E,w,lo); b<-at_lambda(E,w,hi)
    ca<-sum(gamma*a); cb<-sum(gamma*b)
    if(cb>ca&&J<=cb) {
      theta<-max(0,min(1,(J-ca)/(cb-ca)))
      return(pmin(E,a+theta*(b-a)))
    }
  }
  # The final endpoint is exact up to floating-point rounding in normal inputs.
  m02_gate(abs(J-total)<=1e-10*max(1,total),"M02_UNATTAINED_CAPACITY")
  E
}
market <- function(N,p,q,r,w,J,mode) {
  m02_input(N,p,q,r,w,J,mode)
  E<-N*p
  gamma<-if(mode=="no_refill")rep(1,length(N)) else 1-q
  x<-allocate_screen(E,w,gamma,J)
  H<-x*(1-q)
  S<-H*r
  a<-list(eligible=E,screened=x,none=N-x,rejected=x*q,started=H,
          early_exit=H-S,retained=S,consumed=sum(x*gamma),unfilled=J-sum(H))
  tol<-1e-9*max(1,sum(N),J)
  m02_gate(all(x>=-tol)&&all(x<=E+tol)&&sum(H)<=J+tol&&
    a$consumed<=J+tol&&all(abs(a$none+a$rejected+a$early_exit+S-N)<=tol),
    "M02_CONSERVATION")
  a$unused_capacity<-max(0,J-a$consumed)
  a$unfilled<-max(0,a$unfilled)
  a
}
# Branch payoff of one candidate, using exact M01 core and the allocated p.
candidate_value <- function(N,x,q,r,pay) {
  if(N==0)return(NA_real_)
  m<-funnel(max(0,min(1,x/N)),q,r)
  u<-setNames(as.numeric(pay[1,c("none_milli","rejected_milli","early_exit_milli","sustained_milli")])/1000,names(m))
  utility(m,u,pay$cost_milli/1000,pay$skill_milli/1000)
}
# Pairwise sustained-probability ties over each affine segment. Canonical
# frontier inputs have positive cohort sizes, pool masses and pass rates.
segment_tie <- function(lo,hi,dlo,dhi,eps=1e-12) {
  if(abs(dlo)<=eps&&abs(dhi)<=eps)return(list(tie=NA_real_,status="ALL_TIE"))
  if(abs(dlo)<=eps)return(list(tie=lo,status="LEFT_TIE"))
  if(abs(dhi)<=eps)return(list(tie=hi,status="RIGHT_TIE"))
  if(sign(dlo)==sign(dhi))return(list(tie=NA_real_,status="NO_TIE"))
  list(tie=lo+(hi-lo)*(-dlo)/(dhi-dlo),status="INTERIOR_TIE")
}
