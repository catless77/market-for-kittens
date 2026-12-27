#!/usr/bin/env Rscript
args<-commandArgs(TRUE);if(length(args)>2)stop("Usage: Rscript --vanilla run-m9.R [M5 dir] [new output dir]",call.=FALSE)
for(f in c("m5","m6","m9"))source(paste0("R/",f,".R"),encoding="UTF-8")
def<-c("results-m5","results-m9");if(length(args))def[seq_along(args)]<-args
do.call(m9_write,as.list(c(".",def)));cat("Completed M9 finite relational integrity experiment\n")
