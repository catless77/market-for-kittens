options(warn=2)
source("R/design33.R");source("R/report33.R")
a<-commandArgs(TRUE);report33(if(length(a))a[1]else"expected")
