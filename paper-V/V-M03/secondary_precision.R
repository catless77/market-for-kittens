#!/usr/bin/env Rscript
# Descriptive completeness of the predeclared supplementary repeated detection
# endpoint; synthetic-only household-cluster precision planning. No scores read.
args<-commandArgs(trailingOnly=TRUE);stopifnot(length(args)==2)
p<-read.delim(file.path(args[1],"private-person.tsv"),colClasses="character")
w<-read.delim(file.path(args[1],"private-wave.tsv"),colClasses="character")
stopifnot(!anyDuplicated(p$pid))
# Diagnostic: at least one classifiable actually observed interview at each age
# 18..25. This is not a continuous surveillance or actual first-entry label.
known<-w$state!="UNKNOWN"
age_sets<-split(as.integer(w$age[known]),w$pid[known])
covered<-vapply(age_sets,function(v) all(18:25%in%v),logical(1))
complete_ids<-names(covered)[covered]
ever<-p$ever_current=="1";complete<-p$pid%in%complete_ids
f<-p[p$anchor=="1",];families<-sort(unique(f$hh))
RNGkind("Mersenne-Twister","Inversion","Rejection");set.seed(20261229)
held<-sample(families,floor(.25*length(families)));hold<-f$hh%in%held
stopifnot(sum(f$state[hold]=="CURRENT_CORE_DETECTED")==20L,sum(f$state[!hold]=="CURRENT_CORE_DETECTED")==80L)
metrics<-c(eligible=nrow(p),any_current_positive=sum(ever),any_current_positive_households=length(unique(p$hh[ever])),
 complete_eight_actual_ages=nrow(p[complete,]),complete_eight_and_detected=sum(complete&ever),
 complete_eight_no_detection=sum(complete&!ever),unresolved_surveillance_no_detection=sum(!complete&!ever),
 anchored_any_current_positive=sum(f$ever_current=="1"),anchored_holdout_any_current_positive=sum(f$ever_current[hold]=="1"),
 anchored_development_any_current_positive=sum(f$ever_current[!hold]=="1"))
out<-args[2];dir.create(out,showWarnings=FALSE)
write.table(data.frame(metric=names(metrics),count=as.integer(metrics)),file=file.path(out,"secondary-coverage.tsv"),sep="\t",quote=FALSE,row.names=FALSE)
# Conditional missing-label interval among observed anchors only; assumes strict
# reported labels correct for their reporting channel, not true labor-market prevalence.
na<-nrow(f);e<-sum(f$state=="CURRENT_CORE_DETECTED");u<-sum(f$state=="UNKNOWN")
write.table(data.frame(anchor_n=na,known_positive=e,unknown=u,known_label_fraction=e/(na-u),lower_report_channel=e/na,upper_report_channel=(e+u)/na),
 file=file.path(out,"anchor-label-bounds.tsv"),sep="\t",quote=FALSE,row.names=FALSE)
# Synthetic fake outcomes from known-label dev household-size histogram.
dev<-f[!hold&f$state!="UNKNOWN",]
sizes<-as.integer(table(dev$hh));g<-rep(seq_along(sizes),sizes);N<-length(g);E<-80
stopifnot(N==4155L)
set.seed(20261230);nsim<-800L
scen<-expand.grid(OR=c(1,1.15,1.30,1.50),variance=c(1,.5),household_sd=c(0,.75),KEEP.OUT.ATTRS=FALSE)
sim<-function(or,var,fsd){
 rho<-if(fsd==0)0 else .5
 stat<-numeric(nsim);event_n<-numeric(nsim)
 for(i in seq_len(nsim)){
  x<-sqrt(var)*(sqrt(rho)*rnorm(length(sizes))[g]+sqrt(1-rho)*rnorm(N));x<-x-mean(x)
  u<-rnorm(length(sizes),sd=fsd)[g];lp<-log(or)*x+u;lo<--15;hi<-5
  for(j in seq_len(18)){md<-(lo+hi)/2;if(mean(plogis(md+lp))>E/N)hi<-md else lo<-md}
  y<-rbinom(N,1,plogis((lo+hi)/2+lp));event_n[i]<-sum(y)
  s<-rowsum(x*(y-mean(y)),g,reorder=FALSE);stat[i]<-if(sum(s^2)>0)sum(s)/sqrt(sum(s^2)) else 0
 }
 rate<-mean(abs(stat)>qnorm(.975));c(rejection_fraction=rate,mean_sim_events=mean(event_n),mc_se=sqrt(rate*(1-rate)/nsim))
}
results<-t(mapply(sim,scen$OR,scen$variance,scen$household_sd))
write.table(data.frame(scen,nsim=nsim,results),file=file.path(out,"synthetic-precision.tsv"),sep="\t",quote=FALSE,row.names=FALSE)
cat("PASS: supplementary age-by-age coverage and label bounds; synthetic-only precision scenarios executed\n")
