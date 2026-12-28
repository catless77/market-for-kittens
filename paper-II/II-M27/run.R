options(warn=2)
source("R/design27.R");source("R/solve27.R")
args<-commandArgs(TRUE);solve27(read20(),if(length(args))args[1]else"expected",if(length(args)>1)args[2]else NULL)
