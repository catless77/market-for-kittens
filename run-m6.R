#!/usr/bin/env Rscript
args<-commandArgs(trailingOnly=TRUE)
if(length(args)>2L)stop("Usage: Rscript --vanilla run-m6.R [m5-input-directory] [new-output-directory]",call.=FALSE)
source("R/m5.R",encoding="UTF-8")
source("R/m6.R",encoding="UTF-8")
m5_dir<-if(length(args)>=1L)args[1] else "results-m5"
out<-if(length(args)>=2L)args[2] else "results-m6"
m6_write(".",m5_dir,out)
cat("Completed M6 conditional partial-identification analysis:",out,"\n")
