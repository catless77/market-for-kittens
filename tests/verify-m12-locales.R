args<-commandArgs(TRUE);if(length(args)!=2)stop("Supply two complete M12 output directories")
a<-sort(list.files(args[1]),method="radix");b<-sort(list.files(args[2]),method="radix")
stopifnot(length(a)==20,identical(a,b),identical(unname(tools::md5sum(file.path(args[1],a))),unname(tools::md5sum(file.path(args[2],b)))))
cat("PASS:",length(a),"M12 result artifacts byte-identical across locales\n")
