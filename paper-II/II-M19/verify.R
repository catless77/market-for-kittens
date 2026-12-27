options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference19.R")
X<-ref_design17();d<-read_ref11("baseline/m11/config");raw<-read_ref19()
names0<-c("coverage","state_dag","oracle_groups","initial_oracle","refined","rounds","support","rules","dual","first_actions","group_regret","separation")
T<-setNames(lapply(names0,function(n)readt(dir,n)),names0)
old<-readt("baseline/m18/expected","full_frontiers");old<-old[old$objective=="regret",]
Q<-T$refined;R<-T$rounds
check(nrow(Q)==6&&!anyDuplicated(Q$context_id)&&setequal(Q$context_id,X$D$context_id)&&setequal(R$context_id,c("k003","k009"))&&!anyDuplicated(R$run_id),"REF19_CELL_SCOPE")
for(n in c("state_dag","oracle_groups","initial_oracle"))check(setequal(T[[n]]$context_id,Q$context_id),"REF19_ORACLE_SCOPE")
for(n in c("support","rules","dual","first_actions","group_regret","separation"))check(setequal(T[[n]]$run_id,R$run_id),"REF19_RUN_SCOPE")
for(sc in unique(X$D$scenario)){
 if(length(args)>1 && !args[2]%in%X$D$context_id[X$D$scenario==sc])next
 x<-ref_input19(raw,sc);A<-x$A;B<-x$B;C<-ref_count19(A,B)
 c0<-T$coverage[T$coverage$scenario==sc,];compare(c0[names(C)],C,c("base_environment","path_id"),"REF19 coverage")
 check(sum(C$trajectories)==sum(raw$trajectory_summary$exact_trajectories[raw$trajectory_summary$scenario==sc]),"REF19_COVERAGE_TOTAL")
 exact<-sc=="low_heavy_J3_B26"
 if(exact){
  bank<-ref_bank18(A,B)
  allenv<-with(bank$seq,paste("closure",B$worlds$path_id[group],B$worlds$base_environment[group],paste(s1,s2,s3,s4,sep="."),sep=":"))
  check(!anyDuplicated(allenv)&&all(A$worlds$environment[A$worlds$feedback_id=="closure"]%in%allenv),"REF19_PANEL_MEMBERSHIP")
 }
 P<-ref_kernel19(A$kernels,A$worlds$environment)
 M<-split(A$marginal,keys(A$marginal,c("base_environment","path_id")))
 for(id in X$D$context_id[X$D$scenario==sc]){
  if(length(args)>1 && id!=args[2])next
  ca<-X$D[X$D$context_id==id,];q<-Q[Q$context_id==id,];ih<-old[old$context_id==id,]
  check(q$scenario==sc&&q$closure_trajectories==sum(C$trajectories)&&near_ref(c(q$m18_lower,q$m18_upper),c(max(0,-ih$upper),-ih$lower),1e-12),"REF19_INHERITANCE")
  get<-function(n)T[[n]][T[[n]]$context_id==id,]
  compare(get("state_dag"),ref_dag19(d,ca),c("context_id","t"),"REF19 state dag")
  # independently calculate the feasible deterministic stop policy value.
  st<-d$dyn$stop_reward+sum(ca$outside_reward*d$dyn$discount^(1:3))+d$dyn$terminal_outside*d$dyn$discount^4
  check(ca$cash>=d$dyn$stop_tokens,"REF19_STOP_AVAILABLE")
  rect<-vapply(seq_len(nrow(B$worlds)),function(i)ref_rect19(d,ca,M[[keys(B$worlds[i,],c("base_environment","path_id"))]],B$worlds$train_success[i]),0.0)
  or0<-ref_dp19(d,ca,P,A$worlds$train_success)
  io<-get("initial_oracle");compare(io,data.frame(context_id=id,environment=A$worlds$environment,feedback_id=A$worlds$feedback_id,oracle=or0),"environment","REF19 initial oracle")
  check(min(or0)>=st-1e-10&&min(rect)>=st-1e-10,"REF19_STOP_LOWER")
  og<-get("oracle_groups");og<-og[match(keys(C,c("base_environment","path_id")),keys(og,c("base_environment","path_id"))),]
  check(nrow(og)==nrow(C)&&!anyNA(og$trajectories)&&all(og$trajectories==C$trajectories)&&near_ref(og$rectangular_upper,rect,1e-10),"REF19_RECT_UPPER")
  if(!exact){
   ub<-max(0,max(rect,or0)-st)+1e-9
   check(q$status=="CLOSED_STOP_SANDWICH"&&q$rounds==0&&q$master_worlds==nrow(A$worlds)&&q$oracle_dp==0&&q$first_stop==1&&all(og$oracle_method=="STOP_SANDWICH")&&all(og$explicit_oracle_dp==0)&&max(rect,or0)<=st+1e-8,"REF19_STOP_CERTIFICATE")
   check(near_ref(og$oracle_lower,rep(st,nrow(C)),1e-10)&&near_ref(og$oracle_upper,pmax(st,rect),1e-10)&&near_ref(c(q$lower,q$upper,q$gap),c(0,ub,ub),1e-10)&&q$lower_source=="REGRET_NONNEGATIVE"&&q$upper_source=="STOP_RELAXATION","REF19_STOP_BOUNDS")
   cat("independent",id,"stop sandwich",sum(C$trajectories),"closure worlds; all",nrow(A$worlds),"finite/panel oracles\n");flush.console();next
  }
  oracle<-ref_exact19(d,ca,bank,B$worlds)
  check(length(oracle)==306108&&min(oracle)>=st-1e-10&&max(oracle-rect[bank$seq$group])<=1e-10,"REF19_EXACT_ORACLE")
  ext<-t(vapply(bank$groups,function(i)range(oracle[i]),numeric(2)))
  check(near_ref(og$oracle_lower,ext[,1],1e-10)&&near_ref(og$oracle_upper,ext[,2],1e-10),"REF19_ORACLE_EXTREMA")
  method<-ifelse(rect<=st+1e-12,"STOP_SANDWICH","EXACT_DP")
  ncalc<-ifelse(method=="EXACT_DP",C$trajectories,0)
  check(identical(og$oracle_method,method)&&all(og$explicit_oracle_dp==ncalc)&&q$oracle_dp==sum(ncalc),"REF19_ORACLE_METHOD")
  cl<-which(A$worlds$feedback_id=="closure");check(near_ref(or0[cl],oracle[match(A$worlds$environment[cl],allenv)],1e-10),"REF19_PANEL_ORACLE")
  outer<-ref_graph15(d,B,ca,X$paths$path_id,"hidden")
  master<-A[c("worlds","kernels","demand")];m_oracle<-or0
  lo<-max(0,-ih$upper);hi<- -ih$lower;lid<-"M18";uid<-"M18";bst<-NA_real_
  rr<-get("rounds");check(nrow(rr)==q$rounds&&identical(rr$round,seq_len(nrow(rr)))&&q$rounds<=12,"REF19_ROUND_ORDER")
  for(i in seq_len(nrow(rr))){
   s<-rr[i,];getr<-function(n)T[[n]][T[[n]]$run_id==s$run_id,]
   sup<-getr("support");rule<-getr("rules");du<-getr("dual");first<-getr("first_actions");sep<-getr("separation")
   g<-ref_graph15(d,master,ca,X$paths$path_id,"hidden")
   check(g$W==s$master_worlds&&identical(g$env,master$worlds$environment),"REF19_MASTER_SCOPE")
   m<-ref_master19(g,s,sup,rule,du,first,m_oracle)
   v<-ref_full18(outer,bank,rule,sup)
   mc<-which(master$worlds$feedback_id=="closure");ix<-match(master$worlds$environment[mc],allenv)
   check(!anyNA(ix)&&near_ref(as.vector(v[ix,c("E","D","U")]),as.vector(m[mc,c("E","D","U")]),1e-9),"REF19_MASTER_REPLAY")
   regret<-oracle-v[,"U"];mr<-m_oracle-m[,"U"]
   check(min(regret,mr)>=-1e-9,"REF19_REGRET_NONNEGATIVE")
   exg<-t(vapply(bank$groups,function(i)c(E=min(v[i,"E"]),D=max(v[i,"D"]),U=min(v[i,"U"]),mass_error=max(abs(v[i,"mass"]-1)),oracle_min=min(oracle[i]),oracle_max=max(oracle[i]),regret_min=min(regret[i]),regret_max=max(regret[i])),numeric(8)))
   ge<-cbind(C,as.data.frame(exg));got<-getr("group_regret");compare(got[names(ge)],ge,c("base_environment","path_id"),"REF19 group regret")
   cr<-max(regret);fr<-max(mr[-mc]);full<-max(cr,fr);restricted<-max(mr)
   lb<-max(0,-s$negative_master_upper);ub<-max(0,full)+1e-9
   check(near_ref(as.numeric(s[c("restricted_regret","restricted_lower","restricted_upper","full_regret","finite_regret","closure_regret")]),c(restricted,lb,restricted,full,fr,cr),1e-9),"REF19_REGRET_VALUES")
   # Use the independently certified printed bound for deterministic trace
   # accumulation, not an unstable comparison of last-bit floating values.
   if(s$restricted_lower>lo){lo<-s$restricted_lower;lid<-s$run_id}
   if(s$full_regret+1e-9<hi){hi<-s$full_regret+1e-9;uid<-s$run_id;bst<-s$first_stop}
   check(near_ref(c(s$incumbent_lower,s$incumbent_upper,s$gap),c(lo,hi,hi-lo),1e-10)&&lo<=hi+2e-7,"REF19_BOUND_NESTING")
   status<-if(hi-lo<=2e-7)"CLOSED_NUMERIC"else if(i==12L)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
   check(s$status==status&&(status=="CONTINUE")==(i<nrow(rr)),"REF19_TERMINATION")
   check(nrow(sep)==1,"REF19_SEPARATION_ROW")
   k<-match(sep$environment,allenv);sg<-if(!is.na(k))bank$seq[k,]else NULL
   check(!is.na(k)&&sep$base_environment==B$worlds$base_environment[sg$group]&&sep$path_id==B$worlds$path_id[sg$group]&&all(as.numeric(sep[paste0("s",1:4)])==as.numeric(sg[paste0("s",1:4)])),"REF19_SEPARATION_MEMBERSHIP")
   check(near_ref(c(sep$oracle,sep$utility,sep$regret,sep$violation),c(oracle[k],v[k,"U"],cr,cr-restricted),1e-9)&&abs(regret[k]-cr)<1e-9,"REF19_SEPARATION_EXTREME")
   new<-status=="CONTINUE"&&cr>restricted+1e-8&&!sep$environment%in%master$worlds$environment
   check(sep$added==new,"REF19_ROW_ADMISSION")
   if(new){
    w<-ref_add18(A,B,sep);master$worlds<-rbind(master$worlds,w$worlds);master$kernels<-rbind(master$kernels,w$kernels);m_oracle<-c(m_oracle,oracle[k])
   }
   check(status!="CONTINUE"||new,"REF19_PROGRESS")
   cat("independent",s$run_id,"all 306108 exact oracle + candidate replays; finite master and global pricing; admitted",new,"\n");flush.console()
  }
  check(q$status==status&&near_ref(c(q$lower,q$upper,q$gap,q$first_stop),c(lo,hi,hi-lo,bst),1e-9)&&q$master_worlds==nrow(master$worlds),"REF19_FINAL_BOUNDS")
  # Accept ties within decimal serialization tolerance only if the
  # recorded source independently supports the stated bound.
  lsource<-if(q$lower_source=="M18")max(0,-ih$upper)else rr$restricted_lower[rr$run_id==q$lower_source]
  usource<-if(q$upper_source=="M18")-ih$lower else rr$full_regret[rr$run_id==q$upper_source]+1e-9
  check(length(lsource)==1&&length(usource)==1&&near_ref(q$lower,lsource,1e-10)&&near_ref(q$upper,usource,1e-10),"REF19_FINAL_SOURCE")
 }
}
cat(if(length(args)>1)paste0("II-M19 independent verification scoped to ",args[2],":")else "II-M19 independent verification: all six cells;", "  exact layered counts, optimistic oracle inequalities, all J3 fixed-trajectory oracles, exact candidate replay and global regret pricing\n")
