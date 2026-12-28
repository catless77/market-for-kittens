options(warn=2)
source("R/design33.R");source("R/solve33.R")
a<-commandArgs(TRUE);solve33(read20(),if(length(a))a[1]else"expected",if(length(a)>1)a[2]else NULL,if(length(a)>2)a[3]else NULL)
