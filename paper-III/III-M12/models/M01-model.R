# The Market for Kittens III, M01.
# Base R. No web access, no private records, no estimated probabilities.
# All data in data/*.csv are synthetic, deliberately uncalibrated witnesses.
scalar <- function(x) is.numeric(x) && length(x) == 1L && is.finite(x)
count <- function(x) scalar(x) && x >= 0 && x == floor(x)
prob <- function(x) scalar(x) && x >= 0 && x <= 1

# Sharp finite realized-count bounds for correctly classified cohort records.
# Unknown cases may have either label. NOT a confidence interval.
count_bounds <- function(N, a, b) {
  stopifnot(count(N), N > 0, count(a), count(b), as.double(a) + as.double(b) <= N)
  c(lower = a, upper = N-b)
}

# Symmetric cap Gamma=g_num/g_den on ratio of REALIZED publication fractions.
# With a>0, b>0, both population strata nonempty. Use integer products
# (double precision exactly represents the products under these input caps).
ratio_bounds <- function(N, a, b, g_num, g_den=1) {
  count_bounds(N,a,b)
  stopifnot(a>0,b>0,N<=1e6,count(g_num),count(g_den),
            g_den>=1,g_num>=g_den,g_num<=1000,g_den<=1000)
  N<-as.double(N); a<-as.double(a); b<-as.double(b)
  g_num<-as.double(g_num); g_den<-as.double(g_den)
  d <- as.double(seq.int(a,N-b))
  num <- a*(N-d)
  den <- b*d
  feasible <- d[g_num*num >= g_den*den & g_den*num <= g_num*den]
  if (!length(feasible)) return(c(lower=NA_real_,upper=NA_real_))
  c(lower=min(feasible),upper=max(feasible))
}

summarize_publication <- function(d) {
  stopifnot(identical(names(d),c("world","adverse","start","resolved","n","published")),
    nrow(d)>0, !anyNA(d), all(nzchar(d$world)),
    all(d$adverse %in% 0:1),all(d$start %in% 0:1),all(d$resolved %in% 0:1),
    all(vapply(d$n,count,logical(1))), all(vapply(d$published,count,logical(1))),
    all(d$published<=d$n), all(d$resolved<=d$adverse),
    !anyDuplicated(d[c("world","adverse","start","resolved")]))
  do.call(rbind,lapply(split(d,d$world),function(x){
    N <- sum(x$n)
    stopifnot(N>0)
    A <- sum(x$published*x$adverse); B <- sum(x$published*(1-x$adverse))
    D <- sum(x$n*x$adverse); Y <- sum(x$n*x$start)
    stopifnot(A+B>0,D>0,D<N,B>0)
    data.frame(world=x$world[1],N=N,published=A+B,
      adverse_public=A,not_adverse_public=B,
      start_public=sum(x$published*x$start),
      nonstart_public=sum(x$published*(1-x$start)),
      adverse=D,starts=Y,resolved=sum(x$n*x$resolved),
      public_adverse_fraction=A/(A+B),cohort_adverse_fraction=D/N,
      cohort_start_fraction=Y/N,capture_ratio=(A/D)/(B/(N-D)))
  }))
}

# Total fees under a deliberately narrow one-wage-base contract.
# r is absolute refund in same currency units, realized ONLY upon no start.
# No claim this is the actual contract in the reported case.
expected_fee <- function(d,alpha,p,w,r=0) {
  stopifnot(scalar(d),d>=0,scalar(alpha),alpha>=0,prob(p),
            scalar(w),w>=0,scalar(r),r>=0,r<=d)
  d+p*alpha*w-(1-p)*r
}

# One conditional settlement comparison: same complaint and publication channel,
# expected avoided dispute cost B, publication probabilities p0 & p1, loss L.
# Positive means settlement has lower expected provider cost. No intent inference.
settlement_gain <- function(refund,B,p0,p1,L) {
  stopifnot(scalar(refund),refund>=0,scalar(B),B>=0,prob(p0),prob(p1),
            scalar(L),L>=0)
  B+(p0-p1)*L-refund
}

