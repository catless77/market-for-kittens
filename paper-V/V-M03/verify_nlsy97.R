#!/usr/bin/env Rscript
# Independent raw-reference-based anchor adjudication and fixed household split.
# Cognitive score valid-presence only; no relationship with outcome computed.
args<-commandArgs(trailingOnly=TRUE);stopifnot(length(args)==4)
m<-read.delim(file.path(args[1],"variable-map.tsv"),colClasses="character",check.names=FALSE)
d<-read.csv(file.path(args[1],"selected.csv"),colClasses="integer",check.names=FALSE)
code<-read.delim(args[2],colClasses="character");validcodes<-as.integer(code$code);core<-as.integer(code$code[code$status=="IT_CORE"])
stopifnot(nrow(d)==8984L,length(validcodes)==506L,identical(sort(core),c(1000L,1010L,1020L,1040L,1060L,1100L,1110L)))
key<-paste(m$year,m$question,sep="|");stopifnot(!anyDuplicated(key))
refs<-setNames(m$ref,key)
get<-function(y,q){r<-refs[[paste(y,q,sep="|")]];d[[r]]}
n<-nrow(d);pid<-get(1997,"PUBID");hh<-get(1997,"SIDCODE");by<-get(1997,"KEY!BDATE_Y");bm<-get(1997,"KEY!BDATE_M")
stopifnot(!anyDuplicated(pid),all(pid>0))
month<-function(y,m) ifelse(y>=1900&y<=2025&m>=1&m<=12,12*y+m-1,NA_real_)
birth<-month(by,bm);ty<-get("XRND","ASVAB_TEST_DATE~Y");tm<-get("XRND","ASVAB_TEST_DATE~M");tmv<-month(ty,tm)
pct<-get("XRND","ASVAB_MATH_VERBAL_SCORE_PCT")
rawok<-pct>=0&pct<=100000
stopifnot(sum(rawok)==7093L)
screen<-rawok & !is.na(birth) & !is.na(tmv) & by %in% 1980:1984 & ty %in% 1997:1998 & tmv>=birth & tmv-birth<216 & hh>0
screen[is.na(screen)]<-FALSE
pre<-rep(FALSE,n);ever<-rep(FALSE,n);history<-rep(FALSE,n)
anchor_date<-rep(Inf,n);anchor_state<-rep("NO_ANCHOR",n);anchor_main<-rep("NO_ANCHOR",n)
observed_n<-integer(n);wave_state<-matrix("NOT_OBS",nrow=n,ncol=14)
for(y in 1997:2010){
 age<-get(y,"CV_AGE_INT_DATE")
 im<-get(y,if(y==1997)"CV_INTERVIEW_DATE_M" else "CV_INTERVIEW_DATE~M")
 iy<-get(y,if(y==1997)"CV_INTERVIEW_DATE_Y" else "CV_INTERVIEW_DATE~Y")
 dt<-month(iy,im);delta<-dt-birth
 coherent<-!is.na(dt)&!is.na(birth)&age>=12&age<=30&delta>=0&(age==floor(delta/12)|(delta%%12==0&age==floor(delta/12)-1))
 coherent[is.na(coherent)]<-FALSE
 uidq<-m$question[m$year==as.character(y)&grepl("^YEMP_UID\\.[0-9]+$",m$question)]
 suffix<-sort(sub("^YEMP_UID","",uidq))
 uid<-sapply(suffix,function(s)get(y,paste0("YEMP_UID",s)))
 flag<-sapply(suffix,function(s)get(y,paste0("YEMP_CURFLAG",s)))
 occ<-sapply(suffix,function(s)get(y,paste0("YEMP_OCCODE-2002",s)))
 main<-get(y,"CV_MAINJOB_FLG")
 actual<-uid>0;active<-actual&flag==1
 nd<-rowSums(actual)
 # independent duplicate detection and valid unique positive report
 unique_slot<-matrix(TRUE,nrow=n,ncol=ncol(uid))
 for(j in seq_len(ncol(uid))) for(k in seq_len(ncol(uid))) if(j!=k) unique_slot[,j]<-unique_slot[,j]&!(actual[,j]&actual[,k]&uid[,j]==uid[,k])
 duplicate<-rowSums(actual&!unique_slot)>0
 absent<-function(v) v==-4L|v==-5L|is.na(v)
 orphan<-rowSums(!actual&(!absent(uid)|!absent(flag)|!absent(occ)))>0
 flag_known<-rowSums(actual&!(flag==0L|flag==1L))==0
 occ_core<-matrix(occ %in% core,nrow=n)
 occ_known<-matrix(occ %in% validcodes,nrow=n)
 positive<-rowSums(active&unique_slot&occ_core)>0
 past<-rowSums(actual&unique_slot&occ_core)>0
 mainvalid<-main>=1&main<=ncol(uid)
 mi<-pmin(pmax(main,1L),ncol(uid));pos<-cbind(seq_len(n),mi)
 mainvalid<-mainvalid&actual[pos]
 conflict<-(!absent(main)&!mainvalid)|(rowSums(active)>0&mainvalid&flag[pos]!=1)
 clean<-nd>0&!duplicate&!orphan&!conflict&flag_known
 status<-rep("UNKNOWN",n)
 status[clean&rowSums(active)>0&rowSums(active&(!occ_known|occ_core))==0]<-"CURRENT_ALL_REPORTED_NONCORE"
 status[clean&rowSums(active)==0]<-"NO_CURRENT_RECORDED_ROSTER_JOB"
 status[positive]<-"CURRENT_CORE_DETECTED"
 mainstatus<-rep("MAIN_UNKNOWN",n)
 mainstatus[status=="NO_CURRENT_RECORDED_ROSTER_JOB"]<-"MAIN_NO_CURRENT"
 mactive<-mainvalid&unique_slot[pos]&flag[pos]==1&occ_known[pos]
 mainstatus[mactive&!occ_core[pos]]<-"MAIN_CURRENT_NONCORE"
 mainstatus[mactive&occ_core[pos]]<-"MAIN_CURRENT_CORE"
 pre<-pre|(coherent&age<18&past)
 ok<-screen&coherent&age>=18&age<=25&dt>tmv
 ok[is.na(ok)]<-FALSE
 observed_n<-observed_n+ok
 wave_state[ok,y-1996]<-status[ok]
 ever<-ever|(ok&positive);history<-history|(ok&past)
 a<-ok&age>=24&dt<anchor_date;a[is.na(a)]<-FALSE
 anchor_date[a]<-dt[a];anchor_state[a]<-status[a];anchor_main[a]<-mainstatus[a]
}
eligible<-screen&!pre
x<-read.delim(file.path(args[3],"private-person.tsv"),colClasses="character")
ix<-match(pid[eligible],as.integer(x$pid))
stopifnot(length(ix)==nrow(x),!anyNA(ix),all(as.integer(x$hh[ix])==hh[eligible]),
 all(x$state[ix]==anchor_state[eligible]),all(x$mainstate[ix]==anchor_main[eligible]),
 all(as.integer(x$ever_current[ix])==as.integer(ever[eligible])),
 all(as.integer(x$ever_history[ix])==as.integer(history[eligible])),
 all(as.integer(x$anchor[ix])==as.integer(is.finite(anchor_date[eligible]))))
