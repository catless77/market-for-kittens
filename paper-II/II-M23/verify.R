options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference23.R")
x<-ref_input22(read_ref19(),"low_heavy_J3_B26","full");A<-x$A;B<-x$B;ids<-x$ids
bank<-ref_bank23(A,B);reg<-ref_reg23();d<-read_ref11("baseline/m11/config")
names0<-c("design","regimes","coverage","queries","rounds","master","support","rules","dual","first_actions","separation")
T<-setNames(lapply(names0,function(n)readt(dir,n)),names0)
D<-T$design;Q<-T$queries;R<-T$rounds
compare(T$regimes,reg,"regime","REF23 regimes")
check(nrow(D)==6&&identical(D$context_id,sprintf("t%02d",1:6))&&setequal(keys(D,c("cash","support")),keys(expand.grid(cash=c(2,6),support=c("nominal","corner","joint")),c("cash","support")))&&all(D$scenario=="low_heavy_J3_B26"&D$H==4&D$outside_reward==.18&D$train_tokens==2&D$bridge_net==1&D$bridge_reward==.12&D$cap==.1),"REF23_DESIGN")
check(nrow(T$coverage)==1&&identical(as.numeric(T$coverage[1,]),c(1080,306108,307188,360)),"REF23_COVERAGE")
check(nrow(Q)==18&&!anyDuplicated(Q$query_id)&&!anyDuplicated(R$run_id)&&setequal(Q$query_id,R$query_id)&&setequal(Q$context_id,D$context_id),"REF23_SCOPE")
for(n in c("master","support","rules","dual","first_actions","separation"))check(setequal(T[[n]]$run_id,R$run_id),"REF23_RUN_SCOPE")
anchor<-A$worlds$environment[A$worlds$path_id=="flat"&A$worlds$feedback_id=="frozen"][1:2]
# Independently transform every fixed world once by fixed regime.
banks<-setNames(lapply(seq_len(nrow(reg)),function(j)ref_shockbank23(bank,reg[j,])),reg$regime)
for(cash in c(2,6)){
 C<-D[D$cash==cash,];ca<-C[1,]
 outer<-setNames(lapply(seq_len(nrow(reg)),function(j)ref_graph15(d,ref_transform23(B,reg[j,]),ca,ids,"hidden")),reg$regime)
 for(di in seq_len(nrow(C))){
  ca<-C[di,];id<-ca$context_id
  if(length(args)>1&&id!=args[2])next
  rs<-switch(ca$support,nominal="r000",corner="r111",joint=reg$regime)
  master<-NULL
  append<-function(r,world){
   z<-ref_world23(A,B,bank,reg[match(r,reg$regime),],world)
   if(is.null(master))master<<-z else{
    master$worlds<<-rbind(master$worlds,z$worlds);master$kernels<<-rbind(master$kernels,z$kernels)
   }
  }
  for(r in rs)for(a in anchor)append(r,a)
  g<-ref_graph15(d,master,ca,ids,"hidden")
  qs<-Q[Q$context_id==id,]
  check(nrow(qs)==3&&identical(qs$lambda,c(3,6,Inf))&&near_ref(qs$w,c(.75,6/7,1),1e-12),"REF23_ANCHORS")
  for(qi in seq_len(nrow(qs))){
   q<-qs[qi,];rr<-R[R$query_id==q$query_id,]
   check(nrow(rr)==q$rounds&&identical(rr$round,seq_len(nrow(rr)))&&q$rounds<=30&&all(rr$w==q$w&rr$lambda==q$lambda&rr$cap==ca$cap),"REF23_ROUND_ORDER")
   lo<--Inf;hi<-Inf;best<-NULL;uid<-NA_character_
   for(ri in seq_len(nrow(rr))){
    s<-rr[ri,];get<-function(n)T[[n]][T[[n]]$run_id==s$run_id,]
    check(identical(get("master")$environment,g$env)&&s$master_worlds==g$W,"REF23_MASTER_IDENTITY")
    sup<-get("support");rule<-get("rules");m<-ref_master22(g,s,sup,rule,get("dual"),get("first_actions"))
    sep<-get("separation")
    check(identical(sep$regime,rep(rs,each=3))&&identical(sep$metric,rep(c("E","D","U"),length(rs)))&&all(sep$worlds==307188&sep$mass_error>=0&sep$mass_error<1e-10),"REF23_SEPARATOR_SCOPE")
    for(j in seq_along(rs)){
     r<-rs[j];z<-sep[sep$regime==r,]
     v<-ref_full23(outer[[r]],banks[[r]],rule,sup)
     ex<-ref_ext23(v);ix<-match(z$world,bank$ids)
     check(!anyNA(ix)&&near_ref(z$value,ex,1e-9)&&near_ref(v[cbind(ix,1:3)],ex,1e-9),"REF23_EXACT_EXTREMA")
     mi<-which(startsWith(g$env,paste0(r,"|")));ix<-match(sub("^[^|]+[|]","",g$env[mi]),bank$ids)
     check(!anyNA(ix)&&near_ref(as.vector(m[mi,c("E","D","U"),drop=FALSE]),as.vector(v[ix,,drop=FALSE]),1e-9),"REF23_MASTER_REPLAY")
    }
    ex<-c(E=min(sep$value[sep$metric=="E"]),D=max(sep$value[sep$metric=="D"]),U=min(sep$value[sep$metric=="U"]))
    check(near_ref(ex,as.numeric(s[c("full_E","full_D","full_U")]),1e-9),"REF23_EXTREMA_UNION")
    feasible<-ex["D"]<=ca$cap+1e-8;value<-q$w*ex["E"]+(1-q$w)*ex["U"]
    check(s$feasible==feasible&&near_ref(s$candidate_score,value,1e-9),"REF23_FEASIBILITY")
    if(feasible&&value>lo){lo<-value;best<-s};if(s$restricted_upper<hi){hi<-s$restricted_upper;uid<-s$run_id}
    check(near_ref(c(s$incumbent_lower,s$incumbent_upper,s$gap),c(if(is.finite(lo))lo else NA_real_,hi,if(is.finite(lo))hi-lo else NA_real_),1e-9),"REF23_BOUNDS")
    status<-if(is.finite(lo)&&hi-lo<=2e-7)"CLOSED_NUMERIC"else if(ri==30)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
    check(s$status==status&&(status=="CONTINUE")==(ri<nrow(rr)),"REF23_TERMINATION")
    vio<-vapply(seq_len(nrow(sep)),function(i)switch(sep$metric[i],E=if(q$w>0)s$restricted_E-sep$value[i]else NA_real_,D=sep$value[i]-ca$cap,U=if(q$w<1)s$restricted_U-sep$value[i]else NA_real_),0.0)
    check(identical(is.na(vio),is.na(sep$violation))&&near_ref(vio[!is.na(vio)],sep$violation[!is.na(vio)],1e-9),"REF23_VIOLATION")
    add<-character();added<-rep(FALSE,nrow(sep))
    for(metric in c("E","D","U")){
     jj<-which(sep$metric==metric&!is.na(vio));if(!length(jj))next
     j<-jj[which.max(vio[jj])];env<-paste(sep$regime[j],sep$world[j],sep="|")
     if(status=="CONTINUE"&&vio[j]>1e-8&&!env%in%c(g$env,add)){added[j]<-TRUE;append(sep$regime[j],sep$world[j]);add<-c(add,env)}
    }
    check(identical(added,sep$added)&&(status!="CONTINUE"||length(add)>0),"REF23_ADMISSION")
    if(length(add))g<-ref_graph15(d,master,ca,ids,"hidden")
    cat("independent",s$run_id,ca$support,"fixed worlds",length(rs)*307188,"admitted",length(add),"\n");flush.console()
   }
   check(!is.null(best)&&q$status==status&&near_ref(as.numeric(q[c("E","D","U","lower","upper","gap")]),c(as.numeric(best[c("full_E","full_D","full_U")]),lo,hi,hi-lo),1e-9)&&q$witness_run==best$run_id&&q$upper_run==uid,"REF23_QUERY")
  }
 }
 rm(outer,g);invisible(gc())
}
cat("II-M23 independent exact fixed-world union replay and global pricing PASS\n")
