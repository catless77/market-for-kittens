options(warn=2)
source("R/design31.R");source("R/decision31.R")
a<-commandArgs(TRUE);report31(if(length(a))a[1]else"expected")
