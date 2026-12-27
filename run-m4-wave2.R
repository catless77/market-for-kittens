#!/usr/bin/env Rscript
args<-commandArgs(trailingOnly=TRUE)
if(length(args)>1)stop("Usage: Rscript --vanilla run-m4-wave2.R [new-output-dir]")
source("R/m4-wave2.R")
print(w2_write(".",if(length(args))args[1] else "results-m4-wave2"))
