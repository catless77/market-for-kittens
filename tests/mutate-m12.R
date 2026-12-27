# Each mutant must be rejected by its designated semantic witness, not parse/setup failure.
src<-readLines("R/m12.R",warn=FALSE);base<-paste(src,collapse="\n")
mut<-list(
 c("target_promoted","actual_target_identified=FALSE","actual_target_identified=TRUE","no promotion"),
 c("target_account_as_truth","CONTESTED_ACCOUNTS_NOT_IDENTIFIED","NOT_IDENTIFIED","counteraccount not truth"),
 c("freshness_ignored",'keep<-keep&e$access!="carried"','keep<-keep',"historical counteraccount withheld"),
 c("historical_doc_promoted","HISTORICAL_REGISTER_ONLY","DOCUMENT_CONTENT_VERIFIED","historical rule is not freshly verified"),
 c("attribution_promoted","HISTORICAL_ACCOUNT_ONLY","ATTRIBUTED_ACCOUNT_OBSERVED","attribution distinction"),
 c("source_omission_ignored","keep<-!e$family%in%omit","keep<-rep(TRUE,nrow(e))","operator omission"),
 c("conservative_cluster_ignored",'if(dependency=="named_producers")','if(TRUE)',"conservative cluster threshold"),
 c("cluster_threshold_ignored","clusters>=d$min_clusters","clusters>=1","conservative cluster threshold"),
 c("two_producer_gate_removed",'(c$id!="T01"||length(unique(e$producer))>=2)','TRUE',"two named producers required"),
 c("candidate_employer_gate_removed",'(c$id!="T02"||all(c("operator","external")%in%e$family))','TRUE',"both perspectives required"),
 c("scope_as_empirical_contradiction","INFERENCE_NOT_LICENSED","EMPIRICALLY_FALSE","inference not fact contradiction"),
 c("arithmetic_as_estimate","CONDITIONAL_ARITHMETIC","EMPIRICAL_ESTIMATE","arithmetic conditional"),
 c("conjunctive_witness_lost",'(c$id!="S01"||positive==2)','TRUE',"conjunctive witness requirement"),
 c("universal_zero_proves_true","NOT_FALSIFIED_IN_RETAINED_SEARCH","PROVEN_TRUE","zero counterexamples not proof"),
 c("adaptive_search_ignored",'e$domain%in%c("any","reference","directed")','e$domain%in%c("any","reference")',"adaptive witness admitted"),
 c("zero_eligible_as_search","NO_ELIGIBLE_MODEL_EVIDENCE","NOT_FALSIFIED_IN_RETAINED_SEARCH","model omission"),
 c("zero_existence_as_impossible","NO_WITNESS_IN_RETAINED_SEARCH","IMPOSSIBLE","conjunctive witness requirement"),
 c("wrong_denominator","fs<-w$offer/w$search","fs<-w$offer/w$n","distinct denominators"),
 c("wrong_terminal_denominator","fn<-w$offer/(w$n-w$ongoing)","fn<-w$offer/w$n","not studying denominator"),
 c("dropout_future_counted","pending<-(w$offer+w$ongoing+w$no_offer)/w$n","pending<-rep(1,nrow(w))","dropout assumption"),
 c("unrestricted_future_truncated","eventual_all_eligible=rep(1,length(f))","eventual_all_eligible=f","eventual bounds"),
 c("partition_constraint_ignored",'abs(w$n-k["n"])<=t&abs(w$search-k["search"])<=t','rep(TRUE,nrow(w))',"integer count perturbation"),
 c("public_release_promoted","publication_authorized=FALSE","publication_authorized=TRUE","public scope firewall"),
 c("private_statement_released",'allow<-c(sprintf("D%02d",1:9)','allow<-c("A01",sprintf("D%02d",1:9)',"historical and private material withheld"),
 c("release_gate_waived","blocking=c(FALSE,TRUE,TRUE,TRUE,TRUE,TRUE,TRUE,TRUE)","blocking=rep(FALSE,8)","release not authorized")
)
# For the private statement mutant, use D13 (fresh but attribute not in good), instead force A01 scope hold bypass.
mut[[24]]<-c("private_statement_released",'ifelse(c$id%in%allow&good,','ifelse(c$id=="A01"|c$id%in%allow&good,',"historical and private material withheld")
for(x in mut){
 stopifnot(grepl(x[2],base,fixed=TRUE));p<-tempfile(fileext=".R");writeLines(gsub(x[2],x[3],base,fixed=TRUE),p,useBytes=TRUE)
 result<-suppressWarnings(system2("Rscript",c("--vanilla","tests/test-m12.R",shQuote(p)),stdout=TRUE,stderr=TRUE));unlink(p)
 if(is.null(attr(result,"status"))||!any(grepl(paste0("FAIL M12: ",x[4]),result,fixed=TRUE)))stop("MUTANT SURVIVED OR WRONG FAILURE: ",x[1],"\n",paste(result,collapse="\n"))
 cat("KILLED",x[1],"by",x[4],"\n")
}
cat("PASS:",length(mut),"designated M12 semantic mutants\n")
