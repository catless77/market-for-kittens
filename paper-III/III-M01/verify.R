source("model.R")
eq <- function(a,b) stopifnot(isTRUE(all.equal(unname(a),unname(b),tolerance=1e-10)))
fails <- function(expr) stopifnot(inherits(try(force(expr),silent=TRUE),"try-error"))
# Exhaustive independent enumeration over small cohort label/publication counts.
# 0 cells allowed for pure count bounds, both public valences needed for ratio.
checks <- 0L
for(N in 1:15) for(a in 0:N) for(b in 0:(N-a)){
  # independently construct all possible completions of the unobserved subset
  d <- a+0:(N-a-b)
  eq(count_bounds(N,a,b),range(d))
  if(a>0 && b>0) for(G in c(1,2,4)){
    # independent finite oracle using fractions and tolerance, not cross products
    r <- (a/d)/(b/(N-d))
    f <- d[r>=1/G-1e-12 & r<=G+1e-12]
    target <- if(length(f)) range(f) else c(NA_real_,NA_real_)
    eq(ratio_bounds(N,a,b,G),target); checks<-checks+1L
  }
}
eq(ratio_bounds(1000,10,200,4),c(13,166))
stopifnot(all(is.na(ratio_bounds(1000,10,200,1))))
fails(count_bounds(5,3,3)); fails(ratio_bounds(10,0,3,4))
d <- read.csv("data/publication-worlds.csv")
s <- summarize_publication(d)
stopifnot(all(s$N==1000),all(s$published==210),all(s$adverse_public==10),
          all(s$not_adverse_public==200),all(s$start_public==200),
          all(s$nonstart_public==10))
eq(s$adverse,c(40,600)); eq(s$starts,c(700,250)); eq(s$resolved,c(15,520))
eq(s$capture_ratio,c(1.2,1/30))
# Reject broken publication subset and duplicate cell.
bad<-d; bad$published[1]<-691; fails(summarize_publication(bad))
fails(summarize_publication(rbind(d,d[1,])))
eq(expected_fee(149,.5,1,100),expected_fee(79,1.2,1,100))
eq(expected_fee(149,.5,0,999,73),76)
eq(expected_fee(149,.5,.5,200),expected_fee(79,1.2,.5,200))
fails(expected_fee(1,0,0,0,2))
eq(settlement_gain(20,5,.9,.4,40),5)
eq(settlement_gain(20,5,.9,.9,40),-15)
# Direct independent closed-form checks of two-period path values, both cash levels.
d<-read.csv("data/career-worlds.csv")
for(L in 5:6) for(i in seq_len(nrow(d))){
  x<-d[i,]; m<-x$policy=="mentor"; z<-L-if(m)3 else 0
  f<-if(m)1 else 0; r<-if(m)2 else 0
  p<-x$h1; q<-x$h2; t<-x$retain
  # all terminal cash amounts and prefix reserve conditions independently derived
  expected_cash <- p*(z-1+3-f)+(1-p)*q*(z-2+3-f)+(1-p)*(1-q)*(z-2+r)
  breach <- if(z-1<1)1 else if(z-2<1)1-p else 0
  eq(career_eval(p,q,t,L,if(m)3 else 0,f,r),
     c(p+(1-p)*q,p*t+(1-p)*q,breach,expected_cash))
}
fails(career_eval(.5,.5,.5,4,3,1,2))
p<-career_paths(.28,.25,.75,5,3,1,2)
stopifnot(p$breach[p$path=="never_start"]==1, p$terminal_cash[p$path=="never_start"]==2)
# Expected path outcomes; check the shared fixed-world ratio cap, not per-world mixing.
x<-evaluate_career(d,5); ans<-mix_opt(x)
eq(ans,c(.1/.72,.36+(.1/.72)*.10,.10))
y<-evaluate_career(d,6); eq(mix_opt(y),c(1,.46,0))
# Independently scan a dense grid: no feasible sampled share improves the optimum.
for(t in list(x,y)){
  ss<-t[t$policy=="self",]; mm<-t[t$policy=="mentor",]
  for(z in seq(0,1,length.out=10001)){
    risk<-max((1-z)*ss$breach+z*mm$breach)
    if(risk<=.1+1e-12) stopifnot(min((1-z)*ss$ever+z*mm$ever)<=mix_opt(t)["guarantee"]+1e-12)
  }
}
# Interior world-line crossing (neither endpoint optimal); infeasible cap.
x2<-x; x2$ever<-c(.8,.2,.2,.8); x2$breach<-0
eq(mix_opt(x2),c(.5,.5,0))
x2$breach<-1; stopifnot(all(is.na(mix_opt(x2))))
cat("PASS finite ratio comparisons:",checks,"; sharp count bounds, witness invariants,",
    "fees, settlement and two-period independent formulas, mixed optimum checks.\n")
