# M13: internal red-team review; independently checked conditional mathematics.
M13_MARK<-"INTERNAL_RED_TEAM_REPORT_CANDIDATE_PUBLICATION_HELD"
M13_M12_FILES<-c("PUBLIC-DRAFT.md","SUMMARY.txt","adjudication.csv","baseline.csv","claim_sensitivity.csv","claims.csv","design.csv","estimands.csv","evidence.csv","hypotheses.csv","input_receipt.csv","links.csv","mentor_count_sensitivity.csv","paired_sensitivity.csv","publication_disposition.csv","release_gates.csv","rounding.csv","source_deletion.csv","strict.csv","transitions.csv")
M13_PUBLIC_LOCK<-c("39935606b5432c0aba59aa62890d7684","84396e1902c07cf185d00eed1f4e035d")
m13_assert<-function(x,msg)if(!isTRUE(x))stop("M13 invariant: ",msg,call.=FALSE)
m13_read<-function(p)read.csv(p,stringsAsFactors=FALSE,check.names=FALSE,na.strings=c("","NA"))
m13_key<-function(d,k=names(d))do.call(paste,c(unname(d[k]),sep="|"))
m13_eq<-function(x,y,tol=1e-10)length(x)==length(y)&&identical(as.vector(is.na(x)),as.vector(is.na(y)))&&all(abs(x-y)<=tol*pmax(1,abs(x),abs(y)),na.rm=TRUE)
m13_receipt<-function(root,rel,base){
 p<-file.path(root,rel);m13_assert(all(file.exists(p))&&!any(dir.exists(p)),"required input exists")
 data.frame(file=rel,bytes=as.numeric(file.info(p)$size),md5=unname(tools::md5sum(p)),base,interpretation="byte_identity_not_authentication")
}
m13_config<-function(root="."){
 files<-c("data/m13-public-claims.csv","data/m13-public-sources.csv")
 m13_assert(identical(unname(tools::md5sum(file.path(root,files))),M13_PUBLIC_LOCK),"reviewed public wording byte lock")
 review<-m13_read(file.path(root,"data/m13-review.csv"));p<-m13_read(file.path(root,files[1]));s<-m13_read(file.path(root,files[2]))
 ids<-c(sprintf("H%02d",1:12),sprintf("D%02d",1:15),"T01","T02",sprintf("X%02d",1:8),sprintf("A%02d",1:3),sprintf("S%02d",1:10))
 main<-c(sprintf("D%02d",1:8),"T02","X01","X02","X03","X05","X06","X08","A03")
 app<-sprintf("S%02d",1:10)
 a<-ifelse(ids%in%main,"main",ifelse(ids%in%app,"appendix",ifelse(grepl("^H",ids),"gap","hold")))
 m13_assert(identical(review$claim_id,ids)&&identical(review$action,a)&&!anyNA(review),"exact review disposition scope")
 m13_assert(identical(p$id,c(main,app))&&!anyNA(p[c("id","text","limitation")])&&identical(s$id,c(sprintf("P%02d",1:7),sprintf("M%02d",1:3)))&&!anyNA(s)&&all(grepl("^https://",s$url)),"exact public claim and source allowlist")
 sources<-strsplit(ifelse(is.na(p$sources),"",p$sources),"|",fixed=TRUE)
 m13_assert(all(vapply(sources,function(x)all(x%in%s$id),logical(1)))&&all(is.na(p$sources[p$id%in%c("X08",app)])),"public source linkage")
 list(review=review,public=p,sources=s)
}
m13_admit<-function(root=".",prior="."){
 cfg<-m13_config(root);rec<-m13_receipt(prior,paste0("results-m12/",M13_M12_FILES),"prior")
 read12<-function(x)m13_read(file.path(prior,"results-m12",paste0(x,".csv")))
 m13_assert(readLines(file.path(prior,"results-m12/SUMMARY.txt"))[1]=="DRAFT_ONLY_EMPIRICAL_TARGETS_UNIDENTIFIED","M12 withheld marker")
 prev<-read12("input_receipt")
 m13_assert(nrow(prev)==120&&!anyNA(prev[c("file","bytes","md5","base")])&&!anyDuplicated(m13_key(prev,c("base","file")))&&all(prev$base%in%c("prior","source"))&&all(grepl("^results[-a-z0-9]*/[A-Za-z0-9._-]+$",prev$file[prev$base=="prior"]))&&all(grepl("^data/[A-Za-z0-9._-]+[.]csv$",prev$file[prev$base=="source"])),"M12 receipt schema")
 # Validate every actual inherited source and prior output, no arbitrary path traversal.
 j<-prev$base=="prior";old<-rbind(m13_receipt(prior,prev$file[j],"prior"),m13_receipt(root,prev$file[!j],"source"))
 old<-old[match(m13_key(prev,c("base","file")),m13_key(old,c("base","file"))),]
 m13_assert(identical(old$md5,prev$md5)&&m13_eq(old$bytes,prev$bytes),"M12 inherited byte correspondence")
 rec<-rbind(rec,old,m13_receipt(root,c("data/m13-review.csv","data/m13-public-claims.csv","data/m13-public-sources.csv"),"source"))
 m13_assert(nrow(rec)==143&&!anyDuplicated(m13_key(rec,c("base","file"))),"receipt coverage")
 C<-read12("claims");D<-read12("design");Z<-read12("adjudication");P<-read12("publication_disposition")
 E<-read12("estimands");H<-read12("hypotheses")
 # No copying prior private prose into public content; only identity, scope and measured statuses consumed.
 m13_assert(identical(C$id,cfg$review$claim_id)&&identical(C$id,P$claim_id)&&identical(C$scope,P$scope)&&identical(C$id,m13_read(file.path(root,"data/m12-claims.csv"))$id)&&all(!P$publication_authorized),"inherited claim identities and no release")
 m13_assert(identical(E,m13_read(file.path(root,"data/m11-estimands.csv")))&&nrow(E)==15&&all(E$status=="NOT_IDENTIFIED")&&identical(H,m13_read(file.path(root,"data/m11-hypotheses.csv"))),"no inherited empirical promotion")
 m13_assert(nrow(D)==168&&!anyDuplicated(D$design_id)&&nrow(Z)==8400&&!anyDuplicated(m13_key(Z,c("design_id","claim_id")))&&setequal(Z$design_id,D$design_id)&&setequal(Z$claim_id,C$id)&&all(!Z$actual_target_identified)&&all(Z$scope==C$scope[match(Z$claim_id,C$id)])&&all(Z$status[Z$scope=="target"]%in%c("NOT_IDENTIFIED","CONTESTED_ACCOUNTS_NOT_IDENTIFIED")),"M12 full design and target guard")
 strict<-D$design_id[D$source_policy=="all"&D$access=="current_only"&D$dependency=="conservative"&D$min_clusters==2&D$search=="full"];base<-D$design_id[D$source_policy=="all"&D$access=="include_carried"&D$dependency=="named_producers"&D$min_clusters==1&D$search=="full"]
 m13_assert(length(strict)==1&&length(base)==1&&identical(Z$status[Z$design_id==strict],P$strict)&&identical(Z$status[Z$design_id==base],P$baseline),"prior strict and baseline correspondence")
 m13_assert(all(!P$publication_authorized)&&any(read12("release_gates")$blocking),"prior release held")
 # Direct anchor and predecessor grid checks, using actual outputs already qualified.
 obs<-m13_read(file.path(prior,"results-m11/evidence.csv"));v<-setNames(obs$value,obs$id)
 m13_assert(identical(unname(v[c("SURVEY_YES","SURVEY_RATE","SURVEY_N_MIN","HH_EMP_N","HH_ANY","CASE_COUNT","CASE_MEDIAN","HABR_REGULAR","HABR_DOC")]),c(2822,.662,4200,200,.65,2602,290000,.64,.31)),"fixed reported anchors")
 rr<-read12("rounding");m13_assert(identical(as.integer(rr$denominator[rr$anchor=="reported_survey"]),4260:4266),"same-item rounding correspondence")
 sv<-m13_read(file.path(prior,"results-m11/survey_selection.csv"));f<-m13_read(file.path(prior,"results-m11/firm_incidence.csv"))
 m13_assert(nrow(sv)==441&&nrow(f)==72,"M11 original sensitivity coverage")
 # Numeric appendix references independently checked against actual M11 summaries.
 h<-m13_read(file.path(prior,"results-m11/model_hulls.csv"));facts<-m13_read(file.path(prior,"results-m11/model_facts.csv"));adv<-m13_read(file.path(prior,"results-m11/adversarial_status.csv"))
 hv<-function(model,domain,metric,fields){x<-h[h$model==model&h$domain==domain&h$metric==metric,];m13_assert(nrow(x)==1,"one model hull");as.numeric(x[1,fields])}
 fv<-function(model,domain,metric){x<-facts[facts$model==model&facts$domain==domain&facts$metric==metric,];m13_assert(nrow(x)==1,"one model fact");c(x$count,x$eligible)}
 cv<-function(t,domain){x<-adv[adv$target==t&adv$domain==domain,];m13_assert(nrow(x)==1,"one model search");x$counterexamples}
 m13_assert(m13_eq(hv("M3","paid_cell_means","light_enrolled",c("positive","defined")),c(192,192))&&m13_eq(hv("M3","paid_cell_means","placements","negative"),162)&&m13_eq(hv("M4","delay_cell_means","funding_gap",c("positive","zero","defined")),c(26,166,192))&&m13_eq(hv("M5","all_missingness_matched_seeds","expensive_minus_cheap_contribution",c("negative","defined")),c(61,1920))&&m13_eq(c(cv("F1","adaptive"),cv("F1","stress"),cv("F2","adaptive"),cv("F2","stress")),c(5,46,5,44))&&all(vapply(c("reference_scan","systematic"),function(k)cv("F1",k)==0&&cv("F2",k)==0,logical(1)))&&m13_eq(hv("M9","p01","employer_nonwage_cost_excess",c("positive","defined")),c(6216,6360))&&m13_eq(hv("M9","p01","outside_hire_loss","negative"),1092)&&m13_eq(hv("M10","baseline_adaptive_active","cost_excess",c("negative","defined")),c(34,6216))&&m13_eq(fv("M10","baseline_adaptive","distinct_active_endpoints"),c(32,6216))&&m13_eq(fv("M10","temporary_skills","persistent_pulse"),c(0,59)),"public appendix actual model witnesses")
 list(cfg=cfg,receipt=rec,claims=C[c("id","scope")],design=D,decisions=Z,strict=strict,baseline=base,estimands=E,hypotheses=H,v=v,sv=sv,firm=f)
}
m13_survey<-function(v){
 n<-4200:5000;n<-n[2822*2000>=1323*n&2822*2000<1325*n];m13_assert(identical(n,4260:4266)&&v[["SURVEY_YES"]]==2822,"conditional exact rounding")
 d<-expand.grid(denominator=n,gamma=c(1,1.5,2,3,5,10,0),se_min=c(1,.95,.8),sp_min=c(1,.95,.8),coverage=c(0,.25,.5,.75,.9,1),KEEP.OUT.ATTRS=FALSE)
 d$reported<-v[["SURVEY_YES"]]/d$denominator
 d$q_lo<-pmax(0,(d$reported-(1-d$sp_min))/d$sp_min);d$q_hi<-pmin(1,d$reported/d$se_min)
 g<-ifelse(d$gamma==0,1,d$gamma)
 d$frame_lo<-ifelse(d$gamma==0,0,d$q_lo/(d$q_lo+g*(1-d$q_lo)))
 d$frame_hi<-ifelse(d$gamma==0,1,d$q_hi/(d$q_hi+(1-d$q_hi)/g))
 d$lower<-d$coverage*d$frame_lo;d$upper<-pmin(1,d$coverage*d$frame_hi+(1-d$coverage))
 d$width<-d$upper-d$lower;d$majority_lower<-d$lower>.5
 d$minimum_coverage_boundary<-ifelse(d$frame_lo>0,.5/d$frame_lo,NA_real_)
 d$gamma_majority_boundary<-ifelse(d$coverage>.5,d$q_lo*(2*d$coverage-1)/(1-d$q_lo),NA_real_)
 d$interpretation<-"CONDITIONAL_FRAME_AND_SELECTION_CLOSURE_NOT_ESTIMATE"
 m13_assert(nrow(d)==2646&&all(d$lower>=0&d$upper<=1+1e-12&d$lower<=d$upper),"survey stress domain")
 d
}
m13_survey_worlds<-function(v){
 d<-expand.grid(denominator=4260:4266,frame_prevalence=c(.25,.75),KEEP.OUT.ATTRS=FALSE)
 d$reported<-v[["SURVEY_YES"]]/d$denominator;d$overall_response<-.25
 d$response_if_yes<-d$overall_response*d$reported/d$frame_prevalence
 d$response_if_no<-d$overall_response*(1-d$reported)/(1-d$frame_prevalence)
 d$R<-d$response_if_yes/d$response_if_no
 d$implied_response<-d$frame_prevalence*d$response_if_yes+(1-d$frame_prevalence)*d$response_if_no
 d$implied_reported<-d$frame_prevalence*d$response_if_yes/d$implied_response
 m13_assert(all(d$response_if_yes<=1&d$response_if_no<=1&d$response_if_yes>0&d$response_if_no>0)&&m13_eq(d$implied_response,d$overall_response)&&m13_eq(d$implied_reported,d$reported),"observationally equivalent survey worlds")
 d$interpretation<-"CONSTRUCTED_PROBABILITY_WORLDS_NOT_ACTUAL_RESPONSE_RATES";d
}
m13_firm<-function(v){
 n<-as.integer(v[["HH_EMP_N"]]);k<-0:n;k<-k[k*1000>=645*n&k*1000<655*n];m13_assert(identical(k,129:130),"conditional firm rounding")
 d<-expand.grid(firms_positive=k,reviews_per_firm=c(5,20,100,500),sensitivity=c(.25,.5,1),fp=c(0,.002,.01),dependence=c("iid","arbitrary_equal_marginal"),KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE)
 d$firms<-n;d$encounter<-d$firms_positive/n;d$iid_report<--expm1(log1p(-d$encounter)/d$reviews_per_firm)
 iid<-d$dependence=="iid"
 d$raw_report_lo<-ifelse(iid,d$iid_report,d$encounter/d$reviews_per_firm)
 d$raw_report_hi<-ifelse(iid,d$iid_report,d$encounter)
 lo<-pmax(d$raw_report_lo,d$fp);hi<-pmin(d$raw_report_hi,d$sensitivity);d$feasible<-lo<=hi
 d$report_lo<-ifelse(d$feasible,lo,NA_real_);d$report_hi<-ifelse(d$feasible,hi,NA_real_)
 d$lower<-(d$report_lo-d$fp)/(d$sensitivity-d$fp);d$upper<-(d$report_hi-d$fp)/(d$sensitivity-d$fp)
 d$all_weight_lo<-ifelse(!iid&d$feasible,(d$report_lo-d$encounter/d$reviews_per_firm)/(d$encounter-d$encounter/d$reviews_per_firm),NA_real_)
 d$all_weight_hi<-ifelse(!iid&d$feasible,(d$report_hi-d$encounter/d$reviews_per_firm)/(d$encounter-d$encounter/d$reviews_per_firm),NA_real_)
 m13_assert(nrow(d)==144&&all(d$lower>=0&d$upper<=1&d$lower<=d$upper,na.rm=TRUE)&&all(d$all_weight_lo>= -1e-12&d$all_weight_hi<=1+1e-12,na.rm=TRUE),"firm feasibility and dependence witnesses")
 d$interpretation<-"HYPOTHETICAL_EQUAL_REPORT_MARGINALS_NOT_APPLICANT_PREVALENCE";d
}
m13_causal<-function(v){
 K<-v[["CASE_COUNT"]];m13_assert(K==2602,"source case anchor")
 d<-expand.grid(enrollment=c(3000,5000,10000,20000),capture_min=c(0,.5,.8,1),endpoint=c("minimum","maximum"),untreated_y=c(0L,1L),KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE)
 d$captured<-K
 cap<-ifelse(d$capture_min==0,d$enrollment,pmin(d$enrollment,floor(K/ifelse(d$capture_min==0,1,d$capture_min))))
 d$treated_successes<-ifelse(d$endpoint=="minimum",K,cap)
 d$treated_failures<-d$enrollment-d$treated_successes;d$unreported_successes<-d$treated_successes-K;d$capture_rate<-K/d$treated_successes
 d$n11<-d$treated_successes*d$untreated_y;d$n10<-d$treated_successes*(1-d$untreated_y);d$n01<-d$treated_failures*d$untreated_y;d$n00<-d$treated_failures*(1-d$untreated_y)
 d$treated_rate<-d$treated_successes/d$enrollment;d$ATT<-(d$n10-d$n01)/d$enrollment
 m13_assert(nrow(d)==64&&all(rowSums(d[c("n11","n10","n01","n00")])==d$enrollment&d$n11+d$n10==d$treated_successes&d$capture_rate>=d$capture_min&d$unreported_successes>=0),"joint potential outcome and capture accounting")
 d$interpretation<-"CONSTRUCTED_TREATED_COHORT_WORLDS_NOT_CAUSAL_ESTIMATES";d
}
m13_check_upstream<-function(a,s,f){
 x<-s[s$coverage==1,];u<-a$sv;k<-c("denominator","gamma","se_min","sp_min")
 j<-match(m13_key(x,k),m13_key(u,k))
 m13_assert(!anyNA(j)&&!anyDuplicated(j)&&m13_eq(x$frame_lo,u$lower[j])&&m13_eq(x$frame_hi,u$upper[j]),"M11 survey subdomain correspondence")
 x<-f[f$dependence=="iid",];u<-a$firm;k<-c("firms_positive","reviews_per_firm","sensitivity","fp");j<-match(m13_key(x,k),m13_key(u,k))
 m13_assert(!anyNA(j)&&!anyDuplicated(j)&&identical(x$feasible,u$feasible[j])&&m13_eq(x$lower,u$implied_p[j])&&m13_eq(x$upper,u$implied_p[j]),"M11 iid subdomain correspondence")
 invisible(TRUE)
}
m13_survey_hulls<-function(s){
 a<-list()
 for(g in unique(s$gamma))for(c in unique(s$coverage))for(err in c(1,.8)){
  z<-s[s$gamma==g&s$coverage==c&s$se_min==err&s$sp_min==err,]
  a[[length(a)+1]]<-data.frame(gamma=g,coverage=c,se_sp_min=err,rows=nrow(z),lower=min(z$lower),upper=max(z$upper),majority_robust=all(z$majority_lower))
 }
 do.call(rbind,a)
}
m13_firm_hulls<-function(f){
 a<-list()
 for(n in unique(f$reviews_per_firm))for(d in unique(f$dependence)){
  z<-f[f$reviews_per_firm==n&f$dependence==d,]
  a[[length(a)+1]]<-data.frame(reviews_per_firm=n,dependence=d,rows=nrow(z),feasible=sum(z$feasible),lower=min(z$lower,na.rm=TRUE),upper=max(z$upper,na.rm=TRUE))
 }
 do.call(rbind,a)
}
m13_policy<-function(){
 c("full_method_appendix","no_synthetic_appendix","cautious_source_only")
}
m13_dispose<-function(review,decisions){
 # Only identity, scope and adjudication status consumed from predecessor. No prior text travels.
 j<-match(decisions$claim_id,review$claim_id);m13_assert(!anyNA(j),"review claim correspondence")
 base<-review$action[j];s<-decisions$status;scope<-decisions$scope
 mainok<-(scope=="document"&s=="DOCUMENT_CONTENT_VERIFIED")|(scope=="inference"&s=="INFERENCE_NOT_LICENSED")|(scope=="arithmetic"&s=="CONDITIONAL_ARITHMETIC")|(scope=="pattern"&s=="SCOPED_REPORT_PATTERN")
 appok<-(scope=="model_exists"&s%in%c("CONDITIONAL_WITNESS","NO_WITNESS_IN_RETAINED_SEARCH"))|(scope=="model_universal"&s=="CONDITIONAL_COUNTEREXAMPLE")
 rows<-lapply(m13_policy(),function(p){
  disposition<-rep("HOLD_OR_REWRITE",length(j));disposition[base=="gap"]<-"EVIDENCE_GAP_ONLY"
  disposition[base=="main"&mainok&!(p=="cautious_source_only"&scope=="pattern")]<-"MAIN_DRAFT"
  disposition[base=="appendix"&appok&p=="full_method_appendix"]<-"METHOD_APPENDIX"
  data.frame(design_id=decisions$design_id,policy=p,claim_id=decisions$claim_id,scope,prior_status=s,disposition,actual_target_identified=FALSE,publication_authorized=FALSE)
 })
 z<-do.call(rbind,rows);rownames(z)<-NULL;m13_assert(nrow(z)==3L*nrow(decisions)&&all(!z$actual_target_identified&!z$publication_authorized),"draft policy never grants release");z
}
m13_draft_sensitivity<-function(a,z){
 profile<-z[z$design_id==a$strict&z$policy=="full_method_appendix",]
 c<-a$cfg$review
 x<-do.call(rbind,lapply(c$claim_id,function(k){w<-z[z$claim_id==k,];b<-profile$disposition[profile$claim_id==k];data.frame(claim_id=k,strict_full=b,designs=nrow(w),same_as_strict=sum(w$disposition==b),main=sum(w$disposition=="MAIN_DRAFT"),appendix=sum(w$disposition=="METHOD_APPENDIX"),gap=sum(w$disposition=="EVIDENCE_GAP_ONLY"),held=sum(w$disposition=="HOLD_OR_REWRITE"))}))
 # Compare draft policies holding all M12 assumptions fixed.
 pairs<-do.call(rbind,lapply(combn(m13_policy(),2,simplify=FALSE),function(k){
  l<-z[z$policy==k[1],];h<-z[z$policy==k[2],];j<-match(m13_key(l,c("design_id","claim_id")),m13_key(h,c("design_id","claim_id")))
  m13_assert(!anyNA(j),"paired policy identity")
  ch<-l$disposition!=h$disposition[j];data.frame(from=k[1],to=k[2],pairs=nrow(l),changed=sum(ch),never_authorized=TRUE)
 }))
 list(profile=profile,claim_sensitivity=x,policy_pairs=pairs)
}
m13_release<-function(){
 data.frame(gate=c("internal_adversarial_review","local_executable_receipt","public_source_archive","independent_methods_review","independent_subject_translation_and_attribution","author_funding_competing_interest_disclosure","factual_response_opportunity","disclosure_jurisdiction_appropriate_review","operator_publication_authority"),
 status=c("INTERNAL_DRAFT_ONLY","REQUIRES_EXTERNAL_RECEIPT",rep("PENDING",7)),blocking=c(FALSE,rep(TRUE,8)),detail=c("Same research assistant; not independent human reviewer","Separate qualification receipt; runner cannot attest it","Dated attributable snapshots with hashes and context","Independent qualified reviewer with conflicts declared","Check source semantics, translations, speaker and claim alignment","Anonymity does not establish absence of conflicts; obtain truthful disclosure","Invite and log factual corrections from relevant parties; no contact performed","Review final public material without private identifiers; no legal determination","Explicit authority for exact report revision; no publication performed"))
}
m13_format<-function(x)formatC(100*x,digits=2,format="f")
m13_render<-function(path,cfg,profile,sur,world,firm,causal,gates){
 m13_assert(all(!profile$publication_authorized)&&any(gates$blocking),"report release held")
 p<-cfg$public;src<-cfg$sources
 # Use only independently curated, locked public-language register. Never source predecessor prose.
 content<-function(ids){
  lines<-character()
  for(id in ids){j<-match(id,p$id);m13_assert(!is.na(j),"approved report claim")
   r<-p[j,];refs<-if(is.na(r$sources))""else paste0(" (",paste(strsplit(r$sources,"|",fixed=TRUE)[[1]],collapse=", "),")")
   lines<-c(lines,paste0("- **",id,".** ",r$text,refs," ",r$limitation))
  }
  lines
 }
 main<-profile$claim_id[profile$disposition=="MAIN_DRAFT"];app<-profile$claim_id[profile$disposition=="METHOD_APPENDIX"]
 # Exact full-profile report scope is a release candidate template, not freely filterable text.
 m13_assert(identical(main,c(sprintf("D%02d",1:8),"T02","X01","X02","X03","X05","X06","X08","A03"))&&identical(app,sprintf("S%02d",1:10)),"report profile exact scope")
 f<-function(g,c){d<-sur[sur$gamma==g&sur$coverage==c&sur$se_min==1&sur$sp_min==1,];paste0(m13_format(min(d$lower)),"% to ",m13_format(max(d$upper)),"%")}
 # Values calculated, not copied from stakeholder prose.
 i<-firm$firms_positive==130&firm$reviews_per_firm==100&firm$sensitivity==1&firm$fp==0;fi<-firm[i&firm$dependence=="iid",];fd<-firm[i&firm$dependence=="arbitrary_equal_marginal",]
 w<-world[world$denominator==4263,];co<-causal[causal$enrollment==5000&causal$capture_min==1&causal$endpoint=="minimum",]
 lines<-c("# What the public evidence can and cannot tell us about the IT mentoring marketplace",
 "", "**DISCLOSURE-REVIEW CANDIDATE | 2026-12-27 | NOT AUTHORIZED FOR RELEASE**","",
 "## Abstract","",
 "This exploratory document examines public claims about a Russian IT career-mentoring marketplace, selection processes and employer-side reporting. It distinguishes published statements, conditional mathematical implications and finite-model counterexamples. The material does not identify actual platform placement, realized fees, the prevalence of false claims or reviews, or the causal effect on employers or truthful candidates. The central result is nonidentification: more than one underlying outcome process can generate the same displayed aggregate. The research is AI-assisted; internal adversarial review and independent executable checks are not independent human peer review. No participant-level records or direct experimentation were collected.","",
 "## 1. Scope and methods","",
 "The starting case is 2R. We distinguish learner-facing commercial transparency from employer-facing accuracy of experience claims. We do not assign moral classes or labels to actual individuals. We study published aggregate source content and transparent conditional models, not a representative observational cohort. The protocol is exploratory after exposure to the controversy, not externally preregistered. We used the AAPOR disclosure standards and STROBE checklist as methodological prompts (M01, M02), without claiming compliance or survey certification. The review process recognizes COPE's emphasis on relevant competence and conflicts (M03); no independent reviewer has signed this draft.","",
 "Public source pages were inspected on the stated date; archives and underlying records were not independently authenticated. Survey recruitment, inclusion probabilities, item denominators, missing outcomes and adjudication ground truth are not known. Employer reports use organization-level units and distinct definitions. We therefore do not pool them, calculate a design-based sampling error, or use their rates to fit the market model. The same source can make multiple statements without providing independent corroboration.","",
 "## 2. What the sources establish at the level of published content","",
 content(main[main%in%c(sprintf("D%02d",1:8),"T02")]),"",
 "## 3. Identification limits and adversarial numerical checks","",
 content(main[main%in%c("X01","X02","X03","X05","X06","X08","A03")]),"",
 "### 3.1 Survey response and population reach","",
 "Assume the 2,822 affirmative count and rounded 66.2% share an item denominator. Consider a hypothetical reachable target frame, accurate reporting, and a response risk ratio bounded symmetrically by gamma. Gamma=1 assumes equal response probabilities; higher values allow differential participation. If the reachable frame covers fraction c of the target, leave the rest completely unrestricted. These are identification intervals conditional on deliberately chosen assumptions, not confidence intervals.",
 "",
 "| Selection ratio bound | Reachable coverage | Conditional target interval |","|---:|---:|---:|",
 paste0("| 1 | 100% | ",f(1,1)," |"),
 paste0("| 1 | 75% | ",f(1,.75)," |"),
 paste0("| 2 | 100% | ",f(2,1)," |"),
 paste0("| 2 | 75% | ",f(2,.75)," |"),
 paste0("| Unrestricted | Unknown (zero coverage allowed) | ",f(0,0)," |"),"",
 paste0("An explicit counterexample at a compatible denominator of 4,263: in two hypothetical common-frame worlds true prevalence is 25% or 75%, truthful responses and an assumed overall response rate of 25% in both. The response probability among affirmative/negative people is ",
 m13_format(w$response_if_yes[w$frame_prevalence==.25]),"%/",m13_format(w$response_if_no[w$frame_prevalence==.25]),"% in the first world and ",
 m13_format(w$response_if_yes[w$frame_prevalence==.75]),"%/",m13_format(w$response_if_no[w$frame_prevalence==.75]),"% in the second. Both yield the same respondent affirmative fraction. The response rate and worlds are constructed, not observed. Unknown classification accuracy widens bounds further. Without establishing the actual target frame or selection mechanism, actual prevalence remains unidentified."),"",
 "### 3.2 Employer encounters and dependence","",
 "Under the conditional HH same-item whole-percent rounding and equal 100 exposures per firm, take the published 65% encounter rate and perfect per-exposure reporting. If reports are independent, their marginal rate solves 1-(1-r)^100=0.65. With arbitrary dependence and equal marginal rates, a positive firm can have exactly one uniformly placed report or all exposures reported. These constructions attain r=0.65/100 and r=0.65 respectively. Intermediate mixtures also fit exactly.","",
 paste0("The iid result is ",m13_format(fi$lower),"%; arbitrary dependence permits ",m13_format(fd$lower),"% to ",m13_format(fd$upper),"%. The extreme worlds are mathematical witnesses, not the actual behavior of firms. The full stress crosses exposure count, reported firm incidence, reporting sensitivity, false positives and dependence. Real exposure heterogeneity, selection, different meanings of a discrepancy, and repeat applicants further obstruct transport. No true individual applicant prevalence follows."),"",
 "### 3.3 Selected success cases and causal attribution","",
 paste0("Take the displayed 2,602 case count only as a hypothetical numerator of unique verified successes within 5,000 treated entrants, with complete capture. Both constructed worlds have ",m13_format(co$treated_rate[1]),"% treated success and identical observed outcomes. In one, all would have succeeded without mentoring; in the other, none would. The treated-cohort causal effect can be ",m13_format(min(co$ATT))," to +",m13_format(max(co$ATT))," percentage points under those extreme assumptions. Neither the denominator, capture, success event nor counterfactual is established for the marketplace. The construction proves why selected offers do not identify value added, not that any extreme is likely."),"",
 "## 4. What remains unresolved","",
 "The study cannot establish actual mentorship economics, placement or probation outcomes across a complete enrollment cohort, commercial deception toward students, review fabrication or publication bias magnitude, moderation fairness conditional on spend, learning quality, actual employer-facing claims, causal employer costs or displacement, or actual credential-inflation equilibria. The inability to identify these quantities does not prove that the allegations are false, nor that the marketplace is harmless. It prevents quantification and person-level conclusions from available evidence.","",
 "## 5. What would change the conclusion","",
 "Publish dated aggregate cohort denominators with distinct offers, accepted offers, employment starts, follow-up, withdrawals and missing outcomes. Disclose survey recruitment, item denominators, question wording, response mechanisms and verification. Publish aggregate realised receipts, fees, refunds and complaints, with clear publication and adjudication definitions; obtain an independent audit where feasible. For employers, distinguish organization encounters from unique applicants and applications, skills, accuracy, cost and retention, keeping records aggregate. A credible causal design is required before claiming effect sizes. Prospective data collection and external review are separate from this report.","",
 "## 6. Limitations, competing interests and release status","",
 "The research used available public statements and previously qualified internal model outputs; the source list is bounded, not a systematic review. The anonymous working authorship must not be interpreted as an independently verified absence of funding or competing interests: those disclosures remain outstanding. Historical inaccessible accounts and private transcript excerpts are excluded from this candidate. No stakeholder was contacted and no independent human peer reviewer has approved it. It is not a legal conclusion and must not be used to assign wrongdoing or make individual hiring decisions. Before release, preserve sources, obtain independent methods and subject review, validate attribution and translation, disclose relevant interests, provide a factual-response opportunity, conduct disclosure review, and obtain explicit authority for this exact revision.","",
 "## Appendix A. Conditional structural-model counterexamples (not empirical findings)","",
 "Earlier finite designs explored incentive, liquidity, ranking and employer information mechanisms under specified assumptions. The following are conditional matched records, not sampled people or real-market frequencies. The older W taxonomy is not equivalent to the revised relational taxonomy; M9 fixed outside cohort and M10 endogenous novice group are distinct. Failure to find a counterexample cannot establish a universal theorem.","",
 content(app),"",
 "## Public source locators","",
 paste0("- ",src$id,": ",src$label," - ",src$url," (",src$locator,"; accessed 2026-12-27)."),
 "","**End of disclosure-review candidate. No publication authorization.**")
 # No user identity, private paths, transcripts, or source account links permitted.
 m13_assert(!any(grepl("libfile_|T_ANTON|T_CRIT|belman-otvet|gomafia[.]co|/Volumes/|@go_president|t[.]me/",lines)),"public candidate excludes private or unnecessary source locators")
 writeLines(lines,path,useBytes=TRUE)
}
m13_run<-function(root=".",prior=".",out="results-m13"){
 a<-m13_admit(root,prior);m13_assert(!dir.exists(out)||!length(list.files(out,all.files=TRUE,no..=TRUE)),"output destination must be empty")
 s<-m13_survey(a$v);w<-m13_survey_worlds(a$v);f<-m13_firm(a$v);co<-m13_causal(a$v);m13_check_upstream(a,s,f)
 z<-m13_dispose(a$cfg$review,a$decisions);m13_assert(nrow(z)==25200,"complete 25200 draft decisions")
 d<-m13_draft_sensitivity(a,z);g<-m13_release()
 m13_assert(nrow(d$profile)==50&&all(!d$profile$publication_authorized)&&any(g$blocking&g$status!="PASS"),"publication withheld in every design")
 dir.create(out,recursive=TRUE,showWarnings=FALSE);write<-function(x,n)write.csv(x,file.path(out,paste0(n,".csv")),row.names=FALSE,na="")
 write(a$cfg$review,"review");write(a$cfg$public,"public_claims");write(a$cfg$sources,"public_sources");write(a$receipt,"input_receipt");write(a$estimands,"estimands");write(a$hypotheses,"hypotheses")
 write(s,"survey_coverage");write(m13_survey_hulls(s),"survey_hulls");write(w,"survey_equivalence");write(f,"firm_dependence");write(m13_firm_hulls(f),"firm_hulls");write(co,"causal_equivalence")
 write(z,"draft_sensitivity");for(k in names(d))write(d[[k]],k);write(g,"release_gates")
 m13_render(file.path(out,"PUBLIC-REPORT.md"),a$cfg,d$profile,s,w,f,co,g)
 writeLines(c(M13_MARK,paste("Reviewed claims",nrow(a$cfg$review)),paste("Survey rows",nrow(s)),paste("Survey world witnesses",nrow(w)),paste("Firm rows",nrow(f)),paste("Causal world witnesses",nrow(co)),paste("Draft decisions",nrow(z)),paste("Main candidate statements",sum(d$profile$disposition=="MAIN_DRAFT")),paste("Conditional appendix statements",sum(d$profile$disposition=="METHOD_APPENDIX")),paste("Actual target estimands unidentified",nrow(a$estimands)),paste("Input receipts",nrow(a$receipt)),paste("R:",R.version.string),"No external independent human review, actual cohort estimate, or publication."),file.path(out,"SUMMARY.txt"))
 cat("Completed M13 internal adversarial review and disclosure-review report candidate\n")
}
