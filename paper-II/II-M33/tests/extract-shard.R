options(warn=2)
source("R/design33.R")
a<-commandArgs(TRUE);stopifnot(length(a)==2);dest<-a[1];id<-a[2]
dir.create(dest,recursive=TRUE,showWarnings=FALSE)
report<-c("imprecision_leaf_bounds","imprecision_tree_values","probability_tree_values","menu_values","gains","summary","net_uncertainty_brackets")
files<-setdiff(sub("\\.csv$","",list.files("expected",pattern="\\.csv$")),report)
for(n in files){z<-rd11("expected",n);if("context_id"%in%names(z)&&n!="design")z<-z[z$context_id==id,];write.csv(z,file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")}
source("R/report33.R");report33(dest)
for(n in setdiff(report,"summary")){
 z<-rd11(dest,n);q<-rd11("expected",n);q<-q[q$context_id==id,];rownames(q)<-NULL;# CSV type inference can read an all-zero shard column as integer
 # while the full panel, containing noninteger entries, is double.
 # Compare numeric columns as doubles, retaining exact value equality.
 for(k in names(z))if(is.numeric(z[[k]])&&is.numeric(q[[k]])){z[[k]]<-as.double(z[[k]]);q[[k]]<-as.double(q[[k]])}
 gate9(identical(z,q),paste0("M33_SHARD_CORRESPONDENCE_",n))
}
cat("II-M33 actual merged subject shard correspondence",id,"PASS\n")
