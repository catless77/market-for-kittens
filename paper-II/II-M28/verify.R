options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected"
source("tests/reference28.R")
x<-ref_input22(read_ref19(),"low_heavy_J3_B26","full");A<-x$A;B<-x$B;ids<-x$ids
bank<-ref_bank23(A,B);reg<-ref_reg23();d<-read_ref11("baseline/m11/config");dyn<-d$dyn;ret<-d$retention$retention[match(c("L basic","H basic"),paste(d$retention$type,d$retention$action))]
names0<-c("design","preference_design","anchors","regimes","coverage","warm_seed","tree","feasibility","risk_rules","queries","rounds","master","support","rules","dual","first_actions","separation")
T<-setNames(lapply(names0,function(n)readt(dest,n)),names0);D<-T$design;Q<-T$queries;R<-T$rounds
compare(T$regimes,reg,"regime","REF28_REGIMES")
panels<-data.frame(panel=c("prefix3","base4","hold5","rebound5","hold5_duration","rebound5_duration"),H=c(3,4,5,5,5,5),tail=c("none","none","last","first","last","first"),rho=c(1,1,1,1,.85,.85))
P<-expand.grid(cash=2:6,support=c("joint","nominal"),panel=panels$panel,stringsAsFactors=FALSE);P<-P[P$support=="joint"|P$cash==3,]
P<-cbind(P,panels[match(P$panel,panels$panel),c("H","tail","rho")])
check(nrow(D)==36&&identical(D$context_id,sprintf("d%02d",1:36))&&identical(keys(D,names(P)),keys(P,names(P)))&&all(D$scenario=="low_heavy_J3_B26"&D$outside_reward==.18&D$train_tokens==2&D$bridge_net==1&D$bridge_reward==.12&D$cap==.1&D$recovery=="enabled"),"REF28_DESIGN")
O<-data.frame(objective=c(ROUT27,ROUT27,"balanced"),lambda=c(rep(6,4),rep(Inf,4),6),w=c(rep(6/7,4),rep(1,4),6/7),objective_id=sprintf("o%02d",1:9))
for(k in c(ROUT27,"U"))O[[paste0("weight_",k)]]<-if(k=="U")1-O$w else ifelse(O$objective==k,O$w,ifelse(O$objective=="balanced",O$w/4,0))
oldQ<-readt("baseline/m27/expected","queries");oldM<-readt("baseline/m27/expected","master")
anchor<-oldQ[oldQ$objective_id!="o09",names(T$anchors)];rownames(anchor)<-NULL
check(identical(names(T$anchors),c("context_id","query_id","objective_id","objective","lambda","w",paste0("weight_",ra28),"lower","upper","gap","witness_run","upper_run","status"))&&nrow(anchor)==288&&identical(T$anchors,anchor),"REF28_ANCHOR_CORRESPONDENCE")
check(identical(anchor$query_id,paste(rep(D$context_id,each=8),rep(O$objective_id[1:8],36),sep=":"))&&all(anchor$status=="CLOSED_NUMERIC"&anchor$gap>=-1e-10&anchor$gap<=2e-7)&&near_ref(anchor$upper-anchor$lower,anchor$gap,1e-10),"REF28_ANCHOR_SCOPE")
for(i in seq_len(nrow(anchor))){
 q<-anchor[i,];o<-O[match(q$objective_id,O$objective_id),]
 check(near_ref(as.numeric(q[paste0("weight_",ra28)]),as.numeric(o[paste0("weight_",ra28)]),1e-12)&&q$objective==o$objective&&q$lambda==o$lambda&&near_ref(q$w,o$w,1e-12),"REF28_ANCHOR_WEIGHT")
}
PREF<-data.frame(preference_id=c("p01","p02"),description=c("fixed_total_career_weight","career_weight_at_least_six_sevenths"),vertices=c(4L,8L),career_weight_min=rep(6/7,2),career_weight_max=c(6/7,1))
compare(T$preference_design,PREF,"preference_id","REF28_PREF_DESIGN")
check(identical(T$preference_design$preference_id,PREF$preference_id),"REF28_PREF_ORDER")
check(nrow(T$coverage)==1&&identical(as.numeric(T$coverage[1,]),c(1080,306108,307188,360)),"REF28_COVERAGE")
if(length(args)>1)check(args[2]%in%c(D$context_id,D$panel),"REF28_FILTER")
shard<-length(args)>2&&args[3]=="shard"
if(shard){check(args[2]%in%panels$panel,"REF28_SHARD_PANEL");D<-D[D$panel==args[2],]}
check(nrow(T$feasibility)==nrow(D)&&!anyDuplicated(T$feasibility$context_id)&&setequal(T$feasibility$context_id,D$context_id)&&setequal(T$risk_rules$context_id,D$context_id)&&all(T$feasibility$class=="flex")&&all(T$risk_rules$class=="flex"),"REF28_RISK_SCOPE")
scope<-paste(rep(D$context_id,each=2),rep(PREF$preference_id,nrow(D)),sep=":")
check(identical(Q$query_id,scope)&&!anyDuplicated(R$run_id)&&setequal(Q$query_id,R$query_id)&&all(Q$context_id==rep(D$context_id,each=2)),"REF28_QUERY_SCOPE")
check(setequal(T$tree$context_id,D$context_id)&&setequal(T$warm_seed$context_id,D$context_id)&&!anyDuplicated(T$warm_seed)&&!anyDuplicated(keys(T$tree,c("context_id","t"))),"REF28_TREE_SEED_SCOPE")
for(n in c("master","support","rules","dual","first_actions","separation"))check(setequal(T[[n]]$run_id,R$run_id),"REF28_RUN_SCOPE")
banks<-setNames(lapply(seq_len(nrow(reg)),function(j)ref_shockbank23(bank,reg[j,])),reg$regime)
for(di in seq_len(nrow(D))){
 ca<-D[di,];id<-ca$context_id;sp<-ca$support;rs<-if(sp=="nominal")"r000"else reg$regime
 if(length(args)>1&&!args[2]%in%c(id,ca$panel))next
 seed<-unique(oldM$environment[oldM$context_id==id])
 check(identical(seed,T$warm_seed$environment[T$warm_seed$context_id==id]),"REF28_SEED_CORRESPONDENCE")
 master<-NULL
 append<-function(e){
  r<-strsplit(e,"|",fixed=TRUE)[[1]];check(length(r)==2&&r[1]%in%rs,"REF28_SEED_ROW")
  z<-ref_world23(A,B,bank,reg[match(r[1],reg$regime),],r[2])
  if(is.null(master))master<<-z else{master$worlds<<-rbind(master$worlds,z$worlds);master$kernels<<-rbind(master$kernels,z$kernels)}
 }
 for(e in seed)append(e)
 g<-ref_graph27(d,master,ca,ids,"hidden")
 tr<-T$tree[T$tree$context_id==id,]
 check(identical(tr$t,0:ca$H)&&near_ref(tr$histories,vapply(g$paths,length,1L),1e-12),"REF28_TREE")
 check(ca$rho>0&&ca$rho<=1&&all(vapply(bank$P,function(p)all(vapply(p,function(v)all(v>0&v<1),TRUE)),TRUE))&&all(B$worlds$train_success>0&B$worlds$train_success<1)&&all(ret>0&ret<1)&&dyn$recovery_success>0&&dyn$recovery_success<1,"REF28_POSITIVE")
 rrisk<-T$risk_rules[T$risk_rules$context_id==id,];z<-ref_risk25(g,rrisk,"flex");f<-T$feasibility[T$feasibility$context_id==id,]
 check(nrow(f)==1&&near_ref(as.numeric(f[names(z)]),z,1e-12)&&z["upper"]<=.1+1e-8&&f$status=="FEASIBLE","REF28_FEASIBILITY")
 verify_query<-function(q){
  o<-PREF[match(q$preference_id,PREF$preference_id),];check(nrow(o)==1&&q$description==o$description&&q$vertices==o$vertices&&near_ref(as.numeric(q[c("career_weight_min","career_weight_max")]),as.numeric(o[c("career_weight_min","career_weight_max")]),1e-12),"REF28_QUERY_OBJECTIVE")
  b<-anchor[anchor$context_id==id&anchor$objective_id%in%O$objective_id[seq_len(o$vertices)],]
  check(identical(b$objective_id,O$objective_id[seq_len(o$vertices)]),"REF28_VERTEX_SCOPE")
  rr<-R[R$query_id==q$query_id,]
  check(nrow(rr)==q$rounds&&identical(rr$round,seq_len(nrow(rr)))&&q$rounds<=30&&all(rr$cap==ca$cap)&all(rr$context_id==id&rr$preference_id==q$preference_id)&&identical(rr$run_id,sprintf("%s:%02d",q$query_id,seq_len(nrow(rr)))),"REF28_ROUND_ORDER")
  lo<-0;hi<-Inf;best<-NULL;lid<-NA_character_
  for(ri in seq_len(nrow(rr))){
   s<-rr[ri,];get<-function(n){z<-T[[n]][T[[n]]$run_id==s$run_id,];check(all(z$context_id==id&z$query_id==q$query_id&z$round==ri),"REF28_RUN_KEYS");z}
   check(identical(get("master")$environment,g$env)&&s$master_worlds==g$W,"REF28_MASTER_IDENTITY")
   sup<-get("support");rule<-get("rules");m<-ref_master28(g,s,sup,rule,get("dual"),get("first_actions"),b)
   sep<-get("separation")
   check(identical(sep$regime,rep(rs,each=length(RMET27)))&&identical(sep$metric,rep(RMET27,length(rs)))&&all(sep$worlds==307188&sep$mass_error>=0&sep$mass_error<1e-10),"REF28_SEPARATOR_SCOPE")
   for(j in seq_along(rs)){
    r<-rs[j];z<-sep[sep$regime==r,]
    v<-ref_full27(g,banks[[r]],reg[match(r,reg$regime),],ca,rule,sup,B$worlds$train_success,ret,dyn$recovery_success)
    ex<-ref_ext27(v);ix<-match(z$world,bank$ids)
    check(!anyNA(ix)&&near_ref(z$value,ex,1e-9)&&near_ref(v[cbind(ix,seq_along(RMET27))],ex,1e-9),"REF28_EXACT_EXTREMA")
    mi<-which(startsWith(g$env,paste0(r,"|")));ix<-match(sub("^[^|]+[|]","",g$env[mi]),bank$ids)
    check(!anyNA(ix)&&near_ref(as.vector(m[mi,RMET27,drop=FALSE]),as.vector(v[ix,,drop=FALSE]),1e-9),"REF28_MASTER_REPLAY")
   }
   ex<-setNames(vapply(RMET27,function(k)if(k%in%RMIN27)min(sep$value[sep$metric==k])else max(sep$value[sep$metric==k]),0.0),RMET27)
   check(near_ref(ex,as.numeric(s[paste0("full_",RMET27)]),1e-9),"REF28_EXTREMA_UNION")
   feasible<-ex["D"]<=ca$cap+1e-8;value<-ref_loss28(ex,b);lb<-max(0,5-s$payoff_upper)
   check(s$feasible==feasible&&near_ref(as.numeric(s[c("candidate_regret_lower","candidate_regret_upper")]),value,1e-9),"REF28_FEASIBILITY_QUERY")
   if(feasible&&value["upper"]<hi){hi<-unname(value["upper"]);best<-s};if(is.na(lid)||lb>lo){lo<-lb;lid<-s$run_id}
   bounds<-c(lo,if(is.finite(hi))hi else NA_real_,if(is.finite(hi))hi-lo else NA_real_);z<-as.numeric(s[c("incumbent_lower","incumbent_upper","gap")])
   check(identical(is.na(z),is.na(bounds))&&near_ref(z[!is.na(z)],bounds[!is.na(bounds)],1e-9)&&lo<=hi+2e-7,"REF28_BOUNDS")
   status<-if(is.finite(hi)&&hi-lo<=2e-7)"CLOSED_NUMERIC"else if(ri==30)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
   check(s$status==status&&(status=="CONTINUE")==(ri<nrow(rr)),"REF28_TERMINATION")
   vio<-vapply(seq_len(nrow(sep)),function(i){k<-sep$metric[i];if(k=="D")sep$value[i]-ca$cap else if(k%in%ra28)s[[paste0("restricted_",k)]]-sep$value[i]else NA_real_},0.0)
   check(identical(is.na(vio),is.na(sep$violation))&&near_ref(vio[!is.na(vio)],sep$violation[!is.na(vio)],1e-9),"REF28_VIOLATION")
   add<-character();added<-rep(FALSE,nrow(sep))
   for(metric in c(ROUT27,"D","U")){
    jj<-which(sep$metric==metric&!is.na(vio));if(!length(jj))next
    j<-jj[which.max(vio[jj])];env<-paste(sep$regime[j],sep$world[j],sep="|")
    if(status=="CONTINUE"&&vio[j]>1e-8&&!env%in%c(g$env,add)){added[j]<-TRUE;append(env);add<-c(add,env)}
   }
   check(identical(added,sep$added)&&(status!="CONTINUE"||length(add)>0),"REF28_ADMISSION")
   if(length(add))g<<-ref_graph27(d,master,ca,ids,"hidden")
   cat("independent",s$run_id,ca$panel,sp,q$preference_id,"fixed worlds",length(rs)*307188,"admitted",length(add),"\n");flush.console()
  }
  check(!is.null(best)&&q$status==status&&near_ref(as.numeric(q[c(RMET27,"lower","upper","gap")]),c(as.numeric(best[paste0("full_",RMET27)]),lo,hi,hi-lo),1e-9)&&q$witness_run==best$run_id&&q$lower_run==lid,"REF28_QUERY")
 }
 qs<-Q[Q$context_id==id,];check(identical(qs$preference_id,PREF$preference_id),"REF28_QUERY_ORDER")
 for(i in seq_len(nrow(qs)))verify_query(qs[i,])
 cat("independent context",id,ca$panel,ca$cash,sp,"PASS\n");flush.console();rm(g,master);invisible(gc())
}
cat("II-M28 independent normalized-history dual pricing, universal risk and full fixed-world forward replay PASS\n")
