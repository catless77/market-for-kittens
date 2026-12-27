# Admission tests against actual complete M5 output, not a special simulation testbed.
source("R/m5.R",encoding="UTF-8")
source("R/m6.R",encoding="UTF-8")
arg<-commandArgs(trailingOnly=TRUE); src<-if(length(arg))arg[1]else "results-m5"
tmp<-tempfile("m6-admission-");dir.create(tmp)
on.exit(unlink(tmp,recursive=TRUE),add=TRUE)
a<-m6_load_m5(".",src)
stopifnot(nrow(a$features)==6360,nrow(a$receipt)==11)
stopifnot(all(file.copy(file.path(src,a$receipt$file),tmp)))
n<-1L
reject<-function(file,modify,want) {
  path<-file.path(tmp,file)
  modify(path)
  err<-tryCatch({m6_load_m5(".",tmp);NULL},error=function(e)conditionMessage(e))
  stopifnot(!is.null(err),grepl(want,err,fixed=TRUE))
  stopifnot(file.copy(file.path(src,file),tmp,overwrite=TRUE))
  n<<-n+1L
  cat("REJECTED",want,"\n")
}
edit<-function(fun)function(path){x<-m6_read_csv(path);write.csv(fun(x),path,row.names=FALSE,na="")}
reject("factorial_raw.csv",edit(function(x)x[-1,]),"M5 row/schema coverage")
reject("factorial_raw.csv",edit(function(x){x$seed[1]<-270502;x}),"M5 cell/market/seed coverage")
reject("factorial_raw.csv",edit(function(x){x$currency[1]<-"USD";x}),"M5 currency/scope")
reject("factorial_raw.csv",edit(function(x){x$gross[1]<-x$gross[1]+1000000;x}),"M5 cash accounting")
reject("factorial_raw.csv",edit(function(x){i<-which(x$collected_post>0)[1];x$assessed_post[i]<-0;x}),"M5 cash accounting")
reject("factorial_raw.csv",edit(function(x){x$known_slots[1]<-x$known_slots[1]+1;x}),"M5 roster/demand join")
reject("factorial_raw.csv",edit(function(x){x$total_scheduled[1]<-x$total_scheduled[1]+1;x}),"M5 funnel/schedule")
reject("factorial_raw.csv",edit(function(x){x$delivery[1]<-x$delivery[1]+1;x$contribution[1]<-x$contribution[1]-1;x}),"M5 cash accounting")
reject("factorial_grid.csv",edit(function(x){x$demand[1]<-.2;x}),"M5 grid differs")
reject("coverage.csv",edit(function(x){x$known_menu_slots[1]<-x$known_menu_slots[1]+1;x}),"M5 coverage differs")
reject("m5-labour.csv",function(path)cat("\n",file=path,append=TRUE),"M5 evidence snapshot differs")
stopifnot(identical(m6_load_m5(".",tmp)$features,a$features))
unlink(tmp,recursive=TRUE)
cat("PASS:",n+1L,"M6 actual-input admission and restoration checks\n")
