options(warn=2)
source("R/design28.R");source("R/solve28.R")
args<-commandArgs(TRUE);solve28(read20(),if(length(args))args[1]else"expected",if(length(args)>1)args[2]else NULL)
