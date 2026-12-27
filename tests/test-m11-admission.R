for(f in c("m5","m6","m9","m11"))source(paste0("R/",f,".R"),encoding="UTF-8")
args<-commandArgs(TRUE);inroot<-if(length(args))args[1]else"."
run<-function(){
 a<-m11_admit(".",inroot);tmp<-tempfile("m11-admit-");dir.create(tmp);on.exit(unlink(tmp,recursive=TRUE))
 root<-file.path(tmp,"root");dir.create(root);stopifnot(file.copy("data",root,recursive=TRUE),file.copy("config",root,recursive=TRUE))
 # Every source is linked READ ONLY for input admission; mutated files are copied after unlink in temp.
 inp<-file.path(tmp,"upstream");dir.create(inp)
 dirs<-unique(dirname(a$receipt$file))
 for(d in dirs){dir.create(file.path(inp,d),recursive=TRUE);for(f in list.files(file.path(inroot,d),all.files=FALSE)){src<-normalizePath(file.path(inroot,d,f),mustWork=TRUE);stopifnot(file.symlink(src,file.path(inp,d,f)))}}
 n<-1L;edit<-function(fun)function(path){x<-m11_read(path);write.csv(fun(x),path,row.names=FALSE,na="")}
 reject<-function(path,src,modify,want,link=FALSE){
  if(link){stopifnot(unlink(path)==0);stopifnot(file.copy(src,path))}
  modify(path)
  error<-tryCatch({m11_admit(root,inp);NULL},error=conditionMessage)
  stopifnot(!is.null(error),grepl(want,error,fixed=TRUE))
  if(link){unlink(path);stopifnot(file.symlink(normalizePath(src),path))}else stopifnot(file.copy(src,path,overwrite=TRUE))
  cat("REJECTED",want,"\n");n<<-n+1L
 }
 reject(file.path(inp,"results-m10/effects.csv"),file.path(inroot,"results-m10/effects.csv"),function(p)unlink(p),"required upstream input exists",TRUE)
 reject(file.path(inp,"results-m5/factorial_raw.csv"),file.path(inroot,"results-m5/factorial_raw.csv"),edit(function(x){x$gross[1]<-x$gross[1]+1000;x}),"M5 cash accounting",TRUE)
 reject(file.path(inp,"results-m9/m5_input_receipt.csv"),file.path(inroot,"results-m9/m5_input_receipt.csv"),edit(function(x){x$md5[1]<-paste(rep("0",32),collapse="");x}),"upstream receipt mismatch",TRUE)
 reject(file.path(inp,"results/m0_claims.csv"),file.path(inroot,"results/m0_claims.csv"),edit(function(x){x$status[1]<-"PROVEN";x}),"M0 evidence snapshots",TRUE)
 reject(file.path(root,"data/m11-observations.csv"),"data/m11-observations.csv",edit(function(x){x$value[x$id=="SURVEY_YES"]<-2800;x}),"frozen transcribed arithmetic anchors")
 reject(file.path(root,"data/m11-observations.csv"),"data/m11-observations.csv",edit(function(x){x$role[x$id=="HABR_REGULAR"]<-"conditional_encounter";x}),"evidence role and transport guard")
 reject(file.path(root,"data/m11-estimands.csv"),"data/m11-estimands.csv",edit(function(x){x$status[1]<-"IDENTIFIED";x}),"no empirical promotion")
 reject(file.path(root,"config/m11-axes.csv"),"config/m11-axes.csv",edit(function(x){x$value[1]<-3;x}),"frozen sensitivity axes")
 b<-m11_admit(root,inp);stopifnot(identical(a$receipt,b$receipt),identical(a$cfg,b$cfg),identical(a$up$worlds,b$up$worlds));cat("PASS:",n+1L,"M11 actual admission and restoration checks\n")
};run()
