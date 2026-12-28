options(warn=2)
source("R/design32.R")
a<-commandArgs(TRUE);stopifnot(length(a)==2);dest<-a[1];id<-a[2]
dir.create(dest,recursive=TRUE,showWarnings=FALSE)
report<-c("leaf_bounds","tree_values","menu_values","gains","continuous_regions","summary","ambiguity_penalty")
files<-setdiff(sub("\\.csv$","",list.files("expected",pattern="\\.csv$")),report)
for(n in files){z<-rd11("expected",n);if("context_id"%in%names(z)&&n!="design")z<-z[z$context_id==id,];write.csv(z,file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")}
source("R/decision32.R");report32(dest)
for(n in setdiff(report,"summary")){
 z<-rd11(dest,n);q<-rd11("expected",n);q<-q[q$context_id==id,];rownames(q)<-NULL;gate9(identical(z,q),paste0("M32_SHARD_CORRESPONDENCE_",n))
}
cat("II-M32 actual merged subject shard correspondence",id,"PASS\n")
