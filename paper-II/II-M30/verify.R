options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected"
source("tests/reference30.R")
names0<-c("design","preference_design","vertex_design","question_design","cell_design","budget","regimes","coverage","master","tree","prior_bindings","solves","solve_support","dual","separation","anchors","posteriors","first_actions","questions","best_question","policy_catalog","policy_rules","candidate_catalog","candidate_support")
T<-setNames(lapply(names0,function(n)readt(dest,n)),names0);D<-T$design
old<-function(m,n)readt(paste0("baseline/m",m,"/expected"),n)
for(n in c("design","preference_design","regimes","coverage"))check(identical(T[[n]],old(29,n)),paste0("REF30_BASELINE_",toupper(n)))
check(nrow(T$budget)==1&&near_ref(as.numeric(T$budget[1,]),c(60,1,1,2e-7,1e-6),1e-12),"REF30_BUDGET")
V<-ref_vertices30();vv<-T$vertex_design
check(identical(V$objective_id,vv$objective_id)&&near_ref(as.matrix(V[-1]),as.matrix(vv[names(V)[-1]]),1e-12),"REF30_VERTEX")
C<-ref_cells30();check(nrow(C)==nrow(T$cell_design)&&!anyDuplicated(keys(T$cell_design,names(C)))&&setequal(keys(C,names(C)),keys(T$cell_design,names(C))),"REF30_CELL_GEOMETRY")
parents<-rbind(c(1,2),c(3,4),c(5,6),c(7,8),c(1,5),c(2,6),c(3,7),c(4,8))
check(all(vv$kind==rep(c("INHERITED","MIDPOINT"),each=8))&&identical(vv$parent1[9:16],V$objective_id[parents[,1]])&&identical(vv$parent2[9:16],V$objective_id[parents[,2]]),"REF30_PARENT")
cells<-unique(C[c("preference_id","question_id","answer","cell_id")]);qd<-T$question_design;check(identical(qd$question_id,c("q01","q02","q03"))&&identical(qd$test,c("weight_E>=weight_J","weight_C>=weight_T","career_weight>=13/14"))&&identical(qd$p01,c(TRUE,TRUE,FALSE))&&all(qd$p02),"REF30_QUESTION_DESIGN")
filter<-if(length(args)>1)args[2]else NULL;shard<-"shard"%in%args[-seq_len(min(length(args),2L))];cert_only<-"certificates"%in%args[-seq_len(min(length(args),2L))]
if(shard)D<-D[D$context_id==filter|D$panel==filter,]
for(n in setdiff(names0,c("design","preference_design","vertex_design","question_design","cell_design","budget","regimes","coverage","separation")))check(setequal(T[[n]]$context_id,D$context_id),paste0("REF30_CONTEXT_",n))
check(all(T$separation$context_id%in%D$context_id)&&setequal(T$first_actions$query_id,T$posteriors$query_id)&&!anyDuplicated(keys(T$first_actions,c("query_id","action"))),"REF30_EXTRA_SCOPE")
check(identical(T$posteriors$query_id,as.vector(t(outer(D$context_id,cells$cell_id,paste,sep=":")))),"REF30_QUERY_SCOPE")
check(!anyDuplicated(keys(T$solves,c("context_id","solve_id")))&&setequal(T$solves$solve_id,T$solve_support$solve_id)&&setequal(T$solves$solve_id,T$dual$solve_id),"REF30_SOLVE_SCOPE")
PM<-old(29,"master");PT<-old(29,"tree");roots<-old(28,"queries");oldA<-old(29,"anchors")
prior<-lapply(27:29,function(j)if(j==29)list(q=old(j,"full_evaluation"),r=old(j,"policy_rules"))else list(q=old(j,"queries"),r=old(j,"rules"),s=old(j,"support")));names(prior)<-paste0("M",27:29)
x<-ref_input22(read_ref19(),"low_heavy_J3_B26","full");A<-x$A;B<-x$B;ids<-x$ids
bank<-ref_bank23(A,B);reg<-ref_reg23();d<-read_ref11("baseline/m11/config");dyn<-d$dyn;ret<-d$retention$retention[match(c("L basic","H basic"),paste(d$retention$type,d$retention$action))]
banks<-if(!cert_only)setNames(lapply(seq_len(nrow(reg)),function(j)ref_shockbank23(bank,reg[j,])),reg$regime)else NULL
sig<-function(r){i<-order(r$t,r$path);paste(paste(r$t[i],r$path[i],r$action[i],sep="="),collapse="|")}
for(di in seq_len(nrow(D))){
 ca<-D[di,];id<-ca$context_id;rs<-if(ca$support=="nominal")"r000"else reg$regime
 if(!is.null(filter)&&!filter%in%c(id,ca$panel))next
 get<-function(n)T[[n]][T[[n]]$context_id==id,]
 seed<-unique(PM$environment[PM$context_id==id]);check(identical(seed,get("master")$environment),"REF30_MASTER")
 master<-NULL
 for(e in seed){r<-strsplit(e,"|",fixed=TRUE)[[1]];check(length(r)==2&&r[1]%in%rs,"REF30_SEED");z<-ref_world23(A,B,bank,reg[match(r[1],reg$regime),],r[2]);if(is.null(master))master<-z else{master$worlds<-rbind(master$worlds,z$worlds);master$kernels<-rbind(master$kernels,z$kernels)}}
 g<-ref_graph27(d,master,ca,ids,"hidden");tr<-get("tree");oldtr<-PT[PT$context_id==id,];rownames(tr)<-rownames(oldtr)<-NULL;check(identical(tr,oldtr)&&near_ref(tr$histories,vapply(g$paths,length,1L),1e-12),"REF30_TREE")
 pc<-get("policy_catalog");pr<-get("policy_rules");cc<-get("candidate_catalog");cs<-get("candidate_support");pb<-get("prior_bindings");sep<-get("separation");S<-get("solves");sup<-get("solve_support");dual<-get("dual")
 check(identical(pc$policy_id,sprintf("k%04d",seq_len(nrow(pc))))&&setequal(pc$policy_id,pr$policy_id)&&!anyDuplicated(keys(pr,c("policy_id","t","path"))),"REF30_POLICY_SCOPE")
 rules<-split(pr,pr$policy_id);sigs<-vapply(rules,sig,"");check(!anyDuplicated(sigs),"REF30_DUP_RULE")
 val<-list();for(k in pc$policy_id){r<-rules[[k]];p<-pc[pc$policy_id==k,];v<-ref_replay15(g,r,"flex")$v;check(near_ref(as.numeric(p[RMET27]),ref_ext27(mat_ref(v,g$W)),1e-9)&&nrow(r)==p$rule_count&&p$first_action==r$action[r$t==1],"REF30_POLICY_VALUE");val[[k]]<-v}
 check(identical(cc$candidate_id,sprintf("c%04d",seq_len(nrow(cc))))&&setequal(cc$candidate_id,cs$candidate_id)&&all(cc$stage%in%c("PRIOR","ANCHOR","POSTERIOR"))&&all(cs$policy_id%in%pc$policy_id)&&!anyDuplicated(keys(cs,c("candidate_id","policy_id"))),"REF30_CANDIDATE_SCOPE")
 mix<-split(cs,cs$candidate_id);G<-list()
 for(k in cc$candidate_id){c0<-cc[cc$candidate_id==k,];m<-mix[[k]];check(all(m$lambda>0)&&abs(sum(m$lambda)-1)<1e-10,"REF30_MIX_MASS");G[[k]]<-setNames(as.numeric(c0[RMET27]),RMET27);v<-ref_ext27(mat_ref(ref_mix30(m,val),g$W));check(all(G[[k]][RMIN27]<=v[RMIN27]+1e-8)&&all(G[[k]][setdiff(RMET27,RMIN27)]>=v[setdiff(RMET27,RMIN27)]-1e-8)&&c0$feasible==(G[[k]]["D"]<=ca$cap+1e-8),"REF30_CANDIDATE_RESTRICTED")}
 known<-cc$candidate_id[cc$stage=="PRIOR"];check(setequal(pb$candidate_id,known)&&all(pb$source%in%names(prior))&&!anyDuplicated(keys(pb,c("source","source_id"))),"REF30_BINDING_SCOPE")
 find<-function(src,sid){k<-pb$candidate_id[pb$source==src&pb$source_id==sid];check(length(k)==1,"REF30_BINDING");k}
 for(src in names(prior)){
  a<-prior[[src]];q0<-a$q[a$q$context_id==id,];if(src=="M29")q0<-q0[q0$feasible,]
  check(identical(pb$source_id[pb$source==src],if(src=="M29")q0$policy_id else q0$query_id),"REF30_PRIOR_ROWS")
  for(i in seq_len(nrow(q0))){q<-q0[i,];sid<-if(src=="M29")q$policy_id else q$query_id;k<-find(src,sid);m<-mix[[k]];ref<-if(src=="M29")sid else q$witness_run
   check(pb$witness_ref[pb$source==src&pb$source_id==sid]==ref&&near_ref(G[[k]],as.numeric(q[RMET27]),1e-9),"REF30_PRIOR_METRICS")
   if(src=="M29"){ks<-names(sigs)[match(sig(a$r[a$r$context_id==id&a$r$policy_id==sid,]),sigs)];l<-1}
   else{s<-a$s[a$s$run_id==ref,];ks<-vapply(s$column,function(c)names(sigs)[match(sig(a$r[a$r$run_id==ref&a$r$column==c,]),sigs)],"");l<-s$lambda}
   check(!anyNA(ks)&&setequal(m$policy_id,ks)&&near_ref(m$lambda,vapply(m$policy_id,function(c)sum(l[ks==c]),0.0),1e-12),"REF30_PRIOR_MIX")
  }
 }
 new<-setdiff(cc$candidate_id,known);check(setequal(new,sep$candidate_id)&&setequal(new,S$replay_candidate[S$replayed])&&!anyDuplicated(S$replay_candidate[S$replayed]),"REF30_REPLAY_SCOPE")
 for(i in which(S$replay_candidate!="")){
  ss<-S[i,];k<-ss$replay_candidate;check(k%in%cc$candidate_id,"REF30_REPLAY_ID");m<-mix[[k]];sm<-sup[sup$solve_id==ss$solve_id,]
  check(setequal(m$policy_id,sm$policy_id)&&near_ref(m$lambda,sm$lambda[match(m$policy_id,sm$policy_id)],1e-12),"REF30_ATTEMPT_SUPPORT")
 }
 a0<-get("anchors");check(identical(a0$objective_id,V$objective_id)&&near_ref(as.matrix(a0[names(V)[-1]]),as.matrix(V[-1]),1e-12),"REF30_ANCHOR_WEIGHT")
 check(identical(S$kind,c(rep("ANCHOR",8),rep("CELL",10)))&&identical(S$target,c(V$objective_id[9:16],cells$cell_id))&&identical(S$solve_id,paste(id,S$kind,S$target,sep=":")),"REF30_SOLVE_TARGETS")
 elig<-cc$candidate_id[cc$feasible];anchorElig<-intersect(elig,cc$candidate_id[cc$stage!="POSTERIOR"])
 aa<-oldA[oldA$context_id==id,]
 for(i in 1:16){a<-a0[i,];w<-as.numeric(a[paste0("weight_",ra28)]);check(a$lower_candidate%in%elig,"REF30_ANCHOR_WITNESS")
  if(i<=8){check(near_ref(c(a$lower,a$upper),c(aa$lower[i],aa$upper[i]),1e-12)&&a$lower_candidate==find("M27",aa$query_id[i])&&is.na(a$lp_upper)&&is.na(a$convex_upper),"REF30_OLD_ANCHOR")}
  else{ss<-S[S$kind=="ANCHOR"&S$target==a$objective_id,];b<-a;b$lower<-b$upper<-0;ref_lp30(g,ss,sup[sup$solve_id==ss$solve_id,],dual[dual$solve_id==ss$solve_id,],b,val,ca$cap);u<-ss$payoff_upper-5;cu<-mean(a0$upper[parents[i-8,]]);scores<-vapply(G[anchorElig],function(g)sum(w*g[ra28]),0.0);check(near_ref(c(a$lp_upper,a$convex_upper,a$upper,a$lower),c(u,cu,min(u,cu),max(scores)),1e-9)&&a$lower_candidate%in%anchorElig,"REF30_NEW_ANCHOR")}
  check(near_ref(sum(w*G[[a$lower_candidate]][ra28]),a$lower,1e-9)&&near_ref(a$gap,a$upper-a$lower,1e-9)&&a$gap>=-2e-7&&a$status==if(a$gap<=2e-7)"CLOSED_NUMERIC"else"BOUNDED","REF30_ANCHOR_INTERVAL")
 }
 check(max(a0$upper)+20/7<5,"REF30_OFFSET")
 # Answer cells use independently generated membership; preserve production row order for dual rows only.
 P<-get("posteriors");fin<-unique(pb$candidate_id[pb$source=="M29"])
 for(i in seq_len(nrow(cells))){
  c0<-cells[i,];p<-P[P$cell_id==c0$cell_id,];check(nrow(p)==1&&p$preference_id==c0$preference_id&&p$answer==c0$answer&&p$question_id==c0$question_id,"REF30_POSTERIOR_KEY")
  ss<-S[S$kind=="CELL"&S$target==c0$cell_id,];cid<-T$cell_design$objective_id[T$cell_design$cell_id==c0$cell_id];b<-a0[match(cid,a0$objective_id),]
  ref_lp30(g,ss,sup[sup$solve_id==ss$solve_id,],dual[dual$solve_id==ss$solve_id,],b,val,ca$cap)
  root<-roots[roots$context_id==id&roots$preference_id==p$preference_id,];rb<-a0[seq_len(if(p$preference_id=="p01")4 else 8),];best<-ref_best30(G,b,elig);lo<-max(0,5-ss$payoff_upper);hi<-min(root$upper,best$u);ignore<-root$upper<best$u;w<-if(ignore)find("M28",root$query_id)else best$id
  check(near_ref(as.numeric(p[c("root_lower","root_upper","lower","upper","gap","candidate_upper")]),c(root$lower,root$upper,lo,hi,hi-lo,best$u),1e-9)&&p$gap>=-2e-7&&p$witness_candidate%in%elig&&p$upper_source%in%c("IGNORE","CANDIDATE"),"REF30_POSTERIOR_INTERVAL")
  w<-p$witness_candidate;check(if(p$upper_source=="IGNORE")w==find("M28",root$query_id)&&near_ref(hi,root$upper,1e-9)else near_ref(ref_loss28(G[[w]],b)["upper"],hi,1e-9),"REF30_POSTERIOR_WITNESS_BOUND")
  check(p$status==if(p$gap<=2e-7)"CLOSED_NUMERIC"else"BOUNDED","REF30_POSTERIOR_STATUS")
  fr<-ref_best30(G,rb,fin);fc<-ref_best30(G,b,fin);fi<-fr$u<fc$u
  check(near_ref(as.numeric(p[c("finite_root_lower","finite_root_upper","finite_lower","finite_upper")]),c(fr$l,fr$u,fc$l,min(fr$u,fc$u)),1e-9)&&p$finite_witness%in%fin,"REF30_FINITE_COMPARATOR")
  check(p$finite_upper_source%in%c("IGNORE","CANDIDATE")&&near_ref(ref_loss28(G[[p$finite_witness]],if(p$finite_upper_source=="IGNORE")rb else b)["upper"],p$finite_upper,1e-9),"REF30_FINITE_SOURCE")
  m<-mix[[w]];acts<-vapply(m$policy_id,function(k)rules[[k]]$action[rules[[k]]$t==1],"");f0<-get("first_actions");f0<-f0[f0$query_id==p$query_id,];check(near_ref(as.numeric(p[RMET27]),G[[w]],1e-9)&&setequal(f0$action,acts)&&!anyDuplicated(f0$action)&&near_ref(f0$probability,vapply(f0$action,function(a)sum(m$lambda[acts==a]),0.0),1e-9),"REF30_WITNESS")
 }
 q0<-get("questions");best0<-get("best_question");check(nrow(q0)==5&&nrow(best0)==2&&!anyDuplicated(keys(q0,c("preference_id","question_id")))&&!anyDuplicated(best0$preference_id),"REF30_REPORT_SCOPE")
 for(i in seq_len(nrow(q0))){
  q<-q0[i,];p<-P[P$preference_id==q$preference_id&P$question_id==q$question_id,];check(identical(p$answer,c("Y","N")),"REF30_ANSWER_PAIR")
  L<-p$root_lower[1];U<-p$root_upper[1];l<-max(p$lower);u<-max(p$upper);FL<-p$finite_root_lower[1];FU<-p$finite_root_upper[1];fl<-max(p$finite_lower);fu<-max(p$finite_upper)
  check(near_ref(as.numeric(q[c("root_lower","root_upper","worst_lower","worst_upper","gain_lower","gain_upper","fraction_lower","fraction_upper","finite_root_lower","finite_root_upper","finite_worst_lower","finite_worst_upper","finite_gain_lower","finite_gain_upper")]),c(L,U,l,u,max(0,L-u),max(0,U-l),max(0,L-u)/U,min(1,max(0,U-l)/L),FL,FU,fl,fu,max(0,FL-fu),max(0,FU-fl)),1e-9)&&q$worst_upper_answer%in%p$answer&&near_ref(p$upper[match(q$worst_upper_answer,p$answer)],u,1e-9),"REF30_INFORMATION_VALUE")
 }
 for(i in seq_len(nrow(best0))){q<-best0[i,];z<-q0[q0$preference_id==q$preference_id,];j<-which.min(z$worst_upper);l<-min(z$worst_lower);u<-z$worst_upper[j];L<-z$root_lower[1];U<-z$root_upper[1];check(q$selected_question%in%z$question_id&&near_ref(z$worst_upper[match(q$selected_question,z$question_id)],u,1e-9)&&q$eligible_questions==paste(z$question_id[z$worst_lower<=u+1e-6],collapse="|")&&q$certified_unique==(u+1e-6<min(z$worst_lower[-j]))&&q$positive_gain==(L-u>1e-6)&&near_ref(as.numeric(q[c("root_lower","root_upper","worst_lower","worst_upper","gain_lower","gain_upper")]),c(L,U,l,u,max(0,L-u),max(0,U-l)),1e-9),"REF30_BEST_QUESTION")}
 for(k in new){
  c0<-cc[cc$candidate_id==k,];m<-mix[[k]];ss<-S[S$solve_id==c0$source,];check(nrow(ss)==1&&ss$replayed&&ss$replay_candidate==k&&c0$stage==if(ss$kind=="ANCHOR")"ANCHOR"else"POSTERIOR","REF30_REPLAY_SOURCE")
  sm<-sup[sup$solve_id==ss$solve_id,];check(setequal(m$policy_id,sm$policy_id)&&near_ref(m$lambda,sm$lambda[match(m$policy_id,sm$policy_id)],1e-12),"REF30_REPLAY_SUPPORT")
  z<-sep[sep$candidate_id==k,];check(identical(z$regime,rep(rs,each=length(RMET27)))&&identical(z$metric,rep(RMET27,length(rs)))&&all(z$worlds==307188&z$mass_error>=0&z$mass_error<1e-10),"REF30_EXTREMA_SCOPE")
  r<-do.call(rbind,lapply(m$policy_id,function(p)cbind(column=p,rules[[p]])));su<-data.frame(column=m$policy_id,lambda=m$lambda);M<-mat_ref(ref_mix30(m,val),g$W)
  if(!cert_only)for(rg in rs){zz<-z[z$regime==rg,];v<-ref_full27(g,banks[[rg]],reg[match(rg,reg$regime),],ca,r,su,B$worlds$train_success,ret,dyn$recovery_success);ex<-ref_ext27(v);ix<-match(zz$world,bank$ids);check(!anyNA(ix)&&near_ref(zz$value,ex,1e-9)&&near_ref(v[cbind(ix,seq_along(RMET27))],ex,1e-9),"REF30_EXACT_EXTREMA");mi<-which(startsWith(g$env,paste0(rg,"|")));ix<-match(sub("^[^|]+[|]","",g$env[mi]),bank$ids);check(!anyNA(ix)&&near_ref(as.vector(M[mi,RMET27,drop=FALSE]),as.vector(v[ix,,drop=FALSE]),1e-9),"REF30_FULL_MASTER")}
  ex<-vapply(RMET27,function(k)if(k%in%RMIN27)min(z$value[z$metric==k])else max(z$value[z$metric==k]),0.0);check(near_ref(ex,G[[k]],1e-9),"REF30_FULL_VALUE")
  if(!cert_only){cat("independent new full replay",id,k,"PASS\n");flush.console()}
 }
 cat("independent context",id,"18 LPs, 10 posterior intervals, robust information value PASS\n");flush.console()
 rm(g,master);invisible(gc())
}
cat(if(cert_only)"II-M30 CERTIFICATE-ONLY: geometry, global dual pricing, source bindings, reported extrema aggregation, regret intervals PASS; no independent new full-world replay\n"else"II-M30 independent geometry, global dual pricing, source witnesses, extrema, and regret intervals PASS\n")
