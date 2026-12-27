#!/usr/bin/env Rscript
args<-commandArgs(TRUE);if(length(args)>2)stop("Usage: Rscript --vanilla run-m11.R [prior result root] [new output dir]",call.=FALSE)
for(f in c("m5","m6","m9","m11"))source(paste0("R/",f,".R"),encoding="UTF-8")
def<-c(".","results-m11");if(length(args))def[seq_along(args)]<-args
do.call(m11_write,as.list(c(".",def)));cat("Completed M11 empirical identification and research synthesis\n")
