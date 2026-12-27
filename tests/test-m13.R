args<-commandArgs(TRUE);source(if(length(args))args[1]else"R/m13.R",encoding="UTF-8")
n<-0L;ck<-function(x,label){if(!isTRUE(x))stop("FAIL M13: ",label,call.=FALSE);n<<-n+1L}
a<-m13_config(".");v<-c(SURVEY_YES=2822,HH_EMP_N=200,CASE_COUNT=2602)
ck(nrow(a$review)==50&&nrow(a$public)==26&&nrow(a$sources)==10,"review scope and source identity")
s<-m13_survey(v);ck(nrow(s)==2646&&!anyDuplicated(m13_key(s,c("denominator","gamma","se_min","sp_min","coverage"))),"survey tensor")
ck(all(s$lower[s$coverage==0]==0&s$upper[s$coverage==0]==1),"unknown coverage closure")
ck(all(s$lower[s$gamma==0]==0&abs(s$upper[s$gamma==0]-1)<1e-12),"unrestricted selection closure")
r<-s[s$denominator==4263&s$gamma==1&s$coverage==1&s$se_min==1&s$sp_min==1,]
ck(m13_eq(c(r$lower,r$upper),rep(2822/4263,2)),"perfect same frame")
r<-s[s$denominator==4263&s$gamma==1&s$coverage==.75&s$se_min==1&s$sp_min==1,]
ck(m13_eq(c(r$lower,r$upper),c(.75*2822/4263,.75*2822/4263+.25))&&!r$majority_lower,"coverage overturns majority")
r<-s[s$denominator==4263&s$gamma==2&s$coverage==1&s$se_min==1&s$sp_min==1,]
p<-2822/4263;ck(m13_eq(r$lower,p/(p+2*(1-p)))&&m13_eq(r$upper,p/(p+(1-p)/2))&&!r$majority_lower,"selection orientation")
r<-s[s$denominator==4263&s$gamma==1&s$coverage==1&s$se_min==.8&s$sp_min==.8,]
ck(m13_eq(c(r$lower,r$upper),c((p-.2)/.8,p/.8)),"classification range")
ck(all(s$majority_lower==(s$lower>.5))&&all(is.na(s$minimum_coverage_boundary[s$frame_lo==0])),"majority tipping closure")
r<-s[s$denominator==4263&s$gamma==1&s$coverage==.9&s$se_min==1&s$sp_min==1,]
ck(m13_eq(r$minimum_coverage_boundary,.5/p)&&m13_eq(r$gamma_majority_boundary,p*.8/(1-p)),"two tipping boundaries")
w<-m13_survey_worlds(v);ck(nrow(w)==14&&all(w$overall_response==.25)&&all(w$implied_reported==w$reported|abs(w$implied_reported-w$reported)<1e-12),"survey observational equivalence")
ck(setequal(w$frame_prevalence,c(.25,.75))&&all(w$R[w$frame_prevalence==.25]>1)&&all(w$R[w$frame_prevalence==.75]<1),"opposite majority witnesses")
ck(m13_eq(w$response_if_yes,w$overall_response*w$reported/w$frame_prevalence)&&m13_eq(w$response_if_no,w$overall_response*(1-w$reported)/(1-w$frame_prevalence)),"response witness arithmetic")
f<-m13_firm(v);ck(nrow(f)==144&&!anyDuplicated(m13_key(f,c("firms_positive","reviews_per_firm","sensitivity","fp","dependence"))),"firm tensor")
j<-f$firms_positive==130&f$reviews_per_firm==100&f$sensitivity==1&f$fp==0
ii<-f[j&f$dependence=="iid",];dd<-f[j&f$dependence!="iid",]
ck(m13_eq(ii$lower,1-.35^(1/100))&&m13_eq(ii$lower,ii$upper),"iid marginal")
ck(m13_eq(c(dd$lower,dd$upper),c(.0065,.65)),"arbitrary dependence interval")
ck(m13_eq(c(dd$all_weight_lo,dd$all_weight_hi),c(0,1)),"extreme dependence witness")
j<-f$firms_positive==130&f$reviews_per_firm==100&f$sensitivity==.25&f$fp==.01&f$dependence!="iid";x<-f[j,]
ck(m13_eq(c(x$report_lo,x$report_hi),c(.01,.25))&&m13_eq(c(x$lower,x$upper),c(0,1)),"error model intersection")
ck(m13_eq(x$report_hi,.65/100+x$all_weight_hi*(.65-.65/100)),"mixture forward witness")
ck(any(!f$feasible)&all(is.na(f$lower[!f$feasible])),"incompatible scenarios not clipped")
co<-m13_causal(v);ck(nrow(co)==64&&!anyDuplicated(m13_key(co,c("enrollment","capture_min","endpoint","untreated_y"))),"causal tensor")
j<-co$enrollment==5000&co$capture_min==1&co$endpoint=="minimum";x<-co[j,]
ck(m13_eq(x$treated_successes,rep(2602,2))&&m13_eq(x$ATT,c(.5204,-.4796)),"observationally equivalent opposite ATT")
ck(all(co$n11+co$n10==co$treated_successes&co$n11+co$n01==co$untreated_y*co$enrollment),"joint potential outcome counts")
j<-co$enrollment==5000&co$capture_min==.8&co$endpoint=="maximum";ck(all(co$treated_successes[j]==3252&co$capture_rate[j]>=.8),"integer capture endpoint")
ck(all(co$treated_successes[co$capture_min==0&co$endpoint=="maximum"]==co$enrollment[co$capture_min==0&co$endpoint=="maximum"]),"unrestricted capture endpoint")
# Fixtures with complete scopes, some deliberately blocked decisions. No upstream files needed for unit suite.
c<-a$review
scope<-c(rep("target",12),rep("document",10),rep("attributed",5),rep("pattern",2),rep("inference",8),rep("arithmetic",3),"model_exists","model_exists",rep("model_universal",3),"model_exists",rep("model_universal",2),rep("model_exists",2))
status<-ifelse(scope=="target","NOT_IDENTIFIED",ifelse(scope=="document","DOCUMENT_CONTENT_VERIFIED",ifelse(scope=="attributed","ATTRIBUTED_ACCOUNT_OBSERVED",ifelse(scope=="pattern","SCOPED_REPORT_PATTERN",ifelse(scope=="inference","INFERENCE_NOT_LICENSED",ifelse(scope=="arithmetic","CONDITIONAL_ARITHMETIC",ifelse(scope=="model_universal","CONDITIONAL_COUNTEREXAMPLE","CONDITIONAL_WITNESS")))))))
status[c$claim_id=="S10"]<-"NO_WITNESS_IN_RETAINED_SEARCH"
prior<-data.frame(design_id="D_test",claim_id=c$claim_id,scope,status)
z<-m13_dispose(c,prior);a1<-z[z$policy=="full_method_appendix",];a2<-z[z$policy=="no_synthetic_appendix",];a3<-z[z$policy=="cautious_source_only",]
ck(nrow(z)==150&&all(!z$publication_authorized&!z$actual_target_identified),"no release or target promotion")
ck(all(a1$disposition[a1$scope=="target"]=="EVIDENCE_GAP_ONLY"),"gap only")
ck(sum(a1$disposition=="MAIN_DRAFT")==16&&sum(a1$disposition=="METHOD_APPENDIX")==10,"full profile")
ck(all(a1$disposition[a1$claim_id%in%c("D09","D10","D11","D12","D13","D14","D15","A01","A02","T01","X04","X07")]=="HOLD_OR_REWRITE"),"private and unnecessary identification withheld")
ck(sum(a2$disposition=="METHOD_APPENDIX")==0&&sum(a3$disposition=="METHOD_APPENDIX")==0,"appendix exclusion")
ck(a3$disposition[a3$claim_id=="T02"]=="HOLD_OR_REWRITE","cautious pattern scope")
prior$status[prior$claim_id=="D04"]<-"NO_ADMITTED_SOURCE";prior$status[prior$claim_id=="S04"]<-"NOT_FALSIFIED_IN_RETAINED_SEARCH"
zz<-m13_dispose(c,prior);ck(all(zz$disposition[zz$claim_id=="D04"]=="HOLD_OR_REWRITE"),"missing document source")
ck(all(zz$disposition[zz$claim_id=="S04"]=="HOLD_OR_REWRITE"),"failed counterexample search not affirmative")
g<-m13_release();ck(nrow(g)==9&&sum(g$blocking)==8&&all(g$status[g$blocking]!="PASS"),"publication remains blocked")
p<-tempfile();m13_render(p,a,a1,s,w,f,co,g);text<-readLines(p,warn=FALSE);unlink(p)
ck(any(grepl("NOT AUTHORIZED FOR RELEASE",text,fixed=TRUE))&&any(grepl("not independent human peer review",text,fixed=TRUE)),"no false peer review claim")
ck(sum(grepl("^- \\*\\*[A-Z][0-9][0-9][.]\\*\\*",text))==26,"exact article claim projection")
ck(!any(grepl("libfile_|T_ANTON|T_CRIT|gomafia[.]co|belman-otvet|/Volumes/",text)),"private source projection")
ck(any(grepl("0.65% to 65.00%",text,fixed=TRUE))&&any(grepl("-47.96 to +52.04",text,fixed=TRUE)),"numeric report witness correspondence")
cat("PASS:",n,"M13 adversarial review, mathematical and disclosure assertions\n")
