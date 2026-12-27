#!/usr/bin/env Rscript
args<-commandArgs(TRUE);if(length(args)>2)stop("Usage: Rscript --vanilla run-m10.R [M5 dir] [new output dir]",call.=FALSE)
for(f in c("m5","m6","m9","m10"))source(paste0("R/",f,".R"),encoding="UTF-8")
def<-c("results-m5","results-m10");if(length(args))def[seq_along(args)]<-args
do.call(m10_write,as.list(c(".",def)));cat("Completed M10 finite feedback experiment\n")
