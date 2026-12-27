options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"results"
source("R/design17.R");source("R/solve17.R")
X<-read17();B<-bank12(X$d);A<-build17(X$d,B,X$P,X$paths,unique(X$D$scenario))
solve17(X,A,dest)
