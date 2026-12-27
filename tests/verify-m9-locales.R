args<-commandArgs(TRUE);stopifnot(length(args)==2);a<-args[1];b<-args[2];fs<-list.files(a)
stopifnot(identical(fs,list.files(b)))
for(f in fs){x<-file.path(a,f);y<-file.path(b,f);if(endsWith(f,".rds"))stopifnot(identical(readRDS(x),readRDS(y)))else stopifnot(identical(unname(tools::md5sum(x)),unname(tools::md5sum(y))))}
cat("PASS:",length(fs),"M9 locale artifact comparisons; decoded RDS exactly identical, all other files byte-identical\n")