# Two-period path ledger, not the Paper II engine.
# One wage token payment on first start; no second compensation.
# Pay upfront at t=0, search cost before each at-risk draw; wage & fee at start.
# Refund on never-start at end, no later search after entry or separation.
# Reserve breach is measured before transfers can repair it.
# Domain requires all search costs affordable even if no hire; no borrowing.
career_paths <- function(h1,h2,retain,L,d,fee,refund,cost=1,wage=3,reserve=1) {
  stopifnot(prob(h1),prob(h2),prob(retain),
    all(vapply(list(L,d,fee,refund,cost,wage,reserve),function(x) scalar(x)&&x>=0,logical(1))),
    refund<=d,fee<=wage,L>=d+2*cost)
  z <- L-d
  early_before <- z-cost
  late_before <- z-2*cost
  data.frame(path=c("early_retained","early_separated","late_start","never_start"),
    mass=c(h1*retain,h1*(1-retain),(1-h1)*h2,(1-h1)*(1-h2)),
    ever=c(1,1,1,0),deadline=c(1,0,1,0),
    breach=as.integer(c(min(L,z,early_before),min(L,z,early_before),
                         min(L,z,early_before,late_before),min(L,z,early_before,late_before))<reserve),
    terminal_cash=c(early_before+wage-fee,early_before+wage-fee,
                    late_before+wage-fee,late_before+refund))
}

career_eval <- function(h1,h2,retain,L,d,fee,refund,cost=1,wage=3,reserve=1) {
  p <- career_paths(h1,h2,retain,L,d,fee,refund,cost,wage,reserve)
  stopifnot(abs(sum(p$mass)-1)<1e-12)
  vapply(p[c("ever","deadline","breach","terminal_cash")],
         function(x) sum(x*p$mass),numeric(1))
}

evaluate_career <- function(d,L) {
  stopifnot(identical(names(d),c("world","policy","h1","h2","retain")),
            !anyNA(d), !anyDuplicated(d[c("world","policy")]),
            all(d$policy %in% c("self","mentor")),
            all(table(d$world)==2))
  do.call(rbind,lapply(seq_len(nrow(d)),function(i){
    x <- d[i,]; m <- x$policy=="mentor"
    ans <- career_eval(x$h1,x$h2,x$retain,L,d=if(m)3 else 0,
                       fee=if(m)1 else 0,refund=if(m)2 else 0)
    data.frame(world=x$world,policy=x$policy,liquidity=L,as.list(ans))
  }))
}

# Maximize minimum world-specific ever entry over mixtures of two complete rules
# chosen before the fixed world. Cap maximum world-specific reserve breach.
# Candidate vertices: feasible interval endpoints and intersections of all
# affine world-specific J lines. Returns NA if mixed feasible interval empty.
mix_opt <- function(x,cap=.10) {
  stopifnot(prob(cap), !anyNA(x),all(table(x$world)==2),
            all(x$policy %in% c("self","mentor")),!anyDuplicated(x[c("world","policy")]),
            length(unique(x$liquidity))==1,
            all(vapply(x$ever,prob,logical(1))),all(vapply(x$breach,prob,logical(1))))
  v <- x[x$policy=="self",]; m <- x[x$policy=="mentor",]
  m <- m[match(v$world,m$world),]
  stopifnot(identical(as.character(v$world),as.character(m$world)))
  lo <- 0; hi <- 1
  for(i in seq_len(nrow(v))) {
    a <- v$breach[i]; b <- m$breach[i]-a
    if(b>0) hi <- min(hi,(cap-a)/b)
    else if(b<0) lo <- max(lo,(cap-a)/b)
    else if(a>cap) return(c(mentor_share=NA_real_,guarantee=NA_real_,worst_breach=NA_real_))
  }
  if(lo>hi) return(c(mentor_share=NA_real_,guarantee=NA_real_,worst_breach=NA_real_))
  candidates <- c(lo,hi); dj <- m$ever-v$ever
  if(nrow(v)>1) for(i in 1:(nrow(v)-1)) for(j in (i+1):nrow(v)) {
    if(dj[i]!=dj[j]) {
      z <- (v$ever[j]-v$ever[i])/(dj[i]-dj[j])
      if(z>=lo && z<=hi) candidates <- c(candidates,z)
    }
  }
  values <- vapply(candidates,function(z) min(v$ever+z*dj),numeric(1))
  z <- candidates[which.max(values)]
  c(mentor_share=z,guarantee=max(values),
    worst_breach=max(v$breach+z*(m$breach-v$breach)))
}
