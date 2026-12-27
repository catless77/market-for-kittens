#!/usr/bin/env Rscript
args<-commandArgs(TRUE);if(length(args)>2)stop("Usage: Rscript --vanilla run-m13.R [prior result root] [new output dir]",call.=FALSE)
source("R/m13.R",encoding="UTF-8");def<-c(".","results-m13");if(length(args))def[seq_along(args)]<-args
do.call(m13_run,as.list(c(".",def)))
