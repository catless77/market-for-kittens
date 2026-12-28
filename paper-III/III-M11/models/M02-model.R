# III-M02 audit model: finite-population identified interval for difference
# between publication fractions in two groups under unrestricted missingness.
# A 3x3 matrix: row 1 group G1, row 2 G0, row 3 unknown group.
# Columns: public, not public, unknown publication status.
# At least one known member in each group required; otherwise no conclusion.
count_matrix <- function(x) {
  stopifnot(is.matrix(x),identical(dim(x),c(3L,3L)),is.numeric(x),
            all(is.finite(x)),all(x>=0),all(x==floor(x)),sum(x)<=1000000)
}
# Separate direction from the proposed practical five-point classification.
# Vectors are lower/upper endpoint numerators with positive denominators.
sign_envelope <- function(lo,hi) {
  if(all(lo>0)) "POSITIVE" else if(all(hi<0)) "NEGATIVE"
  else if(all(lo==0)&&all(hi==0)) "ZERO"
  else if(all(lo>=0)) "NONNEGATIVE" else if(all(hi<=0)) "NONPOSITIVE"
  else "MIXED_OR_UNRESOLVED"
}
audit_gap <- function(x) {
  count_matrix(x)
  storage.mode(x)<-"double"
  a<-sum(x[1,]); b<-sum(x[2,])
  if(a==0||b==0) return(list(status="unresolved_empty_known_group",direction="UNRESOLVED",lower=NA_real_,upper=NA_real_,classification="UNRESOLVED"))
  u<-x[3,1]; v<-x[3,2]; w<-x[3,3]; k<-seq.int(0,w)
  # Upper: every known-positive-public missing G goes to G1,
  # every known-not-public missing G goes to G0; both-unknown may split.
  n1<-a+u+k; n0<-b+v+w-k
  p1<-x[1,1]+x[1,3]+u+k; p0<-x[2,1]
  hi_num<-p1*n0-p0*n1; hi_den<-n1*n0
  i<-which.max(hi_num/hi_den)
  # Lower: reverse assignments and fill unknown P pessimistically for G1.
  m1<-a+v+k; m0<-b+u+w-k
  q1<-x[1,1]; q0<-x[2,1]+x[2,3]+u+w-k
  lo_num<-q1*m0-q0*m1; lo_den<-m1*m0
  j<-which.min(lo_num/lo_den)
  # Exact sign/margin decisions with 5pp=1/20. Products fit exactly
  # below 2^53 under N<=1e6; float only used to choose among candidates.
  # At very large counts candidate comparison may tie on doubles. Recheck
  # margin classification against ALL candidate endpoints, not chosen index.
  # Since upper/lower extremal arrays are sorted only numerically, the
  # displayed endpoint has ordinary double precision, not rational proof.
  class <- if(all(20*lo_num>lo_den)) "POSITIVE_MATERIAL"
    else if(all(20*hi_num< -hi_den)) "NEGATIVE_MATERIAL"
    else if(all(20*lo_num>= -lo_den)&&all(20*hi_num<=hi_den)) "WITHIN_MARGIN"
    else "UNRESOLVED"
  direction <- sign_envelope(lo_num, hi_num)
  list(status="bounded_aligned_counts",direction=direction,lower=lo_num[j]/lo_den[j],
       upper=hi_num[i]/hi_den[i],classification=class,
       lower_witness=c(g1_n=m1[j],g1_public=q1,g0_n=m0[j],g0_public=q0[j]),
       upper_witness=c(g1_n=n1[i],g1_public=p1[i],g0_n=n0[i],g0_public=p0))
}

audit_schema <- c("cohort_id","question","coverage","frame_units","service_group",
  "policy_version","window_start","window_end","as_of","horizon_days",
  "publication_lag_days","g1_public","g1_not_public","g1_unknown","g0_public",
  "g0_not_public","g0_unknown","gu_public","gu_not_public","gu_unknown")

