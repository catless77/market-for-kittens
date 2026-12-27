args<-commandArgs(TRUE);out<-if(length(args))args[1] else "expected"
conf<-if(length(args)>1)args[2] else "config"
source("tests/oracle.R");ref<-o_oracle(conf)
raw<-lapply(names(ref),function(n)o_read(out,n));names(raw)<-names(ref)
cnt<-vapply(names(ref),function(n)verify_table(n,raw[[n]],ref[[n]]),numeric(1))
cat("PASS independent reference:",sum(cnt),"cells;",paste(names(cnt),cnt,collapse="; "),"\n")
if(length(args)>2&&args[3]=="--mutants"){source("tests/test-mutants.R");test_mutants(raw,ref)}
