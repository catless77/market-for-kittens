options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("R/design.R");source("R/report.R")
x<-read13();r<-function(n)read.csv(file.path(dir,paste0(n,".csv")),stringsAsFactors=FALSE,check.names=FALSE)
D<-r("contexts");gate9(identical(D$context_id,x$D$context_id),"M13_REPORT_FULL_GRID")
T<-report13(D,r("solutions"),r("certificates"),r("transfers"),r("policy_metrics"),r("oracle"),r("worlds"))
for(n in names(T))write.csv(T[[n]],file.path(dir,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M13 reports:",paste(names(T),vapply(T,nrow,1L),collapse="; "),"\n")
