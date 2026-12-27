options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"results"
source("R/design19.R");source("R/oracle19.R");source("R/solve19.R")
solve19(read19(),dest)
