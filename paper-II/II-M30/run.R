options(warn=2)
source("R/design30.R");source("R/solve30.R")
args<-commandArgs(TRUE);solve30(read20(),if(length(args))args[1]else"expected",if(length(args)>1)args[2]else NULL,if(length(args)>2)args[3]else NULL)
