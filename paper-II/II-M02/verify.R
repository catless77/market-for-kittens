#!/usr/bin/env Rscript
args<-commandArgs(trailingOnly=TRUE)
if(length(args)>2)stop("Usage: Rscript --vanilla verify.R [output-dir] [config-dir]")
out<-if(length(args))args[1]else"results";config<-if(length(args)>1)args[2]else"config"
source("tests/oracle.R")
n<-verify_design(config);e<-ref_build();counts<-verify_results(out,e)
cat("PASS: ",n," canonical input cells; ",sum(counts)," output cells across ",length(counts)," tables.\n",sep="")
cat("PASS: independent bisection allocation, nested payoff evaluation, counterfactual decomposition, continuous capacity roots and slack M01 bridge.\n")
print(counts)
