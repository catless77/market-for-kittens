# Independent output verifier: imports no model or runner.
args<-commandArgs(TRUE);stopifnot(length(args)==1);out<-args[1]
read<-function(f)read.csv(f,stringsAsFactors=FALSE,check.names=FALSE,na.strings=c("","NA"))
o<-function(n)read(file.path(out,paste0(n,".csv")))
count<-0L;ck<-function(x,m){if(!length(x)||anyNA(x)||!all(x))stop("FAIL public independent: ",m,call.=FALSE);count<<-count+length(x)}
eq<-function(x,y,m){stopifnot(length(x)==length(y));ck((is.na(x)&is.na(y))|(!is.na(x)&!is.na(y)&abs(x-y)<=1e-10*pmax(1,abs(x),abs(y))),m)}
key<-function(d,k)do.call(paste,c(unname(d[k]),sep="|"))
grid<-function(x,...){d<-expand.grid(...,KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE);k<-names(d);ck(nrow(x)==nrow(d)&&!anyDuplicated(key(x,k))&&setequal(key(x,k),key(d,k)),paste("complete grid",paste(k,collapse=",")))}
a<-read("anchors.csv");ck(identical(a$id,c("survey_yes","survey_rate","firm_n","firm_rate","case_n","case_median","habr_rate"))&&identical(as.numeric(a$value),c(2822,.662,200,.65,2602,290000,.64)),"fixed anchors")
src<-read("sources.csv");ck(identical(src$id,c(sprintf("P%02d",1:7),"M01","M02"))&&!anyDuplicated(src$url),"public source IDs")
# Exact integer rounding by interval inequalities, independent enumeration.
ns<-which(vapply(1:6000,function(n)2822/n>=.6615&&2822/n<.6625,logical(1)))
ks<-which(vapply(0:200,function(k)k/200>=.645&&k/200<.655,logical(1)))-1L
ck(identical(ns,4260:4266)&&identical(ks,129:130),"same-item rounding")
s<-o("survey");grid(s,denominator=ns,gamma=c(0,1,1.5,2,3,5,10),se_min=c(.8,.95,1),sp_min=c(.8,.95,1),coverage=c(0,.25,.5,.75,.9,1))
r<-2822/s$denominator;eq(s$reported,r,"survey count")
# Enumerate classification rectangle corners and odds ratios rather than logits.
corners<-sapply(1:4,function(i){se<-if(i%%2)s$se_min else 1;sp<-if(i<=2)s$sp_min else 1;pmin(1,pmax(0,(r+sp-1)/(se+sp-1)))})
ql<-apply(corners,1,min);qh<-apply(corners,1,max);eq(s$q_lo,ql,"error lower");eq(s$q_hi,qh,"error upper")
g<-pmax(1,s$gamma);fl<-ifelse(s$gamma==0,0,ql/(ql+g*(1-ql)));fh<-ifelse(s$gamma==0,1,qh/(qh+(1-qh)/g))
eq(s$frame_lo,fl,"selection lower");eq(s$frame_hi,fh,"selection upper")
eq(s$lower,fl*s$coverage,"population lower");eq(s$upper,fh*s$coverage+1-s$coverage,"population upper")
eq(s$width,s$upper-s$lower,"interval width");ck(s$majority_lower==(s$lower>.5),"majority")
eq(s$minimum_coverage_boundary,ifelse(fl>0,.5/fl,NA),"coverage tipping")
eq(s$gamma_majority_boundary,ifelse(s$coverage>.5,(2*s$coverage-1)*ql/(1-ql),NA),"selection tipping")
w<-o("survey_worlds");grid(w,denominator=ns,frame_prevalence=c(.25,.75))
y<-w$frame_prevalence*w$response_if_yes;n<-(1-w$frame_prevalence)*w$response_if_no
ck(w$response_if_yes>0&w$response_if_yes<=1&w$response_if_no>0&w$response_if_no<=1,"feasible response")
eq(y+n,rep(.25,nrow(w)),"same response");eq(y/(y+n),2822/w$denominator,"same reported fraction")
eq(w$reported,2822/w$denominator,"reported anchor");eq(w$overall_response,y+n,"overall response");eq(w$implied_response,y+n,"implied response");eq(w$implied_reported,y/(y+n),"implied survey");eq(w$R,w$response_if_yes/w$response_if_no,"response ratio")
f<-o("firm_equal");grid(f,firms_positive=ks,reviews_per_firm=c(5,20,100,500),sensitivity=c(.25,.5,1),fp=c(0,.002,.01),dependence=c("iid","arbitrary_equal_marginal"))
e<-f$firms_positive/200;n<-f$reviews_per_firm;ii<-f$dependence=="iid";r<-1-(1-e)^(1/n)
eq(f$firms,rep(200,nrow(f)),"firm denominator");eq(f$encounter,e,"encounter");eq(f$iid_report,r,"iid inversion")
l<-ifelse(ii,r,e/n);u<-ifelse(ii,r,e);eq(f$raw_report_lo,l,"raw report lower");eq(f$raw_report_hi,u,"raw report upper")
l<-pmax(l,f$fp);u<-pmin(u,f$sensitivity);ok<-l<=u;ck(f$feasible==ok,"incompatible scenarios");eq(f$report_lo,ifelse(ok,l,NA),"feasible lower");eq(f$report_hi,ifelse(ok,u,NA),"feasible upper")
for(end in c("lo","hi")){
  rp<-f[[paste0("report_",end)]];p<-f[[if(end=="lo")"lower"else"upper"]];wt<-f[[paste0("all_weight_",end)]]
  z<-if(end=="lo")l else u
  eq(p,ifelse(ok,(z-f$fp)/(f$sensitivity-f$fp),NA),"classification inversion")
  eq(rp[ok],(p*f$sensitivity+(1-p)*f$fp)[ok],"forward classification")
  a<-ok&ii;b<-ok&!ii;eq((1-(1-rp)^n)[a],e[a],"forward iid")
  ck(wt[b]>=-1e-12&wt[b]<=1+1e-12,"mixture range");eq((e*(wt+(1-wt)/n))[b],rp[b],"forward mixture")
  ck(is.na(wt[!b]),"no mixture asserted")
}
h<-o("firm_heterogeneous");grid(h,firms_positive=ks,pair=1:7,mean_role=c("unknown","minimum","midpoint","maximum"))
ranges<-rbind(c(5,5),c(100,100),c(5,20),c(5,100),c(5,500),c(20,100),c(100,500))
# Exhaust feasible positive-group integer totals. For unknown total, for each
# feasible positive volume choose negative-group extremes by monotonicity.
for(i in seq_len(nrow(h))){
 x<-h[i,];a<-ranges[x$pair,1];b<-ranges[x$pair,2];k<-x$firms_positive;m<-200-k
 ck(x$min_n==a&&x$max_n==b&&x$firms==200,"range identity")
 p<-seq(k*a,k*b);mean<-switch(x$mean_role,unknown=NA_real_,minimum=a,midpoint=floor((a+b)/2),maximum=b)
 eq(x$fixed_mean,mean,"mean identity")
 if(is.na(mean)){low<-k/(p+m*b);high<-p/(p+m*a)}else{
  n<-200*mean-p;keep<-n>=m*a&n<=m*b;p<-p[keep];n<-n[keep];low<-k/(p+n);high<-p/(p+n)
 }
 eq(c(x$lower,x$upper),c(min(low),max(high)),"enumerated heterogeneous bounds")
 for(end in c("lo","hi")){
  pos<-x[[paste0(end,"_pos_exp")]];neg<-x[[paste0(end,"_neg_exp")]];flags<-x[[paste0(end,"_flags")]]
  ck(pos>=k*a&&pos<=k*b&&neg>=m*a&&neg<=m*b&&flags>=k&&flags<=pos&&all(c(pos,neg,flags)==floor(c(pos,neg,flags))),"integer feasible groups")
  if(!is.na(mean))ck(pos+neg==200*mean,"fixed mean witness")
  # Explicitly distribute group exposures among individual hypothetical firms.
  allocate<-function(t,n){z<-rep(a,n);remaining<-t-n*a;for(j in seq_len(n)){v<-min(b-a,remaining);z[j]<-z[j]+v;remaining<-remaining-v};stopifnot(remaining==0);z}
  p1<-allocate(pos,k);p0<-allocate(neg,m)
  z<-rep(1,k);rem<-flags-k;for(j in seq_len(k)){v<-min(rem,p1[j]-1);z[j]<-z[j]+v;rem<-rem-v}
  ck(rem==0&&sum(z>0)==k&&sum(p1)+sum(p0)==pos+neg&&sum(z)==flags&&all(z<=p1),"explicit individual exposure witness")
  eq(flags/(pos+neg),x[[if(end=="lo")"lower"else"upper"]],"witness endpoint")
 }
}
c<-o("causal");grid(c,enrollment=c(3000,5000,10000,20000),capture_min=c(0,.5,.8,1),endpoint=c("minimum","maximum"),untreated_y=0:1)
for(i in seq_len(nrow(c))){
 x<-c[i,];possible<-2602:x$enrollment;possible<-possible[2602/possible>=x$capture_min]
 S<-if(x$endpoint=="minimum")min(possible)else max(possible)
 j<-as.numeric(x[c("n11","n10","n01","n00")]);ck(j>=0&j==floor(j),"potential outcomes integer")
 ck(sum(j)==x$enrollment&&sum(j[1:2])==S&&j[1]+j[3]==x$untreated_y*x$enrollment,"joint marginals")
 ck(x$captured==2602&&x$treated_successes==S&&x$treated_failures==x$enrollment-S&&x$unreported_successes==S-2602,"case accounting")
 eq(c(x$capture_rate,x$treated_rate,x$ATT),c(2602/S,S/x$enrollment,(j[2]-j[3])/x$enrollment),"causal endpoints")
}
i<-o("incentives");grid(i,saving=c(.05,.2,.4),delta_receipts=c(-.3,0,.3),delay_months=c(0,3,6),monthly_discount=c(0,.02,.05),q=c(0,.125,.25,.5,.75,1),false_penalty=c(0,.05,.15),loss=c(.1,.5,1,2))
# Direct comparison of two expected contributions, with distinct penalties.
pv<-i$delta_receipts*exp(-i$delay_months*log1p(i$monthly_discount))
compliant<- -i$saving-i$false_penalty*i$loss
shortcut<-pv-i$q*i$loss
G<-shortcut-compliant
eq(i$pv_delta,pv,"discounted receipts");eq(i$gain,G,"net incentive difference")
eq(i$q_boundary,(pv+i$saving+i$false_penalty*i$loss)/i$loss,"break even")
ck(i$sign==ifelse(G>1e-12,"positive",ifelse(G< -1e-12,"negative","tie")),"incentive sign")
ih<-o("incentive_hulls");grid(ih,q=c(0,.125,.25,.5,.75,1),false_penalty=c(0,.05,.15),loss=c(.1,.5,1,2))
for(j in seq_len(nrow(ih))){x<-ih[j,];z<-G[i$q==x$q&i$false_penalty==x$false_penalty&i$loss==x$loss]
 eq(c(x$rows,x$lower,x$upper,x$positive,x$negative,x$tie),c(length(z),min(z),max(z),sum(z>1e-12),sum(z< -1e-12),sum(abs(z)<=1e-12)),"policy hull")
 ck(x$strictly_discourages_all==(max(z)< -1e-12),"strict robust condition")}
