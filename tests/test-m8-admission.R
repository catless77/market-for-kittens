for(f in c("m5","m6","m7","m8"))source(paste0("R/",f,".R"),encoding="UTF-8")
args<-commandArgs(TRUE);d<-c("results-m5","results-m6","results-m7");d[seq_along(args)]<-args
run<-function(){
  a<-m8_admit(".",d[1],d[2],d[3]);tmp<-tempfile("m8-admission-");dir.create(tmp);on.exit(unlink(tmp,recursive=TRUE))
  stopifnot(all(file.copy(file.path(d[3],a$m7receipt$file),tmp)));count<-1L
  edit<-function(f)function(path){x<-m6_read_csv(path);write.csv(f(x),path,row.names=FALSE,na="")}
  reject<-function(file,modify,want,replay=FALSE){path<-file.path(tmp,file);modify(path)
    error<-tryCatch({o<-m8_admit(".",d[1],d[2],tmp);if(replay){z<-o$z;b<-m6_bounds(z,m6_pars(o$m6,o$m6$grid[1,]));sim<-m8_run(z,b,m8_u("center",b$limits),o$ref,o$m7$constants,o$m8$contexts[1,]);m8_check_center(z,b,sim$sim,o,1)};NULL},error=function(e)conditionMessage(e))
    stopifnot(!is.null(error),grepl(want,error,fixed=TRUE),file.copy(file.path(d[3],file),tmp,overwrite=TRUE));cat("REJECTED",want,"\n");count<<-count+1L}
  reject("SUMMARY.txt",unlink,"M8 admission: required M7 artifacts")
  reject("m5_input_receipt.csv",edit(function(x){x$md5[1]<-strrep("0",32);x}),"M7 upstream and policy correspondence")
  reject("policies.csv",edit(function(x){x$lag[1]<-9;x}),"M7 upstream and policy correspondence")
  reject("m7-constants.csv",function(p)cat("\n",file=p,append=TRUE),"M7 frozen snapshot")
  reject("cell_outcomes.csv",function(p){x<-readLines(p);writeLines(x[-2],p)},"M7 cell coverage")
  reject("cell_outcomes.csv",edit(function(x){i<-which(x$design=="reference"&x$regime==1&x$witness=="center")[1];x$W_capacity_mean[i]<-x$W_capacity_mean[i]+.1;x}),"M7 actual reference-center replay",TRUE)
  restored<-m8_admit(".",d[1],d[2],tmp);stopifnot(identical(restored$m7receipt,a$m7receipt),identical(restored$center,a$center));cat("PASS:",count+1L,"M8 actual-input admission and restoration checks\n")
}
run()
