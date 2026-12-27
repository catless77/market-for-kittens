options(warn=2)
base<-"expected"
mutants<-list(
 coverage=list(file="coverage",col="trajectories",fun=function(x){x[1]<-x[1]-1;x},why="REF18 coverage"),
 support=list(file="support",col="lambda",fun=function(x){x[1]<-x[1]*.9;x},why="REF18_SUPPORT"),
 dual=list(file="dual",col="multiplier",fun=function(x){x[1]<-x[1]-.02;x},why="REF18_GLOBAL_PRICE"),
 extrema=list(file="group_extrema",col="E",fun=function(x){x[1]<-x[1]+.01;x},why="REF18 group extrema"),
 path=list(file="separation",col="s4",fun=function(x){x[1]<- -1L;x},why="REF18_SEPARATION_MEMBERSHIP"),
 admission=list(file="separation",col="added",fun=function(x){x[1]<-!x[1];x},why="REF18_ROW_ADMISSION")
)
for(n in names(mutants)){
 a<-mutants[[n]];tmp<-tempfile("m18-mutant-");dir.create(tmp)
 stopifnot(all(file.copy(list.files(base,full.names=TRUE),tmp)))
 p<-file.path(tmp,paste0(a$file,".csv"));d<-read.csv(p,stringsAsFactors=FALSE);d[[a$col]]<-a$fun(d[[a$col]]);write.csv(d,p,row.names=FALSE,na="NA")
 log<-tempfile();status<-system2("Rscript",c("verify.R",shQuote(tmp)),stdout=log,stderr=log);out<-paste(readLines(log),collapse="\n")
 unlink(c(tmp,log),recursive=TRUE)
 if(status==0||!grepl(a$why,out,fixed=TRUE))stop(sprintf("mutant %s escaped or wrong rejection: %s",n,out),call.=FALSE)
 cat("REJECTED",n,a$why,"\n");flush.console()
}
cat("II-M18 6 independent-verifier output mutations rejected\n")
