options(warn=2)
source("R/design26.R");source("R/solve26.R")
args<-commandArgs(TRUE);solve26(read20(),if(length(args))args[1]else"expected")
