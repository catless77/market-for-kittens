args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"config"
dir.create(dest,recursive=TRUE,showWarnings=FALSE)
write.csv(data.frame(cap=c(0,.025,.05,.10,.25,1),mandates=c(TRUE,FALSE,FALSE,TRUE,TRUE,FALSE)),file.path(dest,"caps.csv"),row.names=FALSE)
write.csv(data.frame(floor=c(0,.05,.15,.25)),file.path(dest,"floors.csv"),row.names=FALSE)
write.csv(data.frame(objective=c("employment","utility","regret","balanced"),E=c(1,0,0,1),safe=c(0,0,0,1),U=c(0,1,0,.25),R=c(0,0,1,.25)),file.path(dest,"weights.csv"),row.names=FALSE)
