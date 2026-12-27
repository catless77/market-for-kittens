for(f in c("m5","m6","m9"))source(paste0("R/",f,".R"),encoding="UTF-8")
args<-commandArgs(TRUE);m5<-if(length(args))args[1]else"results-m5"
run<-function(){
 a<-m9_admit(".",m5);tmp<-tempfile("m9-input-");dir.create(tmp);on.exit(unlink(tmp,recursive=TRUE))
 d<-file.path(tmp,"m5");dir.create(d);stopifnot(all(file.copy(file.path(m5,a$receipt$file),d)))
 root<-file.path(tmp,"root");dir.create(root);stopifnot(file.copy("data",root,recursive=TRUE),file.copy("config",root,recursive=TRUE))
 n<-1L;edit<-function(f)function(path){x<-m9_read(path);write.csv(f(x),path,row.names=FALSE,na="")}
 reject<-function(path,source,modify,want,design=FALSE){
  modify(path)
  error<-tryCatch({o<-m9_admit(root,d);if(design)m9_design(o);NULL},error=conditionMessage)
  stopifnot(!is.null(error),grepl(want,error,fixed=TRUE),file.copy(source,path,overwrite=TRUE))
  cat("REJECTED",want,"\n");n<<-n+1L
 }
 reject(file.path(d,"m5-labour.csv"),file.path(m5,"m5-labour.csv"),function(p)cat("\n",file=p,append=TRUE),"M5 evidence snapshot")
 reject(file.path(d,"factorial_grid.csv"),file.path(m5,"factorial_grid.csv"),edit(function(x){x$demand[1]<-.99;x}),"M5 grid differs")
 reject(file.path(d,"factorial_raw.csv"),file.path(m5,"factorial_raw.csv"),edit(function(x){x$gross[1]<-x$gross[1]+1000;x}),"M5 cash accounting")
 reject(file.path(d,"factorial_raw.csv"),file.path(m5,"factorial_raw.csv"),edit(function(x){x$anchor[1]<-x$anchor[1]+1000;x}),"M5 exposure/salary/zero-capacity correspondence")
 reject(file.path(root,"config/m9-levels.csv"),"config/m9-levels.csv",edit(function(x){i<-which(x$parameter=="fac")[1];x$value[i]<-1.1;x}),"M9 admission: parameter domain")
 reject(file.path(root,"config/m9-contexts.csv"),"config/m9-contexts.csv",edit(function(x){x$overrides[1]<-"credential=imaginary";x}),"M9 admission: override level")
 reject(file.path(root,"config/m9-selection.csv"),"config/m9-selection.csv",edit(function(x){x$cell[4]<-999;x}),"M9 admission: exact finite design coverage",TRUE)
 b<-m9_admit(root,d);stopifnot(identical(a$receipt,b$receipt),identical(a$worlds,b$worlds),identical(a$catalog,b$catalog),identical(m9_design(a),m9_design(b)));cat("PASS:",n+1L,"M9 actual M5/config admission and restoration checks\n")
}
run()
