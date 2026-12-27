options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference20.R")
X<-ref_design17();d<-read_ref11("baseline/m11/config");raw<-read_ref19()
names0<-c("design","coverage","oracle_groups","warm_rows","rounds","support","rules","dual","first_actions","group_extrema","separation","queries","intervals","slices")
T<-setNames(lapply(names0,function(n)readt(dir,n)),names0)
old<-readt("baseline/m19/expected","refined");initial<-readt("baseline/m19/expected","initial_oracle")
warm<-readt("baseline/m18/expected","separation");warm<-warm[warm$added,];warm<-warm[!duplicated(keys(warm,c("context_id","environment"))),]
D<-T$design;S<-T$slices;Q<-T$queries;R<-T$rounds
ids<-c("k001","k007","k003","k009")
check(identical(D$context_id,c(ids[1:2],rep(ids[3:4],each=3)))&&identical(D$slice,c("d10","d10",rep(c("d00","d10","d10_r025"),2)))&&identical(D$cap,c(.1,.1,rep(c(0,.1,.1),2)))&&all(is.infinite(D$regret_cap[D$slice!="d10_r025"])),"REF20_DESIGN")
check(near_ref(D$regret_cap[D$slice=="d10_r025"],old$upper[match(ids[3:4],old$context_id)]+.025,1e-12),"REF20_REGRET_CAP")
key<-c("context_id","slice")
for(n in c("slices","queries","rounds","intervals"))check(setequal(keys(T[[n]],key),keys(D,key)),"REF20_SLICE_SCOPE")
check(!anyDuplicated(keys(S,key))&&!anyDuplicated(Q$query_id)&&!anyDuplicated(R$run_id)&&setequal(R$query_id,Q$query_id),"REF20_QUERY_SCOPE")
for(n in c("support","rules","dual","first_actions","group_extrema","separation"))check(setequal(T[[n]]$run_id,R$run_id),"REF20_RUN_SCOPE")
check(setequal(keys(T$warm_rows,c("context_id","environment")),keys(warm,c("context_id","environment")))&&!anyDuplicated(keys(T$warm_rows,c("context_id","environment"))),"REF20_WARM_SCOPE")
for(sc in c("low_heavy_J1_B20","low_heavy_J3_B26")){
 if(length(args)>1&&!args[2]%in%X$D$context_id[X$D$scenario==sc])next
 x<-ref_input19(raw,sc);A<-x$A;B<-x$B;C<-ref_count19(A,B)
 c0<-T$coverage[T$coverage$scenario==sc,];compare(c0[names(C)],C,c("base_environment","path_id"),"REF20 coverage")
 bank<-ref_bank20(A,B)
 allenv<-with(bank$seq,paste("closure",B$worlds$path_id[group],B$worlds$base_environment[group],paste(s1,s2,s3,s4,sep="."),sep=":"))
 check(!anyDuplicated(allenv)&&all(A$worlds$environment[A$worlds$feedback_id=="closure"]%in%allenv),"REF20_PANEL_MEMBERSHIP")
 P<-ref_kernel19(A$kernels,A$worlds$environment);M<-split(A$marginal,keys(A$marginal,c("base_environment","path_id")))
 for(id in ids[ids%in%X$D$context_id[X$D$scenario==sc]]){
  if(length(args)>1&&id!=args[2])next
  ca<-X$D[X$D$context_id==id,];outer<-ref_graph15(d,B,ca,X$paths$path_id,"hidden")
  st<-d$dyn$stop_reward+sum(ca$outside_reward*d$dyn$discount^(1:3))+d$dyn$terminal_outside*d$dyn$discount^4
  rect<-vapply(seq_len(nrow(B$worlds)),function(i)ref_rect19(d,ca,M[[keys(B$worlds[i,],c("base_environment","path_id"))]],B$worlds$train_success[i]),0.0)
  or0<-ref_dp19(d,ca,P,A$worlds$train_success);oracle<-ref_exact19(d,ca,bank,B$worlds)
  prev<-initial[initial$context_id==id,]
  check(near_ref(or0,prev$oracle[match(A$worlds$environment,prev$environment)],1e-10)&&max(oracle-rect[bank$seq$group])<1e-10,"REF20_ORACLE_INHERITANCE")
  ext<-t(vapply(bank$groups,function(i)range(oracle[i]),numeric(2)))
  og<-T$oracle_groups[T$oracle_groups$context_id==id,];ge<-cbind(C,rectangular_upper=rect,oracle_min=ext[,1],oracle_max=ext[,2],oracle_method=ifelse(rect<=st+1e-12,"STOP_SANDWICH","EXACT_DP"))
  compare(og[names(ge)],ge,c("base_environment","path_id"),"REF20 oracle groups")
  master<-A[c("worlds","kernels","demand")];m_oracle<-or0
  W<-T$warm_rows[T$warm_rows$context_id==id,];w0<-warm[warm$context_id==id,]
  if(nrow(W)){
   compare(W[names(W)!="oracle"],w0[setdiff(names(W),"oracle")],c("context_id","environment"),"REF20 warm correspondence")
   for(i in seq_len(nrow(W))){
    z<-W[i,];k<-match(z$environment,allenv);check(!is.na(k)&&near_ref(z$oracle,oracle[k],1e-10)&&!z$environment%in%master$worlds$environment,"REF20_WARM_MEMBERSHIP")
    a<-ref_add18(A,B,z);master$worlds<-rbind(master$worlds,a$worlds);master$kernels<-rbind(master$kernels,a$kernels);m_oracle<-c(m_oracle,oracle[k])
   }
  }
  g<-NULL
  for(di in which(D$context_id==id)){
   design<-D[di,];slice<-design$slice;qs<-Q[Q$context_id==id&Q$slice==slice,];sl<-S[S$context_id==id&S$slice==slice,]
   check(nrow(qs)==sl$queries&&nrow(qs)>=2&&nrow(qs)<=14&&identical(qs$w[1:2],c(0,1))&&!anyDuplicated(qs$w),"REF20_PREFERENCE_PLAN")
   check(all(qs$cap==design$cap&qs$regret_cap==design$regret_cap)&&sl$cap==design$cap&&sl$regret_cap==design$regret_cap,"REF20_SLICE_DOMAIN")
   for(qi in seq_len(nrow(qs))){
    q<-qs[qi,]
    if(qi>2){
     before<-qs[seq_len(qi-1L),];before<-before[order(before$w),]
     ints<-lapply(seq_len(nrow(before)-1L),function(j)ref_interval20(before[j,],before[j+1L,]));gaps<-vapply(ints,function(z)z["gap"],0.0);j<-which.max(gaps)
     w<-ints[[j]]["at"];a<-before$w[j];b<-before$w[j+1L];if(w<=a+1e-9||w>=b-1e-9)w<-(a+b)/2
     check(max(gaps)>2e-4-1e-10&&near_ref(q$w,w,1e-8),"REF20_ADAPTIVE_WEIGHT")
    }
    rr<-R[R$query_id==q$query_id,];check(nrow(rr)==q$rounds&&identical(rr$round,seq_len(nrow(rr)))&&q$rounds<=12&&all(rr$w==q$w&rr$cap==q$cap&rr$regret_cap==q$regret_cap),"REF20_ROUND_ORDER")
    low<- -Inf;hi<-Inf;best<-NULL;uid<-NA_character_
    for(ri in seq_len(nrow(rr))){
     s<-rr[ri,];get<-function(n)T[[n]][T[[n]]$run_id==s$run_id,]
     if(is.null(g))g<-ref_graph15(d,master,ca,X$paths$path_id,"hidden")
     check(g$W==s$master_worlds&&identical(g$env,master$worlds$environment),"REF20_MASTER_SCOPE")
     m<-ref_master20(g,s,get("support"),get("rules"),get("dual"),get("first_actions"),m_oracle)
     v<-ref_full18(outer,bank,get("rules"),get("support"));mc<-which(master$worlds$feedback_id=="closure");ix<-match(master$worlds$environment[mc],allenv)
     check(!anyNA(ix)&&near_ref(as.vector(v[ix,c("E","D","U")]),as.vector(m[mc,c("E","D","U")]),1e-9),"REF20_MASTER_REPLAY")
     regret<-oracle-v[,"U"];mr<-m_oracle-m[,"U"];check(min(regret,mr)>=-1e-8,"REF20_REGRET_NONNEGATIVE")
     exg<-t(vapply(bank$groups,function(i)c(E=min(v[i,"E"]),D=max(v[i,"D"]),U=min(v[i,"U"]),mass_error=max(abs(v[i,"mass"]-1)),regret_max=max(regret[i])),numeric(5)))
     ge<-cbind(C,as.data.frame(exg));got<-get("group_extrema");compare(got[names(ge)],ge,c("base_environment","path_id"),"REF20 group extrema")
     f<-m[-mc,,drop=FALSE];ex<-c(E=min(v[,"E"],f[,"E"]),D=max(v[,"D"],f[,"D"]),U=min(v[,"U"],f[,"U"]),R=max(regret,mr[-mc]))
     check(near_ref(as.numeric(s[c("full_E","full_D","full_U","full_R")]),ex,1e-9),"REF20_FULL_EXTREMA")
     feasible<-ex["D"]<=s$cap+1e-8&&ex["R"]<=s$regret_cap+1e-8;val<-s$w*ex["E"]+(1-s$w)*ex["U"]
     check(s$feasible==feasible&&near_ref(s$candidate_score,val,1e-9),"REF20_FEASIBLE_SCORE")
     if(feasible&&s$candidate_score>low){low<-s$candidate_score;best<-s}
     if(s$restricted_upper<hi){hi<-s$restricted_upper;uid<-s$run_id}
     check(near_ref(c(s$incumbent_lower,s$incumbent_upper,s$gap),c(low,hi,hi-low),1e-10)&&low<=hi+2e-7,"REF20_BOUND_NESTING")
     status<-if(hi-low<=2e-7)"CLOSED_NUMERIC"else if(ri==12L)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
     check(s$status==status&&(status=="CONTINUE")==(ri<nrow(rr)),"REF20_TERMINATION")
     sep<-get("separation");check(identical(sep$metric,c("E","D","U","R")),"REF20_SEPARATION_SCOPE")
     add<-character()
     for(j in seq_len(nrow(sep))){
      z<-sep[j,];k<-match(z$environment,allenv);sg<-if(!is.na(k))bank$seq[k,]else NULL
      check(!is.na(k)&&z$base_environment==B$worlds$base_environment[sg$group]&&z$path_id==B$worlds$path_id[sg$group]&&all(as.numeric(z[paste0("s",1:4)])==as.numeric(sg[paste0("s",1:4)])),"REF20_SEPARATION_MEMBERSHIP")
      ce<-switch(z$metric,E=min(v[,"E"]),D=max(v[,"D"]),U=min(v[,"U"]),R=max(regret));actual<-if(z$metric=="R")regret[k]else v[k,z$metric]
      check(near_ref(c(z$closure_extreme,z$full_extreme,actual),c(ce,ex[z$metric],ce),1e-9),"REF20_SEPARATION_EXTREME")
      viol<-switch(z$metric,E=if(s$w>0)s$restricted_E-ex["E"]else NA_real_,D=ex["D"]-s$cap,U=if(s$w<1)s$restricted_U-ex["U"]else NA_real_,R=if(is.finite(s$regret_cap))ex["R"]-s$regret_cap else NA_real_)
      check((is.na(viol)&&is.na(z$violation))||near_ref(viol,z$violation,1e-9),"REF20_VIOLATION")
      new<-status=="CONTINUE"&&!is.na(viol)&&viol>1e-8&&!z$environment%in%master$worlds$environment
      check(z$added==new,"REF20_ROW_ADMISSION")
      if(new){a<-ref_add18(A,B,z);master$worlds<-rbind(master$worlds,a$worlds);master$kernels<-rbind(master$kernels,a$kernels);m_oracle<-c(m_oracle,oracle[k]);g<-NULL;add<-c(add,z$environment)}
     }
     check(status!="CONTINUE"||length(add)>0,"REF20_PROGRESS")
     cat("independent",s$run_id,"exact full trajectory replay and global support pricing; admitted",length(add),"\n");flush.console()
    }
    check(!is.null(best)&&q$status==status&&near_ref(as.numeric(q[c("E","D","U","R","lower","upper","gap")]),c(as.numeric(best[c("full_E","full_D","full_U","full_R")]),low,hi,hi-low),1e-9),"REF20_QUERY_RESULT")
    b<-rr[rr$run_id==q$witness_run,];u<-rr[rr$run_id==q$upper_run,]
    check(nrow(b)==1&&nrow(u)==1&&b$feasible&&near_ref(b$candidate_score,q$lower,1e-10)&&near_ref(u$restricted_upper,q$upper,1e-10),"REF20_QUERY_SOURCE")
   }
   a<-qs[order(qs$w),];I<-T$intervals[T$intervals$context_id==id&T$intervals$slice==slice,]
   check(nrow(I)==nrow(a)-1L&&identical(I$left_query,a$query_id[-nrow(a)])&&identical(I$right_query,a$query_id[-1]),"REF20_INTERVAL_PARTITION")
   gaps<-numeric(nrow(I))
   for(i in seq_len(nrow(I))){
    z<-ref_interval20(a[i,],a[i+1L,]);gaps[i]<-z["gap"]
    check(near_ref(as.numeric(I[i,c("w_left","w_right","max_score_gap","w_at_gap")]),c(a$w[i],a$w[i+1L],z["gap"],z["at"]),1e-9),"REF20_INTERVAL_BOUND")
    check((is.na(I$crossing[i])&&is.na(z["cross"]))||near_ref(I$crossing[i],z["cross"],1e-9),"REF20_INTERVAL_CROSS")
    check(I$status[i]==if(z["gap"]<=2e-4)"CERTIFIED_RESOLUTION"else"BOUNDED_RESIDUAL","REF20_INTERVAL_STATUS")
   }
   check(near_ref(sl$max_score_gap,max(gaps),1e-9)&&sl$rounds==sum(qs$rounds)&&sl$master_worlds==nrow(master$worlds)&&sl$status==if(max(gaps)<=2e-4)"CERTIFIED_RESOLUTION"else"BOUNDED_RESIDUAL","REF20_SLICE_RESULT")
   check(max(gaps)<=2e-4+1e-9||nrow(qs)==14,"REF20_SLICE_TERMINATION")
   cat("independent",id,slice,"continuous preference envelope",sprintf("%.7g",max(gaps)),"\n");flush.console()
  }
 }
}
cat(if(length(args)>1)paste0("II-M20 independent verification scoped to ",args[2])else"II-M20 independent verification: all eight slices; full oracle, support pricing, trajectory separation, continuous preference bounds","\n")
