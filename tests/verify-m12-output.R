#!/usr/bin/env Rscript
# Independent implementation: no source() of M12 or any production model.
args<-commandArgs(TRUE);out<-if(length(args))args[1]else"results-m12";prior<-if(length(args)>1)args[2]else"."
rd<-function(p)read.csv(p,stringsAsFactors=FALSE,check.names=FALSE,na.strings=c("","NA"))
o<-function(p)rd(file.path(out,paste0(p,".csv")));s<-function(p)rd(file.path(prior,p))
n<-0L;ck<-function(x,msg){if(!isTRUE(x))stop("M12 verify: ",msg,call.=FALSE);n<<-n+1L}
eq<-function(x,y)length(x)==length(y)&&identical(as.vector(is.na(x)),as.vector(is.na(y)))&&all(abs(x-y)<=1e-9*pmax(1,abs(x),abs(y)),na.rm=TRUE)
key<-function(d,k=names(d))do.call(paste,c(unname(d[k]),sep="|"))
C<-o("claims");E<-o("evidence");L<-o("links");D<-o("design");Z<-o("adjudication")
ck(identical(C,rd("data/m12-claims.csv"))&&identical(L,rd("data/m12-links.csv"))&&identical(E[names(rd("data/m12-evidence.csv"))],rd("data/m12-evidence.csv")),"register snapshots")
Q<-o("input_receipt");p<-ifelse(Q$base=="prior",file.path(prior,Q$file),Q$file)
ck(nrow(Q)==120&&!anyDuplicated(key(Q,c("base","file")))&&all(file.exists(p))&&all(file.info(p)$size==Q$bytes)&&identical(unname(tools::md5sum(p)),Q$md5),"120 actual receipt witnesses")
old<-s("results-m11/upstream_receipt.csv");i<-match(old$file,Q$file);ck(length(i)==90&&!anyNA(i)&&identical(old$md5,Q$md5[i]),"prior chain retained")
ck(identical(o("estimands"),s("results-m11/estimands.csv"))&&nrow(o("estimands"))==15&&all(o("estimands")$status=="NOT_IDENTIFIED")&&identical(o("hypotheses"),s("results-m11/hypotheses.csv")),"no empirical promotion")
ck(nrow(C)==50&&nrow(E)==59&&nrow(L)==101&&!anyDuplicated(C$id)&&!anyDuplicated(E$id)&&setequal(L$claim_id,C$id)&&all(L$evidence_id%in%E$id),"closed graph")
# Reconstruct all evidence values directly from M11/M0/M3, separately from output-adjudication logic.
sources<-list("m11/evidence"=s("results-m11/evidence.csv"),"m11/model_hulls"=s("results-m11/model_hulls.csv"),"m11/model_facts"=s("results-m11/model_facts.csv"),"m11/adversarial_status"=s("results-m11/adversarial_status.csv"),m0=rd("data/observations.csv"),m3=rd("data/m3-stakeholder-evidence.csv"))
for(i in seq_len(nrow(E))){
 e<-E[i,];if(is.na(e$artifact)){ck(is.na(e$observed)&&is.na(e$eligible)&&is.na(e$witness_id),"no invented source value");next}
 a<-sources[[e$artifact]];k<-strsplit(e$key,"|",fixed=TRUE)[[1]]
 j<-switch(e$artifact,"m11/evidence"=which(a$id==k),"m11/model_hulls"=which(a$model==k[1]&a$domain==k[2]&a$metric==k[3]),"m11/model_facts"=which(a$model==k[1]&a$domain==k[2]&a$metric==k[3]),"m11/adversarial_status"=which(a$domain==k[1]&a$target==k[2]),m0=which(a$obs_id==k),m3=which(a$claim_id==k))
 ck(length(j)==1&&eq(e$observed,a[[e$field]][j])&&eq(e$observed,e$expected),"actual evidence correspondence")
 if(e$family=="model"){
  eligible<-if(e$artifact=="m11/model_hulls")a$defined[j]else a$eligible[j];ck(eligible==e$eligible&&e$observed<=eligible,"witness denominator")
  if(e$artifact=="m11/model_hulls")ck(e$witness_id==if(e$field=="negative")a$lo_id[j]else a$hi_id[j],"extremal hull identifier")
  if(e$artifact=="m11/adversarial_status")ck(if(e$observed>0)e$witness_id==paste(a$scenario[j],a$policy[j],sep="@")else is.na(e$witness_id),"M8 witness identifier")
 }
}
axes<-c("source_policy","access","dependency","min_clusters","search")
want<-expand.grid(source_policy=c("all","no_critic","no_operator","no_mentor","no_external","no_model","no_interested"),
 access=c("include_carried","current_only"),dependency=c("named_producers","conservative"),min_clusters=1:2,search=c("reference","reference_adaptive","full"),stringsAsFactors=FALSE)
