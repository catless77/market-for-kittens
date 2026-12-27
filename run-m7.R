#!/usr/bin/env Rscript
arg<-commandArgs(trailingOnly=TRUE)
if(length(arg)>3L)stop("Usage: Rscript --vanilla run-m7.R [M5 directory] [M6 directory] [new output directory]",call.=FALSE)
for(f in c("m5","m6","m7"))source(paste0("R/",f,".R"),encoding="UTF-8")
m7_write(".",if(length(arg)>=1)arg[1]else"results-m5",if(length(arg)>=2)arg[2]else"results-m6",if(length(arg)>=3)arg[3]else"results-m7")
cat("Completed M7 finite conditional market-selection experiment\n")
