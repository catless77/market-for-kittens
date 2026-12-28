options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected"
source("tests/reference30.R")
Q<-readt(dest,"questions");B<-readt(dest,"best_question");D<-readt(dest,"design");S<-readt(dest,"summary");Z<-readt(dest,"best_summary")
Q$support<-D$support[match(Q$context_id,D$context_id)];B$support<-D$support[match(B$context_id,D$context_id)]
check(nrow(Q)==180&&nrow(B)==72&&nrow(S)==10&&nrow(Z)==4,"REF30_SUMMARY_SCOPE")
check(setequal(keys(S,c("preference_id","question_id","support")),keys(Q,c("preference_id","question_id","support")))&&!anyDuplicated(keys(S,c("preference_id","question_id","support"))),"REF30_SUMMARY_KEYS")
for(i in seq_len(nrow(S))){
 r<-S[i,];z<-Q[Q$preference_id==r$preference_id&Q$question_id==r$question_id&Q$support==r$support,];pos<-z$gain_lower>1e-6;zero<-z$gain_upper<=1e-6;check(near_ref(as.numeric(r[4:ncol(S)]),c(nrow(z),sum(pos),sum(!pos&!zero),sum(zero),min(z$gain_lower),max(z$gain_lower),max(z$gain_upper),max(z$fraction_lower),sum(z$finite_gain_lower>1e-6)),1e-9),"REF30_SUMMARY")
}
check(setequal(keys(Z,c("preference_id","support")),keys(B,c("preference_id","support")))&&!anyDuplicated(keys(Z,c("preference_id","support"))),"REF30_BEST_SUMMARY_KEYS")
for(i in seq_len(nrow(Z))){r<-Z[i,];z<-B[B$preference_id==r$preference_id&B$support==r$support,];check(near_ref(as.numeric(r[3:ncol(Z)]),c(nrow(z),sum(z$positive_gain),sum(z$certified_unique),sum(z$selected_question=="q01"),sum(z$selected_question=="q02"),sum(z$selected_question=="q03"),min(z$gain_lower),max(z$gain_lower),max(z$gain_upper)),1e-9),"REF30_BEST_SUMMARY")}
cat("II-M30 independent report aggregation PASS\n")
