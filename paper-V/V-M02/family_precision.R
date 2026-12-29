#!/usr/bin/env Rscript
# Independent aggregation of blind person/wave states, family split replay,
# and synthetic planning simulation. No respondent cognitive values read.
args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args)==2)
p <- read.delim(file.path(args[1],"private_person.tsv"), colClasses="character")
w <- read.delim(file.path(args[1],"private_wave.tsv"), colClasses="character")
stopifnot(!anyDuplicated(p$child), !anyDuplicated(w[c("child","year")]), nrow(p)==3561L, nrow(w)==11089L)
stopifnot(setequal(p$child[p$detected=="1"], unique(w$child[w$detected=="1"])),
          setequal(p$child[p$follow=="1"], unique(w$child)))
stopifnot(all(w$state %in% c("CORE_DETECTED","EXPLICIT_NO_PAID_WORK","LINKED_ALL_REPORTED_NONCORE","UNKNOWN")), all((w$state=="CORE_DETECTED")==(w$detected=="1")))
f <- p[p$follow=="1",]
families <- sort(unique(f$mother))
RNGkind("Mersenne-Twister","Inversion","Rejection")
set.seed(20261229)
held <- sample(families, floor(.25*length(families)))
hold <- f$mother %in% held
stopifnot(length(families)==2076, sum(hold)==820, sum(f$detected[hold]=="1")==26,
          sum(f$detected[!hold]=="1")==70, length(intersect(unique(f$mother[hold]),unique(f$mother[!hold])))==0)
summary_group <- function(g) {
 e <- as.integer(g$detected); e_sizes <- table(g$mother[e==1]); sz <- table(g$mother)
 c(people=nrow(g),families=length(sz),events=sum(e),event_families=length(e_sizes),
   event_family_concentration_proxy=if(sum(e)>0) sum(e)^2/sum(e_sizes^2) else 0,
   complete_nominal_noncore=sum(g$noncore_complete=="1"))
}
o <- rbind(overall=summary_group(f),development=summary_group(f[!hold,]),holdout=summary_group(f[hold,]))
# Separate chronological stress-test roster; midpoint of the ten fully mature
# birth cohorts defined before association, not chosen for event yield.
mature <- p[p$mature=="1",]
early_fam <- unique(mature$mother[as.integer(mature$birth)<=1990])
late_fam <- unique(mature$mother[as.integer(mature$birth)>=1991])
mixed <- intersect(early_fam,late_fam)
temporal_dev <- f[f$mother %in% setdiff(early_fam,mixed)&as.integer(f$birth)<=1990,]
temporal_val <- f[f$mother %in% setdiff(late_fam,mixed)&as.integer(f$birth)>=1991&as.integer(f$birth)<=1995,]
stopifnot(length(intersect(temporal_dev$mother,temporal_val$mother))==0)
o <- rbind(o,temporal_early=summary_group(temporal_dev),temporal_late=summary_group(temporal_val))
write.table(data.frame(group=rownames(o),o,row.names=NULL),file=file.path(args[2],"family-support.tsv"),sep="\t",quote=FALSE,row.names=FALSE)
# Scenario simulation: preserve development family size histogram only; fake
# standardized predictors and fake Bernoulli outcomes with calibrated mean.
# Cluster-robust intercept-only score statistic; no empirical outcome fit.
sizes <- as.integer(table(f$mother[!hold]))
g <- rep(seq_along(sizes),sizes);N <- length(g);E <- 70
set.seed(20261230)
nsim <- 800L
scen <- expand.grid(OR=c(1,1.15,1.30,1.50),variance=c(1,.5),family_sd=c(0,.75),KEEP.OUT.ATTRS=FALSE)
sim <- function(or,var,fsd) {
 rho <- if(fsd==0) 0 else .5
 stat <- numeric(nsim);event_n <- numeric(nsim)
 for(i in seq_len(nsim)) {
  x <- sqrt(var)*(sqrt(rho)*rnorm(length(sizes))[g]+sqrt(1-rho)*rnorm(N)); x <- x-mean(x)
  u <- rnorm(length(sizes),sd=fsd)[g]
  lp <- log(or)*x+u
  # Center the intercept by matching mean to nominal E/N (not data fit)
  lo <- -15;hi <- 5
  for(j in seq_len(18)) {md <- (lo+hi)/2;if(mean(plogis(md+lp))>E/N) hi<-md else lo<-md}
  y <- rbinom(N,1,plogis((lo+hi)/2+lp));event_n[i]<-sum(y)
  s <- rowsum(x*(y-mean(y)),g,reorder=FALSE)
  stat[i] <- if(sum(s^2)>0) sum(s)/sqrt(sum(s^2)) else 0
 }
 c(rejection_fraction=mean(abs(stat)>qnorm(.975)),mean_sim_events=mean(event_n),mc_se=sqrt(mean(abs(stat)>qnorm(.975))*(1-mean(abs(stat)>qnorm(.975)))/nsim))
}
results <- t(mapply(sim,scen$OR,scen$variance,scen$family_sd))
write.table(data.frame(scen,nsim=nsim,results),file=file.path(args[2],"synthetic-precision.tsv"),sep="\t",quote=FALSE,row.names=FALSE)
cat("PASS: R independent person/wave and M01 family split reconciliation; synthetic-only precision scenarios executed\n")
