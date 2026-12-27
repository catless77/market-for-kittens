# M12: deterministic, non-compensatory adjudication of scoped propositions.
M12_STATUS<-"DRAFT_ONLY_EMPIRICAL_TARGETS_UNIDENTIFIED"
M12_FILES<-c("SUMMARY.txt","adversarial_status.csv","axes.csv","case_capture.csv","empirical_hulls.csv","empirical_sensitivity.csv","estimands.csv","evidence.csv","firm_incidence.csv","hypotheses.csv","model_facts.csv","model_hulls.csv","outcome_missingness.csv","policy_robustness.csv","review_selection.csv","source_exclusion.csv","study_missingness.csv","survey_selection.csv","upstream_receipt.csv")
m12_assert<-function(x,msg)if(!isTRUE(x))stop("M12 invariant: ",msg,call.=FALSE)
m12_read<-function(p)read.csv(p,stringsAsFactors=FALSE,check.names=FALSE,na.strings=c("","NA"))
m12_key<-function(d,k)do.call(paste,c(unname(d[k]),sep="|"))
m12_near<-function(x,y)length(x)==length(y)&&all(is.finite(x)&is.finite(y)&abs(x-y)<=1e-10*pmax(1,abs(x),abs(y)))
m12_receipt<-function(root,paths){
 p<-file.path(root,paths);m12_assert(all(file.exists(p))&&!any(dir.exists(p)),"required input exists")
 data.frame(file=paths,bytes=as.numeric(file.info(p)$size),md5=unname(tools::md5sum(p)),interpretation="byte_identity_not_authentication")
}
m12_design<-function(){
 d<-expand.grid(source_policy=c("all","no_critic","no_operator","no_mentor","no_external","no_model","no_interested"),
 access=c("include_carried","current_only"),dependency=c("named_producers","conservative"),min_clusters=c(1L,2L),
 search=c("reference","reference_adaptive","full"),stringsAsFactors=FALSE,KEEP.OUT.ATTRS=FALSE)
 d$design_id<-sprintf("D%03d",seq_len(nrow(d)));d[c("design_id",setdiff(names(d),"design_id"))]
}
m12_config<-function(root){
 c<-m12_read(file.path(root,"data/m12-claims.csv"));e<-m12_read(file.path(root,"data/m12-evidence.csv"));l<-m12_read(file.path(root,"data/m12-links.csv"))
 ids<-c(sprintf("H%02d",1:12),sprintf("D%02d",1:15),"T01","T02",sprintf("X%02d",1:8),sprintf("A%02d",1:3),sprintf("S%02d",1:10))
 scopes<-c(rep("target",12),rep("document",10),rep("attributed",5),rep("pattern",2),rep("inference",8),rep("arithmetic",3),"model_exists","model_exists",rep("model_universal",3),"model_exists",rep("model_universal",2),rep("model_exists",2))
 m12_assert(identical(c$id,ids)&&identical(c$scope,scopes)&&all(c$hypothesis%in%ids[1:12])&&!anyNA(c),"frozen claim identities and scopes")
 m12_assert(nrow(e)==59&&!anyDuplicated(e$id)&&!anyNA(e[c("id","family","producer","access","kind","locator","statement","limitation","domain")])&&all(e$family%in%c("critic","operator","mentor","external","model"))&&all(e$access%in%c("inspected","carried","executed"))&&all(e$kind%in%c("allegation","context","document","account","model"))&&all(e$domain%in%c("any","reference","directed","stress")),"evidence schema")
 m12_assert(all(e$producer[e$family!="external"]==e$family[e$family!="external"])&&setequal(e$producer[e$family=="external"],c("hh","habr"))&&all((e$family=="model")==(e$kind=="model"))&&all((e$access=="executed")==(e$family=="model"))&&all(e$domain[e$family!="model"]=="any"),"dependency and model guard")
 # Freeze literal producer provenance of every source ID; no accidental re-clustering.
 fam<-ifelse(grepl("^CR",e$id),"critic",ifelse(grepl("^OP",e$id),"operator",ifelse(grepl("^B_",e$id)|e$id=="PUB_TARIFF","mentor",ifelse(e$id%in%c("PUB_HH","PUB_HABR"),"external",ifelse(grepl("^M[0-9]",e$id),"model","operator")))))
 m12_assert(all(e$family==fam)&&all(e$producer[match(c("PUB_HH","PUB_HABR"),e$id)]==c("hh","habr")),"frozen source producer identity")
 carried<-c("PUB_RULE","B_CONDUCT","B_POSTPAY","B_VERIFY","B_STRUCTURE","B_DURATION","B_RETENTION","B_COUNT",paste0("CR",c(2,4,7,8)),paste0("OP",1:7))
 m12_assert(setequal(e$id[e$access=="carried"],carried),"historical access guard")
 m12_assert(nrow(l)==101&&!anyNA(l)&&!anyDuplicated(m12_key(l,c("claim_id","evidence_id","role")))&&all(l$claim_id%in%c$id)&all(l$evidence_id%in%e$id)&&setequal(l$claim_id,c$id),"closed claim-evidence graph")
 scope<-c$scope[match(l$claim_id,c$id)];ee<-e[match(l$evidence_id,e$id),]
 allowed<-list(target=c("allegation","context","counteraccount","mechanism"),document="content",attributed="content",pattern="content",inference="scope_defect",arithmetic="anchor",model_exists="witness",model_universal="counterwitness")
 m12_assert(all(mapply(function(s,r)r%in%allowed[[s]],scope,l$role))&&all(ee$kind[l$role=="allegation"]%in%c("allegation","account"))&&all(ee$kind[l$role=="counteraccount"]=="account")&&all(ee$kind[l$role%in%c("mechanism","witness","counterwitness")]=="model")&&all(ee$kind[scope%in%c("document","pattern")]=="document")&&all(ee$kind[scope=="attributed"]=="account"),"role and scope firewall")
 m12_assert(all(ee$family[scope=="pattern"]%in%c("operator","external"))&&all(ee$family[scope%in%c("inference","arithmetic")]!="model")&&all(!is.na(ee$expected[l$role=="anchor"])),"typed source anchors")
 # A typed generic edge is insufficient: each non-target proposition must have its exact source/witness set.
 expected<-c(setNames(c("PUB_AD","PUB_V","PUB_CODE","PUB_STATS","PUB_ADV","PUB_SURV","PUB_HH","PUB_HABR","PUB_TARIFF","PUB_RULE","B_POSTPAY","B_STRUCTURE","OP_REV","OP_P","CR_FLAGS"),sprintf("D%02d",1:15)),
   T01="PUB_HH|PUB_HABR",T02="PUB_SURV|PUB_HABR|PUB_HH",
   X01="PUB_STATS",X02="PUB_SURV",X03="PUB_HH|PUB_HABR",X04="CR_FLAGS",X05="PUB_V|PUB_RULE",X06="PUB_ADV",X07="OP_REV",X08="PUB_TARIFF",
   A01="B_COUNT",A02="OP_REV",A03="PUB_SURV",S01="M3_POS|M3_NEG",S02="M4_DELAY",S03="M5_NEG",
   S04=paste0("M8_",c("reference_scan","systematic","adaptive","boundary","challenge","stress"),"_F1",collapse="|"),
   S05=paste0("M8_",c("reference_scan","systematic","adaptive","boundary","challenge","stress"),"_F2",collapse="|"),
   S06="M9_COST",S07="M9_OUTREV",S08="M10_CREV",S09="M10_MULTI",S10="M10_PULSE")
 m12_assert(all(vapply(names(expected),function(id){z<-l$evidence_id[l$claim_id==id];v<-strsplit(expected[[id]],"|",fixed=TRUE)[[1]];length(z)==length(v)&&setequal(z,v)},logical(1))),"exact scoped claim source correspondence")
 list(claims=c,evidence=e,links=l,design=m12_design())
}
m12_admit<-function(root=".",prior="."){
 cfg<-m12_config(root);rec<-m12_receipt(prior,paste0("results-m11/",M12_FILES));r<-function(f)m12_read(file.path(prior,"results-m11",paste0(f,".csv")))
 m12_assert(grepl("^CONDITIONAL_IDENTIFICATION_STRESS_NOT_POPULATION_ESTIMATE$",readLines(file.path(prior,"results-m11/SUMMARY.txt"))[1]),"M11 conditional marker")
 up<-r("upstream_receipt")
 m12_assert(nrow(up)==90&&!anyNA(up[c("file","bytes","md5")])&&!anyDuplicated(up$file)&&all(grepl("^results[-a-z0-9]*/[A-Za-z0-9._-]+$",up$file)),"M11 receipt schema")
 # Exact predecessor chain; these are identity checks, not source authentication.
 old<-m12_receipt(prior,up$file);m12_assert(identical(old$md5,up$md5)&&m12_near(old$bytes,up$bytes),"M11 upstream byte correspondence")
 sup<-c("data/m3-stakeholder-evidence.csv","data/m3-stakeholder-context.csv","data/m3-advertised-tariffs.csv","data/observations.csv","data/claims.csv","data/m11-estimands.csv","data/m11-hypotheses.csv","data/m11-observations.csv","data/m12-claims.csv","data/m12-evidence.csv","data/m12-links.csv")
 rec<-rbind(rec,old,m12_receipt(root,sup));rec$base<-c(rep("prior",nrow(old)+length(M12_FILES)),rep("source",length(sup)))
 for(k in c("estimands","hypotheses","observations")){
  f<-if(k=="observations")"evidence"else k;m12_assert(identical(r(f),m12_read(file.path(root,paste0("data/m11-",k,".csv")))),paste("M11",k,"snapshot"))
 }
 est<-r("estimands");hyp<-r("hypotheses");m12_assert(identical(est$id,sprintf("E%02d",1:15))&&all(est$status=="NOT_IDENTIFIED")&&identical(hyp$hypothesis_id,sprintf("H%02d",1:12))&&identical(hyp$status[1:9],m12_read(file.path(root,"data/claims.csv"))$status),"no predecessor empirical promotion")
 m0<-m12_read(file.path(root,"data/observations.csv"));m3<-m12_read(file.path(root,"data/m3-stakeholder-evidence.csv"));m3c<-m12_read(file.path(root,"data/m3-stakeholder-context.csv"))
 z<-setNames(m3$value,m3$claim_id);b<-z[c("B_ENROL","B_OFFER","B_ONGOING","B_NO_OFFER","B_DROPOUT","B_SEARCH")]
 a<-setNames(m0$value,m0$obs_id);v<-setNames(r("evidence")$value,r("evidence")$id)
 m12_assert(m12_near(unname(b),c(1200,300,370,90,440,390))&&identical(unname(a[c("ANTON_REVIEW_COUNT","ANTON_NEG_SHARE","ANTON_P_LOW","ANTON_P_HIGH","CRIT_REVIEW_FLAG","CRIT_REVIEW_STRUCTURE")]),c(6160,.0052,.15,.2,.7,.94))&&identical(unname(v[c("SURVEY_YES","SURVEY_RATE","SURVEY_N_MIN","CASE_COUNT","CASE_MEDIAN","HH_EMP_N","HH_ANY","HABR_REGULAR","HABR_DOC")]),c(2822,.662,4200,2602,290000,200,.65,.64,.31)),"fixed source arithmetic anchors")
 for(i in seq_len(nrow(m3c))){j<-match(m3c$claim_id[i],cfg$evidence$id);m12_assert(!is.na(j)&&cfg$evidence$statement[j]==m3c$statement[i]&&cfg$evidence$limitation[j]==m3c$qualification[i],"rebuttal context continuity")}
 t<-m12_read(file.path(root,"data/m3-advertised-tariffs.csv"));m12_assert(any(t$upfront_rub>0&t$rate_each_salary>0&t$number_salaries>0),"advertised hybrid tariff")
 # Resolve typed witnesses from actual M11 artifacts; retain witness identifiers and eligible counts separately by bank.
 tables<-list("m11/evidence"=r("evidence"),"m11/model_hulls"=r("model_hulls"),"m11/model_facts"=r("model_facts"),"m11/adversarial_status"=r("adversarial_status"),m0=m0,m3=m3)
 keys<-list("m11/evidence"="id","m11/model_hulls"=c("model","domain","metric"),"m11/model_facts"=c("model","domain","metric"),"m11/adversarial_status"=c("domain","target"),m0="obs_id",m3="claim_id")
 e<-cfg$evidence;e$observed<-NA_real_;e$eligible<-NA_real_;e$witness_id<-NA_character_
 for(i in which(!is.na(e$artifact))){
  k<-e$artifact[i];m12_assert(k%in%names(tables)&&e$relation[i]=="eq","witness table allowlist");x<-tables[[k]]
  j<-which(m12_key(x,keys[[k]])==e$key[i]);m12_assert(length(j)==1&&e$field[i]%in%names(x),"exact artifact row and field")
  value<-x[[e$field[i]]][j];m12_assert(m12_near(value,as.numeric(e$expected[i])),"witness value correspondence")
  e$observed[i]<-value
  if(e$kind[i]=="model"){
   if(k=="m11/model_hulls"){e$eligible[i]<-x$defined[j];e$witness_id[i]<-if(e$field[i]=="negative")x$lo_id[j]else x$hi_id[j]}
   if(k=="m11/model_facts"){e$eligible[i]<-x$eligible[j];e$witness_id[i]<-paste(e$key[i],"aggregate_criterion",sep="|")}
   if(k=="m11/adversarial_status"){e$eligible[i]<-x$eligible[j];e$witness_id[i]<-if(value>0)paste(x$scenario[j],x$policy[j],sep="@")else NA_character_
    m12_assert((value>0)==(x$status[j]=="COUNTEREXAMPLE_FOUND")&&(e$eligible[i]>0||x$status[j]=="NO_ELIGIBLE_TESTED_SCENARIO"),"M8 search disposition")}
   m12_assert(is.finite(e$eligible[i])&&value>=0&&value<=e$eligible[i]&&(value==0||!is.na(e$witness_id[i])),"witness eligibility")
  }
 }
 m12_assert(all(!is.na(e$observed[e$kind=="model"])),"all model links executed")
 # Cross-check M11 output-derived survey round denominator support.
 sv<-r("survey_selection");m12_assert(identical(sort(unique(sv$denominator)),4260:4266)&&nrow(sv)==441,"M11 rounding correspondence")
 cfg$evidence<-e
 list(cfg=cfg,receipt=rec,estimands=est,hypotheses=hyp,b=b,a=a,v=v)
}
m12_active<-function(e,d){
 omit<-switch(d$source_policy,all=character(),no_critic="critic",no_operator="operator",no_mentor="mentor",no_external="external",no_model="model",no_interested=c("critic","operator","mentor"),stop("unknown policy"))
 keep<-!e$family%in%omit
 if(d$access=="current_only")keep<-keep&e$access!="carried"
 if(d$search=="reference")keep<-keep&e$domain%in%c("any","reference")
 if(d$search=="reference_adaptive")keep<-keep&e$domain%in%c("any","reference","directed")
 keep
}
m12_cluster<-function(e,dependency){
 if(dependency=="named_producers")return(e$producer)
 ifelse(e$family%in%c("operator","mentor"),"platform_ecosystem",ifelse(e$family=="external","external_employers",e$producer))
}
m12_classify<-function(c,e,d){
 # e contains only active linked rows, with role. Never sum banks or treat report count as probability.
 roles<-e$role;clusters<-length(unique(m12_cluster(e[roles=="content",,drop=FALSE],d$dependency)))
 wit<-roles%in%c("witness","counterwitness");positive<-sum(wit&!is.na(e$observed)&e$observed>0);eligible<-sum(wit&!is.na(e$eligible)&e$eligible>0)
 status<-switch(c$scope,
 target=if(any(roles=="allegation")&&any(roles=="counteraccount"))"CONTESTED_ACCOUNTS_NOT_IDENTIFIED"else"NOT_IDENTIFIED",
 document=if(any(roles=="content"&e$access=="inspected"))"DOCUMENT_CONTENT_VERIFIED"else if(any(roles=="content"))"HISTORICAL_REGISTER_ONLY"else"NO_ADMITTED_SOURCE",
 attributed=if(any(roles=="content"&e$access=="inspected"))"ATTRIBUTED_ACCOUNT_OBSERVED"else if(any(roles=="content"))"HISTORICAL_ACCOUNT_ONLY"else"NO_ADMITTED_SOURCE",
 pattern=if(clusters>=d$min_clusters&&(c$id!="T01"||length(unique(e$producer))>=2)&&(c$id!="T02"||all(c("operator","external")%in%e$family)))"SCOPED_REPORT_PATTERN"else if(length(roles))"INSUFFICIENT_REPORT_PATTERN"else"NO_ADMITTED_SOURCE",
 inference=if(any(roles=="scope_defect"))"INFERENCE_NOT_LICENSED"else"NO_ADMITTED_SOURCE",
 arithmetic=if(any(roles=="anchor"))"CONDITIONAL_ARITHMETIC"else"NO_ADMITTED_SOURCE",
 model_exists=if(positive>0&&(c$id!="S01"||positive==2))"CONDITIONAL_WITNESS"else if(eligible>0)"NO_WITNESS_IN_RETAINED_SEARCH"else"NO_ELIGIBLE_MODEL_EVIDENCE",
 model_universal=if(positive>0)"CONDITIONAL_COUNTEREXAMPLE"else if(eligible>0)"NOT_FALSIFIED_IN_RETAINED_SEARCH"else"NO_ELIGIBLE_MODEL_EVIDENCE",
 stop("unknown scope"))
 data.frame(status,active_links=nrow(e),content_clusters=clusters,allegations=sum(roles=="allegation"),counteraccounts=sum(roles=="counteraccount"),mechanism_links=sum(roles=="mechanism"),positive_witness_links=positive,eligible_search_links=eligible,actual_target_identified=FALSE)
}
m12_adjudicate<-function(cfg){
 c<-cfg$claims;e<-cfg$evidence;d<-cfg$design;l<-cfg$links
 # Attach each unique evidence row to its typed relation and pre-split by claim.
 x<-cbind(l,e[match(l$evidence_id,e$id),setdiff(names(e),"id"),drop=FALSE]);sp<-split(x,x$claim_id)
 rows<-vector("list",nrow(d))
 for(i in seq_len(nrow(d))){
  di<-d[i,];active<-e$id[m12_active(e,di)]
  rows[[i]]<-do.call(rbind,lapply(seq_len(nrow(c)),function(j){
   xx<-sp[[c$id[j]]];xx<-xx[xx$evidence_id%in%active,,drop=FALSE]
   cbind(design_id=di$design_id,claim_id=c$id[j],scope=c$scope[j],m12_classify(c[j,],xx,di))
  }))
 }
 out<-do.call(rbind,rows);rownames(out)<-NULL;m12_assert(nrow(out)==8400&&!anyDuplicated(m12_key(out,c("design_id","claim_id")))&&!any(out$actual_target_identified),"balanced adjudication design")
 out
}
m12_profiles<-function(d){
 i<-which(d$source_policy=="all"&d$access=="include_carried"&d$dependency=="named_producers"&d$min_clusters==1&d$search=="full")
 j<-which(d$source_policy=="all"&d$access=="current_only"&d$dependency=="conservative"&d$min_clusters==2&d$search=="full")
 m12_assert(length(i)==1&&length(j)==1,"profile identity");c(baseline=d$design_id[i],strict=d$design_id[j])
}
m12_sensitivity<-function(cfg,z){
 d<-cfg$design;profile<-m12_profiles(d);base<-z[z$design_id==profile[1],];strict<-z[z$design_id==profile[2],]
 byclaim<-split(z,z$claim_id)
 ranges<-do.call(rbind,lapply(byclaim,function(x){
  b<-x$status[x$design_id==profile[1]];t<-x$status[x$design_id==profile[2]]
  data.frame(claim_id=x$claim_id[1],baseline=b,strict=t,designs=nrow(x),same_as_baseline=sum(x$status==b),distinct_statuses=length(unique(x$status)),statuses=paste(sort(unique(x$status),method="radix"),collapse="|"))
 }))
 # All unordered pairs of levels matched on every other design axis.
 axes<-setdiff(names(d),"design_id");status<-matrix(z$status,nrow=nrow(cfg$claims),ncol=nrow(d),dimnames=list(cfg$claims$id,d$design_id))
 effects<-list();trans<-list()
 for(axis in axes){
  vals<-unique(d[[axis]]);groups<-split(seq_len(nrow(d)),m12_key(d,setdiff(axes,axis)))
  for(comb in combn(vals,2,simplify=FALSE)){
   i<-vapply(groups,function(k)k[d[[axis]][k]==comb[1]],integer(1));j<-vapply(groups,function(k)k[d[[axis]][k]==comb[2]],integer(1))
   left<-status[,i,drop=FALSE];right<-status[,j,drop=FALSE];diff<-rowSums(left!=right)
   effects[[length(effects)+1]]<-data.frame(axis,low=as.character(comb[1]),high=as.character(comb[2]),claim_id=rownames(status),pairs=length(i),changed=as.integer(diff))
   t<-as.data.frame(table(from=as.vector(left),to=as.vector(right)),stringsAsFactors=FALSE);t<-t[t$Freq>0,];t<-t[order(t$from,t$to,method="radix"),]
   trans[[length(trans)+1]]<-cbind(axis,low=as.character(comb[1]),high=as.character(comb[2]),t)
  }
 }
 om<-d[d$access=="include_carried"&d$dependency=="named_producers"&d$min_clusters==1&d$search=="full",]
 deletion<-do.call(rbind,lapply(seq_len(nrow(om)),function(i){
  x<-z[z$design_id==om$design_id[i],];data.frame(source_policy=om$source_policy[i],claim_id=x$claim_id,baseline=base$status,retained=x$status,changed=x$status!=base$status)
 }))
 list(claim_sensitivity=ranges,paired_sensitivity=do.call(rbind,effects),transitions=do.call(rbind,trans),source_deletion=deletion,baseline=base,strict=strict)
}
m12_belman<-function(b){
 # Exhaustive integer allocation under declared tolerance and aligned partition.
 k<-unname(b);names(k)<-c("n","offer","ongoing","no_offer","dropout","search")
 ans<-list()
 for(t in c(0L,5L,10L)){
  w<-expand.grid(offer=(k["offer"]-t):(k["offer"]+t),ongoing=(k["ongoing"]-t):(k["ongoing"]+t),no_offer=(k["no_offer"]-t):(k["no_offer"]+t),dropout=(k["dropout"]-t):(k["dropout"]+t),KEEP.OUT.ATTRS=FALSE)
  w$n<-rowSums(w);w$search<-w$offer+w$no_offer
  w<-w[abs(w$n-k["n"])<=t&abs(w$search-k["search"])<=t,]
  m12_assert(nrow(w)>0&&all(w$n>0&w$search>0&w$n>w$ongoing),"conditional count allocation feasible")
  f<-w$offer/w$n;fs<-w$offer/w$search;fn<-w$offer/(w$n-w$ongoing);pending<-(w$offer+w$ongoing+w$no_offer)/w$n
  ids<-m12_key(w,c("n","offer","ongoing","no_offer","dropout","search"))
  for(n in c("snapshot_all","snapshot_interview_stage","snapshot_excluding_ongoing","eventual_no_additional_offers","eventual_no_dropout_reentry","eventual_all_eligible")){
   low<-switch(n,snapshot_interview_stage=fs,snapshot_excluding_ongoing=fn,f)
   high<-switch(n,eventual_no_dropout_reentry=pending,eventual_all_eligible=rep(1,length(f)),low)
   ans[[length(ans)+1]]<-data.frame(tolerance=t,metric=n,allocations=nrow(w),lower=min(low),upper=max(high),lower_id=ids[which.min(low)],upper_id=ids[which.max(high)],interpretation="CONDITIONAL_UNVERIFIED_SNAPSHOT_NOT_COHORT_ESTIMATE")
  }
 }
 do.call(rbind,ans)
}
m12_rounding<-function(a,v){
 n<-a[["ANTON_REVIEW_COUNT"]];x<-0:n;x<-x[x*20000>=103*n&x*20000<105*n]
 ns<-4200:5000;ns<-ns[v[["SURVEY_YES"]]*2000>=1323*ns&v[["SURVEY_YES"]]*2000<1325*ns]
 m12_assert(identical(x,32L)&&identical(ns,4260:4266),"conditional exact rounding witnesses")
 rbind(data.frame(anchor="reported_reviews",compatible=x,denominator=n,numerator=x,fraction=x/n),data.frame(anchor="reported_survey",compatible=ns,denominator=ns,numerator=v[["SURVEY_YES"]],fraction=v[["SURVEY_YES"]]/ns))
}
m12_release<-function(){
 data.frame(gate=c("source_statement_and_scope_ledger","local_executable_qualification","archived_public_source_snapshots","independent_transcript_translation_and_attribution","independent_scientific_review","disclosure_and_jurisdiction_appropriate_review","factual_response_opportunity","operator_release_authority"),
 status=c("DRAFT_PRESENT","REQUIRES_EXTERNAL_RECEIPT","PENDING","PENDING","PENDING","PENDING","PENDING","PENDING"),
 blocking=c(FALSE,TRUE,TRUE,TRUE,TRUE,TRUE,TRUE,TRUE),detail=c("Claim, evidence, uncertainty and counteraccount register","Qualify with separate tests; runner cannot attest completion","Archive dated versions and verify excerpts","Review supplied captions against video and speakers","Independent methodological reviewer","Disclosure and publication review; no legal determination","Invite factual reply before public release; not contacted","No publication authorized by this runner"))
}
m12_publish_rows<-function(cfg,base,strict){
 # Disjoint whitelist; no transcript excerpts, inaccessible rebuttal or allegations in draft.
 c<-cfg$claims;i<-match(c$id,strict$claim_id);j<-match(c$id,base$claim_id)
 allow<-c(sprintf("D%02d",1:9),"T01","T02","X01","X02","X03","X05","X06","X08","A03",sprintf("S%02d",1:10))
 good<-strict$status[i]%in%c("DOCUMENT_CONTENT_VERIFIED","SCOPED_REPORT_PATTERN","INFERENCE_NOT_LICENSED","CONDITIONAL_ARITHMETIC","CONDITIONAL_WITNESS","CONDITIONAL_COUNTEREXAMPLE","NO_WITNESS_IN_RETAINED_SEARCH")
 # A pattern's wording must be narrowed if the two-source criterion fails.
 disposition<-ifelse(c$id%in%allow&good,"DRAFT_SCOPED_STATEMENT",ifelse(c$scope=="target","DRAFT_EVIDENCE_GAP_ONLY","HOLD_OR_REWRITE"))
 data.frame(claim_id=c$id,scope=c$scope,baseline=base$status[j],strict=strict$status[i],disposition,publication_authorized=FALSE)
}
m12_render<-function(path,cfg,pub,release){
 c<-cfg$claims;e<-cfg$evidence;l<-cfg$links
 use<-pub$claim_id[pub$disposition=="DRAFT_SCOPED_STATEMENT"]
 head<-c("# IT mentoring marketplace: evidence and limits","", "**DISCLOSURE-REVIEW DRAFT - NOT AUTHORIZED FOR RELEASE**","", "This exploratory synthesis distinguishes source statements, algebraic implications of reported counts, and finite-model witnesses. It neither attributes wrongdoing to individuals nor estimates the prevalence of deception. Public pages were inspected on 2026-12-27; the original underlying records were not audited.","","## Scoped findings")
 lines<-head
 for(id in use){
  row<-c[c$id==id,];j<-l$evidence_id[l$claim_id==id];src<-e[e$id%in%j&e$access=="inspected"&grepl("^https://",e$locator),]
  urls<-unique(sub(" \\|.*$","",src$locator));refs<-if(length(urls))paste0(" Sources: ",paste(paste0("<",urls,">"),collapse="; "),".")else if(row$scope%in%c("model_exists","model_universal"))" Reproducible finite-model results: M11/M12 witness register (not empirical)."else""
  lines<-c(lines,paste0("- **",id," - ",row$safe_statement,"** ",row$limitation,refs))
 }
 lines<-c(lines,"","## What the public evidence does not establish","",
 "Actual cohort placement, realized fees, review authenticity and satisfaction, moderation fairness, delivery quality, learner awareness, fabrication prevalence, employer causal costs, displacement and market equilibria remain unidentified. These are research questions, not established adverse findings. There are competing accounts and plausible countermechanisms; the underlying evidence is incomplete. A voluntary survey and selected success cases cannot resolve the dispute.","",
 "## Mandatory release conditions","",paste0("- ",release$gate,": ",release$status,". ",release$detail),"","No publication, contact or release authorization has occurred. The underlying private claim ledger is not a public release artifact.")
 writeLines(lines,path,useBytes=TRUE)
}
m12_run<-function(root=".",prior=".",out="results-m12"){
 a<-m12_admit(root,prior);m12_assert(!dir.exists(out)||!length(list.files(out,all.files=TRUE,no..=TRUE)),"output destination must be empty")
 cfg<-a$cfg;z<-m12_adjudicate(cfg);s<-m12_sensitivity(cfg,z);b<-m12_belman(a$b);r<-m12_rounding(a$a,a$v);gate<-m12_release();pub<-m12_publish_rows(cfg,s$baseline,s$strict)
 m12_assert(all(!pub$publication_authorized)&&any(gate$blocking&gate$status!="PASS"),"release always withheld")
 dir.create(out,recursive=TRUE,showWarnings=FALSE);w<-function(x,n)write.csv(x,file.path(out,paste0(n,".csv")),row.names=FALSE,na="")
 for(k in c("claims","evidence","links","design"))w(cfg[[k]],k)
 w(a$receipt,"input_receipt");w(a$estimands,"estimands");w(a$hypotheses,"hypotheses");w(z,"adjudication")
 for(k in names(s))w(s[[k]],k)
 w(b,"mentor_count_sensitivity");w(r,"rounding");w(gate,"release_gates");w(pub,"publication_disposition")
 m12_render(file.path(out,"PUBLIC-DRAFT.md"),cfg,pub,gate)
 writeLines(c(M12_STATUS,paste("Claims",nrow(cfg$claims)),paste("Evidence records",nrow(cfg$evidence)),paste("Typed links",nrow(cfg$links)),paste("Designs",nrow(cfg$design)),paste("Adjudication rows",nrow(z)),paste("Draft scoped statements",sum(pub$disposition=="DRAFT_SCOPED_STATEMENT")),paste("Currently unidentified target estimands",nrow(a$estimands)),paste("Input receipts",nrow(a$receipt)),paste("R:",R.version.string),"No publication authority, independently audited cohort or actual conduct classification."),file.path(out,"SUMMARY.txt"))
 cat("Completed M12 scoped evidence adjudication and publication-readiness draft\n")
}
