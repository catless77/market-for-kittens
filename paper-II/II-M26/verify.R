options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected"
source("tests/reference26.R")
x<-ref_input22(read_ref19(),"low_heavy_J3_B26","full");A<-x$A;B<-x$B;ids<-x$ids
bank<-ref_bank23(A,B);reg<-ref_reg23();d<-read_ref11("baseline/m11/config");dyn<-d$dyn;ret<-d$retention$retention[match(c("L basic","H basic"),paste(d$retention$type,d$retention$action))]
names0<-c("design","focus_design","regimes","coverage","warm_seed","tree","feasibility","risk_rules","queries","rounds","master","support","rules","dual","first_actions","separation")
T<-setNames(lapply(names0,function(n)readt(dest,n)),names0);D<-T$design;Q<-T$queries;R<-T$rounds
compare(T$regimes,reg,"regime","REF26_REGIMES")
panels<-data.frame(panel=c("prefix3","base4","hold5","rebound5","hold5_no_recovery"),H=c(3,4,5,5,5),tail=c("none","none","last","first","last"),recovery=c(rep("enabled",4),"disabled"))
P<-expand.grid(cash=2:6,support=c("nominal","joint"),panel=panels$panel,stringsAsFactors=FALSE);P<-P[P$panel!="hold5_no_recovery"|P$cash<=4,]
P<-cbind(P,panels[match(P$panel,panels$panel),c("H","tail","recovery")])
check(nrow(D)==46&&identical(D$context_id,sprintf("c%02d",1:46))&&identical(keys(D,names(P)),keys(P,names(P)))&&all(D$scenario=="low_heavy_J3_B26"&D$outside_reward==.18&D$train_tokens==2&D$bridge_net==1&D$bridge_reward==.12&D$cap==.1),"REF26_DESIGN")
check(nrow(T$coverage)==1&&identical(as.numeric(T$coverage[1,]),c(1080,306108,307188,360)),"REF26_COVERAGE")
fc<-D[D$panel%in%c("prefix3","hold5","rebound5")&((D$cash==3&D$support=="nominal")|(D$cash==4&D$support=="joint")),]
expected_focus<-bnd(lapply(seq_len(nrow(fc)),function(i)data.frame(context_id=fc$context_id[i],class=REFCL24,lambda=if(fc$cash[i]==3)3 else 6)))
check(nrow(T$focus_design)==36&&identical(keys(T$focus_design,names(expected_focus)),keys(expected_focus,names(expected_focus))),"REF26_FOCUS_DESIGN")
C<-D[D$panel!="base4",];scope<-rbind(data.frame(context_id=C$context_id,class="flex"),expected_focus[c("context_id","class")])
check(nrow(T$feasibility)==72&&setequal(keys(T$feasibility,c("context_id","class")),keys(scope,c("context_id","class")))&&!anyDuplicated(keys(T$feasibility,c("context_id","class")))&&setequal(keys(T$risk_rules,c("context_id","class")),keys(scope,c("context_id","class"))),"REF26_RISK_SCOPE")
check(!anyDuplicated(Q$query_id)&&!anyDuplicated(R$run_id)&&setequal(Q$query_id,R$query_id)&&setequal(Q$context_id,C$context_id)&&all(Q$phase%in%c("base","threshold","focus")),"REF26_QUERY_SCOPE")
check(setequal(T$tree$context_id,C$context_id)&&setequal(T$warm_seed$context_id,C$context_id)&&!anyDuplicated(T$warm_seed),"REF26_TREE_SEED_SCOPE")
for(n in c("master","support","rules","dual","first_actions","separation"))check(setequal(T[[n]]$run_id,R$run_id),"REF26_RUN_SCOPE")
oldD<-readt("baseline/m24/expected","design");oldM<-readt("baseline/m24/expected","master");newD<-readt("baseline/m25/expected","design");newM<-readt("baseline/m25/expected","master")
banks<-setNames(lapply(seq_len(nrow(reg)),function(j)ref_shockbank23(bank,reg[j,])),reg$regime)
for(di in seq_len(nrow(C))){
 ca<-C[di,];id<-ca$context_id;sp<-ca$support;rs<-if(sp=="nominal")"r000"else reg$regime
 if(length(args)>1&&args[2]!=id)next
 seed<-unique(c(oldM$environment[oldM$context_id%in%oldD$context_id[oldD$support==sp]],newM$environment[newM$context_id%in%newD$context_id[newD$support==sp]]))
 check(identical(seed,T$warm_seed$environment[T$warm_seed$context_id==id]),"REF26_SEED_CORRESPONDENCE")
 master<-NULL
 append<-function(e){
  r<-strsplit(e,"|",fixed=TRUE)[[1]];check(length(r)==2&&r[1]%in%rs,"REF26_SEED_ROW")
  z<-ref_world23(A,B,bank,reg[match(r[1],reg$regime),],r[2])
  if(is.null(master))master<<-z else{master$worlds<<-rbind(master$worlds,z$worlds);master$kernels<<-rbind(master$kernels,z$kernels)}
 }
 for(e in seed)append(e)
 g<-ref_graph26(d,master,ca,ids,"hidden")
 tr<-T$tree[T$tree$context_id==id,]
 check(identical(tr$t,0:ca$H)&&near_ref(tr$histories,vapply(g$paths,length,1L),1e-12),"REF26_TREE")
 # Universal topology follows from the inherited positive kernel domain,
 # copied-tail or projected lookup and strict positive nonapplication
 # branch probabilities; disabled recovery removes the explicit action.
 check(all(vapply(bank$P,function(p)all(vapply(p,function(v)all(v>0&v<1),TRUE)),TRUE))&&all(B$worlds$train_success>0&B$worlds$train_success<1)&&all(ret>0&ret<1)&&dyn$recovery_success>0&&dyn$recovery_success<1,"REF26_POSITIVE")
 risk<-function(k){
  menu<-if(k=="flex")"flex"else paste0("root_",k)
  rrisk<-T$risk_rules[T$risk_rules$context_id==id&T$risk_rules$class==k,]
  z<-ref_risk25(g,rrisk,menu);f<-T$feasibility[T$feasibility$context_id==id&T$feasibility$class==k,]
  ok<-z["upper"]<=.1+1e-8
  check(nrow(f)==1&&near_ref(as.numeric(f[names(z)]),z,1e-12)&&f$status==(if(ok)"FEASIBLE"else"INFEASIBLE_PROVED"),"REF26_FEASIBILITY")
  if(k=="stop"){
   path<-g$paths[[g$H+1]];i<-which(startsWith(path,"root/stop:"))
   check(length(i)==1&&path[i]==paste(c("root","stop:exit",rep("outside:outside",ca$H-1)),collapse="/"),"REF26_STOP_ABSORB")
   v<-mat_ref(ref_replay15(g,rrisk,menu)$v,g$W)
   S<-dyn$stop_reward+sum(ca$outside_reward*dyn$discount^seq_len(ca$H-1))+dyn$terminal_outside*dyn$discount^ca$H
   check(near_ref(v[,"U"],rep(S,g$W),1e-12)&&all(v[,"E"]==0&v[,"D"]==0&v[,"X"]==0&v[,"R"]==0),"REF26_STOP_REPLAY")
  }
  ok
 }
 verify_query<-function(q){
   menu<-if(q$class=="flex")"flex"else paste0("root_",q$class)
   rr<-R[R$query_id==q$query_id,]
    check(nrow(rr)==q$rounds&&identical(rr$round,seq_len(nrow(rr)))&&q$rounds<=30&&near_ref(rr$w,rep(q$w,nrow(rr)),1e-12)&&all(rr$lambda==q$lambda&rr$cap==ca$cap)&&all(rr$context_id==ca$context_id)&all(rr$class==q$class)&&identical(rr$run_id,sprintf("%s:%02d",q$query_id,seq_len(nrow(rr)))),"REF26_ROUND_ORDER")
    lo<--Inf;hi<-Inf;best<-NULL;uid<-NA_character_
    for(ri in seq_len(nrow(rr))){
     s<-rr[ri,];get<-function(n)T[[n]][T[[n]]$run_id==s$run_id,]
     check(identical(get("master")$environment,g$env)&&s$master_worlds==g$W,"REF26_MASTER_IDENTITY")
     sup<-get("support");rule<-get("rules");m<-if(menu=="flex")ref_master22(g,s,sup,rule,get("dual"),get("first_actions"))else ref_master24(g,s,sup,rule,get("dual"),get("first_actions"),menu)
     sep<-get("separation")
     check(identical(sep$regime,rep(rs,each=5))&&identical(sep$metric,rep(c("E","D","U","X","R"),length(rs)))&&all(sep$worlds==307188&sep$mass_error>=0&sep$mass_error<1e-10),"REF26_SEPARATOR_SCOPE")
     for(j in seq_along(rs)){
      r<-rs[j];z<-sep[sep$regime==r,]
      v<-ref_full26(g,banks[[r]],reg[match(r,reg$regime),],ca,rule,sup,B$worlds$train_success,ret,dyn$recovery_success)
      ex<-ref_ext26(v);ix<-match(z$world,bank$ids)
      check(!anyNA(ix)&&near_ref(z$value,ex,1e-9)&&near_ref(v[cbind(ix,1:5)],ex,1e-9),"REF26_EXACT_EXTREMA")
      mi<-which(startsWith(g$env,paste0(r,"|")));ix<-match(sub("^[^|]+[|]","",g$env[mi]),bank$ids)
      check(!anyNA(ix)&&near_ref(as.vector(m[mi,c("E","D","U","X","R"),drop=FALSE]),as.vector(v[ix,,drop=FALSE]),1e-9),"REF26_MASTER_REPLAY")
     }
     ex<-c(E=min(sep$value[sep$metric=="E"]),D=max(sep$value[sep$metric=="D"]),U=min(sep$value[sep$metric=="U"]),X=max(sep$value[sep$metric=="X"]),R=max(sep$value[sep$metric=="R"]))
     check(near_ref(ex,as.numeric(s[c("full_E","full_D","full_U","full_X","full_R")]),1e-9),"REF26_EXTREMA_UNION")
     feasible<-ex["D"]<=ca$cap+1e-8;value<-q$w*ex["E"]+(1-q$w)*ex["U"]
     check(s$feasible==feasible&&near_ref(s$candidate_score,value,1e-9),"REF26_FEASIBILITY_QUERY")
     if(feasible&&value>lo){lo<-value;best<-s};if(s$restricted_upper<hi){hi<-s$restricted_upper;uid<-s$run_id}
     a<-c(s$incumbent_lower,s$incumbent_upper,s$gap);b<-c(if(is.finite(lo))lo else NA_real_,hi,if(is.finite(lo))hi-lo else NA_real_)
     check(identical(is.na(as.numeric(a)),is.na(as.numeric(b)))&&near_ref(a[!is.na(a)],b[!is.na(b)],1e-9),"REF26_BOUNDS")
     status<-if(is.finite(lo)&&hi-lo<=2e-7)"CLOSED_NUMERIC"else if(ri==30)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
     check(s$status==status&&(status=="CONTINUE")==(ri<nrow(rr)),"REF26_TERMINATION")
     vio<-vapply(seq_len(nrow(sep)),function(i)switch(sep$metric[i],E=if(q$w>0)s$restricted_E-sep$value[i]else NA_real_,D=sep$value[i]-ca$cap,U=if(q$w<1)s$restricted_U-sep$value[i]else NA_real_,NA_real_),0.0)
     check(identical(is.na(vio),is.na(sep$violation))&&near_ref(vio[!is.na(vio)],sep$violation[!is.na(vio)],1e-9),"REF26_VIOLATION")
     add<-character();added<-rep(FALSE,nrow(sep))
     for(metric in c("E","D","U")){
      jj<-which(sep$metric==metric&!is.na(vio));if(!length(jj))next
      j<-jj[which.max(vio[jj])];env<-paste(sep$regime[j],sep$world[j],sep="|")
      if(status=="CONTINUE"&&vio[j]>1e-8&&!env%in%c(g$env,add)){added[j]<-TRUE;append(env);add<-c(add,env)}
     }
     check(identical(added,sep$added)&&(status!="CONTINUE"||length(add)>0),"REF26_ADMISSION")
     if(length(add))g<<-ref_graph26(d,master,ca,ids,"hidden")
     cat("independent",s$run_id,ca$panel,sp,q$class,"fixed worlds",length(rs)*307188,"admitted",length(add),"\n");flush.console()
    }
    check(!is.null(best)&&q$status==status&&near_ref(as.numeric(q[c("E","D","U","X","R","lower","upper","gap")]),c(as.numeric(best[c("full_E","full_D","full_U","full_X","full_R")]),lo,hi,hi-lo),1e-9)&&q$witness_run==best$run_id&&q$upper_run==uid,"REF26_QUERY")
  }
 check(risk("flex"),"REF26_FLEX_FEASIBLE")
 qs<-Q[Q$context_id==id&Q$class=="flex",]
 check(nrow(qs)>=4&&identical(qs$phase[1:4],rep("base",4))&&near_ref(qs$w[1:4],c(0,.75,6/7,1),1e-12)&&all(qs$phase[-(1:4)]=="threshold"),"REF26_BASE_ORDER")
 for(i in seq_len(nrow(qs)))verify_query(qs[i,])
 f<-expected_focus[expected_focus$context_id==id,]
 if(nrow(f))for(i in seq_len(nrow(f))){
  k<-f$class[i];ok<-risk(k);z<-Q[Q$context_id==id&Q$class==k,]
  if(!ok||k=="stop")check(nrow(z)==0,"REF26_FOCUS_ANALYTIC")else{
   check(nrow(z)==1&&z$phase=="focus"&&abs(z$lambda-f$lambda[i])<1e-10,"REF26_FOCUS_QUERY")
   verify_query(z)
  }
 }
 cat("independent context",id,ca$panel,ca$cash,sp,"PASS\n");flush.console();rm(g,master);invisible(gc())
}
cat("II-M26 independent normalized-history dual pricing, universal risk and full fixed-world forward replay PASS\n")