w<-read.delim(file.path(args[3],"private-wave.tsv"),colClasses="character")
ind<-match(as.integer(w$pid),pid);rind<-as.integer(w$round)-1996L
stopifnot(nrow(w)==sum(observed_n[eligible]),all(w$state==wave_state[cbind(ind,rind)]))
anchor<-eligible&is.finite(anchor_date)
families<-sort(unique(as.character(hh[anchor])))
RNGkind("Mersenne-Twister","Inversion","Rejection");set.seed(20261229)
held<-sample(families,floor(.25*length(families)))
hold<-as.character(hh)%in%held
summ<-function(mask){
 st<-anchor_state[mask];h<-hh[mask];p<-st=="CURRENT_CORE_DETECTED";known<-st!="UNKNOWN"
 sizes<-table(h[p])
 c(people=length(st),households=length(unique(h)),positive=sum(p),positive_households=length(sizes),
   noncore=sum(st=="CURRENT_ALL_REPORTED_NONCORE"),no_current=sum(st=="NO_CURRENT_RECORDED_ROSTER_JOB"),
   unknown=sum(!known),event_concentration_proxy=if(sum(p))sum(p)^2/sum(sizes^2) else 0)
}
o<-rbind(overall=summ(anchor),development=summ(anchor&!hold),holdout=summ(anchor&hold))
stopifnot(length(intersect(unique(hh[anchor&hold]),unique(hh[anchor&!hold])))==0)
out<-args[4];dir.create(out,showWarnings=FALSE)
write.table(data.frame(group=rownames(o),o,row.names=NULL),file=file.path(out,"household-support.tsv"),sep="\t",quote=FALSE,row.names=FALSE)
# Design gate applies solely to the fixed primary anchor, not larger any-wave counts.
gate<-o["overall","positive"]>=100&o["holdout","positive"]>=25
writeLines(c(sprintf("numeric_guard_met=%s",ifelse(gate,"true","false")),
 "score_outcome_association_fitted=false","inference_admitted=false"),file.path(out,"gate.txt"))
cat("PASS: independent R raw-reference primary/secondary cohort, state and person-wave equality; fixed household split no leakage\n")
