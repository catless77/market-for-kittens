args<-commandArgs(TRUE); out<-if(length(args))args[1] else "expected"
conf<-if(length(args)>1)args[2] else "config"
source("tests/oracle.R")
ref<-oracle(conf)
n<-vapply(names(ref),function(n)verify_table(n,read.csv(file.path(out,paste0(n,".csv")),stringsAsFactors=FALSE),ref[[n]]),numeric(1))
cat("PASS independent reference:",sum(n),"cells;",paste(names(n),n,collapse="; "),"\n")
