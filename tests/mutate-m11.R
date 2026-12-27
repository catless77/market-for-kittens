original<-paste(readLines("R/m11.R",warn=FALSE),collapse="\n")
mutants<-list(
 rounding_upper_inclusive=c('k*scale<hi*n]','k*scale<=hi*n]','FAIL M11: half-open rounding numerator'),
 rounding_lower_wrong=c('k*scale>=lo*n&k*scale<hi*n','k*scale>lo*n&k*scale<hi*n','FAIL M11: half-open rounding numerator'),
 wrong_selection_ratio=c('lo<-qlo/(qlo+g*(1-qlo))','lo<-qlo/(qlo+(1-qlo)/g)','FAIL M11: response ratio inversion'),
 selection_point_when_unknown=c('lo[gamma==0]<-as.numeric(qlo[gamma==0]==1)','lo[gamma==0]<-qlo[gamma==0]','FAIL M11: unrestricted closure with boundary'),
 specificity_ignored=c('d$qlo<-pmax(0,(d$reported-(1-d$sp_min))/d$sp_min)','d$qlo<-d$reported','FAIL M11: misclassification sharp endpoints'),
 sensitivity_ignored=c('d$qhi<-pmin(1,d$reported/d$se_min)','d$qhi<-d$reported','FAIL M11: misclassification sharp endpoints'),
 majority_inverted=c('d$majority_lower<-d$lower>.5','d$majority_lower<-d$upper>.5','FAIL M11: majority not robust'),
 tipping_reversed=c('d$qlo/(1-d$qlo)','(1-d$qlo)/d$qlo','FAIL M11: majority tipping ratio'),
 missing_as_observed=c('u$upper<-u$coverage*pmin(1,u$reported+u$half_printed)+1-u$coverage','u$upper<-u$coverage*pmin(1,u$reported+u$half_printed)','FAIL M11: unobserved outcome no restriction'),
 review_gamma_ignored=c('m11_selection(rep(r,length(g)),rep(r,length(g)),g)','m11_selection(rep(r,length(g)),rep(r,length(g)),rep(1,length(g)))','FAIL M11: review selection not dissatisfaction measurement'),
 firm_as_applicant=c('d$per_exposure_report<--expm1(log1p(-d$encounter)/d$reviews_per_firm)','d$per_exposure_report<-d$encounter','FAIL M11: firm incidence feasible domain'),
 firm_fp_ignored=c('(d$per_exposure_report-d$fp)/(d$sensitivity-d$fp)','d$per_exposure_report/d$sensitivity','FAIL M11: firm exposure inversion with false positives'),
 firm_infeasible_clipped=c('ifelse(d$feasible,(d$per_exposure_report-d$fp)/(d$sensitivity-d$fp),NA_real_)','pmax(0,(d$per_exposure_report-d$fp)/(d$sensitivity-d$fp))','FAIL M11: incompatible incident scenario not clipped'),
 missing_study_as_no=c('young_missing_inv=0:(nyoung-c_young)','young_missing_inv=0','FAIL M11: study unresolved outcomes'),
 case_anchors_pooled=c('d$reported_cases<-unname(orig[d$anchor])','d$reported_cases<-rep(sum(orig[c("STATS_CASES","ANTON_OFFER_2026")]),nrow(d))','FAIL M11: separate numerator anchors'),
 capture_fraction_ignored=c('floor(d$K/ifelse(d$capture_min==0,1,d$capture_min)+1e-9)','d$K','FAIL M11: integer case capture'),
 impossible_cases_clipped=c('d$feasible<-d$K<=d$enrollments','d$feasible<-rep(TRUE,nrow(d))','FAIL M11: impossible case counts not clipped'),
 causal_lower_wrong=c('d$causal_lower<-d$lower-1','d$causal_lower<-d$lower','FAIL M11: unrestricted treated counterfactual'),
 bounded_domain_ignored=c('sel[sel$gamma>0,]','sel','FAIL M11: balanced restricted sensitivity'),
 source_promoted=c('actual_prevalence_identified=FALSE','actual_prevalence_identified=TRUE','FAIL M11: source deletion not prevalence'),
 zero_sign_wrong=c('zero=sum(abs(z)<=tol)','zero=sum(z==0)','FAIL M11: currency roundoff and finite witness'),
 pair_sign_reversed=c('delta<-h[[metric]]-l[[metric]]','delta<-l[[metric]]-h[[metric]]','M11 invariant: paired summary correspondence'))
run<-function(p)suppressWarnings(system2(file.path(R.home("bin"),"Rscript"),c("--vanilla","tests/test-m11.R"),env=paste0("M11_CODE=",shQuote(p)),stdout=TRUE,stderr=TRUE))
o<-run("R/m11.R");stopifnot(is.null(attr(o,"status")),any(grepl("PASS:",o,fixed=TRUE)))
for(k in names(mutants)){m<-mutants[[k]];hit<-gregexpr(m[1],original,fixed=TRUE)[[1]];stopifnot(hit[1]>0);# rounding tokens can appear twice; mutate all identical instances deliberately.
 p<-tempfile("m11-mutant",fileext=".R");writeLines(gsub(m[1],m[2],original,fixed=TRUE),p);o<-run(p);unlink(p);if(is.null(attr(o,"status"))||!any(grepl(m[3],o,fixed=TRUE))){cat(o,sep="\n");stop("mutant not killed by designated semantic witness: ",k)};cat("KILLED",k,"by",m[3],"\n")}
cat("PASS:",length(mutants),"designated M11 semantic mutants\n")
