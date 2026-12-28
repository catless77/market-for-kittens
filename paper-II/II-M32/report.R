options(warn=2)
source("R/design32.R");source("R/decision32.R")
a<-commandArgs(TRUE);report32(if(length(a))a[1]else"expected")
