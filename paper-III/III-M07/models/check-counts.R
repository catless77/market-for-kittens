# Versioned integer/double interface acceptance tests for M07.
options(warn=2)
source("models/M01-model.R")
source("models/M02-model.R")
check_ratio <- function(n,a,b,gn,gd,expected=NULL) {
  args <- c(n,a,b,gn,gd)
  i <- do.call(ratio_bounds,as.list(as.integer(args)))
  d <- do.call(ratio_bounds,as.list(as.double(args)))
  stopifnot(identical(as.numeric(i),as.numeric(d)))
  if(!is.null(expected))stopifnot(identical(as.numeric(i),as.numeric(expected)))
  d
}
stopifnot(all(check_ratio(100000,50000,50000,1,1)==50000))
stopifnot(all(check_ratio(1000000,500000,500000,1,1)==500000))
# Cross products up to 10^15 are exact in IEEE 754 double under documented caps.
n<-1000000;a<-123456;b<-234567;gn<-1000;gd<-997
expected<-c(max(a,ceiling(n*a*gd/(a*gd+b*gn))),min(n-b,floor(n*a*gn/(a*gn+b*gd))))
check_ratio(n,a,b,gn,gd,expected)
# equality and just-inside/outside threshold cases with large integer operands
check_gap <- function(x,expected,cl,dir) {
  xi<-matrix(as.integer(x),3,3,byrow=TRUE);xd<-matrix(as.double(x),3,3,byrow=TRUE)
  ai<-audit_gap(xi);ad<-audit_gap(xd);stopifnot(identical(ai,ad),
    abs(ai$lower-expected)<1e-14,abs(ai$upper-expected)<1e-14,
    ai$classification==cl,ai$direction==dir)
}
check_gap(c(50000,0,0,0,50000,0,0,0,0),1,"POSITIVE_MATERIAL","POSITIVE")
check_gap(c(500000,0,0,0,500000,0,0,0,0),1,"POSITIVE_MATERIAL","POSITIVE")
check_gap(c(275000,225000,0,250000,250000,0,0,0,0),.05,"WITHIN_MARGIN","POSITIVE")
check_gap(c(225000,275000,0,250000,250000,0,0,0,0),-.05,"WITHIN_MARGIN","NEGATIVE")
check_gap(c(250000,250000,0,250000,250000,0,0,0,0),0,"WITHIN_MARGIN","ZERO")
check_gap(c(275001,224999,0,250000,250000,0,0,0,0),.050002,"POSITIVE_MATERIAL","POSITIVE")
check_gap(c(224999,275001,0,250000,250000,0,0,0,0),-.050002,"NEGATIVE_MATERIAL","NEGATIVE")
# Empty group/invalid count cases
stopifnot(audit_gap(matrix(0,3,3))$direction=="UNRESOLVED")
stopifnot(inherits(try(ratio_bounds(1000001,500000,500000,1),silent=TRUE),"try-error"))
source("models/M03-model.R")
x<-matrix(c(275000L,225000L,0L,250000L,250000L,0L,0L,0L,0L),3,byrow=TRUE)
stopifnot(identical(coverage_gap(x,0L),coverage_gap(x+0,0)),coverage_gap(x,0)$direction=="POSITIVE")
z<-margin_gap(x,1000000L,500000L,500000L,525000L,525000L)
stopifnot(z$classification=="WITHIN_MARGIN",z$direction=="POSITIVE",z$lower==.05,z$upper==.05)
z<-submission_gap(500000L,500000L,275000L,250000L,500000L,500000L,500000L,500000L)
stopifnot(z$classification=="WITHIN_MARGIN",z$direction=="POSITIVE")
# A zero visible count is valid when both submission denominators are positive.
z<-submission_gap(100L,100L,0L,0L,25L,100L,25L,100L)
stopifnot(z$direction=="ZERO",z$lower==0,z$upper==0)
cat("PASS M07 corrected count APIs: integer/double, million-unit inputs, large rational ratio, exact plus/minus five points, wrappers, empty/zero and direction\n")
