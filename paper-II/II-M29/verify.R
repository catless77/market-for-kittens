options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected"
source("tests/reference29.R")
x<-ref_input22(read_ref19(),"low_heavy_J3_B26","full");A<-x$A;B<-x$B;ids<-x$ids
bank<-ref_bank23(A,B);reg<-ref_reg23();d<-read_ref11("baseline/m11/config");dyn<-d$dyn;ret<-d$retention$retention[match(c("L basic","H basic"),paste(d$retention$type,d$retention$action))]
names0<-c("design","preference_design","anchors","budget","regimes","coverage","master","tree","prior_constituents","nodes","node_support","node_dual","full_evaluation","separation","candidate_screen","queries","policy_catalog","policy_rules")
T<-setNames(lapply(names0,function(n)readt(dest,n)),names0);D<-T$design;Q<-T$queries
old<-function(n)readt("baseline/m28/expected",n)
for(n in c("design","preference_design","anchors","regimes","coverage"))check(identical(T[[n]],old(n)),paste0("REF29_BASELINE_",toupper(n)))
check(identical(as.numeric(T$budget[1,]),c(15,60,2,2e-7,1e-6))&&nrow(T$budget)==1,"REF29_BUDGET")
O<-T$preference_design;P<-old("queries");PS<-old("support");PR<-old("rules");PM<-old("master");PT<-old("tree")
check(nrow(D)==36&&identical(D$context_id,sprintf("d%02d",1:36))&&identical(O$preference_id,c("p01","p02"))&&all(P$status=="CLOSED_NUMERIC"),"REF29_DESIGN")
filter<-if(length(args)>1)args[2]else NULL
if(!is.null(filter))check(filter%in%c(D$context_id,D$panel),"REF29_FILTER")
shard<-length(args)>2&&args[3]=="shard"
if(shard)D<-D[D$context_id==filter|D$panel==filter,]
scope<-paste(rep(D$context_id,each=2),rep(O$preference_id,nrow(D)),sep=":")
check(identical(Q$query_id,scope)&&identical(Q$context_id,rep(D$context_id,each=2)),"REF29_QUERY_SCOPE")
for(n in c("master","tree","policy_catalog","policy_rules","full_evaluation","separation"))check(setequal(T[[n]]$context_id,D$context_id),"REF29_CONTEXT_SCOPE")
for(n in c("prior_constituents","nodes","candidate_screen"))check(setequal(T[[n]]$query_id,scope),"REF29_QUERY_KEYS")
nn<-T$nodes[T$nodes$status%in%c("BRANCHED","INTEGRAL_RELAXATION"),]
for(n in c("node_support","node_dual"))check(setequal(keys(T[[n]],c("context_id","query_id","node_id")),keys(nn,c("context_id","query_id","node_id"))),"REF29_NODE_SCOPE")
banks<-setNames(lapply(seq_len(nrow(reg)),function(j)ref_shockbank23(bank,reg[j,])),reg$regime)
for(di in seq_len(nrow(D))){
 ca<-D[di,];id<-ca$context_id;sp<-ca$support;rs<-if(sp=="nominal")"r000"else reg$regime
 if(!is.null(filter)&&!filter%in%c(id,ca$panel))next
 get<-function(n)T[[n]][T[[n]]$context_id==id,]
 seed<-unique(PM$environment[PM$context_id==id]);check(identical(seed,get("master")$environment),"REF29_MASTER_CORRESPONDENCE")
 master<-NULL
 for(e in seed){
  r<-strsplit(e,"|",fixed=TRUE)[[1]];check(length(r)==2&&r[1]%in%rs,"REF29_SEED_ROW")
  z<-ref_world23(A,B,bank,reg[match(r[1],reg$regime),],r[2])
  if(is.null(master))master<-z else{master$worlds<-rbind(master$worlds,z$worlds);master$kernels<-rbind(master$kernels,z$kernels)}
 }
 g<-ref_graph27(d,master,ca,ids,"hidden");tr<-get("tree")
 oldtr<-PT[PT$context_id==id,];rownames(oldtr)<-NULL;rownames(tr)<-NULL;check(identical(tr$t,0:ca$H)&&near_ref(tr$histories,vapply(g$paths,length,1L),1e-12)&&identical(tr,oldtr),"REF29_TREE")
 check(ca$rho>0&&ca$rho<=1&&all(vapply(bank$P,function(p)all(vapply(p,function(v)all(v>0&v<1),TRUE)),TRUE))&&all(B$worlds$train_success>0&B$worlds$train_success<1)&&all(ret>0&ret<1)&&dyn$recovery_success>0&&dyn$recovery_success<1,"REF29_POSITIVE")
 pc<-get("policy_catalog");pr<-get("policy_rules");fe<-get("full_evaluation");sep<-get("separation")
 check(nrow(pc)>0&&identical(pc$policy_id,sprintf("k%04d",seq_len(nrow(pc))))&&setequal(pc$policy_id,pr$policy_id)&&!anyDuplicated(keys(pr,c("policy_id","t","path"))),"REF29_CATALOG")
 rules<-split(pr,pr$policy_id);sig<-function(r){i<-order(r$t,r$path);paste(paste(r$t[i],r$path[i],r$action[i],sep="="),collapse="|")}
 check(!anyDuplicated(vapply(rules,sig,"")),"REF29_DUP_POLICY")
 values<-metrics<-list()
 for(k in pc$policy_id){
  r<-rules[[k]];p<-pc[pc$policy_id==k,];v<-ref_replay15(g,r,"flex")$v;ex<-ref_ext27(mat_ref(v,g$W))
  check(near_ref(as.numeric(p[RMET27]),ex,1e-9)&&nrow(r)==p$rule_count&&p$first_action==r$action[r$t==1],"REF29_CATALOG_PAYOFF")
  values[[k]]<-v;metrics[[k]]<-ex
 }
 c0<-get("prior_constituents");prior<-P[P$context_id==id,];finite<-list()
 for(i in seq_len(nrow(prior))){
  p<-prior[i,];s<-PS[PS$run_id==p$witness_run,];c<-c0[c0$query_id==p$query_id,]
  check(identical(c$column,s$column)&&all(c$witness_run==p$witness_run)&&near_ref(c$lambda,s$lambda,1e-12)&&all(c$policy_id%in%pc$policy_id),"REF29_PRIOR_CONSTITUENTS")
  for(j in seq_len(nrow(c))){r<-PR[PR$run_id==p$witness_run&PR$column==c$column[j],];check(sig(r)==sig(rules[[c$policy_id[j]]]),"REF29_PRIOR_RULE")}
  finite[[p$preference_id]]<-unique(c$policy_id)
 }
 check(!anyDuplicated(fe$policy_id)&&all(fe$policy_id%in%pc$policy_id)&&identical(fe$replay_order,seq_len(nrow(fe)))&&setequal(fe$policy_id,sep$policy_id),"REF29_FULL_SCOPE")
 check(all(fe$source%in%c("p01:FINITE","p02:FINITE","p01:SEARCH","p02:SEARCH"))&&all(table(fe$source[endsWith(fe$source,":SEARCH")])<=2),"REF29_REPLAY_BUDGET")
 full<-list()
 for(k in fe$policy_id){
  f<-fe[fe$policy_id==k,];z<-sep[sep$policy_id==k,];r<-cbind(column=k,rules[[k]]);sup<-data.frame(column=k,lambda=1)
  check(identical(z$regime,rep(rs,each=length(RMET27)))&&identical(z$metric,rep(RMET27,length(rs)))&&all(z$worlds==307188&z$mass_error>=0&z$mass_error<1e-10),"REF29_EXTREMA_SCOPE")
  for(j in seq_along(rs)){
   rg<-rs[j];zz<-z[z$regime==rg,];v<-ref_full27(g,banks[[rg]],reg[match(rg,reg$regime),],ca,r,sup,B$worlds$train_success,ret,dyn$recovery_success)
   ex<-ref_ext27(v);ix<-match(zz$world,bank$ids)
   check(!anyNA(ix)&&near_ref(zz$value,ex,1e-9)&&near_ref(v[cbind(ix,seq_along(RMET27))],ex,1e-9),"REF29_EXACT_EXTREMA")
   m<-mat_ref(values[[k]],g$W);mi<-which(startsWith(g$env,paste0(rg,"|")));ix<-match(sub("^[^|]+[|]","",g$env[mi]),bank$ids)
   check(!anyNA(ix)&&near_ref(as.vector(m[mi,RMET27,drop=FALSE]),as.vector(v[ix,,drop=FALSE]),1e-9),"REF29_FULL_MASTER_REPLAY")
  }
  ex<-setNames(vapply(RMET27,function(k)if(k%in%RMIN27)min(z$value[z$metric==k])else max(z$value[z$metric==k]),0.0),RMET27)
  check(near_ref(ex,as.numeric(f[RMET27]),1e-9)&&f$feasible==(ex["D"]<=ca$cap+1e-8),"REF29_FULL_EVALUATION")
  full[[k]]<-ex
  cat("independent deterministic",id,k,"fixed worlds",length(rs)*307188,"PASS\n");flush.console()
 }
 for(i in seq_len(nrow(prior))){
  p<-prior[i,];qid<-p$query_id;pid<-p$preference_id;q<-Q[Q$query_id==qid,];check(nrow(q)==1&&q$preference_id==pid&&near_ref(as.numeric(q[c("mixed_lower","mixed_upper")]),as.numeric(p[c("lower","upper")]),1e-12),"REF29_MIXED_BOUNDS")
  b<-T$anchors[T$anchors$context_id==id,][seq_len(if(pid=="p01")4 else 8),]
  n<-get("nodes");n<-n[n$query_id==qid,];sup<-get("node_support");sup<-sup[sup$query_id==qid,];du<-get("node_dual");du<-du[du$query_id==qid,]
  check(nrow(n)>0&&identical(n$node_id,sprintf("n%03d",seq_len(nrow(n))))&&n$side[1]=="ROOT"&&n$parent_id[1]==""&&n$depth[1]==0&&n$restriction_path[1]==""&&n$restriction_action[1]==""&&near_ref(n$inherited_lower[1],p$lower,1e-12),"REF29_ROOT")
  masks<-list(n001=list())
  for(j in seq_len(nrow(n))){
   v<-n[j,];nid<-v$node_id;children<-n[n$parent_id==nid,]
   if(j>1){
    a<-match(v$parent_id,n$node_id);check(!is.na(a)&&a<j&&n$status[a]=="BRANCHED"&&v$depth==n$depth[a]+1&&v$restriction_path==n$split_path[a]&&v$restriction_action==n$split_action[a]&&near_ref(v$inherited_lower,n$lower[a],1e-12),"REF29_PARENT")
    masks[[nid]]<-ref_mask29(g,masks[[v$parent_id]],v$restriction_path,v$restriction_action,v$side)
   }
   if(v$status=="BRANCHED")check(nrow(children)==2&&identical(children$side,c("FIX","EXCLUDE"))&&all(children$restriction_path==v$split_path&children$restriction_action==v$split_action),"REF29_PARTITION")
   else check(!nrow(children),"REF29_LEAF")
   if(v$status%in%c("BRANCHED","INTEGRAL_RELAXATION")){
    check(v$processed_order>0,"REF29_NODE_PROCESSED");ref_node29(g,v,sup[sup$node_id==nid,],du[du$node_id==nid,],b,masks[[nid]],values,rules,ca$cap)
   }else{
    check(v$status%in%c("OPEN_BUDGET","NUMERIC_OPEN")&&v$phase_status==if(v$status=="OPEN_BUDGET")"UNSOLVED"else"NUMERIC_OPEN","REF29_OPEN_STATUS")
    check((v$processed_order==0)==(v$status=="OPEN_BUDGET")&&all(is.na(as.numeric(v[c("cap","payoff_primal","payoff_upper","price","pricing_gap")])))&&v$split_path==""&&v$split_action==""&&v$iterations==0&&near_ref(v$lower,v$inherited_lower,1e-12),"REF29_OPEN_BOUND")
   }
  }
  proc<-n[n$processed_order>0,];proc<-proc[order(proc$processed_order),];check(nrow(proc)<=15&&identical(proc$processed_order,seq_len(nrow(proc)))&&(!any(n$status=="OPEN_BUDGET")||nrow(proc)==15),"REF29_NODE_BUDGET")
  pending<-"n001";created<-1
  for(j in seq_len(nrow(proc))){
   i0<-match(pending,n$node_id);want<-pending[which.min(n$inherited_lower[i0])]
   check(proc$node_id[j]==want,"REF29_BEST_FIRST");pending<-pending[pending!=want]
   ch<-n$node_id[n$parent_id==want];if(length(ch)){check(identical(ch,sprintf("n%03d",created+1:2)),"REF29_CREATION_ORDER");created<-created+2;pending<-c(pending,ch)}
  }
  check(setequal(pending,n$node_id[n$status=="OPEN_BUDGET"]),"REF29_FRONTIER_COVER")
  lb<-min(n$lower[n$status!="BRANCHED"])
  sc<-get("candidate_screen");sc<-sc[sc$query_id==qid,]
  check(identical(sc$policy_id,pc$policy_id)&&identical(sc$finite_constituent,sc$policy_id%in%finite[[pid]]),"REF29_SCREEN_SCOPE")
  for(k in pc$policy_id){
   z<-sc[sc$policy_id==k,];replayed<-k%in%names(full);G<-if(replayed)full[[k]]else metrics[[k]];ok<-G["D"]<=ca$cap+1e-8;r<-ref_loss28(G,b)
   check(z$checked_full==replayed&&z$eligible==ok&&near_ref(z$lower,r["lower"],1e-9)&&if(replayed&&ok)near_ref(z$upper,r["upper"],1e-9)else is.na(z$upper),"REF29_SCREEN_VALUE")
  }
  good<-sc[sc$eligible&sc$checked_full,];f<-sc[sc$finite_constituent&sc$eligible,];fg<-f[f$checked_full,];check(nrow(good)>0&&nrow(fg)>0,"REF29_WITNESS_FEASIBLE")
  w<-good[which.min(good$upper),];fw<-fg[which.min(fg$upper),];hi<-w$upper;fl<-min(f$lower);fu<-fw$upper
  check(lb<=hi+2e-7&&fl<=fu+2e-7&&hi<=fu+2e-7&&near_ref(as.numeric(q[c("det_lower","det_upper","det_gap","randomization_cost_lower","randomization_cost_upper","finite_lower","finite_upper","finite_gap","finite_gain_lower","finite_gain_upper")]),c(lb,hi,hi-lb,max(0,lb-p$upper),max(0,hi-p$lower),fl,fu,fu-fl,max(0,fl-hi),max(0,fu-lb)),1e-9),"REF29_QUERY_INTERVALS")
  check(q$status==if(hi-lb<=2e-7)"CLOSED_NUMERIC"else"BOUNDED","REF29_QUERY_STATUS")
  check(q$witness_policy==w$policy_id&&q$finite_witness==fw$policy_id&&q$first_action==rules[[w$policy_id]]$action[rules[[w$policy_id]]$t==1]&&q$rule_count==nrow(rules[[w$policy_id]])&&q$mixed_support==sum(c0$query_id==qid)&&near_ref(as.numeric(q[RMET27]),full[[w$policy_id]],1e-9),"REF29_WITNESS")
  check(identical(as.numeric(q[c("nodes_processed","nodes_total","open_budget","numeric_open","phase_bounded")]),as.numeric(c(nrow(proc),nrow(n),sum(n$status=="OPEN_BUDGET"),sum(n$status=="NUMERIC_OPEN"),sum(n$phase_status%in%c("DUPLICATE_BOUND","PRICE_LIMIT_BOUND"))))),"REF29_NODE_COUNTS")
  cat("independent global deterministic bound",qid,"nodes",nrow(proc),"lower",sprintf("%.7g",lb),"upper",sprintf("%.7g",hi),"PASS\n");flush.console()
 }
 rm(g,master);invisible(gc())
}
cat("II-M29 independent branch coverage, restricted global dual pricing, deterministic replay and cost intervals PASS\n")
