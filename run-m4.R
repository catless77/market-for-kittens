#!/usr/bin/env Rscript
args<-commandArgs(trailingOnly=TRUE);if(length(args)>1) stop("Usage: Rscript --vanilla run-m4.R [new-output-dir]")
for(f in c("R/model.R","R/pipeline.R","R/m2.R","R/m3.R","R/m4.R")) source(f,encoding="UTF-8")
write_m4(".",if(length(args)) args[1] else "results-m4")
