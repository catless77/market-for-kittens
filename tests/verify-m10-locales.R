args<-commandArgs(TRUE);stopifnot(length(args)==2L);a<-sort(list.files(args[1]),method="radix");b<-sort(list.files(args[2]),method="radix");stopifnot(identical(a,b),length(a)==22L)
for(k in a){p<-file.path(args,k);if(grepl("\\.rds$",k)){stopifnot(identical(readRDS(p[1]),readRDS(p[2])))}else stopifnot(identical(unname(tools::md5sum(p)[1]),unname(tools::md5sum(p)[2])))}
cat("PASS:",length(a),"M10 locale artifact comparisons; decoded RDS exactly identical, all other files byte-identical\n")
