#!/usr/bin/env Rscript
args<-commandArgs(trailingOnly=TRUE)
if(length(args)>2)stop("Usage: Rscript --vanilla run.R [output-dir] [config-dir]")
out<-if(length(args))args[1]else"results"
config<-if(length(args)>1)args[2]else"config"
source("baseline/m01-model.R");source("R/core.R");source("R/scenarios.R")
options(digits=17,scipen=999)
a<-generate_m02(read_design(config))
dir.create(out,recursive=TRUE,showWarnings=FALSE)
for(n in names(a))write.csv(a[[n]],file.path(out,n),row.names=FALSE,na="NA")
cat("GENERATED II-M02: ",paste(sprintf("%s=%d",names(a),vapply(a,nrow,integer(1))),collapse=", "),"\n",sep="")
