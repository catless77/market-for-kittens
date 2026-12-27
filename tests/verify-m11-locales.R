args<-commandArgs(TRUE);if(length(args)!=2)stop("Supply two complete M11 output directories")
files<-sort(list.files(args[1]),method="radix")
stopifnot(length(files)==19,identical(files,sort(list.files(args[2]),method="radix")),identical(unname(tools::md5sum(file.path(args[1],files))),unname(tools::md5sum(file.path(args[2],files)))))
cat("PASS:",length(files),"M11 output artifacts byte-identical across locales\n")