ck(nrow(D)==168&&!anyDuplicated(key(D,axes))&&setequal(key(D,axes),key(want,axes))&&nrow(Z)==8400&&!anyDuplicated(key(Z,c("claim_id","design_id"))),"complete design")
# Independent status oracle uses explicit set operations.
X<-merge(L,E,by.x="evidence_id",by.y="id",sort=FALSE);tab<-split(X,X$claim_id)
for(i in seq_len(nrow(D))){
 d<-D[i,];f<-c("critic","operator","mentor","external","model")
 if(d$source_policy=="no_interested")f<-c("external","model")else if(d$source_policy!="all")f<-setdiff(f,substring(d$source_policy,4))
 mask<-E$id[E$family%in%f & (d$access!="current_only"|E$access!="carried") & (E$domain=="any"|E$domain=="reference"|d$search=="full"|(d$search=="reference_adaptive"&E$domain=="directed"))]
 zz<-Z[Z$design_id==d$design_id,];ck(setequal(zz$claim_id,C$id)&&nrow(zz)==50,"design claim coverage")
 for(j in seq_len(nrow(C))){
  c<-C[j,];y<-tab[[c$id]];y<-y[y$evidence_id%in%mask,];r<-zz[zz$claim_id==c$id,]
  rel<-y$role;doc<-y[rel=="content",];prods<-unique(doc$producer)
  if(d$dependency=="conservative"){prods<-unique(ifelse(prods%in%c("operator","mentor"),"ecosystem",ifelse(prods%in%c("hh","habr"),"external",prods)))}
  w<-y[rel%in%c("witness","counterwitness"),];pos<-sum(w$observed>0,na.rm=TRUE);elig<-sum(w$eligible>0,na.rm=TRUE)
  status<-"NO_ADMITTED_SOURCE"
  if(c$scope=="target"){
   status<-"NOT_IDENTIFIED";if("allegation"%in%rel&&"counteraccount"%in%rel)status<-"CONTESTED_ACCOUNTS_NOT_IDENTIFIED"
  }else if(c$scope%in%c("document","attributed")&&nrow(doc)>0){
   if("inspected"%in%doc$access)status<-if(c$scope=="document")"DOCUMENT_CONTENT_VERIFIED"else"ATTRIBUTED_ACCOUNT_OBSERVED"
   else status<-if(c$scope=="document")"HISTORICAL_REGISTER_ONLY"else"HISTORICAL_ACCOUNT_ONLY"
  }else if(c$scope=="pattern"&&nrow(doc)>0){
   status<-"INSUFFICIENT_REPORT_PATTERN"
   two_producers<-length(unique(doc$producer))>=2;two_views<-all(c("operator","external")%in%doc$family)
   if(length(prods)>=d$min_clusters&&((c$id=="T01"&&two_producers)||(c$id=="T02"&&two_views)))status<-"SCOPED_REPORT_PATTERN"
  }else if(c$scope=="inference"&&"scope_defect"%in%rel)status<-"INFERENCE_NOT_LICENSED"
  else if(c$scope=="arithmetic"&&"anchor"%in%rel)status<-"CONDITIONAL_ARITHMETIC"
  else if(c$scope%in%c("model_exists","model_universal")){
   status<-"NO_ELIGIBLE_MODEL_EVIDENCE"
   if(elig>0){
    if(c$scope=="model_exists"){
     status<-"NO_WITNESS_IN_RETAINED_SEARCH";if(pos>0&&(c$id!="S01"||pos==2))status<-"CONDITIONAL_WITNESS"
    }else{
     status<-"NOT_FALSIFIED_IN_RETAINED_SEARCH";if(pos>0)status<-"CONDITIONAL_COUNTEREXAMPLE"
    }
   }
  }
  ck(nrow(r)==1&&r$scope==c$scope&&r$status==status&&!r$actual_target_identified&&eq(c(r$active_links,r$content_clusters,r$allegations,r$counteraccounts,r$mechanism_links,r$positive_witness_links,r$eligible_search_links),c(nrow(y),length(prods),sum(rel=="allegation"),sum(rel=="counteraccount"),sum(rel=="mechanism"),pos,elig)),paste("adjudication",d$design_id,c$id))
 }
}
b<-D[D$source_policy=="all"&D$access=="include_carried"&D$dependency=="named_producers"&D$min_clusters==1&D$search=="full",]$design_id
t<-D[D$source_policy=="all"&D$access=="current_only"&D$dependency=="conservative"&D$min_clusters==2&D$search=="full",]$design_id
ck(identical(unname(as.matrix(o("baseline"))),unname(as.matrix(Z[Z$design_id==b,]))),"baseline exact")
ck(identical(unname(as.matrix(o("strict"))),unname(as.matrix(Z[Z$design_id==t,]))),"strict exact")
R<-o("claim_sensitivity");ck(nrow(R)==50&&!anyDuplicated(R$claim_id),"claim sensitivity coverage")
for(i in seq_len(nrow(C))){z<-Z[Z$claim_id==C$id[i],];r<-R[R$claim_id==C$id[i],];bs<-z$status[z$design_id==b];ts<-z$status[z$design_id==t];ck(r$baseline==bs&&r$strict==ts&&r$designs==168&&r$same_as_baseline==sum(z$status==bs)&&r$distinct_statuses==length(unique(z$status))&&setequal(strsplit(r$statuses,"|",fixed=TRUE)[[1]],z$status),"claim sensitivity")}
P<-o("paired_sensitivity");T<-o("transitions");pseen<-tseen<-integer()
# Match each contrast using merge on held axes (not production split), independently tabulate observed transitions.
for(axis in axes){
 lev<-unique(D[[axis]])
 for(pair in combn(lev,2,simplify=FALSE)){
  left<-D[D[[axis]]==pair[1],];right<-D[D[[axis]]==pair[2],]
  m<-merge(left,right,by=setdiff(axes,axis),suffixes=c(".l",".r"),sort=FALSE)
  for(id in C$id){
   y<-Z[Z$claim_id==id,];from<-y$status[match(m$design_id.l,y$design_id)];to<-y$status[match(m$design_id.r,y$design_id)]
   i<-which(P$axis==axis&P$low==as.character(pair[1])&P$high==as.character(pair[2])&P$claim_id==id)
   ck(length(i)==1&&P$pairs[i]==nrow(m)&&P$changed[i]==sum(from!=to),"matched pair rates");pseen<-c(pseen,i)
  }
  # Full crossed claim x design pair set, independently counted.
  yy<-merge(Z[,c("design_id","claim_id","status")],m[c("design_id.l","design_id.r")],by.x="design_id",by.y="design_id.l");zz<-Z[,c("design_id","claim_id","status")];names(zz)<-c("design_id.r","claim_id","to");yy<-merge(yy,zz,by=c("design_id.r","claim_id"))
  count<-table(paste(yy$status,yy$to,sep="|"));i<-which(T$axis==axis&T$low==as.character(pair[1])&T$high==as.character(pair[2]));k<-paste(T$from[i],T$to[i],sep="|")
  ck(setequal(k,names(count))&&eq(T$Freq[i],as.numeric(count[k])),"transition contingency");tseen<-c(tseen,i)
 }
}
ck(nrow(P)==1350&&identical(sort(pseen),seq_len(nrow(P)))&&identical(sort(tseen),seq_len(nrow(T))),"complete sensitivity rows")
de<-o("source_deletion");ck(nrow(de)==350&&!anyDuplicated(key(de,c("source_policy","claim_id"))),"deletion grid")
for(i in seq_len(nrow(de))){
 r<-de[i,];di<-D[D$source_policy==r$source_policy&D$access=="include_carried"&D$dependency=="named_producers"&D$min_clusters==1&D$search=="full",]$design_id
 y<-Z[Z$claim_id==r$claim_id,];ck(r$baseline==y$status[y$design_id==b]&&r$retained==y$status[y$design_id==di]&&r$changed==(r$baseline!=r$retained),"baseline source deletion")
}
# Reconstruct feasible counts via N and stage totals, unlike model component enumeration.
B<-o("mentor_count_sensitivity");ck(nrow(B)==18&&!anyDuplicated(key(B,c("tolerance","metric"))),"count sensitivity coverage")
for(tol in c(0,5,10)){
 w<-expand.grid(n=(1200-tol):(1200+tol),search=(390-tol):(390+tol),offer=(300-tol):(300+tol),ongoing=(370-tol):(370+tol),KEEP.OUT.ATTRS=FALSE)
 w$no_offer<-w$search-w$offer;w$dropout<-w$n-w$search-w$ongoing;w<-w[abs(w$no_offer-90)<=tol&abs(w$dropout-440)<=tol,]
 for(i in which(B$tolerance==tol)){
  r<-B[i,];p<-w$offer/w$n;lo<-switch(r$metric,snapshot_interview_stage=w$offer/w$search,snapshot_excluding_ongoing=w$offer/(w$n-w$ongoing),p)
  hi<-switch(r$metric,eventual_no_dropout_reentry=1-w$dropout/w$n,eventual_all_eligible=rep(1,nrow(w)),lo)
  ids<-key(w,c("n","offer","ongoing","no_offer","dropout","search"));il<-match(r$lower_id,ids);ih<-match(r$upper_id,ids)
  ck(r$allocations==nrow(w)&&!anyNA(c(il,ih))&&eq(c(r$lower,r$upper,lo[il],hi[ih]),c(min(lo),max(hi),min(lo),max(hi))),"count bounds and witnesses")
 }
}
rr<-o("rounding");ck(nrow(rr)==8&&rr$numerator[1]==32&&rr$denominator[1]==6160&&all(rr$numerator[-1]==2822)&&identical(rr$denominator[-1],4260:4266)&&eq(rr$fraction,rr$numerator/rr$denominator),"rounding correspondence")
G<-o("release_gates");U<-o("publication_disposition");ck(nrow(G)==8&&sum(G$blocking)==7&&all(G$status[G$blocking]!="PASS")&&nrow(U)==50&&all(!U$publication_authorized),"release gates")
allow<-c(sprintf("D%02d",1:9),"T01","T02","X01","X02","X03","X05","X06","X08","A03",sprintf("S%02d",1:10))
base<-o("baseline");strict<-o("strict")
for(i in seq_len(nrow(U))){
 u<-U[i,];s1<-strict$status[strict$claim_id==u$claim_id];s0<-base$status[base$claim_id==u$claim_id]
 allowed<-u$claim_id%in%allow&&s1%in%c("DOCUMENT_CONTENT_VERIFIED","SCOPED_REPORT_PATTERN","INFERENCE_NOT_LICENSED","CONDITIONAL_ARITHMETIC","CONDITIONAL_WITNESS","CONDITIONAL_COUNTEREXAMPLE","NO_WITNESS_IN_RETAINED_SEARCH")
 expected<-if(allowed)"DRAFT_SCOPED_STATEMENT"else if(u$scope=="target")"DRAFT_EVIDENCE_GAP_ONLY"else"HOLD_OR_REWRITE"
 ck(u$baseline==s0&&u$strict==s1&&u$disposition==expected,"public scope projection")
}
draft<-readLines(file.path(out,"PUBLIC-DRAFT.md"),warn=FALSE);actual<-sub("^- \\*\\*([A-Z][0-9][0-9]) - .*","\\1",grep("^- \\*\\*[A-Z][0-9][0-9] - ",draft,value=TRUE))
ck(setequal(actual,U$claim_id[U$disposition=="DRAFT_SCOPED_STATEMENT"])&&length(actual)==sum(U$disposition=="DRAFT_SCOPED_STATEMENT")&&!any(grepl("libfile_|T_ANTON|T_CRIT|belman-otvet|t.me/",draft))&&any(grepl("NOT AUTHORIZED FOR RELEASE",draft,fixed=TRUE)),"draft disclosure projection")
ck(readLines(file.path(out,"SUMMARY.txt"))[1]=="DRAFT_ONLY_EMPIRICAL_TARGETS_UNIDENTIFIED","draft marker")
cat("PASS:",n,"independent M12 output checks (complete decision table, sensitivity, arithmetic, input witnesses and draft firewall)\n")
