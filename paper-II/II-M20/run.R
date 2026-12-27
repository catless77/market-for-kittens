options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"results"
source("R/design20.R");source("R/solve20.R")
solve20(read20(),dest)
