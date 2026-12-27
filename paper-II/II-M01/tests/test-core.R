source("R/model.R"); source("R/scenarios.R")
near <- function(a,b,eps=1e-12) isTRUE(all.equal(a,b,tolerance=eps,check.attributes=FALSE))
must <- function(ok,msg) if(!isTRUE(ok)) stop(msg,call.=FALSE)
reject <- function(expr,code) {
  e <- tryCatch({force(expr);NULL},error=identity)
  must(inherits(e,"error") && startsWith(conditionMessage(e),paste0(code,":")),paste("expected",code))
}
# Independently enumerate each of the 11^3 parameter triples on a denominator-10
# artificial path lattice. No randomness, no empirical individuals.
i <- rep(1:10,each=100); j <- rep(rep(1:10,each=10),10); k <- rep(1:10,100)
n <- 0L
for(pb in 0:10) for(qb in 0:10) for(rb in 0:10) {
  term <- rep(1L,1000); term[i<=pb & j<=qb] <- 2L
  term[i<=pb & j>qb & k>rb] <- 3L
  term[i<=pb & j>qb & k<=rb] <- 4L
  expected <- tabulate(term,4)/1000
  z <- funnel(pb/10,qb/10,rb/10)
  must(near(z,expected),"integer lattice path mass mismatch")
  must(all(z>=0)&&near(sum(z),1),"simplex violation")
  must(near(utility(z,setNames(c(-.1,-.3,.25,.9),names(z)),.05,.02),
       sum(expected*c(-.1,-.3,.25,.9))-.03),"general payoff mismatch")
  if(pb<10) must(funnel((pb+1)/10,qb/10,rb/10)["sustained"]>=z["sustained"]-1e-12,"p monotonicity")
  if(qb<10) must(funnel(pb/10,(qb+1)/10,rb/10)["sustained"]<=z["sustained"]+1e-12,"q monotonicity")
  if(rb<10) must(funnel(pb/10,qb/10,(rb+1)/10)["sustained"]>=z["sustained"]-1e-12,"r monotonicity")
  n<-n+1L
}
# Direct boundary and domain cases.
must(near(funnel(0,.3,.8),c(1,0,0,0)),"zero opportunity")
must(near(funnel(1,1,1),c(0,1,0,0)),"complete rejection")
must(near(funnel(1,0,0),c(0,0,1,0)),"immediate exit")
must(near(funnel(1,0,1),c(0,0,0,1)),"certain sustained")
reject(funnel(-.01,0,0),"M01_PROB_DOMAIN")
reject(funnel(1.01,0,0),"M01_PROB_DOMAIN")
reject(funnel(0,NA,0),"M01_PROB_DOMAIN")
reject(funnel(0,0,Inf),"M01_PROB_DOMAIN")
reject(funnel(c(0,.1),0,0),"M01_PROB_DOMAIN")
reject(funnel("0",0,0),"M01_PROB_DOMAIN")
z <- funnel(.2,.3,.4); q <- setNames(c(0,0,0,1),names(z))
reject(utility(z[-1],q),"M01_MASS_DOMAIN")
reject(utility(setNames(c(.5,.4,.3,0),names(z)),q),"M01_MASS_DOMAIN")
reject(utility(z,q[-1]),"M01_PAYOFF_DOMAIN")
reject(utility(z,q,-.1,0),"M01_PAYOFF_DOMAIN")
reject(utility(z,q,0,-.1),"M01_PAYOFF_DOMAIN")
reject(utility(z,q,NA,0),"M01_PAYOFF_DOMAIN")
reject(is_best(c(1,NA)),"M01_DECISION_DOMAIN")
must(identical(is_best(c(1,1,.5)),c(TRUE,TRUE,FALSE)),"ties must survive")
must(identical(is_best(c(0,0,0)),rep(TRUE,3)),"all ties")
for(t in list(c(0,0,NA,"ALL_TIE"),c(2,2,NA,"NO_TIE"),
  c(3,1,NA,"NO_TIE"),c(-3,-1,NA,"NO_TIE"),c(1,-1,.5,"INTERIOR_TIE"),
  c(-2,1,1/3,"INTERIOR_TIE"),c(0,1,1,"BOUNDARY_TIE"),c(1,0,0,"BOUNDARY_TIE"))) {
  g<-affine_frontier(as.numeric(t[1]),as.numeric(t[2]))
  must(identical(g$status,t[4]) && near(g$tie_weight,as.numeric(t[3])),"affine root")
}
reject(affine_frontier(Inf,0),"M01_FRONTIER_DOMAIN")
reject(affine_frontier("one",0),"M01_FRONTIER_DOMAIN")
f <- read_inputs()
tab <- generate(f$funnel,f$payoffs)
# Explicit tie behavior: every action ties at zero under sustain-only;
# for strictly positive common scale, rankings of employment probabilities
# are invariant, and fixed-cost terms remain at scale zero.
u <- tab[["common_scale.csv"]]
must(all(u$best[u$scale_bp==0 & u$objective=="sustain_only"]),"zero-scale tie")
for(w in worlds) {
  base <- u$strategy[u$world==w & u$scale_bp==10000 & u$objective=="sustain_only" & u$best]
  for(s in scales_bp[scales_bp>0]) must(identical(base,u$strategy[u$world==w & u$scale_bp==s & u$objective=="sustain_only" & u$best]),"positive common-scale ranking")
}
must(near(u$utility[u$scale_bp==0 & u$objective=="constructed_net" & u$world=="W1"],c(-.01,-.01,-.02)),"unscaled fixed terms")
cat("PASS: ",n," exhaustive parameter triples, 1,331,000 grid paths, probability conservation, payoff and monotonicity.\n",sep="")
cat("PASS: domain rejection, zero/unit boundaries, all ties, affine endpoint/interior/no-tie cases, scale invariance.\n")
