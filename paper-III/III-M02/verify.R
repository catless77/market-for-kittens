source("model.R")
eq<-function(a,b)stopifnot(isTRUE(all.equal(unname(a),unname(b),tolerance=1e-10)))
fails<-function(x)stopifnot(inherits(try(force(x),silent=TRUE),"try-error"))
# Independent small-count brute force, allocating each record with missing
# G and/or P to each compatible complete (G,P) outcome.
oracle<-function(x){
  opts<-list(); n<-0L
  for(i in 1:3)for(j in 1:3)if(x[i,j]>0){
    g<-if(i==3)1:2 else i;p<-if(j==3)1:2 else j
    idx<-as.vector(outer(g,p,function(a,b)2*(a-1)+b))
    for(k in seq_len(x[i,j])) {n<-n+1L;opts[[n]]<-idx}
  }
  tab<-as.matrix(expand.grid(opts,KEEP.OUT.ATTRS=FALSE))
  gaps<-apply(tab,1,function(y){v<-tabulate(y,4);v[1]/sum(v[1:2])-v[3]/sum(v[3:4])})
  range(gaps)
}
# Enumerate all weak compositions of total N across 9 cells independently.
compositions<-function(n,k){
 if(k==1)return(matrix(n,nrow=1))
 do.call(rbind,lapply(0:n,function(a)cbind(a,compositions(n-a,k-1))))
}
nchecks<-0L
for(N in 2:5)for(i in seq_len(nrow(comps<-compositions(N,9)))){
 x<-matrix(comps[i,],3,3,byrow=TRUE)
 if(any(rowSums(x)[1:2]==0))next
 a<-audit_gap(x); z<-oracle(x); eq(c(a$lower,a$upper),z)
 expected<-if(z[1]>.05+1e-12)"POSITIVE_MATERIAL" else if(z[2]< -.05-1e-12)"NEGATIVE_MATERIAL" else if(z[1]>= -.05-1e-12 && z[2]<=.05+1e-12)"WITHIN_MARGIN" else "UNRESOLVED"
 stopifnot(a$classification==expected)
 nchecks<-nchecks+1L
}
# Edge equality uses inclusive margin, not a significance claim.
x<-matrix(c(22,18,0,18,22,0,0,0,0),3,3,byrow=TRUE)
# diff = .10, material
stopifnot(audit_gap(x)$classification=="POSITIVE_MATERIAL")
x<-matrix(c(21,19,0,19,21,0,0,0,0),3,3,byrow=TRUE)
stopifnot(audit_gap(x)$classification=="WITHIN_MARGIN")
x<-matrix(c(30,10,10,15,20,15,10,10,10),3,3,byrow=TRUE)
a<-audit_gap(x); stopifnot(a$lower<0,a$upper>.05)
eq(a$lower,a$lower_witness["g1_public"]/a$lower_witness["g1_n"]-a$lower_witness["g0_public"]/a$lower_witness["g0_n"])
eq(a$upper,a$upper_witness["g1_public"]/a$upper_witness["g1_n"]-a$upper_witness["g0_public"]/a$upper_witness["g0_n"])
stopifnot(is.na(audit_gap(matrix(0,3,3))$lower))
fails(audit_gap(matrix(-1,3,3)))
d<-read.csv("data/historical-audit-template.csv",stringsAsFactors=FALSE)
stopifnot(nrow(d)==0,nrow(analyze_audit(d))==0)
r<-as.data.frame(as.list(setNames(c("synthetic-test","H1","partial_or_sample","100","experienced","v-test","2025-01-01","2025-01-01","2025-08-01","180","30","50","0","0","0","50","0","0","0","0"),audit_schema)),stringsAsFactors=FALSE)
# Use realistic types as R read.csv would infer.
for(nm in c("frame_units","horizon_days","publication_lag_days",audit_schema[12:20]))r[[nm]]<-as.numeric(r[[nm]])
stopifnot(analyze_audit(r)$classification=="FRAME_OR_SAMPLING_UNRESOLVED")
r$coverage<-"complete_audited_frame";stopifnot(analyze_audit(r)$classification=="POSITIVE_MATERIAL")
bad<-r;bad$frame_units<-99;fails(analyze_audit(bad))
bad<-r;bad$as_of<-"2025-01-10";fails(analyze_audit(bad))
bad<-r;bad$as_of<-"2025-08-01x";fails(analyze_audit(bad))
bad<-r;bad$question<-"H3";fails(analyze_audit(bad))
h2<-r;h2$question<-"H2";h2$horizon_days<-0;h2$as_of<-"2025-02-01";stopifnot(analyze_audit(h2)$classification=="POSITIVE_MATERIAL")
wrong<-h2;wrong$horizon_days<-180;fails(analyze_audit(wrong))
# Public source ledger admission gates: observed source != verified transaction.
s<-read.csv("data/source-register.csv",stringsAsFactors=FALSE)
c<-read.csv("data/claims.csv",stringsAsFactors=FALSE)
t<-read.csv("data/advertised-tariffs.csv",stringsAsFactors=FALSE)
stopifnot(!anyDuplicated(s$id),!anyDuplicated(c$claim_id),all(c$source_id %in% s$id),
 all(c$status %in% c("source_observed","unverified","not_retrieved","scope_excluded")),
 all(c$status[c$claim_id %in% sprintf("C%02d",2:9)]=="unverified"),
 s$admission[s$id=="T01a"]=="testimony_only",s$admission[s$id=="T02"]=="not_admitted",
 all(t$source_id=="P13"),all(t$admission=="advertised_snapshot"),nrow(t)==9,
 !anyDuplicated(t[c("service_group","menu_option")]))
eq(t$displayed_fixed_rub[t$service_group=="experienced"],c(49000,69000,129000))
eq(t$displayed_postpayment_pct[t$service_group=="experienced"],c(150,100,20))
# Independent checks on M38 selected-result correspondence.
w<-read.csv("evidence/fresh-witnesses.csv"); g<-read.csv("evidence/fresh-regimes.csv")
stopifnot(nrow(w)==2,nrow(g)==16,all(w$worlds==2457504))
for(i in seq_len(nrow(w))){
 q<-g[g$query_id==w$query_id[i],];eq(sum(q$worlds),w$worlds[i])
 for(k in c("J","E","K","FRESH"))eq(min(q[[k]]),w[[k]][i])
}
stopifnot(w$K[1]==0,w$J[2]>w$J[1],w$E[2]<w$E[1],
 abs(w$E[2]-w$K[2]-w$FRESH[2])>.002)
l<-read.csv("evidence/ledger-grid.csv")
stopifnot(nrow(l)==32,all(l$lower<=l$upper),max(l$gap)<3e-10)
z<-l[l$H==5,];eq(nrow(z),16);stopifnot(all(z$first[z$bridge==.5]=="stop"),all(z$first[z$bridge==1]!="stop"))
cat("PASS",nchecks,"exhaustive small-count comparisons; endpoint witnesses; exact margin, frame, maturity and source-admission checks; II-M38 selected evidence correspondence.\n")
