args<-commandArgs(TRUE);stopifnot(length(args)==2)
a<-args[1];b<-args[2];f<-list.files(a);stopifnot(identical(f,list.files(b)))
keys<-list(adversarial_search.csv=c("regime","market","target","attack_policy"),policy_robustness.csv=c("domain","market","subset","policy"))
for(n in f){
  x<-file.path(a,n);y<-file.path(b,n)
  if(endsWith(n,".rds"))stopifnot(identical(readRDS(x),readRDS(y)))
  else if(n%in%names(keys)){
    rr<-function(f){h<-names(read.csv(f,nrows=1));d<-read.csv(f,colClasses=ifelse(grepl("^(start_)?u_",h),"character",NA),stringsAsFactors=FALSE);d<-d[do.call(order,c(d[keys[[n]]],list(method="radix"))),];rownames(d)<-NULL;d}
    stopifnot(identical(rr(x),rr(y)))
  }else stopifnot(identical(unname(tools::md5sum(x)),unname(tools::md5sum(y))))
}
cat("PASS:",length(f),"locale artifact comparisons (identical numerical RDS, keyed CSVs, all other files identical bytes)\n")
