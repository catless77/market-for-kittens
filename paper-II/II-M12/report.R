options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("R/design.R");source("R/report.R")
x<-read12();D<-read.csv(file.path(dir,"design.csv"),stringsAsFactors=FALSE);S<-read.csv(file.path(dir,"solutions.csv"),stringsAsFactors=FALSE);C<-read.csv(file.path(dir,"certificates.csv"),stringsAsFactors=FALSE)
gate9(identical(D$case_id,x$D$case_id),"M12_REPORT_FULL_GRID")
r<-report12(D,S,C,x$d)
for(n in names(r))write.csv(r[[n]],file.path(dir,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M12 reports:",paste(names(r),vapply(r,nrow,1L),collapse="; "),"\n")
