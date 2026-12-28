options(warn=2)
source("R/design33.R")
args<-commandArgs(TRUE);stopifnot(length(args)==2)
dest<-args[1];shards<-args[2];panels<-panels27()$panel
dir.create(dest,recursive=TRUE,showWarnings=FALSE)
shared<-c("design","preference_design","vertex_design","question_design","cell_design","anchor_decomposition","tree_design","leaf_design","imprecision_design","probability_design","cost_design","probability_cost_design","coverage","regimes","budget")
files<-sort(list.files(file.path(shards,panels[1]),pattern="\\.csv$"))
for(n in files){
 inputs<-file.path(shards,panels,n);stopifnot(all(file.exists(inputs)))
 if(sub("\\.csv$","",n)%in%shared){stopifnot(all(vapply(inputs[-1],function(p)identical(readLines(inputs[1]),readLines(p)),TRUE)));file.copy(inputs[1],file.path(dest,n),overwrite=TRUE)}
 else {q<-lapply(inputs,readLines);stopifnot(all(vapply(q,function(z)identical(z[1],q[[1]][1]),TRUE)));writeLines(c(q[[1]][1],unlist(lapply(q,function(z)z[-1]),use.names=FALSE)),file.path(dest,n),useBytes=TRUE)}
}
stopifnot(nrow(rd11(dest,"imprecision_posteriors"))==36*78,nrow(rd11(dest,"anchors"))==36*nrow(geometry33()$vertices))
cat("II-M33 six complete panel shards merged in declared order\n")
