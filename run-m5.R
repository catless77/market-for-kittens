#!/usr/bin/env Rscript
args <- commandArgs(trailingOnly=TRUE)
if(length(args)>1L)stop("Usage: Rscript --vanilla run-m5.R [new-output-directory]",call.=FALSE)
source("R/m5.R",encoding="UTF-8")
out <- if(length(args))args[1] else "results-m5"
m5_write(".",out)
cat("Completed M5 conditional membership-market simulation:",out,"\n")
