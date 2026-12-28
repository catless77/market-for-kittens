options(warn=2)
source("R/design31.R");source("R/solve31.R")
a<-commandArgs(TRUE);solve31(read20(),if(length(a))a[1]else"expected",if(length(a)>1)a[2]else NULL,if(length(a)>2)a[3]else NULL)
