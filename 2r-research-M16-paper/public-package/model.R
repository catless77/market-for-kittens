# Public conditional mathematics; no empirical calibration or person-level data.
check<-function(x,m)if(!isTRUE(x))stop("PUBLIC invariant: ",m,call.=FALSE)
readtab<-function(f)read.csv(f,stringsAsFactors=FALSE,check.names=FALSE,na.strings=c("","NA"))
tensor<-function(...)expand.grid(...,KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE)
keys<-function(d,k)do.call(paste,c(unname(d[k]),sep="|"))
anchors<-function(){
 a<-readtab("anchors.csv");s<-readtab("sources.csv")
 check(identical(a$id,c("survey_yes","survey_rate","firm_n","firm_rate","case_n","case_median","habr_rate"))&&identical(a$source,c("P05","P05","P06","P06","P03","P03","P07"))&&identical(as.numeric(a$value),c(2822,.662,200,.65,2602,290000,.64)),"fixed public anchors")
 check(identical(s$id,c(sprintf("P%02d",1:7),"M01","M02"))&&!anyNA(s)&&all(grepl("^https://",s$url)),"public sources")
 setNames(a$value,a$id)
}
survey<-function(a){
 ns<-4200:5000;ns<-ns[2000*a["survey_yes"]>=1323*ns&2000*a["survey_yes"]<1325*ns]
 d<-tensor(denominator=ns,gamma=c(0,1,1.5,2,3,5,10),se_min=c(.8,.95,1),sp_min=c(.8,.95,1),coverage=c(0,.25,.5,.75,.9,1))
 d$reported<-a["survey_yes"]/d$denominator
 d$q_lo<-pmax(0,(d$reported-(1-d$sp_min))/d$sp_min);d$q_hi<-pmin(1,d$reported/d$se_min)
 g<-pmax(1,d$gamma)
 d$frame_lo<-ifelse(d$gamma==0,0,plogis(qlogis(d$q_lo)-log(g)))
 d$frame_hi<-ifelse(d$gamma==0,1,plogis(qlogis(d$q_hi)+log(g)))
 d$lower<-d$coverage*d$frame_lo;d$upper<-pmin(1,(1-d$coverage)+d$coverage*d$frame_hi)
 d$majority_lower<-d$lower>.5;d$width<-d$upper-d$lower
 d$minimum_coverage_boundary<-ifelse(d$frame_lo>0,.5/d$frame_lo,NA_real_)
 d$gamma_majority_boundary<-ifelse(d$coverage>.5,d$q_lo*(2*d$coverage-1)/(1-d$q_lo),NA_real_)
 check(nrow(d)==2646&&all(d$lower<=d$upper+1e-12),"survey bounds");d
}
survey_worlds<-function(a){
 d<-tensor(denominator=4260:4266,frame_prevalence=c(.25,.75))
 d$reported<-a["survey_yes"]/d$denominator;d$overall_response<-.25
 d$response_if_yes<-d$overall_response*d$reported/d$frame_prevalence
 d$response_if_no<-d$overall_response*(1-d$reported)/(1-d$frame_prevalence)
 d$R<-d$response_if_yes/d$response_if_no
 d$implied_response<-d$frame_prevalence*d$response_if_yes+(1-d$frame_prevalence)*d$response_if_no
 d$implied_reported<-d$frame_prevalence*d$response_if_yes/d$implied_response
 check(all(d$response_if_yes<=1&d$response_if_no<=1),"survey witness");d
}
firm_counts<-function(a){n<-a["firm_n"];k<-0:n;k[1000*k>=645*n&1000*k<655*n]}
firm_equal<-function(a){
 d<-tensor(firms_positive=firm_counts(a),reviews_per_firm=c(5,20,100,500),sensitivity=c(.25,.5,1),fp=c(0,.002,.01),dependence=c("iid","arbitrary_equal_marginal"))
 d$firms<-a["firm_n"];d$encounter<-d$firms_positive/d$firms;n<-d$reviews_per_firm;e<-d$encounter
 d$iid_report<- -expm1(log1p(-e)/n);iid<-d$dependence=="iid"
 d$raw_report_lo<-ifelse(iid,d$iid_report,e/n);d$raw_report_hi<-ifelse(iid,d$iid_report,e)
 lo<-pmax(d$raw_report_lo,d$fp);hi<-pmin(d$raw_report_hi,d$sensitivity)
 d$feasible<-lo<=hi;d$report_lo<-ifelse(d$feasible,lo,NA_real_);d$report_hi<-ifelse(d$feasible,hi,NA_real_)
 d$lower<-(d$report_lo-d$fp)/(d$sensitivity-d$fp);d$upper<-(d$report_hi-d$fp)/(d$sensitivity-d$fp)
 d$all_weight_lo<-ifelse(!iid&d$feasible,(d$report_lo-e/n)/(e-e/n),NA_real_)
 d$all_weight_hi<-ifelse(!iid&d$feasible,(d$report_hi-e/n)/(e-e/n),NA_real_)
 check(nrow(d)==144,"equal firm grid");d
}
firm_heterogeneous<-function(a){
 pairs<-data.frame(a=c(5,100,5,5,5,20,100),b=c(5,100,20,100,500,100,500))
 d<-tensor(firms_positive=firm_counts(a),pair=seq_len(nrow(pairs)),mean_role=c("unknown","minimum","midpoint","maximum"))
 d$firms<-a["firm_n"];d$min_n<-pairs$a[d$pair];d$max_n<-pairs$b[d$pair]
 n<-d$firms;k<-d$firms_positive;m<-n-k;lo<-d$min_n;hi<-d$max_n
 d$fixed_mean<-ifelse(d$mean_role=="unknown",NA,ifelse(d$mean_role=="minimum",lo,ifelse(d$mean_role=="midpoint",floor((lo+hi)/2),hi)))
 T<-n*d$fixed_mean
 # Integer sums at endpoints, each group total is allocable to bounded individual firms.
 pos<-ifelse(is.na(T),k*hi,pmin(k*hi,T-m*lo));neg<-ifelse(is.na(T),m*hi,T-pos)
 d$lo_pos_exp<-pos;d$lo_neg_exp<-neg;d$lo_flags<-k
 d$hi_pos_exp<-pos;d$hi_neg_exp<-ifelse(is.na(T),m*lo,T-pos);d$hi_flags<-pos
 d$lower<-d$lo_flags/(d$lo_pos_exp+d$lo_neg_exp)
 d$upper<-d$hi_flags/(d$hi_pos_exp+d$hi_neg_exp)
 check(nrow(d)==56&&all(d$lower<=d$upper&pos>=k*lo&pos<=k*hi&neg>=m*lo&neg<=m*hi),"heterogeneous witnesses");d
}
causal<-function(a){
 d<-tensor(enrollment=c(3000,5000,10000,20000),capture_min=c(0,.5,.8,1),endpoint=c("minimum","maximum"),untreated_y=0:1)
 K<-a["case_n"];d$captured<-K
 cap<-pmin(d$enrollment,floor(K/ifelse(d$capture_min==0,1e-100,d$capture_min)))
 d$treated_successes<-ifelse(d$endpoint=="minimum",K,cap)
 d$treated_failures<-d$enrollment-d$treated_successes;d$unreported_successes<-d$treated_successes-K;d$capture_rate<-K/d$treated_successes
 d$n11<-d$treated_successes*d$untreated_y;d$n10<-d$treated_successes-d$n11
 d$n01<-d$treated_failures*d$untreated_y;d$n00<-d$treated_failures-d$n01
 d$treated_rate<-d$treated_successes/d$enrollment;d$ATT<-d$treated_rate-d$untreated_y
 check(nrow(d)==64&&all(d$capture_rate>=d$capture_min),"causal capture");d
}
incentives<-function(){
 d<-tensor(saving=c(.05,.2,.4),delta_receipts=c(-.3,0,.3),delay_months=c(0,3,6),monthly_discount=c(0,.02,.05),q=c(0,.125,.25,.5,.75,1),false_penalty=c(0,.05,.15),loss=c(.1,.5,1,2))
 d$pv_delta<-d$delta_receipts/(1+d$monthly_discount)^d$delay_months
 d$gain<-d$saving+d$pv_delta-(d$q-d$false_penalty)*d$loss
 d$q_boundary<-d$false_penalty+(d$saving+d$pv_delta)/d$loss
 d$sign<-ifelse(d$gain>1e-12,"positive",ifelse(d$gain< -1e-12,"negative","tie"))
 check(nrow(d)==5832,"incentive tensor");d
}
incentive_hulls<-function(d){
 p<-unique(d[c("q","false_penalty","loss")])
 for(i in seq_len(nrow(p))){
  j<-d$q==p$q[i]&d$false_penalty==p$false_penalty[i]&d$loss==p$loss[i];v<-d$gain[j]
  p$rows[i]<-sum(j);p$lower[i]<-min(v);p$upper[i]<-max(v)
  p$positive[i]<-sum(v>1e-12);p$negative[i]<-sum(v< -1e-12);p$tie[i]<-sum(abs(v)<=1e-12)
  p$strictly_discourages_all[i]<-max(v)< -1e-12
 }
 check(nrow(p)==72&&all(p$rows==81),"policy hulls");p
}
source_loss<-function(){
 ids<-sprintf("P%02d",1:7);claims<-c(paste0("document_",ids),"cross_report_pattern","survey_math","firm_math","causal_math","incentive_mechanism","actual_market_targets")
 d<-tensor(mask=0:127,claim=claims)
 for(i in seq_len(nrow(d))){
  have<-ids[as.logical(intToBits(d$mask[i])[1:7])];cl<-d$claim[i]
  ok<-if(startsWith(cl,"document_"))substring(cl,10)%in%have else
   switch(cl,cross_report_pattern="P05"%in%have&&any(c("P06","P07")%in%have),survey_math="P05"%in%have,firm_math="P06"%in%have,causal_math="P03"%in%have,incentive_mechanism=TRUE,actual_market_targets=FALSE)
  d$disposition[i]<-if(cl=="actual_market_targets")"NOT_IDENTIFIED" else if(ok)"SCOPED_CANDIDATE" else "WITHHOLD_SOURCE_ANCHOR"
 }
 d$actual_target_identified<-FALSE;d$publication_authorized<-FALSE;d
}
format_pct<-function(x)sprintf("%.2f%%",100*x)
format_pp<-function(x)sprintf("%+.2f",100*x)
report_values<-function(s,fe,fh,c,ih,a){
 hull<-function(g,c){x<-s[s$gamma==g&s$coverage==c&s$se_min==1&s$sp_min==1,];paste(format_pct(min(x$lower)),"to",format_pct(max(x$upper)))}
 e<-fe[fe$firms_positive==130&fe$reviews_per_firm==100&fe$sensitivity==1&fe$fp==0,];ii<-e[e$dependence=="iid",];ee<-e[e$dependence!="iid",]
 h<-fh[fh$firms_positive==130&fh$min_n==5&fh$max_n==500&fh$mean_role=="unknown",]
 hm<-fh[fh$firms_positive==130&fh$min_n==5&fh$max_n==500&fh$mean_role=="midpoint",]
 co<-c[c$enrollment==5000&c$capture_min==1&c$endpoint=="minimum",]
 pol<-function(q,f){j<-ih$q==q&ih$false_penalty==f&ih$loss==1;sprintf("%.2f to %.2f",ih$lower[j],ih$upper[j])}
 c(SURVEY_FULL=hull(1,1),SURVEY_PART=hull(1,.75),SURVEY_SEL=hull(2,1),SURVEY_BOTH=hull(2,.75),SURVEY_UNRESTRICTED=hull(0,0),
 FIRM_IID=format_pct(ii$lower),FIRM_DEP=paste(format_pct(ee$lower),"to",format_pct(ee$upper)),
 FIRM_HET=paste(format_pct(h$lower),"to",format_pct(h$upper)),FIRM_MEAN=paste(format_pct(hm$lower),"to",format_pct(hm$upper)),
 CAUSAL_RATE=format_pct(co$treated_rate[1]),CAUSAL_ATT=paste(format_pp(min(co$ATT)),"to",format_pp(max(co$ATT))),
 POLICY50=pol(.5,0),POLICY75=pol(.75,0),POLICY_ERROR=pol(.75,.15),ROBUST_COUNT=as.character(sum(ih$strictly_discourages_all)))
}
run_public<-function(out){
 check(!dir.exists(out)||!length(list.files(out,all.files=TRUE,no..=TRUE)),"empty output required")
 a<-anchors();s<-survey(a);w<-survey_worlds(a);fe<-firm_equal(a);fh<-firm_heterogeneous(a);c<-causal(a);i<-incentives();ih<-incentive_hulls(i);sl<-source_loss()
 check(nrow(sl)==1664&&all(!sl$publication_authorized&!sl$actual_target_identified),"no release or target promotion")
 vals<-report_values(s,fe,fh,c,ih,a)
 lines<-readLines("REPORT-template.md",warn=FALSE,encoding="UTF-8")
 for(k in names(vals))lines<-gsub(paste0("{{",k,"}}"),vals[[k]],lines,fixed=TRUE)
 check(!any(grepl("{{",lines,fixed=TRUE)),"all report tokens resolved")
 dir.create(out,recursive=TRUE,showWarnings=FALSE)
 tables<-list(survey=s,survey_worlds=w,firm_equal=fe,firm_heterogeneous=fh,causal=c,incentives=i,incentive_hulls=ih,source_loss=sl,report_values=data.frame(id=names(vals),value=unname(vals)))
 for(n in names(tables))write.csv(tables[[n]],file.path(out,paste0(n,".csv")),row.names=FALSE,na="")
 writeLines(lines,file.path(out,"REPORT.md"),useBytes=TRUE)
 cat("PUBLIC_CANDIDATE_HELD: reproduced",length(tables),"tables and report\n")
}
