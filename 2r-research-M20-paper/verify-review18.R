args <- commandArgs(TRUE); out <- if(length(args)) args[1] else "generated"
eq <- function(x,y) stopifnot(isTRUE(all.equal(unname(x),unname(y),tolerance=1e-10)))
d <- read.csv(file.path(out,"fixed_promotion18.csv"))
stopifnot(nrow(d)==4,identical(d$x,c(0L,0L,1L,1L)),identical(d$y,c(0L,1L,0L,1L)))
eq(d$visibility,rep(1,4)); eq(d$promotion,rep(0,4))
eq(d$fixed_fee,rep(.6,4)); eq(d$outcome_fee,rep(.8,4));eq(d$delivery_cost,c(.4,.4,.1,.1))
eq(d$opportunity,c(.65,.75,.45,.9));eq(d$false_rejection,rep(.05,4));eq(d$true_rejection,rep(.3,4))
eq(d$false_remedy,rep(.05,4));eq(d$true_remedy,rep(.6,4));eq(d$remedy_loss,rep(.5,4))
# Direct integer probability branches: opportunities /100 and rejection /100.
n <- c(65,75,45,90); rejection <- c(5,30,5,30); rem <- c(5,5,60,60)
prob <- n*(100-rejection)/10000
pay <- (600-c(400,400,100,100)+800*prob-500*rem/100)/1000
eq(d$p,prob); eq(d$payoff,pay); eq(d$delta,pay-pay[1]); eq(pay,c(.669,.595,.542,.704))
stopifnot(pay[2]<pay[1],pay[3]<pay[1],pay[4]>pay[1])
eq(pay[4]+pay[1]-pay[2]-pay[3],.236)
eq(.2+.8*.8375*.7,pay[1])
stopifnot(.2+.8*.8374*.7<pay[1],.2+.8*.8376*.7>pay[1])
stopifnot(1.5*.669-.02>.817)
g <- read.csv(file.path(out,"benchmark18.csv"))
stopifnot(nrow(g)==4);eq(g$b,rep(.73,4));eq(g$allowance,c(.05,.1,.05,.1));eq(g$capture,c(1,1,.8,.8))
for(i in 1:4){
  z <- g[i,]; Bs <- (0:5000)[abs((0:5000)/5000-.73)<=z$allowance+1e-12]
  Ss <- (2602:5000)[2602/(2602:5000)>=z$capture]
  eq(c(z$base_min,z$base_max),range(Bs));eq(z$max_success,max(Ss))
  eq(c(z$lower,z$upper),c(min(Ss)-max(Bs),max(Ss)-min(Bs))/5000)
}
eq(.73-2602/5000,.2096);eq(.73-3252/5000,.0796)
q <- read.csv(file.path(out,"skills_bridge18.csv"))
eq(q$skill,c(.3,.6,.3,.6));eq(q$capacity,c(50,50,120,120));eq(q$Q,c(70,100,70,100))
eq(q$mentored_N,rep(100,4));eq(q$outside_N,rep(100,4));eq(q$outside_skill,rep(.4,4))
eq(q$opp_m,c(30/70*50/100,30/100,.3,.6));eq(q$opp_o,c(40/70*50/100,.2,.4,.4))
expected <- c(FixedBase="0.669",FixedClaim="-0.074",FixedDelivery="-0.127",FixedJoint="+0.035",FixedInteraction="0.236",FixedThreshold="83.75\\%",OldPromotedCompliance="0.9835",OldJoint="0.817",BenchCompleteCut="20.96\\%",BenchIncompleteCut="7.96\\%",BenchWideCompleteLo="-30.96",BenchWideCompleteHi="-10.96",BenchWideIncompleteLo="-30.96",BenchWideIncompleteHi="+2.04",BenchNarrowIncompleteLo="-25.96",BenchNarrowIncompleteHi="-2.96")
stopifnot(identical(readLines(file.path(out,"review18-values.tex")),sprintf("\\newcommand{\\%s}{%s}",names(expected),expected)))
cat("PASS: M18 independent branch, count-enumeration, capacity and binding checks\n")
