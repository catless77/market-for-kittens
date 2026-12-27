# M11 evidence synthesis; no empirical fit, target population imputation or conduct classification.
M11_MARK<-"CONDITIONAL_IDENTIFICATION_STRESS_NOT_POPULATION_ESTIMATE"
M11_INPUTS<-c(
"results/m0_observations.csv","results/m0_claims.csv","results/m1_review_selection.csv","results/m1_offer_coverage.csv","results/m1_tariff_break_even.csv",
"results-m2/m2_capacity_constraints.csv","results-m2/m2_capacity_summary.csv","results-m2/m2_sign_summary.csv","results-m2/m2_comparator_bounds.csv",
"results-m3/m3_runs.csv","results-m3/m3_paired_paid.csv","results-m3/m3_paired_audit.csv",
"results-m4/m4_runs.csv","results-m4/m4_paired_delay.csv","results-m4/m4_paired_adaptive.csv","results-m4/m4_paired_entry.csv","results-m4-comparators/nominal_scenarios.csv","results-m4-wave2/nominal_scenarios.csv",
"results-m5/factorial_raw.csv","results-m5/coverage.csv","results-m5/missingness_paired_contrasts.csv","results-m5/nominal_all_tariffs.csv",
"results-m6/market_bounds.csv","results-m6/universal_preference.csv","results-m6/empirical_identification.csv",
"results-m7/market_outcomes.csv","results-m7/paired_policy.csv","results-m7/identification_status.csv",
"results-m8/falsification.csv","results-m8/witness_metrics.csv","results-m8/policy_robustness.csv","results-m8/identification_status.csv",
"results-m9/scenarios.csv","results-m9/contexts.csv","results-m9/paired_metrics.rds","results-m9/effect_hulls.csv","results-m9/identification_status.csv","results-m9/policy_robustness.csv","results-m9/panel_policy_robustness.csv",
"results-m10/scenarios.csv","results-m10/contexts.csv","results-m10/parameters.csv","results-m10/worlds.csv","results-m10/trajectories.rds","results-m10/effects.csv","results-m10/equilibria.csv","results-m10/stress_pairs.csv","results-m10/hulls.csv","results-m10/policy_regret.csv",
paste0("results-m",6:10,"/m5_input_receipt.csv"),"results-m7/m6_input_receipt.csv","results-m8/m6_input_receipt.csv","results-m8/m7_input_receipt.csv")
m11_assert<-function(ok,msg)if(!isTRUE(ok))stop("M11 invariant: ",msg,call.=FALSE)
m11_eq<-m9_near
m11_read<-function(file)read.csv(file,stringsAsFactors=FALSE,check.names=FALSE,na.strings=c("","NA"))
m11_key<-function(d,k=names(d))do.call(paste,c(unname(d[k]),sep="|"))
m11_config<-function(root="."){
  o<-m11_read(file.path(root,"data/m11-observations.csv"));e<-m11_read(file.path(root,"data/m11-estimands.csv"));h<-m11_read(file.path(root,"data/m11-hypotheses.csv"));a<-m11_read(file.path(root,"config/m11-axes.csv"))
  ids<-strsplit("SURVEY_N_MIN SURVEY_YES SURVEY_RATE SURVEY_FIRST_JOB SURVEY_FILTER SURVEY_NOREVEAL SURVEY_PROB_NO_DIFFICULTY SURVEY_PROB_PASS_DIFFICULTY SURVEY_PROB_FIRED CASE_COUNT CASE_MEDIAN CASE_FIRST CASE_MONTHS HH_EMP_N HH_ANY HH_SKILLS HABR_AWARE HABR_REGULAR HABR_DOC HABR_TEST HSE_OLD_SENT HSE_YOUNG_SENT HSE_OLD_NONE HSE_OLD_INV HSE_OLD_NO HSE_YOUNG_NONE HSE_YOUNG_INV HSE_YOUNG_NO"," ",fixed=TRUE)[[1]]
  m11_assert(identical(o$id,ids)&&!anyNA(o[setdiff(names(o),"denominator")])&&all(is.finite(o$value)&o$value>=0)&&all(o$value[o$unit=="fraction_printed"]<=1)&&all(grepl("^https://",o$source_url)),"observation register identity and domain")
  roles<-setNames(rep("context_only",length(ids)),ids)
  roles[c("SURVEY_N_MIN","SURVEY_YES","SURVEY_RATE")]<-"conditional_rounding"
  roles[c("SURVEY_NOREVEAL","SURVEY_PROB_NO_DIFFICULTY","SURVEY_PROB_FIRED")]<-"conditional_missingness"
  roles["CASE_COUNT"]<-"conditional_case_capture";roles[c("HH_EMP_N","HH_ANY")]<-"conditional_encounter"
  roles[grepl("^HSE_",ids)]<-"finite_missingness"
  m11_assert(identical(o$role,unname(roles)),"evidence role and transport guard")
  v<-setNames(o$value,o$id)
  m11_assert(identical(as.numeric(v[c("SURVEY_N_MIN","SURVEY_YES","SURVEY_RATE","HH_EMP_N","HH_ANY","CASE_COUNT","HSE_OLD_SENT","HSE_YOUNG_SENT","HSE_OLD_NONE","HSE_OLD_INV","HSE_OLD_NO","HSE_YOUNG_NONE","HSE_YOUNG_INV","HSE_YOUNG_NO")]),c(4200,2822,.662,200,.65,2602,110,110,50,5,52,57,18,31)),"frozen transcribed arithmetic anchors")
  m11_assert(identical(e$id,sprintf("E%02d",1:15))&&all(e$status=="NOT_IDENTIFIED")&&all(e$logical_lower[e$unit=="fraction"]==0&e$logical_upper[e$unit=="fraction"]==1)&&all(e$logical_lower[e$unit=="fraction_difference"]== -1&e$logical_upper[e$unit=="fraction_difference"]==1)&&all(is.na(e$logical_lower[e$unit%in%c("RUB","category")])&is.na(e$logical_upper[e$unit%in%c("RUB","category")])),"logical target domains and no empirical promotion")
  m11_assert(identical(h$hypothesis_id,sprintf("H%02d",1:12))&&all(h$status%in%c("NOT_IDENTIFIED","MECHANISM_REPORTED_EFFECT_UNKNOWN","SELECTION_PLAUSIBLE_MAGNITUDE_UNKNOWN","DISPUTED_NOT_IDENTIFIED","SETTLEMENT_RULE_REPORTED_MAGNITUDE_UNKNOWN")),"original and extended hypothesis coverage")
  axes<-split(a$value,factor(a$axis,levels=unique(a$axis)))
  want<-list(gamma=c(1,1.5,2,3,5,10,0),se_min=c(1,.95,.8),sp_min=c(1,.95,.8),coverage=c(0,.25,.5,.75,1),reviews_per_firm=c(5,20,100,500),incident_sensitivity=c(.25,.5,1),incident_fp=c(0,.002,.01),enrollments=c(2000,3000,5000,10000,20000),valid_fraction=c(0,.5,1),capture_min=c(0,.25,.5,.8,1))
  m11_assert(identical(names(axes),names(want))&&all(vapply(names(want),function(k)identical(as.numeric(axes[[k]]),want[[k]]),logical(1))),"frozen sensitivity axes")
  list(obs=o,estimands=e,hypotheses=h,axes=axes,axis_table=a,v=v)
}
m11_receipt<-function(inroot,rel){
  p<-file.path(inroot,rel);m11_assert(all(file.exists(p))&&!any(dir.exists(p)),"required upstream input exists")
  data.frame(file=rel,bytes=as.numeric(file.info(p)$size),md5=unname(tools::md5sum(p)),interpretation="byte_identity_not_authentication")
}
m11_check_receipt<-function(inroot,receipt,dir){
  r<-m11_read(file.path(inroot,receipt));m11_assert(all(c("file","bytes","md5")%in%names(r))&&!anyNA(r[c("file","bytes","md5")])&&!anyDuplicated(r$file)&&all(grepl("^[A-Za-z0-9._-]+$",r$file)),"upstream receipt schema")
  n<-m11_receipt(inroot,file.path(dir,r$file));m11_assert(identical(r$md5,n$md5)&&m11_eq(r$bytes,n$bytes),paste("upstream receipt mismatch",receipt));n
}
m11_admit<-function(root=".",inroot="."){
  cfg<-m11_config(root);rec<-m11_receipt(inroot,M11_INPUTS)
  # Reuse M5 full source/exposure admission rather than treating prior result filenames as evidence.
  up<-m9_admit(root,file.path(inroot,"results-m5"))
  chain<-lapply(6:10,function(n)m11_check_receipt(inroot,paste0("results-m",n,"/m5_input_receipt.csv"),"results-m5"))
  chain<-c(chain,list(m11_check_receipt(inroot,"results-m7/m6_input_receipt.csv","results-m6"),m11_check_receipt(inroot,"results-m8/m6_input_receipt.csv","results-m6"),m11_check_receipt(inroot,"results-m8/m7_input_receipt.csv","results-m7")))
  rec<-rbind(rec,do.call(rbind,chain));rec<-rec[!duplicated(rec$file),];rec<-rec[order(rec$file,method="radix"),]
  read<-function(f)m11_read(file.path(inroot,f))
  m0<-read("results/m0_observations.csv");claim<-read("results/m0_claims.csv")
  m11_assert(identical(m0,m11_read(file.path(root,"data/observations.csv")))&&identical(claim,m11_read(file.path(root,"data/claims.csv"))),"M0 evidence snapshots")
  m11_assert(identical(claim$hypothesis_id,cfg$hypotheses$hypothesis_id[1:9])&&identical(claim$status,cfg$hypotheses$status[1:9]),"original hypotheses preserved")
  orig<-setNames(m0$value,m0$obs_id);m11_assert(orig[["STATS_CASES"]]==cfg$v[["CASE_COUNT"]]&&orig[["ANTON_OFFER_2026"]]==2550&&orig[["ANTON_NEG_SHARE"]]==.0052,"separate case anchors and review anchor")
  list(root=root,inroot=inroot,cfg=cfg,receipt=rec,up=up,orig=orig)
}
# Exact integer nearest-rounding intervals [lo,hi) using rational scale.
m11_denominators<-function(k,lo,hi,scale,min_n){
  a<-max(min_n,floor(k*scale/hi));b<-floor(k*scale/lo);if(a>b)return(integer());n<-seq.int(a,b)
  n[k*scale>=lo*n&k*scale<hi*n]
}
m11_numerators<-function(n,lo,hi,scale){k<-0:n;k[k*scale>=lo*n&k*scale<hi*n]}
m11_selection<-function(qlo,qhi,gamma){
  n<-max(length(qlo),length(qhi),length(gamma));m11_assert(all(c(length(qlo),length(qhi),length(gamma))%in%c(1,n)),"selection broadcast")
  qlo<-rep_len(qlo,n);qhi<-rep_len(qhi,n);gamma<-rep_len(gamma,n)
  m11_assert(all(is.finite(qlo)&is.finite(qhi)&is.finite(gamma)&qlo>=0&qhi<=1&qlo<=qhi&gamma>=0&(gamma==0|gamma>=1)),"selection domain")
  g<-ifelse(gamma==0,1,gamma)
  lo<-qlo/(qlo+g*(1-qlo));hi<-qhi/(qhi+(1-qhi)/g)
  lo[gamma==0]<-as.numeric(qlo[gamma==0]==1);hi[gamma==0]<-as.numeric(qhi[gamma==0]>0)
  cbind(lower=lo,upper=hi)
}
m11_selection_grid<-function(cfg){
  v<-cfg$v;a<-cfg$axes
  ns<-m11_denominators(v[["SURVEY_YES"]],1323,1325,2000,v[["SURVEY_N_MIN"]])
  m11_assert(identical(as.integer(ns),4260:4266),"survey rounding denominator set")
  d<-expand.grid(denominator=ns,gamma=a$gamma,se_min=a$se_min,sp_min=a$sp_min,KEEP.OUT.ATTRS=FALSE)
  d$yes<-v[["SURVEY_YES"]];d$reported<-d$yes/d$denominator
  d$qlo<-pmax(0,(d$reported-(1-d$sp_min))/d$sp_min);d$qhi<-pmin(1,d$reported/d$se_min)
  b<-m11_selection(d$qlo,d$qhi,d$gamma);d$lower<-b[,1];d$upper<-b[,2];d$width<-d$upper-d$lower
  d$majority_lower<-d$lower>.5;d$gamma_majority_tip<-ifelse(d$qlo>.5,d$qlo/(1-d$qlo),1)
  d$interpretation<-M11_MARK;d
}
m11_missing<-function(cfg){
  ids<-c("SURVEY_NOREVEAL","SURVEY_PROB_NO_DIFFICULTY","SURVEY_PROB_FIRED");u<-expand.grid(id=ids,coverage=cfg$axes$coverage,KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE)
  u$reported<-unname(cfg$v[u$id]);u$half_printed<-ifelse(u$id=="SURVEY_PROB_NO_DIFFICULTY",.005,.0005)
  u$lower<-u$coverage*pmax(0,u$reported-u$half_printed);u$upper<-u$coverage*pmin(1,u$reported+u$half_printed)+1-u$coverage;u$width<-u$upper-u$lower;u$interpretation<-M11_MARK;u
}
m11_reviews<-function(cfg,r){
  g<-cfg$axes$gamma;b<-m11_selection(rep(r,length(g)),rep(r,length(g)),g)
  data.frame(gamma=g,negative_review_anchor=r,b,width=b[,2]-b[,1],interpretation=M11_MARK)
}
m11_encounter<-function(cfg){
  a<-cfg$axes;n<-cfg$v[["HH_EMP_N"]];ks<-m11_numerators(n,645,655,1000)
  d<-expand.grid(firms_positive=ks,reviews_per_firm=a$reviews_per_firm,sensitivity=a$incident_sensitivity,fp=a$incident_fp,KEEP.OUT.ATTRS=FALSE)
  d$firms<-n;d$encounter<-d$firms_positive/n;d$per_exposure_report<--expm1(log1p(-d$encounter)/d$reviews_per_firm)
  d$feasible<-d$per_exposure_report>=d$fp&d$per_exposure_report<=d$sensitivity
  d$implied_p<-ifelse(d$feasible,(d$per_exposure_report-d$fp)/(d$sensitivity-d$fp),NA_real_);d$interpretation<-M11_MARK;d
}
m11_study<-function(cfg){
  v<-cfg$v
  nold<-v[["HSE_OLD_SENT"]];nyoung<-v[["HSE_YOUNG_SENT"]];old<-v[["HSE_OLD_INV"]];young<-v[["HSE_YOUNG_INV"]]
  c_old<-sum(v[c("HSE_OLD_NONE","HSE_OLD_INV","HSE_OLD_NO")]);c_young<-sum(v[c("HSE_YOUNG_NONE","HSE_YOUNG_INV","HSE_YOUNG_NO")])
  m11_assert(c_old==107&&c_young==106&&nold>=c_old&&nyoung>=c_young,"study table discrepancy preserved")
  d<-expand.grid(old_missing_inv=0:(nold-c_old),young_missing_inv=0:(nyoung-c_young),KEEP.OUT.ATTRS=FALSE)
  d$old_sent<-nold;d$young_sent<-nyoung;d$old_classified<-c_old;d$young_classified<-c_young
  d$old_inv<-old+d$old_missing_inv;d$young_inv<-young+d$young_missing_inv;d$old_rate<-d$old_inv/nold;d$young_rate<-d$young_inv/nyoung
  d$difference<-d$young_rate-d$old_rate;d$overall<-(d$old_inv+d$young_inv)/(nold+nyoung)
  d$interpretation<-"FINITE_STUDY_ACCOUNTING_IF_TABLE_SUBSET_NOT_PLACEMENT";d
}
m11_capture<-function(cfg,orig){
  a<-cfg$axes;ids<-c("STATS_CASES","ANTON_OFFER_2026")
  d<-expand.grid(anchor=ids,enrollments=a$enrollments,valid_fraction=a$valid_fraction,capture_min=a$capture_min,KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE)
  d$reported_cases<-unname(orig[d$anchor]);d$K<-d$reported_cases*d$valid_fraction;m11_assert(all(d$K==floor(d$K)),"unique aligned count integer")
  d$feasible<-d$K<=d$enrollments
  cap<-ifelse(d$capture_min==0,d$enrollments,floor(d$K/ifelse(d$capture_min==0,1,d$capture_min)+1e-9))
  d$lower<-ifelse(d$feasible,d$K/d$enrollments,NA_real_);d$upper<-ifelse(d$feasible,pmin(d$enrollments,cap)/d$enrollments,NA_real_)
  d$causal_lower<-d$lower-1;d$causal_upper<-d$upper;d$interpretation<-M11_MARK;d
}
m11_hull<-function(x,ids=seq_along(x),tol=1e-9){
  i<-which(is.finite(x));if(!length(i))return(data.frame(records=length(x),defined=0L,negative=0L,zero=0L,positive=0L,lo=NA_real_,hi=NA_real_,mean=NA_real_,lo_id=NA_character_,hi_id=NA_character_))
  z<-x[i];data.frame(records=length(x),defined=length(i),negative=sum(z< -tol),zero=sum(abs(z)<=tol),positive=sum(z>tol),lo=min(z),hi=max(z),mean=mean(z),lo_id=as.character(ids[i[which.min(z)]]),hi_id=as.character(ids[i[which.max(z)]]))
}
m11_empirical<-function(a){
  c<-a$cfg;sel<-m11_selection_grid(c);miss<-m11_missing(c);rev<-m11_reviews(c,a$orig[["ANTON_NEG_SHARE"]]);enc<-m11_encounter(c);study<-m11_study(c);cap<-m11_capture(c,a$orig)
  m11_assert(nrow(sel)==441&&nrow(miss)==15&&nrow(rev)==7&&nrow(enc)==72&&nrow(study)==20&&nrow(cap)==150,"exact empirical finite design")
  sen<-do.call(rbind,lapply(c("all_gamma","bounded_gamma"),function(k){z<-if(k=="all_gamma")sel else sel[sel$gamma>0,]
    cbind(domain=k,m9_indices(as.matrix(z[c("lower","upper","width")]),z[c("denominator","gamma","se_min","sp_min")]))}))
  # Explicit grouping of assumption profiles; not averaged as posterior probabilities.
  hulls<-list()
  add<-function(family,profile,metric,z,ids=seq_along(z)){hulls[[length(hulls)+1]]<<-cbind(family=family,profile=profile,metric=metric,m11_hull(z,ids))}
  for(g in c$axes$gamma)for(m in c("lower","upper","width","gamma_majority_tip")){i<-which(sel$gamma==g);add("survey",paste0("gamma=",g),m,sel[[m]][i],i)}
  for(id in unique(miss$id))for(k in c("lower","upper")){i<-which(miss$id==id);add("missing_outcome",id,k,miss[[k]][i],i)}
  for(n in c$axes$reviews_per_firm){i<-which(enc$reviews_per_firm==n);add("firm_incidence",paste0("reviews=",n),"implied_p",enc$implied_p[i],i)}
  for(n in c("old_rate","young_rate","difference","overall"))add("study","all_missing_allocations",n,study[[n]])
  for(id in unique(cap$anchor))for(n in c$axes$enrollments)for(k in c("lower","upper","causal_lower","causal_upper")){i<-which(cap$anchor==id&cap$enrollments==n);add("case_capture",paste0(id,"|N=",n),k,cap[[k]][i],i)}
  # No pooling, only source-family deletion on 'reports exist' proposition.
  families<-c("platform_survey","hh_employers","habr_employers")
  excl<-do.call(rbind,lapply(c("none",families),function(k){rem<-setdiff(families,k);data.frame(excluded=k,remaining=paste(rem,collapse="|"),source_families=length(rem),candidate_report="platform_survey"%in%rem,employer_report=any(c("hh_employers","habr_employers")%in%rem),actual_prevalence_identified=FALSE,interpretation="SOURCE_REPORTED_EXPERIENCE_OR_BROADER_CV_DISCREPANCY_NOT_HARMONIZED")}))
  list(survey_selection=sel,outcome_missingness=miss,review_selection=rev,firm_incidence=enc,study_missingness=study,case_capture=cap,empirical_sensitivity=sen,empirical_hulls=do.call(rbind,hulls),source_exclusion=excl)
}
m11_pair_runs<-function(raw,summary,vary,metrics){
  factors<-setdiff(names(summary),c("metric","mean","sd","mcse","minimum","maximum","replicates","interpretation","contrast","low","high"))
  low<-unique(summary$low);high<-unique(summary$high);m11_assert(length(low)==1&&length(high)==1&&all(summary$contrast==vary),"paired factor identity")
  k<-c(factors,"seed");l<-raw[raw[[vary]]==low,];h<-raw[raw[[vary]]==high,];lk<-m11_key(l,k);hk<-m11_key(h,k)
  m11_assert(!anyDuplicated(lk)&&!anyDuplicated(hk)&&setequal(lk,hk),"paired raw seed correspondence")
  h<-h[match(lk,hk),];m11_assert(nrow(h)==nrow(l),"complete match")
  g<-m11_key(l,factors);groups<-split(seq_len(nrow(l)),g)
  rows<-list()
  for(metric in metrics){
    delta<-h[[metric]]-l[[metric]]
    calc<-do.call(rbind,lapply(groups,function(i)c(mean=mean(delta[i]),minimum=min(delta[i]),maximum=max(delta[i]),replicates=length(i))))
    sr<-summary[summary$metric==metric,];j<-match(m11_key(sr,factors),rownames(calc))
    # CSV decimal serialization of large operands can perturb a near-zero difference.
    precision<-vapply(groups,function(i)max(1,max(abs(c(h[[metric]][i],l[[metric]][i]))))*2e-14,numeric(1))
    obs<-as.matrix(sr[c("mean","minimum","maximum")]);re<-calc[j,1:3,drop=FALSE]
    m11_assert(nrow(sr)==length(groups)&&!anyNA(j)&&all(abs(obs-re)<=pmax(1e-9,precision[j]))&&identical(as.integer(sr$replicates),as.integer(calc[j,"replicates"])),paste("paired summary correspondence",vary,metric))
    rows[[metric]]<-list(cell=sr$mean,cell_ids=m11_key(sr,factors),seed=delta,seed_ids=lk)
  };rows
}
m11_synthesis<-function(a){
  rd<-function(f)m11_read(file.path(a$inroot,f));rows<-list();facts<-list()
  add<-function(model,domain,metric,unit,x,ids=seq_along(x)){
    tol<-if(grepl("^RUB",unit))1e-4 else 1e-9
    rows[[length(rows)+1]]<<-cbind(model=model,domain=domain,metric=metric,unit=unit,sign_threshold=tol,m11_hull(x,ids,tol),interpretation="FINITE_SYNTHETIC_DESIGN_NOT_REAL_MARKET")
  }
  fact<-function(model,domain,metric,n,eligible,detail){
    facts[[length(facts)+1]]<<-data.frame(model=model,domain=domain,metric=metric,count=n,eligible=eligible,detail=detail,interpretation="CONDITIONAL_OR_SOURCE_DESCRIPTIVE_NOT_PREVALENCE")
  }
  fact("M0","source_register","hypotheses",9,9,"original disputed hypotheses retained");fact("M0","source_register","numeric_observations",length(a$orig),length(a$orig),"source-reported inputs")
  z<-rd("results/m1_offer_coverage.csv");m11_assert(nrow(z)>0&&all(z$anchor_id%in%c("STATS_CASES","ANTON_OFFER_2026"))&&m11_eq(z$reported_cases,unname(a$orig[z$anchor_id]))&&m11_eq(z$implied_enrollment,z$reported_cases*z$authentic_fraction/(z$multiplicity*z$coverage*z$placement)),"M1 separate offer arithmetic")
  for(k in unique(z$anchor_id)){i<-which(z$anchor_id==k);add("M1",k,"implied_enrollment","hypothetical_enrollments",z$implied_enrollment[i],i)}
  z<-rd("results/m1_review_selection.csv");m11_assert(m11_eq(z$reconstructed_negative_share,z$reported_negative_share)&&m11_eq(z$implied_dissatisfaction,z$reported_negative_share*z$q_positive/(z$q_negative*(1-z$reported_negative_share)+z$reported_negative_share*z$q_positive)),"M1 review selection arithmetic")
  add("M1","review_selection","implied_dissatisfaction","fraction",z$implied_dissatisfaction)
  z<-rd("results/m1_tariff_break_even.csv");m11_assert(m11_eq(z$break_even_placement,z$upfront_rub/(z$contingent_rub*z$collection*z$discount)),"M1 tariff arithmetic");add("M1","hypothetical_fee_examples","break_even_placement","fraction",z$break_even_placement)
  z<-rd("results-m2/m2_capacity_constraints.csv");sum2<-rd("results-m2/m2_capacity_summary.csv")
  m11_assert(nrow(z)==1080&&sum(z$probability_domain_compatible)==sum2$domain_compatible[sum2$subset=="expanded_stress"]&&m11_eq(z$required_placement,z$reported_cases*z$authenticity/(z$multiplicity*z$coverage*z$hypothetical_enrollments)),"M2 capacity arithmetic")
  fact("M2","expanded_stress","probability_domain_incompatible",sum(!z$probability_domain_compatible),nrow(z),"conditional hypothetical aligned capacity only")
  sg<-rd("results-m2/m2_sign_summary.csv");m11_assert(all(sg$negative+sg$zero+sg$positive==sg$n),"M2 sign summary")
  for(i in seq_len(nrow(sg))){fact("M2",sg$model_id[i],paste0(sg$quantity[i],"_negative"),sg$negative[i],sg$n[i],"stored model sign summary");fact("M2",sg$model_id[i],paste0(sg$quantity[i],"_positive"),sg$positive[i],sg$n[i],"stored model sign summary")}
  raw3<-rd("results-m3/m3_runs.csv");raw4<-rd("results-m4/m4_runs.csv")
  m11_assert(nrow(raw3)==3456L&&nrow(raw4)==2304L,"M3/M4 raw coverage")
  specs<-list(list("M3","paid","paid_weight",c("light_enrolled","placements","net_diff")),list("M3","audit","audit",c("detected","placements","net_diff")),list("M4","delay","start_lag",c("funding_gap","starts","mentor_net")),list("M4","adaptive","adaptive",c("funding_gap","starts","mentor_net")),list("M4","entry","entry_open",c("funding_gap","starts","mentor_net")))
  for(spec in specs){n<-spec[[1]];domain<-spec[[2]];raw<-if(n=="M3")raw3 else raw4;file<-paste0("results-",tolower(n),"/",tolower(n),"_paired_",domain,".csv");r<-m11_pair_runs(raw,rd(file),spec[[3]],spec[[4]])
    for(k in names(r)){unit<-if(k%in%c("net_diff","funding_gap","mentor_net"))"RUB"else"synthetic_count";add(n,paste0(domain,"_cell_means"),k,unit,r[[k]]$cell,r[[k]]$cell_ids);add(n,paste0(domain,"_matched_seeds"),k,unit,r[[k]]$seed,r[[k]]$seed_ids)}
  }
  # Advertised tariff snapshots are nominal, not transactions. Count unique IDs separately.
  for(f in c("results-m4-comparators/nominal_scenarios.csv","results-m4-wave2/nominal_scenarios.csv","results-m5/nominal_all_tariffs.csv")){
    t<-rd(f);fact(if(grepl("m5",f))"M5"else"M4",dirname(f),"unique_tariff_ids",length(unique(t$tariff_id)),nrow(t),"nominal grid not observed contracts")
  }
  z<-rd("results-m5/missingness_paired_contrasts.csv");x<-rd("results-m5/factorial_raw.csv");m11_assert(nrow(z)==1920L&&nrow(x)==5760L,"M5 missingness coverage")
  k<-c("cell","market","seed");k1<-m11_key(data.frame(cell=z$cell_cheap,market=z$market,seed=z$seed),k);k2<-m11_key(data.frame(cell=z$cell_expensive,market=z$market,seed=z$seed),k);j<-match(k1,m11_key(x,k));l<-match(k2,m11_key(x,k));m11_assert(!anyNA(j)&&!anyNA(l)&&!anyDuplicated(k1)&&!anyDuplicated(k2),"M5 exact raw pairs")
  for(m in c("enrolled","placed","gross","contribution","collected_post")){delta<-x[[m]][l]-x[[m]][j];m11_assert(m11_eq(delta,z[[paste0("delta_",m)]]),"M5 matched tariff contrast")
    add("M5","all_missingness_matched_seeds",paste0("expensive_minus_cheap_",m),if(m%in%c("enrolled","placed"))"synthetic_count"else"RUB",delta,k1)
    for(s in sort(unique(z$market),method="radix")){i<-which(z$market==s);add("M5",paste0("missingness_",s),paste0("expensive_minus_cheap_",m),if(m%in%c("enrolled","placed"))"synthetic_count"else"RUB",delta[i],k1[i])}}
  cv<-rd("results-m5/coverage.csv");m11_assert(all(cv$roster_count==cv$known_menu_slots+cv$missing_menu_slots)&&m11_eq(cv$missing_menu_fraction,cv$missing_menu_slots/cv$roster_count),"M5 roster coverage")
  for(s in unique(cv$evidence)){i<-which(cv$evidence==s);add("M5",paste0("roster_",s),"missing_menu_fraction","membership_slot_fraction",cv$missing_menu_fraction[i],cv$market[i])}
  z<-rd("results-m6/market_bounds.csv");u<-rd("results-m6/universal_preference.csv")
  m11_assert(nrow(z)==8910L&&nrow(u)==891L&&!anyDuplicated(m11_key(z,c("regime","market","scope","contrast")))&&all(z$lower<=z$upper),"M6 bound coverage and orientation")
  for(s in c("main","stress","all"))for(k in c("B_G","B_W","G_W")){i<-which(z$scope==s&z$contrast==k);ids<-m11_key(z[i,],c("regime","market","scope","contrast"));add("M6",paste0("legacy_",s),paste0(k,"_lower"),"RUB_per_common_enrollment",z$lower[i],ids);add("M6",paste0("legacy_",s),paste0(k,"_upper"),"RUB_per_common_enrollment",z$upper[i],ids);fact("M6",paste0("legacy_",s),paste0(k,"_strict_positive_hull"),sum(z$lower[i]>1e-9),length(i),"continuous within box finite union")}
  for(s in c("main","stress","all"))for(k in c("W","G","B")){i<-which(u$scope==s&u$practice==k);fact("M6",paste0("legacy_",s),paste0(k,"_weak_best_all_specialties"),sum(u$all_specialties_weak_best[i]),length(i),"legacy taxonomy only")}
  z<-rd("results-m7/market_outcomes.csv");pp<-rd("results-m7/paired_policy.csv")
  m11_assert(nrow(z)==4680L&&nrow(pp)==17280L&&all(z$nonempty+z$empty==z$defined)&&all(z$defined<=z$worlds)&&all(z$W_disp_count<=z$nonempty),"M7 admitted market counts")
  for(des in c("reference","policy","stress")){i<-which(z$design==des&z$scope=="all");fact("M7",paste0("legacy_",des),"W_displacement_records",sum(z$W_disp_count[i]),sum(z$nonempty[i]),"synthetic trajectories within named domain");fact("M7",paste0("legacy_",des),"empty_records",sum(z$empty[i]),sum(z$defined[i]),"separate from displacement")}
  for(s in c("main","stress","all"))for(f in c("capital","entry","lag","visibility"))for(k in c("W_capacity_mean","served_mean","W_displacement_count_fraction")){i<-which(pp$scope==s&pp$factor==f&pp$metric==k);add("M7",paste0("legacy_",s,"_",f),k,"paired_cell_summary",pp$mean_difference[i],m11_key(pp[i,],c("low_policy","high_policy","regime","market")))}
  f8<-rd("results-m8/falsification.csv");w8<-rd("results-m8/witness_metrics.csv")
  m11_assert(nrow(f8)==44L&&!anyDuplicated(m11_key(f8,c("domain","target")))&&all(f8$counterexamples>=0&f8$eligible>=f8$counterexamples)&&all((f8$counterexamples>0)==(f8$status=="COUNTEREXAMPLE_FOUND")),"M8 adversarial status and count")
  # Directed bank witnesses must be present in recorded witness metrics; systematic/reference witnesses may have different IDs.
  i<-which(f8$domain%in%c("adaptive","boundary","challenge","stress")&f8$counterexamples>0)
  m11_assert(all(paste(f8$scenario[i],f8$policy[i],sep="@")%in%w8$case),"M8 selected common-bank counterexample custody")
  for(i in seq_len(nrow(f8)))fact("M8",f8$domain[i],f8$target[i],f8$counterexamples[i],f8$eligible[i],f8$status[i])
  # Keep M8 tradeoffs and M9/M10 estimands separate; verify actual paired output against stored hulls.
  d<-rd("results-m9/scenarios.csv");ct<-rd("results-m9/contexts.csv");x<-readRDS(file.path(a$inroot,"results-m9/paired_metrics.rds"));w<-a$up$worlds;h9<-rd("results-m9/effect_hulls.csv")
  m11_assert(nrow(d)==213720L&&nrow(x$effects)==nrow(d)&&identical(d$scenario,seq_len(nrow(d)))&&identical(d$market,w$market[d$world]),"M9 scenario identity")
  xx<-x$actual;yy<-x$truth;salary<-w$salary[d$world];m11_assert(m11_eq(x$effects[,"outside_hire_loss"],yy[,"outside_hires"]-xx[,"outside_hires"])&&m11_eq(x$effects[,"outside_retained_loss"],yy[,"outside_retained"]-xx[,"outside_retained"])&&m11_eq(x$effects[,"employer_surplus_loss"],(yy[,"employer_surplus"]-xx[,"employer_surplus"])/salary)&&m11_eq(x$effects[,"employer_nonwage_cost_excess"],(xx[,"nonwage_cost"]-yy[,"nonwage_cost"])/salary),"M9 matched effect arithmetic")
  ctx<-ct$context[d$context_id];fx<-c("outside_hire_loss","outside_retained_loss","employer_surplus_loss","employer_nonwage_cost_excess","resource_balance_gain","mentor_contribution_gain")
  for(k in c("p01","p08","near","zero","core","response")){i<-if(k%in%c("core","response"))which(d$design==k)else which(ctx==k);for(m in fx){z<-x$effects[i,m];a9<-h9[h9$design==if(k%in%c("core","response"))k else "sweep",];a9<-a9[a9$context==if(k%in%c("core","response"))"ALL_CONTEXTS"else k,];a9<-a9[a9$market=="ALL_SPECIALTIES_RANGE"&a9$metric==m,];m11_assert(nrow(a9)==1&&m11_eq(c(min(z),max(z),mean(z)),c(a9$lo,a9$hi,a9$mean))&&sum(z>1e-9)==a9$positive&&sum(z< -1e-9)==a9$negative,"M9 full effect hull correspondence")
    add("M9",k,m,if(grepl("loss|gain|excess",m)&&!grepl("hire|retained",m))"salary_month_per_enrollment"else"mass_per_mentor_enrollment",z,d$scenario[i])
    if(k%in%c("p01","p08")){j<-i[w$vac[d$world[i]]>0];add("M9",paste0(k,"_active"),m,if(grepl("loss|gain|excess",m)&&!grepl("hire|retained",m))"salary_month_per_enrollment"else"mass_per_mentor_enrollment",x$effects[j,m],d$scenario[j])}
  }}
  rm(x,xx,yy);invisible(gc())
  d<-rd("results-m10/scenarios.csv");ct<-rd("results-m10/contexts.csv");p<-rd("results-m10/parameters.csv");w<-rd("results-m10/worlds.csv");e<-rd("results-m10/effects.csv");q<-rd("results-m10/equilibria.csv");st<-rd("results-m10/stress_pairs.csv");x<-readRDS(file.path(a$inroot,"results-m10/trajectories.rds"))
  m11_assert(nrow(d)==25260L&&identical(d$scenario,e$scenario)&&identical(d$scenario,q$scenario)&&identical(d$market,w$market[d$world])&&identical(dim(x$end),c(25260L,4L,6L)),"M10 scenario identity")
  ac<-w$vac[d$world]>0;endo<-p$a_rate[d$context_id]>0;gap<-x$end[,2,"a"]-x$end[,1,"a"];ig<-x$late[,2,"inflation"]-x$late[,1,"inflation"];dist<-ac&endo&x$drift[,1]<=1e-5&x$drift[,2]<=1e-5&abs(gap)>=.1&abs(ig)>=.01
  m11_assert(identical(dist,q$distinct)&&identical(ac,q$active_market)&&m11_eq(gap,e$basin_gap)&&m11_eq(ig,e$inflation_gap)&&m11_eq(e$novice_loss,x$late[,4,"novice_retained"]-x$late[,2,"novice_retained"])&&m11_eq(e$employer_loss,x$late[,4,"employer_surplus"]-x$late[,2,"employer_surplus"])&&m11_eq(e$cost_excess,x$late[,2,"nonwage_cost"]-x$late[,4,"nonwage_cost"]),"M10 active and paired criterion")
  ctx<-ct$context[d$context_id]
  for(k in c("baseline_adaptive","baseline_skills","small_outside","core","pulse")){i<-if(k%in%c("core","pulse"))which(d$design==k)else which(ctx==k);j<-i[ac[i]];fact("M10",k,"distinct_active_endpoints",sum(dist[j]),length(j),"near-stationary finite criterion not proof")
    for(m in c("novice_loss","employer_loss","cost_excess","resource_gain","inflation","a_end","basin_gap")){add("M10",paste0(k,"_active"),m,if(m%in%c("employer_loss","cost_excess","resource_gain"))"salary_month_per_enrollment"else if(m=="novice_loss")"retained_novice_mass"else"fraction_or_propensity_gap",e[[m]][j],d$scenario[j])}}
  i<-which(st$context=="temporary_skills");b<-st$base[i];j<-st$scenario[i];pers<-ac[j]&endo[j]&x$drift[j,2]<=1e-5&x$drift[b,2]<=1e-5&abs(e$a_end[j]-e$a_end[b])>=.1&abs(e$inflation[j]-e$inflation[b])>=.01
  m11_assert(identical(pers,st$persistent_pulse[i]),"M10 pulse criterion");fact("M10","temporary_skills","persistent_pulse",sum(pers),sum(ac[j]),"particular pulse only")
  list(model_hulls=do.call(rbind,rows),model_facts=do.call(rbind,facts),adversarial_status=f8,policy_robustness=m11_policy(a))
}
# Separate policy banks and objectives. Never compare levels across models or collapse objectives.
m11_policy<-function(a){
  rd<-function(f)m11_read(file.path(a$inroot,f));rows<-list()
  make<-function(model,domain,policy,objective,records,regret,minimum,witness){
    rows[[length(rows)+1]]<<-data.frame(model=model,domain=domain,policy=policy,objective=objective,records=records,max_regret=regret,minimum=minimum,witness=as.character(witness),interpretation="FINITE_MATCHED_POLICY_BANK_NOT_POLICY_EFFECT")
  }
  z<-rd("results-m8/policy_robustness.csv");z<-z[z$market=="ALL_SPECIALTIES_WORST"&z$subset=="all",]
  for(i in seq_len(nrow(z)))for(k in c("Wcap","Wserved","served"))make("M8",z$domain[i],z$policy[i],k,z$scenarios[i],z[[paste0("regret_",k)]][i],z[[paste0("min_",k)]][i],z[[paste0("regret_",k,"_id")]][i])
  for(file in c("results-m9/policy_robustness.csv","results-m9/panel_policy_robustness.csv")){
    z<-rd(file);z<-z[z$market=="ALL_SPECIALTIES_WORST",];if(!"domain"%in%names(z)){z$domain<-"universal_sweep";z$comparison_records<-z$worlds}else z$domain<-paste0("exploratory_",z$domain)
    for(i in seq_len(nrow(z)))for(k in c("employer_surplus","outside_retained","mentored_retained"))make("M9",z$domain[i],z$policy[i],k,z$comparison_records[i],z[[paste0("regret_",k)]][i],z[[paste0("min_",k)]][i],z[[paste0("regret_",k,"_id")]][i])
  }
  z<-rd("results-m10/policy_regret.csv");z<-z[z$market=="ALL_SPECIALTIES",]
  for(i in seq_len(nrow(z)))make("M10",z$design[i],z$policy[i],z$objective[i],z$records[i],z$max_regret[i],z$minimum[i],z$witness[i])
  d<-do.call(rbind,rows);m11_assert(nrow(d)==399L&&!anyDuplicated(m11_key(d,c("model","domain","policy","objective")))&&all(is.finite(d$max_regret)&d$max_regret>= -1e-9)&&all(d$records>0),"separate policy banks")
  g<-m11_key(d,c("model","domain","objective"));best<-ave(d$max_regret,g,FUN=min);d$minimax<-abs(d$max_regret-best)<=1e-9;d$zero_regret<-abs(d$max_regret)<=1e-9;d
}
m11_write<-function(root=".",inroot=".",out="results-m11"){
  a<-m11_admit(root,inroot);m11_assert(!dir.exists(out)||!length(list.files(out,all.files=TRUE,no..=TRUE)),"output destination must be empty")
  emp<-m11_empirical(a);cat("M11 empirical sensitivity complete\n");flush.console();sy<-m11_synthesis(a);cat("M11 upstream synthesis complete\n");flush.console()
  dir.create(out,recursive=TRUE,showWarnings=FALSE);write<-function(x,n)write.csv(x,file.path(out,paste0(n,".csv")),row.names=FALSE,na="")
  write(a$cfg$obs,"evidence");write(a$cfg$estimands,"estimands");write(a$cfg$hypotheses,"hypotheses");write(a$cfg$axis_table,"axes");write(a$receipt,"upstream_receipt")
  for(k in names(emp))write(emp[[k]],k);for(k in names(sy))write(sy[[k]],k)
  writeLines(c(M11_MARK,paste("Evidence rows",nrow(a$cfg$obs)),paste("Unidentified target estimands",nrow(a$cfg$estimands)),paste("Input receipts",nrow(a$receipt)),paste("Model hulls",nrow(sy$model_hulls)),paste("Model facts",nrow(sy$model_facts)),paste("R:",R.version.string),"No external preregistration, calibrated population model, causal claim or person-level classification."),file.path(out,"SUMMARY.txt"))
}
