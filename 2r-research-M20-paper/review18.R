# Fixed-promotion joint deviation, truthful skills bridge, nontransportable benchmark stress.
args <- commandArgs(TRUE); out <- if(length(args)) args[1] else "generated"
dir.create(out,recursive=TRUE,showWarnings=FALSE)
d <- data.frame(x=c(0L,0L,1L,1L),y=c(0L,1L,0L,1L),visibility=1,promotion=0,
  fixed_fee=.6,outcome_fee=.8,delivery_cost=c(.4,.4,.10,.10),opportunity=c(.65,.75,.45,.90),
  false_rejection=.05,true_rejection=.30,false_remedy=.05,true_remedy=.60,remedy_loss=.5)
d$p <- with(d,opportunity*(1-ifelse(y==1,true_rejection,false_rejection)))
d$payoff <- with(d,visibility*(fixed_fee+outcome_fee*p-delivery_cost-remedy_loss*ifelse(x==1,true_remedy,false_remedy))-promotion)
d$delta <- d$payoff-d$payoff[1]
write.csv(d,file.path(out,"fixed_promotion18.csv"),row.names=FALSE)
a <- read.csv("review18-anchors.csv")
stopifnot(nrow(a)==1,a$id=="practicum_report_share")
b <- a$value
N <- 5000; K <- 2602
grid <- expand.grid(allowance=c(.05,.10),capture=c(1,.8))
grid$b <- b
grid$base_min <- ceiling(round(N*pmax(0,b-grid$allowance),10))
grid$base_max <- floor(round(N*pmin(1,b+grid$allowance),10))
grid$max_success <- pmin(N,floor(K/grid$capture))
grid$lower <- (K-grid$base_max)/N
grid$upper <- (grid$max_success-grid$base_min)/N
write.csv(grid,file.path(out,"benchmark18.csv"),row.names=FALSE)
q <- expand.grid(skill=c(.3,.6),capacity=c(50,120))
q$outside_skill <- .4; q$mentored_N <- 100L; q$outside_N <- 100L
q$Q <- with(q,mentored_N*skill+outside_N*outside_skill)
q$opp_m <- with(q,skill*pmin(1,capacity/Q))
q$opp_o <- with(q,outside_skill*pmin(1,capacity/Q))
write.csv(q,file.path(out,"skills_bridge18.csv"),row.names=FALSE)
threshold <- (d$payoff[1]-(d$fixed_fee[4]-d$delivery_cost[4]-d$remedy_loss[4]*d$true_remedy[4]))/(d$outcome_fee[4]*(1-d$true_rejection[4]))
pct <- function(x) sprintf("%.2f\\%%",100*x)
pp <- function(x) sprintf("%+.2f",100*x)
f <- function(x) sprintf("%+.3f",x)
m <- c(FixedBase=sprintf("%.3f",d$payoff[1]),FixedClaim=f(d$delta[2]),FixedDelivery=f(d$delta[3]),FixedJoint=f(d$delta[4]),
       FixedInteraction=sprintf("%.3f",d$payoff[4]-d$payoff[3]-d$payoff[2]+d$payoff[1]),
       FixedThreshold=pct(threshold),OldPromotedCompliance=sprintf("%.4f",1.5*.669-.02),OldJoint=sprintf("%.3f",.817),
       BenchCompleteCut=pct(b-K/N),BenchIncompleteCut=pct(b-floor(K/.8)/N),
       BenchWideCompleteLo=pp(grid$lower[2]),BenchWideCompleteHi=pp(grid$upper[2]),
       BenchWideIncompleteLo=pp(grid$lower[4]),BenchWideIncompleteHi=pp(grid$upper[4]),
       BenchNarrowIncompleteLo=pp(grid$lower[3]),BenchNarrowIncompleteHi=pp(grid$upper[3]))
writeLines(sprintf("\\newcommand{\\%s}{%s}",names(m),m),file.path(out,"review18-values.tex"))
cat("PASS: generated M18 fixed-promotion, bridge and reference-point scenarios\n")
