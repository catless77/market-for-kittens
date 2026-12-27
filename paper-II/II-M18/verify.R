options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference18.R")
X<-ref_design17();d<-read_ref11("baseline/m11/config");x<-ref_input18();A<-x$A;B<-x$B;bank<-ref_bank18(A,B)
names<-c("coverage","rounds","support","rules","dual","group_extrema","first_actions","separation","refined")
T<-setNames(lapply(names,function(n)readt(dir,n)),names)
C<-data.frame(base_environment=B$worlds$base_environment,path_id=B$worlds$path_id,trajectories=lengths(bank$groups))
compare(T$coverage,C,c("base_environment","path_id"),"REF18 coverage")
R<-T$rounds;Q<-T$refined
keys0<-c("k003 employment_zero","k003 employment_ten","k009 employment_zero","k009 employment_ten","k009 mandate")
check(identical(paste(Q$context_id,Q$objective),keys0)&&identical(unique(paste(R$context_id,R$objective)),keys0)&&!anyDuplicated(R$run_id),"REF18_CELL_SCOPE")
check(identical(Q$cap,c(0,.1,0,.1,.1))&&identical(Q$floor,c(0,0,0,0,.15)),"REF18_FIXED_OBJECTIVES")
allenv<-with(bank$seq,paste("closure",B$worlds$path_id[group],B$worlds$base_environment[group],paste(s1,s2,s3,s4,sep="."),sep=":"))
check(!anyDuplicated(allenv)&&all(A$worlds$environment[A$worlds$feedback_id=="closure"]%in%allenv),"REF18_PANEL_MEMBERSHIP")
for(n in setdiff(names,c("coverage","rounds","refined")))check(setequal(T[[n]]$run_id,R$run_id),"REF18_RUN_COVERAGE")
for(context in unique(Q$context_id)){
 ca<-X$D[X$D$context_id==context,];outer<-ref_graph15(d,B,ca,X$paths$path_id,"hidden")
 master<-A[c("worlds","kernels","demand")];g<-NULL
 for(j in which(Q$context_id==context)){
  q<-Q[j,];inh<-A$full_bounds[A$full_bounds$context_id==context&A$full_bounds$objective==q$objective,]
  check(near_ref(c(q$m17_lower,q$m17_upper),c(inh$witness_lower,inh$panel_upper),1e-12),"REF18_INHERITANCE")
  lo<-inh$witness_lower;hi<-inh$panel_upper;lid<-uid<-"M17";wtbest<-inh$panel_weight
  rr<-R[R$context_id==context&R$objective==q$objective,]
  check(nrow(rr)==q$rounds&&identical(rr$round,seq_len(nrow(rr)))&&q$rounds<=12&&all(rr$cap==q$cap&rr$floor==q$floor),"REF18_ROUND_ORDER")
  for(i in seq_len(nrow(rr))){
   s<-rr[i,];get<-function(n)T[[n]][T[[n]]$run_id==s$run_id,]
   sup<-get("support");rule<-get("rules");du<-get("dual");first<-get("first_actions");sep<-get("separation")
   if(is.null(g))g<-ref_graph15(d,master,ca,X$paths$path_id,"hidden")
   check(g$W==s$master_worlds,"REF18_MASTER_SIZE")
   m<-ref_certificate18(g,s,sup,rule,du,first)
   v<-ref_full18(outer,bank,rule,sup)
   mi<-which(master$worlds$feedback_id=="closure");ii<-match(master$worlds$environment[mi],allenv)
   check(!anyNA(ii)&&near_ref(as.vector(v[ii,c("E","D","U")]),as.vector(m[mi,c("E","D","U")]),1e-9),"REF18_MASTER_CLOSURE_CORRESPONDENCE")
   exg<-t(vapply(bank$groups,function(i)c(E=min(v[i,"E"]),D=max(v[i,"D"]),U=min(v[i,"U"]),mass_error=max(abs(v[i,"mass"]-1))),numeric(4)))
   ge<-cbind(C,as.data.frame(exg));got<-get("group_extrema");compare(got[names(ge)],ge,c("base_environment","path_id"),"REF18 group extrema")
   finite<-m[master$worlds$feedback_id!="closure",]
   ex<-c(E=min(v[,"E"],finite[,"E"]),D=max(v[,"D"],finite[,"D"]),U=min(v[,"U"],finite[,"U"]))
   check(near_ref(as.numeric(s[c("full_E","full_D","full_U")]),ex,1e-9),"REF18_FULL_EXTREMA")
   wt<-if(ex["D"]<=s$cap+1e-12)1 else s$cap/ex["D"]
   wit<-if(s$floor==0)unname(wt*ex["E"])else if(ex["E"]>=s$floor-1e-10&&ex["D"]<=s$cap+1e-10)unname(ex["U"])else NA_real_
   check(near_ref(s$stop_mix_weight,wt,1e-8)&&((is.na(wit)&&is.na(s$candidate_lower))||near_ref(wit,s$candidate_lower,1e-8)),"REF18_WITNESS")
   # Use printed primal/dual certificate values for deterministic incumbent
   # identity, after checking them independently above.
   if(!is.na(s$candidate_lower)&&s$candidate_lower>lo){lo<-s$candidate_lower;lid<-s$run_id;wtbest<-wt}
   if(s$restricted_upper<hi){hi<-s$restricted_upper;uid<-s$run_id}
   check(near_ref(c(s$incumbent_lower,s$incumbent_upper,s$gap),c(lo,hi,hi-lo),1e-10)&&lo<=hi+2e-7,"REF18_BOUNDS")
   status<-if(hi-lo<=2e-7)"CLOSED_NUMERIC"else if(i==12L)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
   check(s$status==status&&(status=="CONTINUE")== (i<nrow(rr)),"REF18_TERMINATION")
   check(identical(sep$metric,c("E","D","U")),"REF18_SEPARATION_SCOPE")
   added<-character()
   for(a in seq_len(nrow(sep))){
    z<-sep[a,];gidx<-which(B$worlds$base_environment==z$base_environment&B$worlds$path_id==z$path_id)
    idx<-bank$groups[[gidx]];ss<-as.numeric(z[paste0("s",1:4)])
    k<-idx[which(rowSums(as.matrix(bank$seq[idx,paste0("s",1:4)])==matrix(ss,length(idx),4,byrow=TRUE))==4)]
    check(length(k)==1&&z$environment==paste("closure",z$path_id,z$base_environment,paste(ss,collapse="."),sep=":"),"REF18_SEPARATION_MEMBERSHIP")
    cv<-if(z$metric=="D")max(v[,z$metric])else min(v[,z$metric])
    check(near_ref(v[k,z$metric],cv,1e-9)&&near_ref(z$closure_extreme,cv,1e-9)&&near_ref(z$full_extreme,ex[z$metric],1e-9),"REF18_SEPARATION_EXTREME")
    violation<-switch(z$metric,E=if(s$objective=="mandate")s$floor-ex["E"]else s$restricted_lower-ex["E"],D=ex["D"]-s$cap,U=if(s$objective=="mandate")s$restricted_lower-ex["U"]else NA_real_)
    check((is.na(violation)&&is.na(z$violation))||near_ref(violation,z$violation,1e-9),"REF18_VIOLATION")
    new<-status=="CONTINUE"&&!is.na(violation)&&violation>1e-8&&!z$environment%in%master$worlds$environment
    check(z$added==new,"REF18_ROW_ADMISSION")
    if(new){w<-ref_add18(A,B,z);master$worlds<-rbind(master$worlds,w$worlds);master$kernels<-rbind(master$kernels,w$kernels);added<-c(added,z$environment);g<-NULL}
   }
   check(status!="CONTINUE"||length(added)>0,"REF18_PROGRESS")
   cat("independent",s$run_id,"all 306108 closure + 1080 finite worlds; exact-support replay and global pricing; admitted",length(added),"\n");flush.console()
  }
  check(q$status==status&&near_ref(c(q$lower,q$upper,q$gap,q$lower_mix_weight),c(lo,hi,hi-lo,wtbest),1e-9)&&q$lower_source==lid&&q$upper_source==uid&&q$master_worlds==nrow(master$worlds),"REF18_FINAL_BOUNDS")
 }
}
cat("II-M18 independent verification: all five cells, all candidate rounds, complete relational closure, forward trajectory replay, global policy pricing, row membership and final bounds\n")
