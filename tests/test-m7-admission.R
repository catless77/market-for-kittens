for(f in c("m5","m6","m7"))source(paste0("R/",f,".R"),encoding="UTF-8")
args<-commandArgs(trailingOnly=TRUE);m5<-if(length(args))args[1]else"results-m5";m6<-if(length(args)>1)args[2]else"results-m6"
run<-function() {
  a<-m7_admit(".",m5,m6);tmp<-tempfile("m7-input-");dir.create(tmp);on.exit(unlink(tmp,recursive=TRUE))
  stopifnot(all(file.copy(file.path(m6,a$receipt$file),tmp)));n<-1L
  edit<-function(fun)function(f){d<-m6_read_csv(f);write.csv(fun(d),f,row.names=FALSE,na="")}
  reject<-function(file,modify,want,bounds=FALSE) {
    path<-file.path(tmp,file);modify(path)
    err<-tryCatch({aug<-m7_admit(".",m5,tmp);if(bounds){z<-aug$m5$features;lay<-m6_layout(z);b<-m6_bounds(z,m6_pars(aug$m6,aug$m6$grid[1,]));m7_check_m6(z,lay,b,aug$cells[["1"]])};NULL},error=function(e)conditionMessage(e))
    stopifnot(!is.null(err),grepl(want,err,fixed=TRUE),file.copy(file.path(m6,file),tmp,overwrite=TRUE));n<<-n+1L;cat("REJECTED",want,"\n")
  }
  reject("m5_world_features.csv",edit(function(x){x$D[1]<-x$D[1]+100;x}),"M6/M5 input correspondence")
  reject("m5_input_receipt.csv",edit(function(x){x$md5[1]<-paste0("0",substring(x$md5[1],2));x}),"M6/M5 input correspondence")
  reject("m6_grid.csv",edit(function(x){x$cost[1]<-"overlap";x}),"M6 grid correspondence")
  reject("m6-loss.csv",function(f)cat("\n",file=f,append=TRUE),"M6 config snapshot")
  reject("m6-method-sources.csv",function(f)cat("\n",file=f,append=TRUE),"M6 source snapshot")
  reject("cell_bounds.csv",edit(function(x)x[-1,]),"M6 cell coverage")
  reject("cell_bounds.csv",edit(function(x){x$upper[1]<-x$upper[1]+100;x}),"M6 paired-bound correspondence",TRUE)
  restored<-m7_admit(".",m5,tmp);stopifnot(identical(restored$m5$features,a$m5$features),identical(restored$receipt,a$receipt));cat("PASS:",n+1L,"M7 actual-input admission and restoration checks\n")
}
run()
