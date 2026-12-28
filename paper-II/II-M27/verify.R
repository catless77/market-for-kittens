options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected"
source("tests/reference27.R")
x<-ref_input22(read_ref19(),"low_heavy_J3_B26","full");A<-x$A;B<-x$B;ids<-x$ids
bank<-ref_bank23(A,B);reg<-ref_reg23();d<-read_ref11("baseline/m11/config");dyn<-d$dyn;ret<-d$retention$retention[match(c("L basic","H basic"),paste(d$retention$type,d$retention$action))]
names0<-c("design","objective_design","regimes","coverage","warm_seed","tree","feasibility","risk_rules","queries","rounds","master","support","rules","dual","first_actions","separation")
T<-setNames(lapply(names0,function(n)readt(dest,n)),names0);D<-T$design;Q<-T$queries;R<-T$rounds
compare(T$regimes,reg,"regime","REF27_REGIMES")
panels<-data.frame(panel=c("prefix3","base4","hold5","rebound5","hold5_duration","rebound5_duration"),H=c(3,4,5,5,5,5),tail=c("none","none","last","first","last","first"),rho=c(1,1,1,1,.85,.85))
P<-expand.grid(cash=2:6,support=c("joint","nominal"),panel=panels$panel,stringsAsFactors=FALSE);P<-P[P$support=="joint"|P$cash==3,]
P<-cbind(P,panels[match(P$panel,panels$panel),c("H","tail","rho")])
check(nrow(D)==36&&identical(D$context_id,sprintf("d%02d",1:36))&&identical(keys(D,names(P)),keys(P,names(P)))&&all(D$scenario=="low_heavy_J3_B26"&D$outside_reward==.18&D$train_tokens==2&D$bridge_net==1&D$bridge_reward==.12&D$cap==.1&D$recovery=="enabled"),"REF27_DESIGN")
O<-data.frame(objective=c(ROUT27,ROUT27,"balanced"),lambda=c(rep(6,4),rep(Inf,4),6),w=c(rep(6/7,4),rep(1,4),6/7),objective_id=sprintf("o%02d",1:9))
for(k in c(ROUT27,"U"))O[[paste0("weight_",k)]]<-if(k=="U")1-O$w else ifelse(O$objective==k,O$w,ifelse(O$objective=="balanced",O$w/4,0))
compare(T$objective_design,O,"objective_id","REF27_OBJECTIVES")
check(identical(T$objective_design$lambda,O$lambda)&&identical(T$objective_design$objective_id,O$objective_id),"REF27_LAMBDA_GRID")
check(nrow(T$coverage)==1&&identical(as.numeric(T$coverage[1,]),c(1080,306108,307188,360)),"REF27_COVERAGE")
if(length(args)>1)check(args[2]%in%c(D$context_id,D$panel),"REF27_FILTER")
shard<-length(args)>2&&args[3]=="shard"
if(shard){check(args[2]%in%panels$panel,"REF27_SHARD_PANEL");D<-D[D$panel==args[2],]}
check(nrow(T$feasibility)==nrow(D)&&!anyDuplicated(T$feasibility$context_id)&&setequal(T$feasibility$context_id,D$context_id)&&setequal(T$risk_rules$context_id,D$context_id)&&all(T$feasibility$class=="flex")&&all(T$risk_rules$class=="flex"),"REF27_RISK_SCOPE")
scope<-paste(rep(D$context_id,each=9),rep(O$objective_id,nrow(D)),sep=":")
check(identical(Q$query_id,scope)&&!anyDuplicated(R$run_id)&&setequal(Q$query_id,R$query_id)&&all(Q$context_id==rep(D$context_id,each=9)),"REF27_QUERY_SCOPE")
check(setequal(T$tree$context_id,D$context_id)&&setequal(T$warm_seed$context_id,D$context_id)&&!anyDuplicated(T$warm_seed)&&!anyDuplicated(keys(T$tree,c("context_id","t"))),"REF27_TREE_SEED_SCOPE")
for(n in c("master","support","rules","dual","first_actions","separation"))check(setequal(T[[n]]$run_id,R$run_id),"REF27_RUN_SCOPE")
oldD<-readt("baseline/m24/expected","design");oldM<-readt("baseline/m24/expected","master");newD<-readt("baseline/m25/expected","design");newM<-readt("baseline/m25/expected","master");prevD<-readt("baseline/m26/expected","design");prevM<-readt("baseline/m26/expected","master")
banks<-setNames(lapply(seq_len(nrow(reg)),function(j)ref_shockbank23(bank,reg[j,])),reg$regime)
for(di in seq_len(nrow(D))){
 ca<-D[di,];id<-ca$context_id;sp<-ca$support;rs<-if(sp=="nominal")"r000"else reg$regime
 if(length(args)>1&&!args[2]%in%c(id,ca$panel))next
 seed<-unique(c(oldM$environment[oldM$context_id%in%oldD$context_id[oldD$support==sp]],newM$environment[newM$context_id%in%newD$context_id[newD$support==sp]],prevM$environment[prevM$context_id%in%prevD$context_id[prevD$support==sp]]))
 check(identical(seed,T$warm_seed$environment[T$warm_seed$context_id==id]),"REF27_SEED_CORRESPONDENCE")
 master<-NULL
 append<-function(e){
  r<-strsplit(e,"|",fixed=TRUE)[[1]];check(length(r)==2&&r[1]%in%rs,"REF27_SEED_ROW")
  z<-ref_world23(A,B,bank,reg[match(r[1],reg$regime),],r[2])
  if(is.null(master))master<<-z else{master$worlds<<-rbind(master$worlds,z$worlds);master$kernels<<-rbind(master$kernels,z$kernels)}
 }
 for(e in seed)append(e)
 g<-ref_graph27(d,master,ca,ids,"hidden")
 tr<-T$tree[T$tree$context_id==id,]
 check(identical(tr$t,0:ca$H)&&near_ref(tr$histories,vapply(g$paths,length,1L),1e-12),"REF27_TREE")
 check(ca$rho>0&&ca$rho<=1&&all(vapply(bank$P,function(p)all(vapply(p,function(v)all(v>0&v<1),TRUE)),TRUE))&&all(B$worlds$train_success>0&B$worlds$train_success<1)&&all(ret>0&ret<1)&&dyn$recovery_success>0&&dyn$recovery_success<1,"REF27_POSITIVE")
 rrisk<-T$risk_rules[T$risk_rules$context_id==id,];z<-ref_risk25(g,rrisk,"flex");f<-T$feasibility[T$feasibility$context_id==id,]
 check(nrow(f)==1&&near_ref(as.numeric(f[names(z)]),z,1e-12)&&z["upper"]<=.1+1e-8&&f$status=="FEASIBLE","REF27_FEASIBILITY")
 verify_query<-function(q){
  o<-O[match(q$objective_id,O$objective_id),];check(nrow(o)==1&&q$objective==o$objective&&q$lambda==o$lambda&&near_ref(as.numeric(q[c("w",paste0("weight_",c(ROUT27,"U")))]),as.numeric(o[c("w",paste0("weight_",c(ROUT27,"U")))]),1e-12),"REF27_QUERY_OBJECTIVE")
  a<-ref_weights27(o)
  rr<-R[R$query_id==q$query_id,]
  check(nrow(rr)==q$rounds&&identical(rr$round,seq_len(nrow(rr)))&&q$rounds<=30&&near_ref(rr$w,rep(q$w,nrow(rr)),1e-12)&&all(rr$lambda==q$lambda&rr$cap==ca$cap)&all(rr$context_id==id&rr$objective_id==q$objective_id)&&identical(rr$run_id,sprintf("%s:%02d",q$query_id,seq_len(nrow(rr)))),"REF27_ROUND_ORDER")
  lo<--Inf;hi<-Inf;best<-NULL;uid<-NA_character_
  for(ri in seq_len(nrow(rr))){
   s<-rr[ri,];get<-function(n){z<-T[[n]][T[[n]]$run_id==s$run_id,];check(all(z$context_id==id&z$query_id==q$query_id&z$round==ri),"REF27_RUN_KEYS");z}
   check(identical(get("master")$environment,g$env)&&s$master_worlds==g$W,"REF27_MASTER_IDENTITY")
   sup<-get("support");rule<-get("rules");m<-ref_master27(g,s,sup,rule,get("dual"),get("first_actions"),a)
   sep<-get("separation")
   check(identical(sep$regime,rep(rs,each=length(RMET27)))&&identical(sep$metric,rep(RMET27,length(rs)))&&all(sep$worlds==307188&sep$mass_error>=0&sep$mass_error<1e-10),"REF27_SEPARATOR_SCOPE")
   for(j in seq_along(rs)){
    r<-rs[j];z<-sep[sep$regime==r,]
    v<-ref_full27(g,banks[[r]],reg[match(r,reg$regime),],ca,rule,sup,B$worlds$train_success,ret,dyn$recovery_success)
    ex<-ref_ext27(v);ix<-match(z$world,bank$ids)
    check(!anyNA(ix)&&near_ref(z$value,ex,1e-9)&&near_ref(v[cbind(ix,seq_along(RMET27))],ex,1e-9),"REF27_EXACT_EXTREMA")
    mi<-which(startsWith(g$env,paste0(r,"|")));ix<-match(sub("^[^|]+[|]","",g$env[mi]),bank$ids)
    check(!anyNA(ix)&&near_ref(as.vector(m[mi,RMET27,drop=FALSE]),as.vector(v[ix,,drop=FALSE]),1e-9),"REF27_MASTER_REPLAY")
   }
   ex<-setNames(vapply(RMET27,function(k)if(k%in%RMIN27)min(sep$value[sep$metric==k])else max(sep$value[sep$metric==k]),0.0),RMET27)
   check(near_ref(ex,as.numeric(s[paste0("full_",RMET27)]),1e-9),"REF27_EXTREMA_UNION")
   feasible<-ex["D"]<=ca$cap+1e-8;value<-sum(a*ex[names(a)])
   check(s$feasible==feasible&&near_ref(s$candidate_score,value,1e-9),"REF27_FEASIBILITY_QUERY")
   if(feasible&&value>lo){lo<-value;best<-s};if(s$restricted_upper<hi){hi<-s$restricted_upper;uid<-s$run_id}
   b<-c(if(is.finite(lo))lo else NA_real_,hi,if(is.finite(lo))hi-lo else NA_real_);z<-as.numeric(s[c("incumbent_lower","incumbent_upper","gap")])
   check(identical(is.na(z),is.na(b))&&near_ref(z[!is.na(z)],b[!is.na(b)],1e-9)&&lo<=hi+2e-7,"REF27_BOUNDS")
   status<-if(is.finite(lo)&&hi-lo<=2e-7)"CLOSED_NUMERIC"else if(ri==30)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
   check(s$status==status&&(status=="CONTINUE")==(ri<nrow(rr)),"REF27_TERMINATION")
   vio<-vapply(seq_len(nrow(sep)),function(i){k<-sep$metric[i];if(k=="D")sep$value[i]-ca$cap else if(k%in%names(a)&&a[k]>0)s[[paste0("restricted_",k)]]-sep$value[i]else NA_real_},0.0)
   check(identical(is.na(vio),is.na(sep$violation))&&near_ref(vio[!is.na(vio)],sep$violation[!is.na(vio)],1e-9),"REF27_VIOLATION")
   add<-character();added<-rep(FALSE,nrow(sep))
   for(metric in c(ROUT27,"D","U")){
    jj<-which(sep$metric==metric&!is.na(vio));if(!length(jj))next
    j<-jj[which.max(vio[jj])];env<-paste(sep$regime[j],sep$world[j],sep="|")
    if(status=="CONTINUE"&&vio[j]>1e-8&&!env%in%c(g$env,add)){added[j]<-TRUE;append(env);add<-c(add,env)}
   }
   check(identical(added,sep$added)&&(status!="CONTINUE"||length(add)>0),"REF27_ADMISSION")
   if(length(add))g<<-ref_graph27(d,master,ca,ids,"hidden")
   cat("independent",s$run_id,ca$panel,sp,q$objective,"fixed worlds",length(rs)*307188,"admitted",length(add),"\n");flush.console()
  }
  check(!is.null(best)&&q$status==status&&near_ref(as.numeric(q[c(RMET27,"lower","upper","gap")]),c(as.numeric(best[paste0("full_",RMET27)]),lo,hi,hi-lo),1e-9)&&q$witness_run==best$run_id&&q$upper_run==uid,"REF27_QUERY")
 }
 qs<-Q[Q$context_id==id,];check(identical(qs$objective_id,O$objective_id),"REF27_QUERY_ORDER")
 for(i in seq_len(nrow(qs)))verify_query(qs[i,])
 cat("independent context",id,ca$panel,ca$cash,sp,"PASS\n");flush.console();rm(g,master);invisible(gc())
}
cat("II-M27 independent normalized-history dual pricing, universal risk and full fixed-world forward replay PASS\n")
