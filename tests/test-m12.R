args<-commandArgs(TRUE);source(if(length(args))args[1]else"R/m12.R",encoding="UTF-8")
n<-0L;ck<-function(x,label){if(!isTRUE(x))stop("FAIL M12: ",label,call.=FALSE);n<<-n+1L}
a<-m12_config(".");d<-a$design
ck(nrow(d)==168&&!anyDuplicated(d),"full design identity")
ck(nrow(a$claims)==50&&nrow(a$links)==101&&nrow(a$evidence)==59,"register dimensions")
P<-m12_profiles(d);base<-d[d$design_id==P[1],];strict<-d[d$design_id==P[2],]
ck(base$source_policy=="all"&&base$search=="full"&&strict$access=="current_only"&&strict$dependency=="conservative"&&strict$min_clusters==2,"profile definitions")
e<-a$evidence;e$observed<-as.numeric(e$expected);e$eligible<-ifelse(e$kind=="model",ifelse(grepl("boundary",e$id),0,10000),NA_real_)
a$evidence<-e
sel<-function(id,di=base){
 l<-a$links[a$links$claim_id==id,];z<-cbind(l,e[match(l$evidence_id,e$id),]);z[z$id%in%e$id[m12_active(e,di)],]
}
class<-function(id,di=base){m12_classify(a$claims[a$claims$id==id,],sel(id,di),di)$status}
ck(class("H01")=="CONTESTED_ACCOUNTS_NOT_IDENTIFIED"&&class("H05")=="CONTESTED_ACCOUNTS_NOT_IDENTIFIED","counteraccount not truth")
ck(class("H06")=="NOT_IDENTIFIED"&&class("H04")=="NOT_IDENTIFIED","nonopposing context not counteraccount")
ck(class("H01",strict)=="NOT_IDENTIFIED","historical counteraccount withheld")
ck(class("D01")=="DOCUMENT_CONTENT_VERIFIED","document content not behavior")
ck(class("D10")=="HISTORICAL_REGISTER_ONLY","historical rule is not freshly verified")
ck(class("D10",strict)=="NO_ADMITTED_SOURCE","strict access exclusion")
ck(class("D13")=="ATTRIBUTED_ACCOUNT_OBSERVED"&&class("D11")=="HISTORICAL_ACCOUNT_ONLY","attribution distinction")
di<-base;di$source_policy<-"no_operator";ck(class("D04",di)=="NO_ADMITTED_SOURCE","operator omission")
di$source_policy<-"no_mentor";ck(class("A01",di)=="NO_ADMITTED_SOURCE","arithmetic follows source")
di$source_policy<-"no_critic";ck(class("H05",di)=="NOT_IDENTIFIED","critic omission")
di$source_policy<-"no_external";ck(class("T02",di)=="INSUFFICIENT_REPORT_PATTERN","both perspectives required")
di$source_policy<-"no_operator";ck(class("T02",di)=="INSUFFICIENT_REPORT_PATTERN","both perspectives required other side")
di<-strict;ck(class("T01",di)=="INSUFFICIENT_REPORT_PATTERN","conservative cluster threshold")
di$dependency<-"named_producers";ck(class("T01",di)=="SCOPED_REPORT_PATTERN","named producers distinct")
di$dependency<-"conservative";di$min_clusters<-1;ck(class("T01",di)=="SCOPED_REPORT_PATTERN","cluster threshold sensitivity")
x<-sel("T01");x<-x[1,];ck(m12_classify(a$claims[a$claims$id=="T01",],x,base)$status=="INSUFFICIENT_REPORT_PATTERN","two named producers required")
ck(class("T02",strict)=="SCOPED_REPORT_PATTERN","cross-perspective scoped pattern")
ck(class("X01")=="INFERENCE_NOT_LICENSED","inference not fact contradiction")
ck(class("A01")=="CONDITIONAL_ARITHMETIC","arithmetic conditional")
ck(class("S01")=="CONDITIONAL_WITNESS","paired existence witness")
x<-sel("S01");x$observed[2]<-0;ck(m12_classify(a$claims[a$claims$id=="S01",],x,base)$status=="NO_WITNESS_IN_RETAINED_SEARCH","conjunctive witness requirement")
ck(class("S04")=="CONDITIONAL_COUNTEREXAMPLE"&&class("S05")=="CONDITIONAL_COUNTEREXAMPLE","finite counterexample")
di<-base;di$search<-"reference";ck(class("S04",di)=="NOT_FALSIFIED_IN_RETAINED_SEARCH","zero counterexamples not proof")
di$search<-"reference_adaptive";ck(class("S04",di)=="CONDITIONAL_COUNTEREXAMPLE","adaptive witness admitted")
di$source_policy<-"no_model";ck(class("S04",di)=="NO_ELIGIBLE_MODEL_EVIDENCE","model omission")
ck(class("S10")=="NO_WITNESS_IN_RETAINED_SEARCH","zero existence witness not impossibility")
xx<-sel("S04");xx$eligible[]<-0;xx$observed[]<-0;ck(m12_classify(a$claims[a$claims$id=="S04",],xx,base)$status=="NO_ELIGIBLE_MODEL_EVIDENCE","no eligible separate from zero witness")
ck(!m12_classify(a$claims[a$claims$id=="H01",],sel("H01"),base)$actual_target_identified,"no promotion")
b<-c(1200,300,370,90,440,390);s<-m12_belman(b);f<-function(t,k)s[s$tolerance==t&s$metric==k,]
ck(nrow(s)==18&&all(f(0,"snapshot_all")$allocations==1),"count partition design")
ck(abs(f(0,"snapshot_all")$lower-.25)<1e-12&&abs(f(0,"snapshot_interview_stage")$lower-300/390)<1e-12,"distinct denominators")
ck(abs(f(0,"snapshot_excluding_ongoing")$lower-300/830)<1e-12,"not studying denominator")
ck(abs(f(0,"eventual_no_dropout_reentry")$upper-760/1200)<1e-12,"dropout assumption")
ck(f(0,"eventual_all_eligible")$upper==1&&f(0,"eventual_no_additional_offers")$upper==.25,"eventual bounds")
ck(f(10,"snapshot_all")$lower<.25&&f(10,"snapshot_all")$upper>.25&&f(5,"snapshot_all")$allocations==7521,"integer count perturbation")
r<-m12_rounding(c(ANTON_REVIEW_COUNT=6160),c(SURVEY_YES=2822));ck(nrow(r)==8&&r$numerator[1]==32&&identical(as.integer(r$denominator[-1]),4260:4266),"conditional rounding")
# Complete design once per source test; semantic mutants use the targeted earlier gates.
if(!length(args)){
 z<-m12_adjudicate(a);p<-m12_sensitivity(a,z);x<-m12_publish_rows(a,p$baseline,p$strict);g<-m12_release()
 ck(nrow(z)==8400&&all(!z$actual_target_identified),"no modeled target promotion full grid")
 ck(nrow(p$paired_sensitivity)==1350&&nrow(p$source_deletion)==350&&all(p$paired_sensitivity$changed<=p$paired_sensitivity$pairs),"full factorial matched comparison")
 ck(all(x$disposition[x$scope=="target"]=="DRAFT_EVIDENCE_GAP_ONLY")&&all(!x$publication_authorized),"public scope firewall")
 ck(all(x$disposition[x$claim_id%in%c("A01","A02","D10","D11","D12","D13","D14","D15","X04","X07")]=="HOLD_OR_REWRITE"),"historical and private material withheld")
 ck(any(g$blocking&g$status!="PASS"),"release not authorized")
}else{
 b0<-data.frame(claim_id=a$claims$id,status=vapply(a$claims$id,class,character(1)));s0<-data.frame(claim_id=a$claims$id,status=vapply(a$claims$id,function(k)class(k,strict),character(1)))
 x<-m12_publish_rows(a,b0,s0);g<-m12_release()
 ck(all(x$disposition[x$scope=="target"]=="DRAFT_EVIDENCE_GAP_ONLY")&&all(!x$publication_authorized),"public scope firewall")
 ck(all(x$disposition[x$claim_id%in%c("A01","A02","D10","D11","D12","D13","D14","D15","X04","X07")]=="HOLD_OR_REWRITE"),"historical and private material withheld")
 ck(any(g$blocking&g$status!="PASS"),"release not authorized")
}
cat("PASS:",n,"M12 scoped adjudication, sensitivity, arithmetic and release assertions\n")
