# Independent output checker. Deliberately does not source ANY production model code.
args<-commandArgs(TRUE);stopifnot(length(args)==2);out<-args[1];prior<-args[2]
read<-function(path)read.csv(path,stringsAsFactors=FALSE,check.names=FALSE,na.strings=c("","NA"))
o<-function(name)read(file.path(out,paste0(name,".csv")))
p<-function(name)read(file.path(prior,paste0("results-m12/",name,".csv")))
s<-function(name)read(file.path("data",paste0(name,".csv")))
n<-0L;ck<-function(x,label){if(!length(x)||anyNA(x)||!all(x))stop("FAIL independent M13: ",label,call.=FALSE);n<<-n+length(x)}
close<-function(x,y){stopifnot(length(x)==length(y));(is.na(x)&is.na(y))|(!is.na(x)&!is.na(y)&abs(x-y)<=1e-10*pmax(1,abs(x),abs(y)))}
eq<-function(x,y,label)ck(close(x,y),label)
key<-function(d,k)do.call(paste,c(unname(d[k]),sep="|"))
grid<-function(x,...) {d<-expand.grid(...,KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE);k<-names(d);ck(nrow(x)==nrow(d)&&!anyDuplicated(key(x,k))&&setequal(key(x,k),key(d,k)),paste("complete design",paste(k,collapse=",")))}
z<-o("survey_coverage")
grid(z,denominator=4260:4266,gamma=c(0,1,1.5,2,3,5,10),se_min=c(.8,.95,1),sp_min=c(.8,.95,1),coverage=c(0,.25,.5,.75,.9,1))
r<-2822/z$denominator;eq(z$reported,r,"same item arithmetic")
# Independently enumerate error rectangle corners and selection-logit endpoints.
q<-sapply(1:4,function(i){se<-if(i%%2)z$se_min else 1;sp<-if(i<=2)z$sp_min else 1;pmin(1,pmax(0,(r-(1-sp))/(se+sp-1)))})
ql<-apply(q,1,min);qh<-apply(q,1,max);eq(z$q_lo,ql,"error corner lower");eq(z$q_hi,qh,"error corner upper")
fl<-ifelse(z$gamma==0,0,plogis(qlogis(ql)-log(pmax(1,z$gamma))))
fh<-ifelse(z$gamma==0,1,plogis(qlogis(qh)+log(pmax(1,z$gamma))))
eq(z$frame_lo,fl,"selection lower");eq(z$frame_hi,fh,"selection upper")
eq(z$lower,fl*z$coverage,"population lower");eq(z$upper,fh*z$coverage+1-z$coverage,"population upper")
eq(z$width,z$upper-z$lower,"population width");ck(z$majority_lower==(z$lower>.5),"majority strict")
eq(z$minimum_coverage_boundary,ifelse(fl>0,.5/fl,NA),"coverage tipping")
eq(z$gamma_majority_boundary,ifelse(z$coverage>.5,(2*z$coverage-1)*ql/(1-ql),NA),"selection tipping")
h<-o("survey_hulls");grid(h,gamma=c(0,1,1.5,2,3,5,10),coverage=c(0,.25,.5,.75,.9,1),se_sp_min=c(.8,1))
for(i in seq_len(nrow(h))){a<-h[i,];x<-z[z$gamma==a$gamma&z$coverage==a$coverage&z$se_min==a$se_sp_min&z$sp_min==a$se_sp_min,];ck(a$rows==7&&a$majority_robust==all(x$lower>.5),"survey summary count and majority");eq(c(a$lower,a$upper),c(min(x$lower),max(x$upper)),"survey hull")}
w<-o("survey_equivalence");grid(w,denominator=4260:4266,frame_prevalence=c(.25,.75))
mass1<-w$frame_prevalence*w$response_if_yes;mass0<-(1-w$frame_prevalence)*w$response_if_no
ck(w$response_if_yes>0&w$response_if_yes<=1&w$response_if_no>0&w$response_if_no<=1,"feasible response world")
eq(mass1+mass0,rep(.25,nrow(w)),"forward participation");eq(mass1/(mass1+mass0),2822/w$denominator,"forward survey observational equivalence")
eq(w$reported,2822/w$denominator,"world reported anchor");eq(w$overall_response,mass1+mass0,"world participation field");eq(w$implied_response,mass1+mass0,"world implied response");eq(w$implied_reported,mass1/(mass1+mass0),"world implied fraction");eq(w$R,w$response_if_yes/w$response_if_no,"response ratio")
f<-o("firm_dependence");grid(f,firms_positive=129:130,reviews_per_firm=c(5,20,100,500),sensitivity=c(.25,.5,1),fp=c(0,.002,.01),dependence=c("iid","arbitrary_equal_marginal"))
e<-f$firms_positive/200;nn<-f$reviews_per_firm;ii<-f$dependence=="iid";rr<-1-(1-e)^(1/nn)
eq(f$encounter,e,"encounter");eq(f$firms,rep(200,nrow(f)),"firm denominator");eq(f$iid_report,rr,"iid root")
l<-ifelse(ii,rr,e/nn);u<-ifelse(ii,rr,e);eq(f$raw_report_lo,l,"dependence raw lower");eq(f$raw_report_hi,u,"dependence raw upper")
l<-pmax(l,f$fp);u<-pmin(u,f$sensitivity);ok<-l<=u;ck(f$feasible==ok,"incompatible scenarios")
eq(f$report_lo,ifelse(ok,l,NA),"feasible report lower");eq(f$report_hi,ifelse(ok,u,NA),"feasible report upper")
ck(is.na(f$lower[!ok])&is.na(f$upper[!ok]),"infeasible no inference")
for(k in c("lo","hi")){
  rp<-f[[paste0("report_",k)]];pp<-f[[if(k=="lo")"lower"else"upper"]];wt<-f[[paste0("all_weight_",k)]]
  eq(rp[ok],(f$sensitivity*pp+f$fp*(1-pp))[ok],"forward classification")
  ck(pp[ok]>=0&pp[ok]<=1,"latent feasible")
  a<-ok&ii;eq((1-(1-rp)^nn)[a],e[a],"forward iid encounter")
  b<-ok&!ii;ck(wt[b]>=-1e-10&wt[b]<=1+1e-10,"mixture admissible")
  eq((e*(wt+(1-wt)/nn))[b],rp[b],"forward mixture marginal")
  ck(is.na(wt[!b]),"no mixture claim for IID or infeasible")
  eq(pp,ifelse(ok,((if(k=="lo")l else u)-f$fp)/(f$sensitivity-f$fp),NA),"sharp latent endpoint")
}
fh<-o("firm_hulls");grid(fh,reviews_per_firm=c(5,20,100,500),dependence=c("iid","arbitrary_equal_marginal"))
for(i in seq_len(nrow(fh))){a<-fh[i,];x<-f[f$reviews_per_firm==a$reviews_per_firm&f$dependence==a$dependence,];ck(a$rows==nrow(x)&&a$feasible==sum(x$feasible),"firm summary coverage");eq(c(a$lower,a$upper),c(min(x$lower,na.rm=TRUE),max(x$upper,na.rm=TRUE)),"firm hull")}
c<-o("causal_equivalence");grid(c,enrollment=c(3000,5000,10000,20000),capture_min=c(0,.5,.8,1),endpoint=c("minimum","maximum"),untreated_y=0:1)
for(i in seq_len(nrow(c))){
 a<-c[i,];K<-2602;possible<-K:a$enrollment;possible<-possible[K/possible>=a$capture_min]
 S<-if(a$endpoint=="minimum")min(possible)else max(possible)
 ck(a$captured==K&&a$treated_successes==S&&a$treated_failures==a$enrollment-S&&a$unreported_successes==S-K,"exact integer enumeration endpoint")
 j<-as.numeric(a[c("n11","n10","n01","n00")]);ck(j>=0&j==floor(j),"integer joint cells")
 ck(sum(j)==a$enrollment&&sum(j[1:2])==S&&j[1]+j[3]==a$untreated_y*a$enrollment,"forward treated and untreated marginal")
 eq(c(a$capture_rate,a$treated_rate,a$ATT),c(K/S,S/a$enrollment,S/a$enrollment-a$untreated_y),"causal extremal rate")
}
# Review claims: derive scope and disposition independently from actual predecessor records.
rev<-s("m13-review");u<-p("adjudication");design<-p("design");d<-o("draft_sensitivity")
pol<-c("full_method_appendix","no_synthetic_appendix","cautious_source_only")
main<-c(sprintf("D%02d",1:8),"T02","X01","X02","X03","X05","X06","X08","A03");app<-sprintf("S%02d",1:10)
ck(nrow(rev)==50&&setequal(rev$claim_id,u$claim_id)&&identical(rev,o("review")),"review registry")
grid(d,design_id=design$design_id,claim_id=rev$claim_id,policy=pol)
j<-match(key(d,c("design_id","claim_id")),key(u,c("design_id","claim_id")))
ck(!is.na(j),"prior matched row");ck(d$scope==u$scope[j]&d$prior_status==u$status[j],"actual predecessor status")
want<-rep("HOLD_OR_REWRITE",nrow(d))
want[grepl("^H",d$claim_id)]<-"EVIDENCE_GAP_ONLY"
ok<-d$claim_id%in%main & d$prior_status%in%c("DOCUMENT_CONTENT_VERIFIED","INFERENCE_NOT_LICENSED","CONDITIONAL_ARITHMETIC","SCOPED_REPORT_PATTERN") & !(d$policy==pol[3]&d$scope=="pattern")
want[ok]<-"MAIN_DRAFT"
ok<-d$claim_id%in%app & d$policy==pol[1] & ((d$scope=="model_exists"&d$prior_status%in%c("CONDITIONAL_WITNESS","NO_WITNESS_IN_RETAINED_SEARCH"))|(d$scope=="model_universal"&d$prior_status=="CONDITIONAL_COUNTEREXAMPLE"))
want[ok]<-"METHOD_APPENDIX";ck(d$disposition==want,"independent policy adjudication")
ck(!d$actual_target_identified&!d$publication_authorized,"no target or release promotion")
strict<-subset(design,source_policy=="all"&access=="current_only"&dependency=="conservative"&min_clusters==2&search=="full")$design_id
pr<-o("profile");expected<-d[d$design_id==strict&d$policy==pol[1],];rownames(expected)<-NULL
ck(identical(pr,expected)&&nrow(pr)==50,"strict public profile")
ck(identical(pr$claim_id[pr$disposition=="MAIN_DRAFT"],main)&&identical(pr$claim_id[pr$disposition=="METHOD_APPENDIX"],app),"strict public IDs")
cs<-o("claim_sensitivity");ck(identical(cs$claim_id,rev$claim_id),"claim summary IDs")
for(i in seq_len(nrow(cs))){a<-cs[i,];x<-d[d$claim_id==a$claim_id,];b<-pr$disposition[pr$claim_id==a$claim_id];ck(a$strict_full==b,"strict claim");eq(as.numeric(a[c("designs","same_as_strict","main","appendix","gap","held")]),c(nrow(x),sum(x$disposition==b),sum(x$disposition=="MAIN_DRAFT"),sum(x$disposition=="METHOD_APPENDIX"),sum(x$disposition=="EVIDENCE_GAP_ONLY"),sum(x$disposition=="HOLD_OR_REWRITE")),"claim sensitivity summary")}
pa<-o("policy_pairs");ck(nrow(pa)==3&&!anyDuplicated(key(pa,c("from","to")))&&all(pa$never_authorized),"policy pairs")
for(i in seq_len(nrow(pa))){a<-pa[i,];l<-d[d$policy==a$from,];r<-d[d$policy==a$to,];j<-match(key(l,c("design_id","claim_id")),key(r,c("design_id","claim_id")));ck(!is.na(j),"pair identity");eq(c(a$pairs,a$changed),c(nrow(l),sum(l$disposition!=r$disposition[j])),"pair sensitivity")}
for(k in c("estimands","hypotheses"))ck(identical(o(k),p(k))&&identical(o(k),s(paste0("m11-",k))),paste(k,"unchanged"))
ck(nrow(o("estimands"))==15&&all(o("estimands")$status=="NOT_IDENTIFIED"),"no empirical promotion")
g<-o("release_gates");ck(nrow(g)==9&&sum(g$blocking)==8&&all(g$status[g$blocking]!="PASS"),"release gates held")
# File-level custody: compare actual bytes to every receipt, including inherited source/output chain.
rec<-o("input_receipt");old<-p("input_receipt")
ck(nrow(rec)==143&&!anyDuplicated(key(rec,c("base","file"))),"receipt cardinality")
j<-match(key(old,c("base","file")),key(rec,c("base","file")));ck(!is.na(j),"inherited receipt inclusion")
ck(old$md5==rec$md5[j]&old$bytes==rec$bytes[j],"inherited receipt exactness")
paths<-file.path(ifelse(rec$base=="prior",prior,"."),rec$file)
ck(file.exists(paths),"receipt files present");ck(unname(tools::md5sum(paths))==rec$md5&file.info(paths)$size==rec$bytes,"receipt bytes and checksums")
ck(sum(grepl("^results-m12/",rec$file))==20L,"all M12 outputs")
# Exact public wording and every public source row against separately locked registers.
locks<-c("39935606b5432c0aba59aa62890d7684","84396e1902c07cf185d00eed1f4e035d")
ck(unname(tools::md5sum(c("data/m13-public-claims.csv","data/m13-public-sources.csv")))==locks,"public text custody")
pub<-o("public_claims");src<-o("public_sources")
ck(identical(pub,s("m13-public-claims"))&&identical(src,s("m13-public-sources")),"public register projection")
report<-readLines(file.path(out,"PUBLIC-REPORT.md"),encoding="UTF-8",warn=FALSE)
lines<-grep("^- \\*\\*[A-Z][0-9][0-9][.]\\*\\*",report,value=TRUE)
expected<-vapply(seq_len(nrow(pub)),function(i){a<-pub[i,];refs<-if(is.na(a$sources))""else paste0(" (",gsub("|",", ",a$sources,fixed=TRUE),")");paste0("- **",a$id,".** ",a$text,refs," ",a$limitation)},character(1))
ck(identical(lines,expected),"exact public claim sentences")
ck(vapply(src$url,function(url)sum(grepl(url,report,fixed=TRUE))==1,logical(1)),"public source locators exact once")
ck(!any(grepl("libfile_|T_ANTON|T_CRIT|gomafia[.]co|belman-otvet|/Volumes/|@go_president|t[.]me/",report)),"no disallowed locators")
ck(any(grepl("NOT AUTHORIZED FOR RELEASE",report,fixed=TRUE))&&any(grepl("not independent human peer review",report,fixed=TRUE)),"explicit held and review status")
pct<-function(v)sprintf("%.2f",100*v)
for(i in 1:5){gg<-c(1,1,2,2,0)[i];cc<-c(1,.75,1,.75,0)[i];x<-z[z$gamma==gg&z$coverage==cc&z$se_min==1&z$sp_min==1,];t<-paste0(pct(min(x$lower)),"% to ",pct(max(x$upper)),"%");ck(any(grepl(t,report,fixed=TRUE)),"published conditional survey interval")}
x<-f[f$firms_positive==130&f$reviews_per_firm==100&f$sensitivity==1&f$fp==0,];a<-x[x$dependence=="iid",];b<-x[x$dependence!="iid",];ck(any(grepl(paste0("iid result is ",pct(a$lower),"%; arbitrary dependence permits ",pct(b$lower),"% to ",pct(b$upper),"%"),report,fixed=TRUE)),"published firm counterexample")
x<-c[c$enrollment==5000&c$capture_min==1&c$endpoint=="minimum",];ck(any(grepl(paste0(pct(min(x$ATT))," to +",pct(max(x$ATT))),report,fixed=TRUE)),"published causal counterexample")
w<-w[w$denominator==4263,];for(i in seq_len(nrow(w)))ck(any(grepl(paste0(pct(w$response_if_yes[i]),"%/",pct(w$response_if_no[i]),"%"),report,fixed=TRUE)),"published response world")
cat("PASS:",n,"independent M13 emitted-output checks (no production source imported)\n")
