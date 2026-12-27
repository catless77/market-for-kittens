args<-commandArgs(TRUE);out<-if(length(args))args[1] else "expected"
conf<-if(length(args)>1)args[2] else "config"
source("tests/oracle.R");ref<-o_oracle(conf)
cnt<-vapply(names(ref),function(n)verify_table(n,o_read(out,n),ref[[n]]),numeric(1))
cat("PASS independent reference:",sum(cnt),"cells;",paste(names(cnt),cnt,collapse="; "),"\n")
