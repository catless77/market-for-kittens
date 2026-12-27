for(f in c("m5","m6","m9","m10"))source(paste0("R/",f,".R"),encoding="UTF-8")
args<-commandArgs(TRUE);m5<-if(length(args))args[1]else"results-m5"
run<-function(){
 a<-m10_admit(".",m5);tmp<-tempfile("m10-input-");dir.create(tmp);on.exit(unlink(tmp,recursive=TRUE))
 d<-file.path(tmp,"m5");dir.create(d);stopifnot(all(file.copy(file.path(m5,a$up$receipt$file),d)))
 root<-file.path(tmp,"root");dir.create(root);stopifnot(file.copy("data",root,recursive=TRUE),file.copy("config",root,recursive=TRUE))
 n<-1L;edit<-function(f)function(path){x<-m9_read(path);write.csv(f(x),path,row.names=FALSE,na="")}
 reject<-function(path,source,modify,want){
  modify(path);error<-tryCatch({m10_admit(root,d);NULL},error=conditionMessage)
  stopifnot(!is.null(error),grepl(want,error,fixed=TRUE),file.copy(source,path,overwrite=TRUE));cat("REJECTED",want,"\n");n<<-n+1L
 }
 reject(file.path(d,"m5-labour.csv"),file.path(m5,"m5-labour.csv"),function(p)cat("\n",file=p,append=TRUE),"M5 evidence snapshot")
 reject(file.path(d,"factorial_raw.csv"),file.path(m5,"factorial_raw.csv"),edit(function(x){x$gross[1]<-x$gross[1]+1000;x}),"M5 cash accounting")
 reject(file.path(root,"config/m10-factors.csv"),"config/m10-factors.csv",edit(function(x){x$parameter[x$factor=="peer"]<-"oracle";x}),"factor parameter schema")
 reject(file.path(root,"config/m10-factors.csv"),"config/m10-factors.csv",edit(function(x){x$value[x$parameter=="fac"][1]<-1.1;x}),"parameter domain")
 reject(file.path(root,"config/m10-policies.csv"),"config/m10-policies.csv",edit(function(x){x$audit_cap[1]<-0;x}),"policy domain")
 reject(file.path(root,"config/m10-constants.csv"),"config/m10-constants.csv",edit(function(x){x$value[x$parameter=="horizon"]<-1;x}),"frozen constant registry")
 reject(file.path(root,"config/m10-stress.csv"),"config/m10-stress.csv",edit(function(x){x$parameter[2]<-"oracle";x}),"stress override name")
 b<-m10_admit(root,d);stopifnot(identical(a$up$receipt,b$up$receipt),identical(a$up$worlds,b$up$worlds),identical(a$catalog,b$catalog),identical(a$scenarios,b$scenarios));cat("PASS:",n+1L,"M10 actual admission and restoration checks\n")
};run()
