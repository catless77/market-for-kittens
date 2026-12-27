# Every mutant is run as an otherwise identical public package, independently checked.
source("R/m14.R",encoding="UTF-8")
base<-paste(readLines("public/m14/model.R",warn=FALSE),collapse="\n")
mut<-list(
 c("coverage_ignored","d$lower<-d$coverage*d$frame_lo","d$lower<-d$frame_lo","population lower"),
 c("remainder_ignored","d$upper<-pmin(1,(1-d$coverage)+d$coverage*d$frame_hi)","d$upper<-d$coverage*d$frame_hi","population upper"),
 c("unrestricted_gamma_fixed","ifelse(d$gamma==0,0,plogis(qlogis(d$q_lo)-log(g)))","plogis(qlogis(d$q_lo)-log(g))","selection lower"),
 c("specificity_ignored","pmax(0,(d$reported-(1-d$sp_min))/d$sp_min)","d$reported","error lower"),
 c("majority_threshold","d$majority_lower<-d$lower>.5","d$majority_lower<-d$lower>.4","majority"),
 c("response_world_changed","d$overall_response<-.25","d$overall_response<-.3","same response"),
 c("iid_assumed_for_all","ifelse(iid,d$iid_report,e/n)","d$iid_report","raw report lower"),
 c("arbitrary_upper_as_iid","ifelse(iid,d$iid_report,e)","d$iid_report","raw report upper"),
 c("incompatible_as_feasible","d$feasible<-lo<=hi","d$feasible<-rep(TRUE,nrow(d))","incompatible scenarios"),
 c("heter_low_volume_assumed","neg<-ifelse(is.na(T),m*hi,T-pos)","neg<-ifelse(is.na(T),m*lo,T-pos)","enumerated heterogeneous bounds"),
 c("heter_upper_all_large","d$hi_neg_exp<-ifelse(is.na(T),m*lo,T-pos)","d$hi_neg_exp<-ifelse(is.na(T),m*hi,T-pos)","enumerated heterogeneous bounds"),
 c("heter_wrong_mean","floor((lo+hi)/2)","ceiling((lo+hi)/2)","mean identity"),
 c("heter_one_extra_flag","d$lo_flags<-k","d$lo_flags<-k+1","enumerated heterogeneous bounds"),
 c("causal_no_counterfactual","untreated_y=0:1","untreated_y=0:0","causal capture"),
 c("causal_fractional_endpoint","floor(K/ifelse(d$capture_min==0,1e-100,d$capture_min))","K/ifelse(d$capture_min==0,1e-100,d$capture_min)","potential outcomes integer"),
 c("causal_sign_reversed","d$ATT<-d$treated_rate-d$untreated_y","d$ATT<-d$untreated_y-d$treated_rate","causal endpoints"),
 c("no_discount","d$delta_receipts/(1+d$monthly_discount)^d$delay_months","d$delta_receipts","discounted receipts"),
 c("false_penalty_ignored","(d$q-d$false_penalty)*d$loss","d$q*d$loss","net incentive difference"),
 c("saving_sign_reversed","d$gain<-d$saving+d$pv_delta","d$gain<- -d$saving+d$pv_delta","net incentive difference"),
 c("non_strict_robust","max(v)< -1e-12","max(v)<=1e-12","strict robust condition"),
 c("cross_source_or","\"P05\"%in%have&&any(c(\"P06\",\"P07\")%in%have)","\"P05\"%in%have||any(c(\"P06\",\"P07\")%in%have)","source loss disposition"),
 c("actual_target_promoted","d$actual_target_identified<-FALSE","d$actual_target_identified<-TRUE","no release or target promotion"),
 c("publication_promoted","d$publication_authorized<-FALSE","d$publication_authorized<-TRUE","no release or target promotion"),
 c("wrong_report_heter_bound","format_pct(h$upper)","format_pct(hm$upper)","report value bindings")
)
src<-normalizePath(file.path("public/m14",M14_STATIC))
# No mutation of source or baseline data; each run uses a temporary independent copy.
invoke<-function(dir,script,args){old<-getwd();on.exit(setwd(old));setwd(dir);suppressWarnings(system2("Rscript",c("--vanilla",script,args),stdout=TRUE,stderr=TRUE))}
for(x in mut){
 stopifnot(grepl(x[2],base,fixed=TRUE));dir<-tempfile("mut14-");dir.create(dir);stopifnot(all(file.copy(src,dir)))
 writeLines(gsub(x[2],x[3],base,fixed=TRUE),file.path(dir,"model.R"),useBytes=TRUE)
 r<-invoke(dir,"run.R","out")
 if(is.null(attr(r,"status")))r<-invoke(dir,"verify.R","out")
 unlink(dir,recursive=TRUE)
 ok<-!is.null(attr(r,"status"))&&any(grepl(paste0("FAIL public independent: ",x[4]),r,fixed=TRUE)|grepl(paste0("PUBLIC invariant: ",x[4]),r,fixed=TRUE))
 if(!ok)stop("MUTANT WRONG FAILURE OR SURVIVED: ",x[1],"\n",paste(r,collapse="\n"),call.=FALSE)
 cat("KILLED",x[1],"by",x[4],"\n")
}
cat("PASS:",length(mut),"M14 designated semantic mutants\n")
