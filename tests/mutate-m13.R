# Each source mutant must trip its specified check/invariant, not a syntax or setup failure.
base<-paste(readLines("R/m13.R",warn=FALSE),collapse="\n")
mut<-list(
 c("coverage_ignored","d$lower<-d$coverage*d$frame_lo","d$lower<-d$frame_lo","unknown coverage closure"),
 c("unsampled_remainder_ignored","d$upper<-pmin(1,d$coverage*d$frame_hi+(1-d$coverage))","d$upper<-d$coverage*d$frame_hi","unknown coverage closure"),
 c("unrestricted_gamma_as_equal","ifelse(d$gamma==0,0,d$q_lo/(d$q_lo+g*(1-d$q_lo)))","d$q_lo/(d$q_lo+g*(1-d$q_lo))","unrestricted selection closure"),
 c("selection_direction_reversed","d$q_lo/(d$q_lo+g*(1-d$q_lo))","d$q_lo/(d$q_lo+(1-d$q_lo)/g)","selection orientation"),
 c("specificity_ignored","pmax(0,(d$reported-(1-d$sp_min))/d$sp_min)","d$reported","classification range"),
 c("sensitivity_ignored","pmin(1,d$reported/d$se_min)","d$reported","classification range"),
 c("majority_ignores_coverage","d$majority_lower<-d$lower>.5","d$majority_lower<-d$frame_lo>.5","coverage overturns majority"),
 c("coverage_tipping_wrong","ifelse(d$frame_lo>0,.5/d$frame_lo,NA_real_)","ifelse(d$frame_lo>0,d$frame_lo/.5,NA_real_)","two tipping boundaries"),
 c("gamma_tipping_wrong","d$q_lo*(2*d$coverage-1)/(1-d$q_lo)","d$q_lo/(1-d$q_lo)","two tipping boundaries"),
 c("world_p_equal","frame_prevalence=c(.25,.75)","frame_prevalence=c(.25,.25)","opposite majority witnesses"),
 c("different_response_rate","d$overall_response<-.25","d$overall_response<-.3","survey observational equivalence"),
 c("bad_positive_response","d$overall_response*d$reported/d$frame_prevalence","d$overall_response*d$reported","observationally equivalent survey worlds"),
 c("iid_assumed_for_all","ifelse(iid,d$iid_report,d$encounter/d$reviews_per_firm)","d$iid_report","arbitrary dependence interval"),
 c("dependence_upper_as_iid","ifelse(iid,d$iid_report,d$encounter)","d$iid_report","arbitrary dependence interval"),
 c("sensitivity_intersection_ignored","hi<-pmin(d$raw_report_hi,d$sensitivity)","hi<-d$raw_report_hi","firm feasibility and dependence witnesses"),
 c("infeasible_retained_as_defined","d$feasible<-lo<=hi","d$feasible<-rep(TRUE,nrow(d))","firm feasibility and dependence witnesses"),
 c("bad_mixture_weight","(d$report_hi-d$encounter/d$reviews_per_firm)/(d$encounter-d$encounter/d$reviews_per_firm)","rep(0,nrow(d))","extreme dependence witness"),
 c("causal_counterfactual_fixed","untreated_y=c(0L,1L)","untreated_y=c(0L,0L)","causal tensor"),
 c("causal_sign_reversed","d$ATT<-(d$n10-d$n01)/d$enrollment","d$ATT<-(d$n01-d$n10)/d$enrollment","observationally equivalent opposite ATT"),
 c("capture_floor_lost","floor(K/ifelse(d$capture_min==0,1,d$capture_min))","K/ifelse(d$capture_min==0,1,d$capture_min)","integer capture endpoint"),
 c("unrestricted_capture_lost","ifelse(d$capture_min==0,d$enrollment,pmin(","ifelse(d$capture_min==0,K,pmin(","unrestricted capture endpoint"),
 c("target_promoted","actual_target_identified=FALSE","actual_target_identified=TRUE","draft policy never grants release"),
 c("publication_promoted","publication_authorized=FALSE","publication_authorized=TRUE","draft policy never grants release"),
 c("no_model_exclusion_ignored",'&p=="full_method_appendix"','&TRUE',"appendix exclusion"),
 c("cautious_scope_ignored",'&!(p=="cautious_source_only"&scope=="pattern")','&TRUE',"cautious pattern scope"),
 c("missing_source_ignored",'base=="main"&mainok','base=="main"',"missing document source"),
 c("failed_search_as_witness",'scope=="model_universal"&s=="CONDITIONAL_COUNTEREXAMPLE"','scope=="model_universal"',"failed counterexample search not affirmative"),
 c("release_gate_waived","blocking=c(FALSE,rep(TRUE,8))","blocking=rep(FALSE,9)","publication remains blocked"),
 c("private_marker_escape",'writeLines(lines,path,useBytes=TRUE)','writeLines(c(lines,"T_ANTON"),path,useBytes=TRUE)',"private source projection")
)
for(x in mut){
 stopifnot(grepl(x[2],base,fixed=TRUE));p<-tempfile(fileext=".R");writeLines(gsub(x[2],x[3],base,fixed=TRUE),p,useBytes=TRUE)
 result<-suppressWarnings(system2("Rscript",c("--vanilla","tests/test-m13.R",shQuote(p)),stdout=TRUE,stderr=TRUE));unlink(p)
 if(is.null(attr(result,"status"))||!any(grepl(x[4],result,fixed=TRUE)))stop("MUTANT SURVIVED OR WRONG FAILURE: ",x[1],"\n",paste(result,collapse="\n"))
 cat("KILLED",x[1],"by",x[4],"\n")
}
cat("PASS:",length(mut),"designated M13 semantic mutants\n")
