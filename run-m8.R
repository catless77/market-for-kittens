#!/usr/bin/env Rscript
arg<-commandArgs(trailingOnly=TRUE)
if(length(arg)>4L)stop("Usage: Rscript --vanilla run-m8.R [M5 dir] [M6 dir] [M7 dir] [new output dir]",call.=FALSE)
for(f in c("m5","m6","m7","m8"))source(paste0("R/",f,".R"),encoding="UTF-8")
def<-c("results-m5","results-m6","results-m7","results-m8");if(length(arg))def[seq_along(arg)]<-arg
do.call(m8_write,as.list(c(".",def)));cat("Completed M8 finite adversarial robustness experiment\n")
