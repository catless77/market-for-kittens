#!/usr/bin/env Rscript
args<-commandArgs(TRUE);if(length(args)>2)stop("Usage: Rscript --vanilla run-m12.R [prior result root] [new output dir]",call.=FALSE)
source("R/m12.R",encoding="UTF-8");def<-c(".","results-m12");if(length(args))def[seq_along(args)]<-args
do.call(m12_run,as.list(c(".",def)))
