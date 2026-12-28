args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected";out<-if(length(args)>1)args[2]else"RESEARCH-NOTE.md"
rd<-function(n)read.csv(file.path(dest,paste0(n,".csv")),stringsAsFactors=FALSE)
A<-rd("anchors");P<-rd("posteriors");Q<-rd("questions");B<-rd("best_question");C<-rd("candidate_catalog");S<-rd("solves");D<-rd("design");F<-rd("prior_bindings")
fmt<-function(x)sprintf("%.8g",x)
lines<-c("# II-M30 — Research note: the guaranteed value of eliciting preferences","",
"Date: 2026-12-28. Constructed experiment; no population preference distribution or market calibration.","",
"## Numerical scope","",
sprintf("- %d contexts; %d preference-root problems; %d predeclared question evaluations; %d posterior problems.",nrow(D),nrow(B),nrow(Q),nrow(P)),
sprintf("- %d inherited anchor intervals and %d new midpoint anchor intervals; %d of the latter closed to 2e-7.",sum(A$kind=="INHERITED"),sum(A$kind=="MIDPOINT"),sum(A$kind=="MIDPOINT"&A$status=="CLOSED_NUMERIC")),
sprintf("- %d globally priced LPs; %d closed pricing phases, %d bounded pricing phases.",nrow(S),sum(S$phase_status=="CLOSED"),sum(S$phase_status!="CLOSED")),
sprintf("- %d posterior intervals closed; %d bounded; largest posterior gap %s.",sum(P$status=="CLOSED_NUMERIC"),sum(P$status=="BOUNDED"),fmt(max(P$gap))),
sprintf("- %d prior source bindings; %d distinct context-local full-value candidates, including %d new full-support replays; %d full-feasible candidates.",nrow(F),nrow(C),sum(S$replayed),sum(C$feasible)),
sprintf("- %d posterior upper bounds use the ignore-answer root witness instead of a tighter candidate-bank calculation.",sum(P$upper_source=="IGNORE")),"",
"## Question-level guarantees","",
"| Preference | Question | Material positive / all | No material gain | Unresolved material gain | Largest certified gain lower bound | Largest certified fraction recovered (lower) | Finite pure material positive |","|---|---|---:|---:|---:|---:|---:|---:|")
for(pid in unique(Q$preference_id))for(q in unique(Q$question_id[Q$preference_id==pid])){
 z<-Q[Q$preference_id==pid&Q$question_id==q,];pos<-z$gain_lower>1e-6;zero<-z$gain_upper<=1e-6
 lines<-c(lines,sprintf("| %s | %s | %d/%d | %d | %d | %s | %.2f%% | %d |",pid,q,sum(pos),nrow(z),sum(zero),sum(!pos&!zero),fmt(max(z$gain_lower)),100*max(z$fraction_lower),sum(z$finite_gain_lower>1e-6)))
}
lines<-c(lines,"","q01: terminal employment versus ever hired; q02: career occupancy versus earlier first hire; q03: total career weight at least 13/14 (P2 only). The comparison is within the declared question menu.","",
"## Best-question menu","",
"| Preference | Material positive / all | Certified unique ranking | q01 selected | q02 selected | q03 selected |","|---|---:|---:|---:|---:|---:|")
for(pid in unique(B$preference_id)){z<-B[B$preference_id==pid,];lines<-c(lines,sprintf("| %s | %d/%d | %d | %d | %d | %d |",pid,sum(z$positive_gain),nrow(z),sum(z$certified_unique),sum(z$selected_question=="q01"),sum(z$selected_question=="q02"),sum(z$selected_question=="q03")))}
i<-which.max(Q$gain_lower);z<-Q[i,];lines<-c(lines,"",sprintf("Largest certified question-level gain: %s %s %s, [%s, %s] score units, from root [%s, %s] to worst-answer regret [%s, %s].",z$context_id,z$preference_id,z$question_id,fmt(z$gain_lower),fmt(z$gain_upper),fmt(z$root_lower),fmt(z$root_upper),fmt(z$worst_lower),fmt(z$worst_upper)),
"","## Conditional versus guaranteed value","",
sprintf("Of %d answer cells, %d have a certified material reduction compared with the root. Of the %d questions, %d guarantee a material reduction under **both** answers. An answer may be useful without its question guaranteeing improvement.",nrow(P),sum(P$root_lower-P$upper>1e-6),nrow(Q),sum(Q$gain_lower>1e-6)),
"","## Interpretation and limitations","",
"The worst answer, not an expectation over answer probabilities, defines the value. Value is on the constructed normalized preference score, not a percentage-point employment probability, a wage increment, or a recommendation about an actual newcomer. No claim follows about résumé fabrication, current labour-market conditions, or how often candidates hold these preferences. Results concern the inherited truthful policy menu and bounded world support.",
"",
"The finite pure comparator is the complete evaluated M29 candidate set in each context; it is not the global deterministic optimum. Its root can differ from M29's global deterministic bounds and narrower constituent set. No M29 residual is reopened.",
"",
"Next separate step: test adaptive two-question policies and explicit elicitation cost on the same continuous preference sets, with a predeclared menu and no assumption about a preference-answer distribution.")
writeLines(lines,out)
