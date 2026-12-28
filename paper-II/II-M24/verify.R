options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference24.R")
x<-ref_input22(read_ref19(),"low_heavy_J3_B26","full");A<-x$A;B<-x$B;ids<-x$ids
bank<-ref_bank23(A,B);reg<-ref_reg23();d<-read_ref11("baseline/m11/config")
names0<-c("design","regimes","coverage","warm_seed","feasibility","risk_rules","queries","rounds","master","support","rules","dual","first_actions","separation")
T<-setNames(lapply(names0,function(n)readt(dir,n)),names0)
D<-T$design;Q<-T$queries;R<-T$rounds
compare(T$regimes,reg,"regime","REF24 regimes")
check(nrow(D)==24&&identical(D$context_id,sprintf("a%02d",1:24))&&setequal(keys(D,c("class","cash","support")),keys(expand.grid(class=REFCL24,cash=c(2,6),support=c("nominal","joint")),c("class","cash","support")))&&all(D$scenario=="low_heavy_J3_B26"&D$H==4&D$outside_reward==.18&D$train_tokens==2&D$bridge_net==1&D$bridge_reward==.12&D$cap==.1),"REF24_DESIGN")
check(nrow(T$coverage)==1&&identical(as.numeric(T$coverage[1,]),c(1080,306108,307188,360)),"REF24_COVERAGE")
check(nrow(Q)==96&&!anyDuplicated(Q$query_id)&&!anyDuplicated(R$run_id)&&setequal(Q$query_id[Q$rounds>0],R$query_id)&&setequal(Q$context_id,D$context_id),"REF24_SCOPE")
check(nrow(T$feasibility)==24&&!anyDuplicated(T$feasibility$context_id)&&setequal(T$feasibility$context_id,D$context_id)&&setequal(T$risk_rules$context_id,D$context_id),"REF24_RISK_SCOPE")
for(n in c("master","support","rules","dual","first_actions","separation"))check(setequal(T[[n]]$run_id,R$run_id),"REF24_RUN_SCOPE")
oldD<-readt("baseline/m23/expected","design");oldM<-readt("baseline/m23/expected","master")
check(nrow(T$warm_seed)==nrow(unique(T$warm_seed))&&setequal(keys(T$warm_seed,c("cash","support")),keys(D,c("cash","support"))),"REF24_WARM_SCOPE")
banks<-setNames(lapply(seq_len(nrow(reg)),function(j)ref_shockbank23(bank,reg[j,])),reg$regime)
for(cash in c(2,6)){
 C<-D[D$cash==cash,];ca<-C[1,]
 outer<-setNames(lapply(seq_len(nrow(reg)),function(j)ref_graph15(d,ref_transform23(B,reg[j,]),ca,ids,"hidden")),reg$regime)
 for(sp in c("nominal","joint")){
  C0<-C[C$support==sp,];rs<-if(sp=="nominal")"r000"else reg$regime
  if(length(args)>1&&args[2]!=paste(cash,sp,sep=":"))next
  master<-NULL
  append<-function(r,world){
   z<-ref_world23(A,B,bank,reg[match(r,reg$regime),],world)
   if(is.null(master))master<<-z else{
    master$worlds<<-rbind(master$worlds,z$worlds);master$kernels<<-rbind(master$kernels,z$kernels)
   }
  }
  oldid<-oldD$context_id[oldD$cash==cash&oldD$support==sp]
  seed<-unique(oldM$environment[oldM$context_id==oldid]);m0<-T$warm_seed[T$warm_seed$cash==cash&T$warm_seed$support==sp,]
  check(identical(seed,m0$environment)&&length(seed)>1,"REF24_WARM_CORRESPONDENCE")
  for(e in seed){r<-strsplit(e,"|",fixed=TRUE)[[1]];check(length(r)==2&&r[1]%in%rs,"REF24_WARM_ROW");append(r[1],r[2])}
  for(di in seq_len(nrow(C0))){
   ca<-C0[di,];id<-ca$context_id;menu<-paste0("root_",ca$class)
   g<-ref_graph15(d,master,ca,ids,"hidden")
   for(r in rs)check(identical(lapply(g$paths,sort),lapply(outer[[r]]$paths,sort)),"REF24_FULL_PUBLIC_TREE")
   rrisk<-T$risk_rules[T$risk_rules$context_id==id,]
   z<-ref_risk24(g,rrisk,menu)
   f<-T$feasibility[T$feasibility$context_id==id,];ok<-z["upper"]<=.1+1e-8
   check(f$class==ca$class&&f$cash==cash&&f$support==sp&&near_ref(as.numeric(f[names(z)]),z,1e-12)&&f$status==(if(ok)"FEASIBLE"else"INFEASIBLE_PROVED"),"REF24_FEASIBILITY")
   qs<-Q[Q$context_id==id,]
   check(nrow(qs)==4&&identical(qs$lambda,c(0,3,6,Inf))&&near_ref(qs$w,c(0,.75,6/7,1),1e-12),"REF24_ANCHORS")
   for(qi in seq_len(nrow(qs))){
    q<-qs[qi,];rr<-R[R$query_id==q$query_id,]
    if(!ok){check(q$status=="INFEASIBLE_PROVED"&&q$rounds==0&&nrow(rr)==0&&all(is.na(q[c("E","D","U","lower","upper","gap","witness_run","upper_run")])),"REF24_INFEASIBLE_QUERY");next}
    if(ca$class=="stop"){
     # Outside is absorbing with the only subsequent action 'outside'.
     s<-g$paths[[g$H+1]];i<-which(startsWith(s,"root/stop:"))
     check(length(i)==1&&identical(s[i],"root/stop:exit/outside:outside/outside:outside/outside:outside"),"REF24_STOP_ABSORB")
     v<-ref_replay15(g,rrisk,menu);m<-mat_ref(v$v,g$W);u<-m[1,"U"]
     check(all(m[,"E"]==0&m[,"D"]==0)&&near_ref(m[,"U"],rep(u,g$W),1e-12)&&q$status=="ANALYTIC_STOP"&&q$rounds==0&&nrow(rr)==0&&is.na(q$witness_run)&&is.na(q$upper_run)&&near_ref(as.numeric(q[c("E","D","U","lower","upper","gap")]),c(0,0,u,(1-q$w)*u,(1-q$w)*u,0),1e-12),"REF24_STOP_QUERY")
     next
    }
    check(nrow(rr)==q$rounds&&identical(rr$round,seq_len(nrow(rr)))&&q$rounds<=30&&all(rr$w==q$w&rr$lambda==q$lambda&rr$cap==ca$cap),"REF24_ROUND_ORDER")
    lo<--Inf;hi<-Inf;best<-NULL;uid<-NA_character_
    for(ri in seq_len(nrow(rr))){
     s<-rr[ri,];get<-function(n)T[[n]][T[[n]]$run_id==s$run_id,]
     check(identical(get("master")$environment,g$env)&&s$master_worlds==g$W,"REF24_MASTER_IDENTITY")
     sup<-get("support");rule<-get("rules");m<-ref_master24(g,s,sup,rule,get("dual"),get("first_actions"),menu)
     sep<-get("separation")
     check(identical(sep$regime,rep(rs,each=3))&&identical(sep$metric,rep(c("E","D","U"),length(rs)))&&all(sep$worlds==307188&sep$mass_error>=0&sep$mass_error<1e-10),"REF24_SEPARATOR_SCOPE")
     for(j in seq_along(rs)){
      r<-rs[j];z<-sep[sep$regime==r,]
      v<-ref_full23(outer[[r]],banks[[r]],rule,sup)
      ex<-ref_ext23(v);ix<-match(z$world,bank$ids)
      check(!anyNA(ix)&&near_ref(z$value,ex,1e-9)&&near_ref(v[cbind(ix,1:3)],ex,1e-9),"REF24_EXACT_EXTREMA")
      mi<-which(startsWith(g$env,paste0(r,"|")));ix<-match(sub("^[^|]+[|]","",g$env[mi]),bank$ids)
      check(!anyNA(ix)&&near_ref(as.vector(m[mi,c("E","D","U"),drop=FALSE]),as.vector(v[ix,,drop=FALSE]),1e-9),"REF24_MASTER_REPLAY")
     }
     ex<-c(E=min(sep$value[sep$metric=="E"]),D=max(sep$value[sep$metric=="D"]),U=min(sep$value[sep$metric=="U"]))
     check(near_ref(ex,as.numeric(s[c("full_E","full_D","full_U")]),1e-9),"REF24_EXTREMA_UNION")
     feasible<-ex["D"]<=ca$cap+1e-8;value<-q$w*ex["E"]+(1-q$w)*ex["U"]
     check(s$feasible==feasible&&near_ref(s$candidate_score,value,1e-9),"REF24_FEASIBILITY_QUERY")
     if(feasible&&value>lo){lo<-value;best<-s};if(s$restricted_upper<hi){hi<-s$restricted_upper;uid<-s$run_id}
     a<-c(s$incumbent_lower,s$incumbent_upper,s$gap);b<-c(if(is.finite(lo))lo else NA_real_,hi,if(is.finite(lo))hi-lo else NA_real_)
     check(identical(is.na(as.numeric(a)),is.na(as.numeric(b)))&&near_ref(a[!is.na(a)],b[!is.na(b)],1e-9),"REF24_BOUNDS")
     status<-if(is.finite(lo)&&hi-lo<=2e-7)"CLOSED_NUMERIC"else if(ri==30)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
     check(s$status==status&&(status=="CONTINUE")==(ri<nrow(rr)),"REF24_TERMINATION")
     vio<-vapply(seq_len(nrow(sep)),function(i)switch(sep$metric[i],E=if(q$w>0)s$restricted_E-sep$value[i]else NA_real_,D=sep$value[i]-ca$cap,U=if(q$w<1)s$restricted_U-sep$value[i]else NA_real_),0.0)
     check(identical(is.na(vio),is.na(sep$violation))&&near_ref(vio[!is.na(vio)],sep$violation[!is.na(vio)],1e-9),"REF24_VIOLATION")
     add<-character();added<-rep(FALSE,nrow(sep))
     for(metric in c("E","D","U")){
      jj<-which(sep$metric==metric&!is.na(vio));if(!length(jj))next
      j<-jj[which.max(vio[jj])];env<-paste(sep$regime[j],sep$world[j],sep="|")
      if(status=="CONTINUE"&&vio[j]>1e-8&&!env%in%c(g$env,add)){added[j]<-TRUE;append(sep$regime[j],sep$world[j]);add<-c(add,env)}
     }
     check(identical(added,sep$added)&&(status!="CONTINUE"||length(add)>0),"REF24_ADMISSION")
     if(length(add))g<-ref_graph15(d,master,ca,ids,"hidden")
     cat("independent",s$run_id,sp,ca$class,"fixed worlds",length(rs)*307188,"admitted",length(add),"\n");flush.console()
    }
    check(!is.null(best)&&q$status==status&&near_ref(as.numeric(q[c("E","D","U","lower","upper","gap")]),c(as.numeric(best[c("full_E","full_D","full_U")]),lo,hi,hi-lo),1e-9)&&q$witness_run==best$run_id&&q$upper_run==uid,"REF24_QUERY")
   }
   cat("independent class",id,ca$class,cash,sp,f$status,"min risk",f$lower,"\n")
  }
 }
 rm(outer,g);invisible(gc())
}
cat("II-M24 independent class feasibility, restricted global pricing and exact fixed-world union replay PASS\n")
