options(warn=2)
args<-commandArgs(TRUE);out<-if(length(args))args[1] else "results";conf<-if(length(args)>1)args[2] else "config"
source("R/design.R");source("R/queue.R");source("R/game.R")
res<-generate9(read9(conf),if(length(args)>2)args[3] else NULL)
dir.create(out,recursive=TRUE,showWarnings=FALSE)
for(n in names(res))write.csv(res[[n]],file.path(out,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M09:",paste(names(res),vapply(res,nrow,integer(1)),collapse="; "),"\n")