# Default template has no rows. Real input supplied separately only after
# consent, cohort alignment, independent review, provenance validation.
# Classification is finite cohort only; partial frame/sample results explicitly
# not eligible. No automatic claim of a causal or marketplace-wide finding.
# M08: reject factor codes, strings, classes, list/array columns and
# other ambiguous numeric representations before any coercion or unlisting.
plain_count_column <- function(x) {
  !is.object(x) && is.null(dim(x)) && typeof(x) %in% c("integer","double") &&
    all(is.finite(x)) && all(x>=0) && all(x==floor(x))
}
positive_prediction <- function(direction) {
  if(direction=="POSITIVE") "SUPPORTED"
  else if(direction %in% c("NEGATIVE","NONPOSITIVE","ZERO")) "CONTRADICTED"
  else "INDETERMINATE"
}
# M09: reject ambiguous or blank identity columns before duplicate checks.
# Preserve canonical text exactly: no silent trimming or code conversion.
plain_identifier_column <- function(x) {
  !is.object(x) && is.null(dim(x)) && typeof(x)=="character" &&
    !anyNA(x) && all(nzchar(x)) &&
    all(x==trimws(x,whitespace="[\\h\\v]")) &&
    !any(grepl("[[:cntrl:]]",x)) &&
    !any(grepl("\\p{Cf}",enc2utf8(x),perl=TRUE))
}
analyze_audit <- function(d) {
  stopifnot(is.data.frame(d),identical(names(d),audit_schema))
  numeric_fields<-c("frame_units","horizon_days","publication_lag_days",audit_schema[12:20])
  if(!all(vapply(d[numeric_fields],plain_count_column,logical(1))))
    stop("audit count/clock columns must be plain finite nonnegative integer-valued numeric vectors; ambiguous types rejected")
  identifier_fields<-c("cohort_id","service_group","policy_version")
  if(!all(vapply(d[identifier_fields],plain_identifier_column,logical(1))))
    stop("audit identifiers must be plain nonempty trimmed character vectors without control or Unicode format characters")
  out<-data.frame(cohort_id=character(),question=character(),coverage=character(),
    frame_units=numeric(),service_group=character(),policy_version=character(),
    window_start=character(),window_end=character(),as_of=character(),
    status=character(),lower=numeric(),upper=numeric(),classification=character(),
    observed_direction=character(),direction=character(),hypothesis_decision=character())
  if(!nrow(d)) return(out)
  stopifnot(!anyNA(d),!anyDuplicated(d[c("cohort_id","question","service_group","policy_version",
    "window_start","window_end","as_of")]))
  for(i in seq_len(nrow(d))){
    r<-d[i,]
    stopifnot(r$question %in% c("H1","H2"), r$coverage %in% c("complete_audited_frame","partial_or_sample"),
      r$horizon_days==(if(r$question=="H1")180 else 0), r$publication_lag_days==30)
    raw_dates<-as.character(unlist(r[c("window_start","window_end","as_of")],use.names=FALSE))
    dates<-as.Date(raw_dates,format="%Y-%m-%d")
    stopifnot(!anyNA(dates),identical(format(dates,"%Y-%m-%d"),raw_dates),
      dates[1]<=dates[2],dates[3]-dates[2]>=if(r$question=="H1")210 else 30)
    vals<-unlist(lapply(r[audit_schema[12:20]],as.double),use.names=FALSE)
    x<-matrix(vals,3,3,byrow=TRUE); count_matrix(x)
    stopifnot(is.finite(r$frame_units),r$frame_units==sum(vals),r$frame_units>0)
    ans<-audit_gap(x)
    # No claim about a whole population from sample/partial-frame bounds.
    complete<-r$coverage=="complete_audited_frame"
    classification<-if(complete)ans$classification else "FRAME_OR_SAMPLING_UNRESOLVED"
    direction<-if(complete)ans$direction else "UNRESOLVED"
    status<-if(complete)ans$status else "partial_frame_population_unresolved"
    out<-rbind(out,data.frame(cohort_id=r$cohort_id,question=r$question,coverage=r$coverage,
      frame_units=r$frame_units,service_group=r$service_group,policy_version=r$policy_version,
      window_start=r$window_start,window_end=r$window_end,as_of=r$as_of,
      status=status,lower=ans$lower,upper=ans$upper,classification=classification,
      observed_direction=ans$direction,direction=direction,hypothesis_decision=positive_prediction(direction)))
  }
  out
}
