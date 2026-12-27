options(warn=2)
args<-commandArgs(TRUE);d<-if(length(args))args[1]else"expected"
source("R/report14.R")
T<-setNames(lapply(c("solutions","feasibility","dual"),function(n)read.csv(file.path(d,paste0(n,".csv")),stringsAsFactors=FALSE)),c("solutions","feasibility","dual"))
D<-read.csv("config/contexts.csv",stringsAsFactors=FALSE)
stopifnot(setequal(T$solutions$context_id,D$context_id))
R<-report14(T,D)
for(n in names(R))write.csv(R[[n]],file.path(d,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M14 derived reports:",paste(names(R),vapply(R,nrow,1L),collapse="; "),"\n")
