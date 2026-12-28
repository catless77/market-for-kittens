# III-M03: deterministic finite-cohort bounds under admitted aggregate margins.
# All input tables here are hypothetical; M02's model is a sealed dependency.
source("models/M02-model.R")

# An incomplete audited subset, plus an externally justified cap on missing
# units. With both known groups nonempty, extrema expand monotonically with
# omitted count, so evaluating at the cap is sharp for all counts <= cap.
coverage_gap <- function(x, cap=Inf) {
  count_matrix(x)
  storage.mode(x)<-"double"
  stopifnot(is.numeric(cap),length(cap)==1L,!is.na(cap),cap>=0,
            is.infinite(cap)||cap==floor(cap))
  if(sum(x[1,])==0||sum(x[2,])==0)
    return(list(status="GROUP_NOT_ESTABLISHED",direction="UNRESOLVED",lower=NA_real_,upper=NA_real_,
                classification="UNRESOLVED"))
  if(is.infinite(cap))
    return(list(status="UNBOUNDED_FRAME_CLOSURE",direction="UNRESOLVED",lower=-1,upper=1,
                classification="UNRESOLVED"))
  stopifnot(sum(x)+cap<=1e6)
  x[3,3] <- x[3,3]+cap
  ans <- audit_gap(x)
  ans$status <- "CONDITIONAL_ON_CAP"
  ans
}

# Bits encode final cells (G1 P1, G1 P0, G0 P1, G0 P0).
# Hall inequalities count records with ALL allowed destinations inside a
# subset; integer capacities guarantee an actual record assignment.
allowed_masks <- c(1L,2L,3L,4L,8L,12L,5L,10L,15L)
cell_bits <- c(1L,2L,4L,8L)
cell_z <- c(1,-1,-1,1)

# Fixed total N, independently bounded G1 total g and public total r.
# The observed 3x3 matrix is a subset of unique, correctly aligned units.
# Any omitted N-sum(x) units have both labels unknown.
# g can include 0 or N; if either is feasible refuse the gap (undefined).
# R is all linked visible engagements/submissions, NOT a review-message count.
# The enumeration cap is a computational limit, not a population assumption.
margin_gap <- function(x,N,g_lo=0,g_hi=N,r_lo=0,r_hi=N) {
  count_matrix(x)
  counts <- c(N,g_lo,g_hi,r_lo,r_hi)
  stopifnot(length(counts)==5L,is.numeric(counts),all(is.finite(counts)),
    all(counts==floor(counts)),N>=2,N<=1e6,sum(x)<=N,
    0<=g_lo,g_lo<=g_hi,g_hi<=N,0<=r_lo,r_lo<=r_hi,r_hi<=N,
    (as.double(g_hi)-as.double(g_lo)+1)*(as.double(r_hi)-as.double(r_lo)+1)<=1e6)
  storage.mode(x)<-"double"
  N<-as.numeric(N)
  x[3,3] <- x[3,3]+N-sum(x)
  obs <- as.numeric(t(x))
  g <- rep(seq.int(g_lo,g_hi),each=r_hi-r_lo+1)
  r <- rep(seq.int(r_lo,r_hi),times=g_hi-g_lo+1)
  # Numeric rather than integer vectors: precise cross-products up to 2^53.
  g <- as.numeric(g); r <- as.numeric(r)
  low <- pmax(0,g+r-N); high <- pmin(g,r)
  viable <- rep(TRUE,length(g))
  base <- list(rep(0,length(g)),g,r,N-g-r)
  for(s in seq_len(15L)){
    in_set <- bitwAnd(cell_bits,s)!=0L
    demand <- sum(obs[bitwAnd(allowed_masks,s)==allowed_masks])
    A <- sum(cell_z[in_set])
    B <- Reduce("+",base[in_set])
    if(A>0) low <- pmax(low,ceiling((demand-B)/A))
    else if(A<0) high <- pmin(high,floor((demand-B)/A))
    else viable <- viable & (B>=demand)
  }
  good <- which(viable & low<=high)
  fail <- function(status) list(status=status,direction="UNRESOLVED",lower=NA_real_,upper=NA_real_,
                                classification="UNRESOLVED",feasible_margins=length(good))
  if(!length(good)) return(fail("INCONSISTENT"))
  if(any(g[good]==0|g[good]==N)) return(fail("GROUP_MAY_BE_EMPTY"))
  g<-g[good];r<-r[good];low<-low[good];high<-high[good]
  dd <- g*(N-g)
  # Delta increases strictly with z at fixed g,r.
  ll <- low*N-r*g; hh <- high*N-r*g
  i<-which.min(ll/dd);j<-which.max(hh/dd)
  class<-if(all(20*ll>dd)) "POSITIVE_MATERIAL"
    else if(all(20*hh< -dd)) "NEGATIVE_MATERIAL"
    else if(all(20*ll>= -dd)&&all(20*hh<=dd)) "WITHIN_MARGIN"
    else "UNRESOLVED"
  witness <- function(k,z)c(g1_pub=z[k],g1_not=g[k]-z[k],
      g0_pub=r[k]-z[k],g0_not=N-g[k]-r[k]+z[k])
  list(status="CONDITIONAL_ON_MARGINS",direction=sign_envelope(ll,hh),lower=ll[i]/dd[i],upper=hh[j]/dd[j],
       classification=class,feasible_margins=length(g),
       lower_witness=witness(i,low),upper_witness=witness(j,high))
}