d<-o("source_loss");docs<-paste0("document_",sprintf("P%02d",1:7));claims<-c(docs,"cross_report_pattern","survey_math","firm_math","causal_math","incentive_mechanism","actual_market_targets")
grid(d,mask=0:127,claim=claims)
has<-sapply(0:6,function(i)(d$mask%/%2^i)%%2==1)
want<-rep(FALSE,nrow(d));for(j in 1:7)want[d$claim==docs[j]]<-has[d$claim==docs[j],j]
for(cl in c("cross_report_pattern","survey_math","firm_math","causal_math","incentive_mechanism")){
 z<-d$claim==cl;want[z]<-switch(cl,cross_report_pattern=has[z,5]&(has[z,6]|has[z,7]),survey_math=has[z,5],firm_math=has[z,6],causal_math=has[z,3],incentive_mechanism=rep(TRUE,sum(z)))
}
ck(d$disposition==ifelse(d$claim=="actual_market_targets","NOT_IDENTIFIED",ifelse(want,"SCOPED_CANDIDATE","WITHHOLD_SOURCE_ANCHOR")),"source loss disposition")
ck(!d$actual_target_identified&!d$publication_authorized,"no target/release promotion")
# Independently derive exact report substitutions from verified tables and compare
# whole rendered report against the curated template; no imported rendering code.
pct<-function(v)sprintf("%.2f%%",100*v);rng<-function(v)paste(pct(min(v)),pct(max(v)),sep=" to ")
sv<-function(g,c){x<-s[s$gamma==g&s$coverage==c&s$se_min==1&s$sp_min==1,];rng(c(x$lower,x$upper))}
x<-f[f$firms_positive==130&f$reviews_per_firm==100&f$sensitivity==1&f$fp==0,]
he<-h[h$firms_positive==130&h$min_n==5&h$max_n==500,];hr<-function(m){a<-he[he$mean_role==m,];rng(c(a$lower,a$upper))}
co<-c[c$enrollment==5000&c$capture_min==1&c$endpoint=="minimum",];p<-function(q,f){z<-ih[ih$q==q&ih$false_penalty==f&ih$loss==1,];sprintf("%.2f to %.2f",z$lower,z$upper)}
v<-c(SURVEY_FULL=sv(1,1),SURVEY_PART=sv(1,.75),SURVEY_SEL=sv(2,1),SURVEY_BOTH=sv(2,.75),SURVEY_UNRESTRICTED=sv(0,0),
 FIRM_IID=pct(x$lower[x$dependence=="iid"]),FIRM_DEP=rng(c(x$lower[x$dependence!="iid"],x$upper[x$dependence!="iid"])),
 FIRM_HET=hr("unknown"),FIRM_MEAN=hr("midpoint"),CAUSAL_RATE=pct(co$treated_rate[1]),
 CAUSAL_ATT=paste(sprintf("%+.2f",100*min(co$ATT)),"to",sprintf("%+.2f",100*max(co$ATT))),POLICY50=p(.5,0),POLICY75=p(.75,0),POLICY_ERROR=p(.75,.15),ROBUST_COUNT=as.character(sum(ih$strictly_discourages_all)))
rv<-o("report_values");ck(identical(rv$id,names(v))&&identical(rv$value,unname(v)),"report value bindings")
template<-readLines("REPORT-template.md",encoding="UTF-8",warn=FALSE)
for(j in seq_along(v))template<-gsub(paste0("{{",names(v)[j],"}}"),v[j],template,fixed=TRUE)
report<-readLines(file.path(out,"REPORT.md"),encoding="UTF-8",warn=FALSE)
ck(identical(template,report),"exact complete public report")
ck(vapply(src$url,function(u)sum(grepl(u,report,fixed=TRUE))==1,logical(1)),"public URLs exact once")
ck(any(grepl("NOT AUTHORIZED FOR RELEASE",report,fixed=TRUE))&&any(grepl("not yet established",report,fixed=TRUE))&&!any(grepl("{{",report,fixed=TRUE)),"release/disclosure held")
cat("PASS:",count,"independent public output checks\n")
