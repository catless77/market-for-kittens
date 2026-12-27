options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference21.R")
X<-ref_design17();d<-read_ref11("baseline/m11/config");raw<-read_ref19()
x<-ref_input19(raw,"high_heavy_J2_B26");A<-x$A;B<-x$B;C<-ref_count19(A,B)
names0<-c("design","coverage","oracle_groups","rounds","support","rules","dual","first_actions","group_bounds","separation","queries","intervals","slices")
T<-setNames(lapply(names0,function(n)readt(dir,n)),names0)
compare(T$coverage[names(C)],C,c("base_environment","path_id"),"REF21 coverage")
check(sum(C$trajectories)==17881830&&nrow(C)==240,"REF21_WORLD_COUNT")
D<-T$design;S<-T$slices;Q<-T$queries;R<-T$rounds;ids<-c("k002","k008");key<-c("context_id","slice")
check(identical(D$context_id,rep(ids,each=3))&&identical(D$slice,rep(c("d00","d10","d10_r025"),2))&&identical(D$cap,rep(c(0,.1,.1),2))&&all(is.infinite(D$regret_cap[D$slice!="d10_r025"])),"REF21_DESIGN")
old<-readt("baseline/m19/expected","refined")
check(near_ref(D$regret_cap[D$slice=="d10_r025"],old$upper[match(ids,old$context_id)]+.025,1e-12),"REF21_REGRET_CAP")
for(n in c("slices","queries","rounds","intervals"))check(setequal(keys(T[[n]],key),keys(D,key)),"REF21_SLICE_SCOPE")
for(n in c("support","rules","dual","first_actions","group_bounds","separation"))check(setequal(T[[n]]$run_id,R$run_id),"REF21_RUN_SCOPE")
check(!anyDuplicated(Q$query_id)&&!anyDuplicated(R$run_id)&&!anyDuplicated(keys(S,key))&&setequal(Q$query_id,R$query_id),"REF21_QUERY_SCOPE")
P<-ref_panel21(A,B);M<-split(A$marginal,keys(A$marginal,c("base_environment","path_id")))
for(id in ids){
 if(length(args)>1&&args[2]!=id)next
 ca<-X$D[X$D$context_id==id,];outer<-ref_graph15(d,B,ca,X$paths$path_id,"hidden")
 st<-d$dyn$stop_reward+sum(ca$outside_reward*d$dyn$discount^(1:3))+d$dyn$terminal_outside*d$dyn$discount^4
 rect<-vapply(seq_len(nrow(B$worlds)),function(i)ref_rect19(d,ca,M[[keys(B$worlds[i,],c("base_environment","path_id"))]],B$worlds$train_success[i]),0.0)
 master<-A[c("worlds","kernels","demand")];m_oracle<-ref_dp19(d,ca,ref_kernel19(A$kernels,A$worlds$environment),A$worlds$train_success)
 check(max(rect-st)<1e-12&&max(abs(m_oracle-st))<1e-10,"REF21_STOP_ORACLE")
 compare(T$oracle_groups[T$oracle_groups$context_id==id,c(names(C),"rectangular_upper","stop_value")],cbind(C,rectangular_upper=rect,stop_value=st),c("base_environment","path_id"),"REF21 oracle")
 g<-ref_graph15(d,master,ca,X$paths$path_id,"hidden");g0<-g
 for(di in which(D$context_id==id)){
  design<-D[di,];slice<-design$slice;qs<-Q[Q$context_id==id&Q$slice==slice,];sl<-S[S$context_id==id&S$slice==slice,]
  check(nrow(qs)==sl$queries&&nrow(qs)>=2&&nrow(qs)<=16&&identical(qs$w[1:2],c(0,1))&&!anyDuplicated(qs$w)&&all(qs$cap==design$cap&qs$regret_cap==design$regret_cap),"REF21_PREFERENCE_PLAN")
  for(qi in seq_len(nrow(qs))){
   q<-qs[qi,]
   if(qi>2){
    b<-qs[seq_len(qi-1L),];b<-b[order(b$w),];z<-lapply(seq_len(nrow(b)-1),function(i)ref_interval20(b[i,],b[i+1,]));gs<-vapply(z,function(a)a["gap"],0.0);j<-which.max(gs);w<-z[[j]]["at"];if(w<=b$w[j]+1e-9||w>=b$w[j+1]-1e-9)w<-mean(b$w[j:(j+1)])
    check(max(gs)>2e-4-1e-10&&near_ref(q$w,w,1e-8),"REF21_ADAPTIVE_WEIGHT")
   }
   rr<-R[R$query_id==q$query_id,];check(nrow(rr)==q$rounds&&identical(rr$round,seq_len(nrow(rr)))&&all(rr$w==q$w&rr$cap==q$cap&rr$regret_cap==q$regret_cap),"REF21_ROUND_ORDER")
   low<--Inf;high<-Inf;best<-NULL;uid<-NA_character_
   for(ri in seq_len(nrow(rr))){
    s<-rr[ri,];get<-function(n)T[[n]][T[[n]]$run_id==s$run_id,]
    check(g$W==s$master_worlds,"REF21_MASTER_COUNT")
    m<-ref_master20(g,s,get("support"),get("rules"),get("dual"),get("first_actions"),rep(st,g$W))
    # Panel replay on the independent outer tree, not using polynomial bounds.
    v<-ref_full18(outer,P,get("rules"),get("support"));ix<-which(master$worlds$feedback_id=="closure")[seq_len(nrow(P$seq))]
    check(near_ref(as.vector(v[,c("E","D","U")]),as.vector(m[ix,c("E","D","U")]),1e-9),"REF21_PANEL_REPLAY")
    poly<-ref_poly21(outer,get("rules"),get("support"),st)
    b<-get("group_bounds");compare(b[names(C)],C,c("base_environment","path_id"),"REF21 group coverage")
    b<-b[match(keys(C,c("base_environment","path_id")),keys(b,c("base_environment","path_id"))),]
    attained<-c(E=min(m[,"E"]),D=max(m[,"D"]),U=min(m[,"U"]));env<-g$env[c(which.min(m[,"E"]),which.max(m[,"D"]),which.min(m[,"U"]))];bound<-attained
    for(i in seq_len(nrow(C))){
     z<-ref_range21(M[[keys(C[i,],c("base_environment","path_id"))]],poly,i,st)
     check(near_ref(z,as.numeric(b[i,c("interval_E","interval_D","interval_U")]),1e-9),"REF21_GROUP_INTERVAL")
     exact<-z["E"]<attained["E"]-1e-10||z["D"]>attained["D"]+1e-10||z["U"]<attained["U"]-1e-10
     if(exact){
      check(b$method[i]=="EXACT_GROUP","REF21_PRUNING")
      seq<-ref_seq21(A,B,i);check(nrow(seq)==C$trajectories[i],"REF21_EXACT_COUNT")
      v<-ref_full18(outer,ref_b21(A,B,seq),get("rules"),get("support"))
      a<-c(which.min(v[,"E"]),which.max(v[,"D"]),which.min(v[,"U"]));z<-c(E=v[a[1],"E"],D=v[a[2],"D"],U=v[a[3],"U"])
      for(k in 1:3)if(if(k==2)z[k]>attained[k]+1e-12 else z[k]<attained[k]-1e-12){attained[k]<-z[k];env[k]<-paste("closure",C$path_id[i],C$base_environment[i],paste(seq[a[k],paste0("s",1:4)],collapse="."),sep=":")}
     }else check(b$method[i]=="GROUP_INTERVAL"&&is.na(b$mass_error[i]),"REF21_PRUNING")
     check(near_ref(z,as.numeric(b[i,c("cert_E","cert_D","cert_U")]),1e-9),"REF21_GROUP_CERTIFICATE")
     bound<-c(E=min(bound["E"],z["E"]),D=max(bound["D"],z["D"]),U=min(bound["U"],z["U"]))
    }
    bound<-c(E=max(0,min(bound["E"],attained["E"])),D=min(1,max(bound["D"],attained["D"])),U=min(bound["U"],attained["U"]));ex<-c(bound,R=st-bound["U"]);names(ex)<-c("E","D","U","R")
    check(max(abs(bound-attained))<=1.1e-10&&near_ref(ex,as.numeric(s[c("full_E","full_D","full_U","full_R")]),1e-9),"REF21_FULL_BOUND")
    expand<-sum(b$trajectories[b$method=="EXACT_GROUP"]);check(s$expanded_trajectories==expand&&s$pruned_trajectories==sum(C$trajectories)-expand,"REF21_COVERAGE_TOTAL")
    feasible<-ex["D"]<=s$cap+1e-8&&ex["R"]<=s$regret_cap+1e-8;val<-s$w*ex["E"]+(1-s$w)*ex["U"]
    check(s$feasible==feasible&&near_ref(s$candidate_score,val,1e-9),"REF21_FEASIBILITY")
    if(feasible&&val>low){low<-val;best<-s};if(s$restricted_upper<high){high<-s$restricted_upper;uid<-s$run_id}
    check(near_ref(c(s$incumbent_lower,s$incumbent_upper,s$gap),c(low,high,high-low),1e-9),"REF21_QUERY_BOUNDS")
    status<-if(high-low<=2e-7)"CLOSED_NUMERIC"else if(ri==12)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
    check(s$status==status&&(status=="CONTINUE")==(ri<nrow(rr)),"REF21_STATUS")
    sep<-get("separation");check(identical(sep$metric,c("E","D","U","R"))&&near_ref(sep$bound,ex,1e-9)&&near_ref(sep$attained,c(attained,st-attained["U"]),1e-9),"REF21_SEPARATOR")
    for(j in 1:4){
     z<-sep[j,];k<-if(j==4)3L else j;met<-c("E","D","U")[k];i<-match(z$environment,g$env)
     if(!is.na(i)){v<-m[i,met]}else{
      i<-match(paste(z$base_environment,z$path_id),paste(B$worlds$base_environment,B$worlds$path_id));check(!is.na(i),"REF21_WITNESS_WORLD")
      sq<-ref_seq21(A,B,i);s0<-as.integer(z[paste0("s",1:4)]);j0<-which(rowSums(as.matrix(sq[paste0("s",1:4)])==matrix(s0,nrow(sq),4,byrow=TRUE))==4)
      check(length(j0)==1&&z$environment==paste("closure",z$path_id,z$base_environment,paste(s0,collapse="."),sep=":"),"REF21_WITNESS_WORLD")
      v<-ref_full18(outer,ref_b21(A,B,sq[j0,,drop=FALSE]),get("rules"),get("support"))[1,met]
     };check(near_ref(v,attained[k],1e-9),"REF21_WITNESS_WORLD")
    }
    viol<-c(if(s$w>0)s$restricted_E-ex["E"]else NA_real_,ex["D"]-s$cap,if(s$w<1)s$restricted_U-ex["U"]else NA_real_,if(is.finite(s$regret_cap))ex["R"]-s$regret_cap else NA_real_)
    check(identical(is.na(sep$violation),unname(is.na(viol)))&&near_ref(sep$violation[!is.na(viol)],viol[!is.na(viol)],1e-9),"REF21_VIOLATION")
    added<-character()
    for(j in 1:4){
     row<-sep[j,];new<-status=="CONTINUE"&&!is.na(viol[j])&&viol[j]>1e-8&&!row$environment%in%c(g$env,added)
     check(row$added==new,"REF21_ROW_ADMISSION")
     if(new){a<-ref_add18(A,B,row);master$worlds<-rbind(master$worlds,a$worlds);master$kernels<-rbind(master$kernels,a$kernels);added<-c(added,row$environment)}
    }
    if(length(added))g<-ref_graph15(d,master,ca,X$paths$path_id,"hidden")
    check(status!="CONTINUE"||length(added)>0,"REF21_PROGRESS")
    cat("independent",s$run_id,"full bound, oracle, dual and panel replay; pruned",s$pruned_trajectories,"expanded",expand,"\n");flush.console()
   }
   check(!is.null(best)&&q$status==status&&near_ref(as.numeric(q[c("E","D","U","R","lower","upper","gap")]),c(as.numeric(best[c("full_E","full_D","full_U","full_R")]),low,high,high-low),1e-9)&&q$witness_run==best$run_id&&q$upper_run==uid,"REF21_QUERY_RESULT")
  }
  a<-qs[order(qs$w),];I<-T$intervals[T$intervals$context_id==id&T$intervals$slice==slice,]
  check(nrow(I)==nrow(a)-1L&&identical(I$left_query,a$query_id[-nrow(a)])&&identical(I$right_query,a$query_id[-1]),"REF21_INTERVAL_PARTITION")
  gaps<-numeric(nrow(I))
  for(i in seq_len(nrow(I))){
   z<-ref_interval20(a[i,],a[i+1,]);gaps[i]<-z["gap"]
   check(near_ref(as.numeric(I[i,c("w_left","w_right","max_score_gap","w_at_gap")]),c(a$w[i],a$w[i+1],z["gap"],z["at"]),1e-9),"REF21_INTERVAL_BOUND")
   check((is.na(I$crossing[i])&&is.na(z["cross"]))||near_ref(I$crossing[i],z["cross"],1e-9),"REF21_INTERVAL_CROSS")
   check(I$status[i]==if(z["gap"]<=2e-4)"CERTIFIED_RESOLUTION"else"BOUNDED_RESIDUAL","REF21_INTERVAL_STATUS")
  }
  check(near_ref(sl$max_score_gap,max(gaps),1e-9)&&sl$rounds==sum(qs$rounds)&&sl$master_worlds==g$W&&sl$status==if(max(gaps)<=2e-4)"CERTIFIED_RESOLUTION"else"BOUNDED_RESIDUAL","REF21_SLICE_RESULT")
  check(max(gaps)<=2e-4+1e-9||nrow(qs)==16,"REF21_SLICE_TERMINATION")
 }
}
cat("II-M21 independent J2 weighted support, full group bounds, panel correspondence and continuous preference certificates PASS\n")
