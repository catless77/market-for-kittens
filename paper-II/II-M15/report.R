options(warn=2)
args<-commandArgs(TRUE);d<-if(length(args))args[1]else"expected"
source("R/report15.R")
n<-c("solutions","transfers","path_metrics");T<-setNames(lapply(n,function(k)read.csv(file.path(d,paste0(k,".csv")),stringsAsFactors=FALSE)),n)
D<-read.csv("config/timing.csv",stringsAsFactors=FALSE);stopifnot(setequal(T$solutions$context_id,D$context_id))
R<-report15(T,D);for(n in names(R))write.csv(R[[n]],file.path(d,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M15 derived reports:",paste(names(R),vapply(R,nrow,1L),collapse="; "),"\n")
