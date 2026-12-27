args<-commandArgs(TRUE);if(length(args)!=1)stop("Usage: Rscript --vanilla run.R NEW_OUTPUT_DIR",call.=FALSE)
source("model.R",encoding="UTF-8");run_public(args[1])