# Funnel visibility conditional on initial submission, under nesting:
# V subset S subset G for each group, all count units aligned.
# v1/v0 are visible counts, S sampled nowhere: external intervals on all
# distinct submitters. Positive S is necessary to define both ratios.
# Does NOT attribute any residual to moderation and is not H2.
submission_gap <- function(n1,n0,v1,v0,s1_lo=v1,s1_hi=n1,s0_lo=v0,s0_hi=n0) {
  a<-c(n1,n0,v1,v0,s1_lo,s1_hi,s0_lo,s0_hi)
  stopifnot(length(a)==8L,is.numeric(a))
  n1<-as.numeric(n1);n0<-as.numeric(n0);v1<-as.numeric(v1);v0<-as.numeric(v0)
  s1_lo<-as.numeric(s1_lo);s1_hi<-as.numeric(s1_hi);s0_lo<-as.numeric(s0_lo);s0_hi<-as.numeric(s0_hi)
  stopifnot(all(is.finite(a)),all(a==floor(a)),
    all(a>=0),n1>0,n0>0,n1+n0<=1e6,
    v1<=s1_lo,s1_lo<=s1_hi,s1_hi<=n1,
    v0<=s0_lo,s0_lo<=s0_hi,s0_hi<=n0)
  if(s1_lo==0||s0_lo==0)
    return(list(status="SUBMITTER_GROUP_MAY_BE_EMPTY",direction="UNRESOLVED",lower=NA_real_,upper=NA_real_,
        classification="UNRESOLVED"))
  lnum<-v1*s0_lo-v0*s1_hi;lden<-s1_hi*s0_lo
  unum<-v1*s0_hi-v0*s1_lo;uden<-s1_lo*s0_hi
  class<-if(20*lnum>lden)"POSITIVE_MATERIAL"
    else if(20*unum< -uden)"NEGATIVE_MATERIAL"
    else if(20*lnum>= -lden&&20*unum<=uden)"WITHIN_MARGIN" else "UNRESOLVED"
  list(status="CONDITIONAL_ON_SUBMISSION_BOUNDS",direction=sign_envelope(lnum,unum),lower=lnum/lden,upper=unum/uden,
       classification=class,lower_witness=c(s1=s1_hi,s0=s0_lo),
       upper_witness=c(s1=s1_lo,s0=s0_hi))
}
