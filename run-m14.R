args<-commandArgs(TRUE);if(length(args)>2)stop("Usage: Rscript --vanilla run-m14.R [prior result root] [new output path]",call.=FALSE)
source("R/m14.R",encoding="UTF-8");def<-c(".","results-m14");if(length(args))def[seq_along(args)]<-args
do.call(m14_export,as.list(c(".",def)))
