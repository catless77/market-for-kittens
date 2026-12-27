# Independent M15 verification: no import or evaluation of frontier.R.
args <- commandArgs(TRUE); stopifnot(length(args)==2)
a <- read.csv(args[1],stringsAsFactors=FALSE); dir <- args[2]
A <- function(id) {stopifnot(sum(a$id==id)==1); a$value[a$id==id]}
read <- function(n) read.csv(file.path(dir,paste0(n,".csv")),stringsAsFactors=FALSE)
checks <- 0L
check <- function(x) {stopifnot(isTRUE(x)); checks <<- checks+1L}
eq <- function(x,y) check(isTRUE(all.equal(as.numeric(x),as.numeric(y),tolerance=1e-10)))
# Invert via odds independently; enumerate exact compatible denominators.
m <- Filter(function(j) {r<-A("survey_yes")/j; r>=.6615 && r<.6625}, 4000:5000)
check(identical(as.integer(m),4260:4266))
s <- read("survey_frontier")
check(nrow(s)==27L && !anyDuplicated(s[c("specificity","coverage","gamma")]))
check(setequal(s$specificity,c(.8,.95,1)) && setequal(s$coverage,c(.75,.9,1)) && setequal(s$gamma,c(1,1.5,2)))
for(j in seq_len(nrow(s))){
  d <- s[j,]; rr <- A("survey_yes")/max(m)
  # Worst feasible report mix: true positive rate 1, false positive rate 1-sp.
  z <- 1-(1-rr)/d$specificity
  odds <- z/(1-z); p <- plogis(log(odds)-log(d$gamma))
  eq(d$z_lower,z); eq(d$lower,d$coverage*p)
  # Verify the claimed boundary by substitution and perturbation, rather than counting a grid.
  q <- odds/(odds+d$gamma_critical)
  eq(d$coverage*q,.5)
  eq(d$coverage_critical*p,.5)
  check(identical(d$strict_majority,d$coverage*p>.5+1e-10))
}
f <- read("firm_frontier"); N <- A("firm_n")
k <- Filter(function(i) i/N>=.645 && i/N<.655,0:N)
check(identical(as.integer(k),129:130)); check(nrow(f)==2 && identical(f$threshold,c(.01,.05)))
for(j in seq_len(nrow(f))){
 d <- f[j,]; check(d$max_b_strict>=1)
 check(min(k)/(N*d$max_b_strict)>d$threshold)
 check(min(k)/(N*(d$max_b_strict+1))<=d$threshold)
 check(d$max_h_strict>=1 && d$max_h_strict<d$b)
 # All positive firms at cap, allocate remaining exposures without exceeding b.
 for(kk in k){
  cap <- kk*d$max_h_strict
  positive_min <- kk*max(d$a,d$max_h_strict)
  check(positive_min+(N-kk)*d$a<=d$T_example && d$T_example<=N*d$b)
  check(cap/d$T_example<d$threshold)
 }
 check(max(k)*(d$max_h_strict+1)/d$T_example>=d$threshold)
 eq(d$lower_known,min(k)/d$T_example); eq(d$upper_at_cap,max(k)*d$max_h_strict/d$T_example)
}
ct <- read("att_frontier")
check(identical(ct$id,c("unrestricted","baseline40","baseline60","baseline60_incomplete","mtr","mtr40","mts60")))
check(all(ct$N==5000)); eq(ct$lambda,c(1,1,1,.8,1,1,1)); eq(ct$base_low,c(0,.35,.55,.55,0,.35,.6)); eq(ct$base_high,c(1,.45,.65,.65,1,.45,1))
check(identical(ct$mtr,c(FALSE,FALSE,FALSE,FALSE,TRUE,TRUE,FALSE)))
K <- A("case_n")
for(j in seq_len(nrow(ct))){
 d <- ct[j,]; S <- Filter(function(x) K/x>=d$lambda,K:d$N)
 B <- Filter(function(x) x/d$N>=d$base_low && x/d$N<=d$base_high,0:d$N)
 eq(c(d$S_min,d$S_max),range(S)); eq(c(d$B_min,d$B_max),range(B))
 # Enumerate feasible count pairs by each S and independently take attainable extrema.
 z <- lapply(S,function(x){y<-if(d$mtr)B[B<=x]else B;if(length(y))range(x-y)else numeric(0)})
 z <- unlist(z); check(d$compatible==as.logical(length(z)))
 if(length(z)){eq(c(d$lo,d$hi),range(z)/d$N)}
}
u <- read("dual_market")
check(nrow(u)==4 && identical(u$x,c(0L,0L,1L,1L)) && identical(u$y,c(0L,1L,0L,1L)))
eq(u$A,c(1,1,1,1.5));eq(u$h,c(.65,.75,.45,.85));eq(u$m,c(0,0,0,.02))
eq(u$F,rep(.6,4));eq(u$B,rep(.8,4));eq(u$c,c(.4,.4,.15,.15));eq(u$qE,rep(.4,4));eq(u$fE,rep(.05,4))
eq(u$qL,rep(.6,4));eq(u$fL,rep(.05,4));eq(u$L,rep(.5,4))
# Independent expected value: enumerate rejection/placement and remedy branches.
U <- numeric(4)
for(j in 1:4){
 d<-u[j,];reject <- if(d$y) d$qE else d$fE
 remedy <- if(d$x) d$qL else d$fL
 prob<-c(1-d$h,d$h*reject,d$h*(1-reject))
 value <- sum(prob*(d$F-d$c+c(0,0,d$B)))-sum(c(1-remedy,remedy)*c(0,d$L))
 U[j]<-d$A*value-d$m
 eq(d$p,prob[3]);eq(d$U,U[j])
}
eq(u$delta,U-U[1]);check(U[2]<U[1] && U[3]<U[1] && U[4]>U[1])
eq(U[4]-U[3]-U[2]+U[1],.459)
p <- read("employer_screen");check(identical(p$policy,c("light","strong")))
eq(p$q,c(.25,.65));eq(p$f,c(.02,.08));eq(p$cost,c(.01,.05));eq(p$pi,c(.2,.2));eq(p$H,c(1,1));eq(p$J,c(.5,.5))
for(j in 1:2){d<-p[j,];eq(d$loss,sum(c(d$cost,d$pi*d$H,d$J*d$f*(1-d$pi),-d$pi*d$H*d$q)))}
g <- read("remedy_boundary");check(nrow(g)==3);eq(g$q,c(.5,.75,.75));eq(g$f,c(0,0,.15));eq(g$L,rep(1,3))
for(j in 1:3){d<-g[j,]; extrema<-range(outer(c(.05,.4),c(-.3,.3),"+")-d$q*d$L+d$f*d$L);eq(c(d$lo,d$hi),extrema);check(d$discourages_all==(extrema[2]<0))}
bindings <- readLines(file.path(dir,"frontier-values.tex"))
expected <- c(SurveyGammaFull="1.9543",SurveyCoverageFull="75.58%",SurveyGammaNinety="1.5634",SurveyGammaSp="1.8066",
 FirmCapOne="64",FirmCapFive="12",FirmFlagCapFive="7",FirmFlagUpperFive="4.55%",ATTPositive="52.04%",ATTNegativeIncomplete="65.04%",
 DualZero="0.6690",DualY="-0.1340",DualX="-0.1770",DualXY="0.1480",DualInteraction="0.4590",ScreenLight="0.168",ScreenStrong="0.152")
expected <- c(expected,AttNoRestrictionLo="-47.96",AttNoRestrictionHi="+52.04",AttBaselineFortyLo="+7.04",AttBaselineFortyHi="+17.04",AttBaselineSixtyLo="-12.96",AttBaselineSixtyHi="-2.96",AttIncompleteLo="-12.96",AttIncompleteHi="+10.04",AttMonotoneLo="+0.00",AttMonotoneHi="+52.04",AttSelectionLo="-47.96",AttSelectionHi="-7.96")
for(n in names(expected)){v<-expected[n]; if(endsWith(v, "%")) v<-paste0(substr(v,1,nchar(v)-1),"\\%"); check(any(bindings==sprintf("\\newcommand{\\%s}{%s}",n,v)))}
check(length(bindings)==length(expected))
cat("PASS:",checks,"independent M15 frontier and model checks\n")
