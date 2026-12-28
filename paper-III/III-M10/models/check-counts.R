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
# M08 audit wrapper interface: same display and total, factor codes must fail.
make_audit <- function(x, coverage="complete_audited_frame") {
  d<-data.frame(cohort_id="example",question="H2",coverage=coverage,frame_units=sum(x),
    service_group="example",policy_version="A",window_start="2026-01-01",
    window_end="2026-01-31",as_of="2026-03-05",horizon_days=0L,publication_lag_days=30L)
  for(i in 1:9)d[[audit_schema[11+i]]]<-as.integer(as.vector(t(x))[i])
  d
}
reject_type <- function(d){
  error<-tryCatch({analyze_audit(d);NULL},error=identity)
  stopifnot(inherits(error,"error"),grepl("plain finite nonnegative integer-valued",conditionMessage(error),fixed=TRUE))
}
a<-matrix(c(8,0,0,0,8,0,0,0,0),3,byrow=TRUE)
d<-make_audit(a)
baseline<-analyze_audit(d)
stopifnot(baseline$lower==1,baseline$upper==1,baseline$direction=="POSITIVE",
  baseline$observed_direction=="POSITIVE",baseline$hypothesis_decision=="SUPPORTED",
  baseline$classification=="POSITIVE_MATERIAL")
dd<-d
for(i in 12:20)dd[[i]]<-factor(dd[[i]],levels=c(8,0))
reject_type(dd)
for(bad in list("8",TRUE,NA_real_,Inf,NaN,8.5,-8,as.Date("2026-01-01"),
    structure(8,class="custom"),matrix(8,1,1),list(8),8+0i)) {
  dd<-d; dd[[12]]<-bad;reject_type(dd)
}
for(field in c("frame_units","horizon_days","publication_lag_days")){
  dd<-d;dd[[field]]<-factor(dd[[field]]);reject_type(dd)
}
double<-d
for(field in c("frame_units","horizon_days","publication_lag_days",audit_schema[12:20]))
  double[[field]]<-as.double(double[[field]])
stopifnot(identical(baseline,analyze_audit(double)),
  identical(names(analyze_audit(d[FALSE,])),names(baseline)),nrow(analyze_audit(d[FALSE,]))==0L)
# The weak endpoints and zero decide the strict positive hypothesis separately.
m<-matrix(c(0,0,1,0,1,0,0,0,0),3,byrow=TRUE)
# m yields a nonnegative range: reversing known groups yields nonpositive.
for(pair in list(list(m,"NONNEGATIVE","INDETERMINATE"),
                 list(m[c(2,1,3),],"NONPOSITIVE","CONTRADICTED"),
                 list(matrix(c(1,1,0,1,1,0,0,0,0),3,byrow=TRUE),"ZERO","CONTRADICTED"),
                 list(matrix(c(0,2,0,2,0,0,0,0,0),3,byrow=TRUE),"NEGATIVE","CONTRADICTED"),
                 list(matrix(c(0,0,1,0,0,1,0,0,0),3,byrow=TRUE),"MIXED_OR_UNRESOLVED","INDETERMINATE"),
                 list(matrix(c(1,0,0,0,0,0,0,0,0),3,byrow=TRUE),"UNRESOLVED","INDETERMINATE"))) {
  out<-analyze_audit(make_audit(pair[[1]]))
  stopifnot(out$direction==pair[[2]],out$hypothesis_decision==pair[[3]])
}
partial<-analyze_audit(make_audit(a,"partial_or_sample"))
stopifnot(partial$observed_direction=="POSITIVE",partial$direction=="UNRESOLVED",
  partial$hypothesis_decision=="INDETERMINATE",partial$classification=="FRAME_OR_SAMPLING_UNRESOLVED",
  partial$status=="partial_frame_population_unresolved")
cat("PASS M08 audit wrapper: factor witness, ambiguous count/clock types, empty/populated schema, six sign cases, int/double, partial-population guard\n")
# M09: exact six referee red cases; reject ambiguity and whitespace before
# duplicate checks, preserve valid identifiers including internal spaces.
reject_identifier <- function(x) {
  error<-tryCatch({analyze_audit(x);NULL},error=identity)
  stopifnot(inherits(error,"error"),grepl("audit identifiers must be plain",conditionMessage(error),fixed=TRUE))
}
ids<-c("cohort_id","service_group","policy_version")
for(field in ids) {
  for(bad in list(factor(""),"   ","",NA_character_,1L,TRUE,factor("valid"),
    " padded","padded ","\t","\u00a0","abc\nxyz",list("valid"),
    matrix("valid",1,1),structure("valid",class="custom"))) {
    dd<-d; dd[[field]]<-bad; reject_identifier(dd)
  }
  dd<-d[FALSE,];dd[[field]]<-factor(character());reject_identifier(dd)
}
valid<-d
valid$cohort_id<-"cohort 1";valid$service_group<-"service 2";valid$policy_version<-"policy 3"
accepted<-analyze_audit(valid)
stopifnot(identical(accepted[ids],valid[ids]),accepted$hypothesis_decision=="SUPPORTED",
          identical(analyze_audit(d),baseline))
duplicated<-rbind(valid,valid)
stopifnot(inherits(try(analyze_audit(duplicated),silent=TRUE),"try-error"))
distinct<-rbind(valid,valid);distinct$cohort_id[2]<-"cohort 2"
stopifnot(identical(analyze_audit(distinct)$cohort_id,distinct$cohort_id))
cat("PASS M09 identifier admission: all six referee cases, 39 additional malformed populated cases, 3 malformed empty columns, canonical round-trip and duplicate guard\n")

# M10: reproduce invisible-format witnesses in frozen M09, reject before grouping.
for(field in ids) {
  for(bad in c("\u200b","\ufeff","label\u200b","\u202eabc","a\u200db")) {
    dd<-d; dd[[field]]<-bad; reject_identifier(dd)
  }
  dd<-rbind(valid,valid);dd[[field]][2]<-paste0(dd[[field]][2],"\u200b");reject_identifier(dd)
}
stopifnot(identical(analyze_audit(valid),accepted),plain_identifier_column("caf\u00e9"))
cat("PASS M10 format-character guard: 15 populated cases and three apparent duplicate cases, canonical round-trip retained\n")
