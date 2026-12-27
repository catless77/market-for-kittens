options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"results"
source("R/design18.R");source("R/separate18.R");source("R/solve18.R")
x<-read18();bank<-bank18(x$A,x$B);solve18(x,bank,dest)
