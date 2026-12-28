# Merge complete panel shards in the exact declared design order.
options(warn=2)
source("R/design29.R")
args<-commandArgs(TRUE);stopifnot(length(args)==2)
dest<-args[1];shards<-args[2];panels<-panels27()$panel
dir.create(dest,recursive=TRUE,showWarnings=FALSE)
shared<-c("design","preference_design","anchors","budget","regimes","coverage")
files<-sort(list.files(file.path(shards,panels[1]),pattern="\\.csv$"))
for(n in files){
 inputs<-file.path(shards,panels,n)
 stopifnot(all(file.exists(inputs)))
 if(sub("\\.csv$","",n)%in%shared){
  stopifnot(all(vapply(inputs[-1],function(p)identical(readLines(inputs[1]),readLines(p)),TRUE)))
  file.copy(inputs[1],file.path(dest,n),overwrite=TRUE)
 }else{
  q<-lapply(inputs,readLines);stopifnot(all(vapply(q,function(z)identical(z[1],q[[1]][1]),TRUE)))
  writeLines(c(q[[1]][1],unlist(lapply(q,function(z)z[-1]),use.names=FALSE)),file.path(dest,n),useBytes=TRUE)
 }
}
stopifnot(nrow(rd11(dest,"queries"))==72,identical(rd11(dest,"queries")$query_id,paste(rep(design27()$context_id,each=2),rep(pref28()$preference_id,36),sep=":")))
cat("II-M29 six complete panel shards merged in declared order\n")
