options(warn=2)
source("R/design24.R")
source("R/solve24.R")
a<-commandArgs(TRUE);solve24(read20(),if(length(a))a[1]else"expected")
