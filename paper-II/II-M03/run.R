args<-commandArgs(TRUE); out<-if(length(args))args[1] else "results"
conf<-if(length(args)>1)args[2] else "config"
source("baseline/m01-model.R");source("baseline/m02-core.R")
source("R/core.R");source("R/scenarios.R")
res<-generate_m03(read_design(conf))
dir.create(out,recursive=TRUE,showWarnings=FALSE)
for(n in names(res))write.csv(res[[n]],file.path(out,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M03:",paste(names(res),vapply(res,nrow,integer(1)),collapse="; "),"\n")
