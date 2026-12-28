options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected";filter<-if(length(args)>1)args[2]else NULL;shard<-length(args)>2&&args[3]=="shard"
source("tests/reference32.R")
old<-function(n)readt("baseline/m31/expected",n);older<-function(n)readt("baseline/m30/expected",n)
names0<-c("design","preference_design","vertex_design","question_design","pair_design","tree_design","leaf_design","error_design","profile_design","cost_design","union_design","union_spec","budget","coverage","regimes","master","tree","anchors","solves","solve_support","dual","union_posteriors","hull_support","hull_dual","witness_support","policy_catalog","policy_rules")
T<-setNames(lapply(names0,function(n)readt(dest,n)),names0);D<-T$design
for(n in c("design","preference_design","vertex_design","question_design","pair_design","tree_design","regimes","coverage"))check(identical(T[[n]],old(n)),paste0("REF32_BASELINE_",n))
check(nrow(T$budget)==1&&near_ref(as.numeric(T$budget[1,]),c(60,0,2,2e-7,1e-6),1e-12),"REF32_BUDGET")
check(identical(T$error_design$error_id,c("E0","E1","E2"))&&identical(T$error_design$max_errors,0:2),"REF32_ERROR_DESIGN")
K<-ref_cost32();check(identical(T$profile_design$profile_id,K$profile_id)&&near_ref(as.matrix(T$profile_design[-1]),as.matrix(K[-1]),1e-12),"REF32_PROFILE_DESIGN")
c0<-old("cost_design");C<-T$cost_design;check(nrow(C)==91&&!anyDuplicated(keys(C,c("profile_id","cost_id")))&&setequal(keys(C,c("profile_id","cost_id")),as.vector(outer(K$profile_id,c0$cost_id,paste,sep="|"))),"REF32_COST_SCOPE")
i<-match(C$profile_id,K$profile_id);s<-c0$cost[match(C$cost_id,c0$cost_id)];check(near_ref(C$scale,s,1e-12)&&near_ref(as.matrix(C[c("c_q01","c_q02","c_q03")]),as.matrix(K[i,-1])*s,1e-12),"REF32_COST_VALUES")
L<-ref_leaf32();check(nrow(L)==nrow(T$leaf_design)&&setequal(keys(L,names(L)),keys(T$leaf_design,names(L)))&&!anyDuplicated(keys(T$leaf_design,c("tree_id","path"))),"REF32_LEAF_DESIGN")
U<-ref_union32();check(nrow(U$membership)==336&&nrow(T$union_design)==336&&setequal(keys(U$membership,names(U$membership)),keys(T$union_design,names(U$membership)))&&!anyDuplicated(keys(T$union_design,names(U$membership))),"REF32_UNION_GEOMETRY")
check(nrow(T$union_spec)==16&&setequal(keys(U$spec,names(U$spec)),keys(T$union_spec,names(U$spec))),"REF32_UNION_SPEC")
if(shard)D<-D[D$context_id==filter|D$panel==filter,]
for(n in setdiff(names0,c("design","preference_design","vertex_design","question_design","pair_design","tree_design","leaf_design","error_design","profile_design","cost_design","union_design","union_spec","budget","coverage","regimes")))check(setequal(T[[n]]$context_id,D$context_id),paste0("REF32_SCOPE_",n))
check(nrow(T$union_posteriors)==16*nrow(D)&&!anyDuplicated(keys(T$union_posteriors,c("context_id","report_id")))&&setequal(keys(T$union_posteriors,c("context_id","report_id")),as.vector(outer(D$context_id,U$spec$report_id,paste,sep="|"))),"REF32_POSTERIOR_SCOPE")
prev<-setNames(lapply(c("master","tree","policy_rules","policy_catalog","anchors","pair_posteriors"),old),c("master","tree","policy_rules","policy_catalog","anchors","pair_posteriors"))
cc0<-older("candidate_catalog");cs0<-older("candidate_support");pb<-older("prior_bindings");root<-readt("baseline/m28/expected","queries")
x<-ref_input22(read_ref19(),"low_heavy_J3_B26","full");A<-x$A;B<-x$B;ids<-x$ids;bank<-ref_bank23(A,B);reg<-ref_reg23();d<-read_ref11("baseline/m11/config")
sig<-function(r){i<-order(r$t,r$path);paste(paste(r$t[i],r$path[i],r$action[i],sep="="),collapse="|")}
for(di in seq_len(nrow(D))){
 ca<-D[di,];id<-ca$context_id;if(!is.null(filter)&&!filter%in%c(id,ca$panel))next
 get<-function(n)T[[n]][T[[n]]$context_id==id,];pr0<-function(n)prev[[n]][prev[[n]]$context_id==id,]
 seed<-pr0("master")$environment;check(identical(seed,get("master")$environment),"REF32_MASTER")
 master<-NULL
 for(e in seed){r<-strsplit(e,"|",fixed=TRUE)[[1]];z<-ref_world23(A,B,bank,reg[match(r[1],reg$regime),],r[2]);if(is.null(master))master<-z else{master$worlds<-rbind(master$worlds,z$worlds);master$kernels<-rbind(master$kernels,z$kernels)}}
 g<-ref_graph27(d,master,ca,ids,"hidden");tr<-get("tree");tr0<-pr0("tree");rownames(tr)<-rownames(tr0)<-NULL;check(identical(tr,tr0)&&near_ref(tr$histories,vapply(g$paths,length,1L),1e-12),"REF32_HISTORY")
 pc<-get("policy_catalog");pr<-get("policy_rules");p0<-pr0("policy_rules");check(!anyDuplicated(pc$policy_id)&&!anyDuplicated(keys(pr,c("policy_id","t","path")))&&setequal(pc$policy_id,pr$policy_id)&&all(p0$policy_id%in%pc$policy_id),"REF32_RULE_SCOPE")
 rules<-split(pr,pr$policy_id);sigs<-vapply(rules,sig,"");check(!anyDuplicated(sigs)&&all(sigs[names(split(p0,p0$policy_id))]==vapply(split(p0,p0$policy_id),sig,"")),"REF32_WARM_RULE")
 val<-list();for(k in pc$policy_id){r<-rules[[k]];p<-pc[pc$policy_id==k,];v<-ref_replay15(g,r,"flex")$v;check(near_ref(as.numeric(p[RMET27]),ref_ext27(mat_ref(v,g$W)),1e-9)&&nrow(r)==p$rule_count&&p$first_action==r$action[r$t==1],"REF32_RULE_METRICS");val[[k]]<-v}
 cc<-cc0[cc0$context_id==id,];cs<-cs0[cs0$context_id==id,];mix<-split(cs,cs$candidate_id);G<-as.matrix(cc[RMET27]);rownames(G)<-cc$candidate_id
 check(setequal(cc$candidate_id,cs$candidate_id),"REF32_CANDIDATE_SCOPE")
 for(k in cc$candidate_id){m<-mix[[k]];check(all(m$lambda>0)&&abs(sum(m$lambda)-1)<1e-10,"REF32_BASE_MIX");v<-ref_ext27(mat_ref(ref_mix30(m,val),g$W));check(all(G[k,RMIN27]<=v[RMIN27]+1e-8)&&all(G[k,setdiff(RMET27,RMIN27)]>=v[setdiff(RMET27,RMIN27)]-1e-8),"REF32_BASE_EXTREMA")}
 elig<-cc$candidate_id[cc$feasible];check(identical(cc$feasible,as.logical(G[,"D"]<=ca$cap+1e-8)),"REF32_FEASIBILITY")
 aa<-get("anchors");a0<-pr0("anchors");rownames(aa)<-rownames(a0)<-NULL;check(identical(aa,a0),"REF32_ANCHOR_INHERIT")
 S<-get("solves");sup<-get("solve_support");dual<-get("dual");check(nrow(S)==8&&!anyDuplicated(S$solve_id)&&setequal(S$solve_id,sup$solve_id)&&setequal(S$solve_id,dual$solve_id)&&setequal(S$target,U$spec$report_id[U$spec$source=="PRICED_UNION"])&&all(S$kind=="UNION"),"REF32_SOLVE_SCOPE")
 P<-get("union_posteriors");P0<-pr0("pair_posteriors");hs<-get("hull_support");ws<-get("witness_support");hd<-get("hull_dual")
 check(setequal(P$report_id[P$source=="PRICED_UNION"],hs$report_id)&&setequal(P$report_id,ws$report_id)&&setequal(P$report_id[P$hull_status=="HULL_LP"],hd$report_id),"REF32_HULL_SCOPE")
 for(i in seq_len(nrow(U$spec))){
  a<-U$spec[i,];p<-P[P$report_id==a$report_id,];check(nrow(p)==1&&identical(as.character(unlist(p[c("preference_id","report_id","source","vertices")])),as.character(unlist(a[c("preference_id","report_id","source","vertices")]))),"REF32_CELL_KEY")
  u<-U$membership[U$membership$report_id==a$report_id,];const<-P0[P0$cell_id%in%unique(u$truth_cell),];r<-root[root$context_id==id&root$preference_id==a$preference_id,]
  rk<-pb$candidate_id[pb$context_id==id&pb$source=="M28"&pb$source_id==r$query_id&pb$witness_ref==r$witness_run];check(length(rk)==1&&rk%in%elig&&identical(p$root_candidate,rk)&&near_ref(c(p$root_lower,p$root_upper,p$constituent_lower),c(r$lower,r$upper,max(const$lower)),1e-10),"REF32_ROOT_BIND")
  w<-ws[ws$report_id==a$report_id,];check(all(w$candidate_id%in%elig)&&all(w$lambda>0)&&!anyDuplicated(w$candidate_id)&&abs(sum(w$lambda)-1)<1e-10,"REF32_WITNESS_MASS")
  if(a$source=="ROOT_EQUIVALENT"){
   lo<-r$lower;hi<-r$upper
   check(p$hull_status=="NOT_NEEDED"&&all(is.na(unlist(p[c("lp_lower","hull_upper","hull_payoff","hull_offset")])))&&p$upper_source=="ROOT"&&nrow(w)==1&&w$candidate_id==rk&&near_ref(w$lambda,1,1e-12),"REF32_ROOT_EQUIVALENT")
  }else{
   s<-S[S$target==a$report_id,];check(nrow(s)==1,"REF32_TARGET_SOLVE")
   # Order preference dual rows as in the actual certificate, but require
   # independent set membership before using them.
   dd<-dual[dual$solve_id==s$solve_id,];v<-sub("^pref:","",dd$row[startsWith(dd$row,"pref:")]);check(setequal(v,unique(u$objective_id))&&!anyDuplicated(v),"REF32_TARGET_VERTICES")
   b<-aa[match(v,aa$objective_id),]
   ref_lp30(g,s,sup[sup$solve_id==s$solve_id,],dd,b,val,ca$cap)
   h<-hs[hs$report_id==a$report_id,];check(all(h$candidate_id%in%elig)&&all(h$lambda>0)&&!anyDuplicated(h$candidate_id)&&abs(sum(h$lambda)-1)<1e-10,"REF32_HULL_MASS")
   GG<-setNames(as.numeric(crossprod(h$lambda,G[h$candidate_id,,drop=FALSE])),RMET27);U0<-ref_loss28(GG,b)["upper"]
   M<-sweep(-as.matrix(b[paste0("weight_",ra28)])%*%t(G[elig,ra28,drop=FALSE]),1,b$upper,"+");off<-max(0,max(M))+.01
   check(near_ref(c(p$hull_upper,p$hull_payoff,p$hull_offset),c(U0,off-U0,off),1e-9)&&GG["D"]<=ca$cap+1e-8,"REF32_HULL_VALUE")
   if(p$hull_status=="HULL_LP"){
    hdual<-hd[hd$report_id==a$report_id,];check(nrow(hdual)==nrow(b)+1L&&identical(hdual$row,c("sum",b$objective_id))&&near_ref(hdual$rhs,c(1,rep(off,nrow(M))),1e-12),"REF32_HULL_DUAL_ROWS")
    y<-hdual$multiplier;AA<-rbind(c(rep(1,ncol(M)),0),cbind(M,1));check(all(y[-1]>=-1e-8)&&all(as.numeric(crossprod(y,AA))>=c(rep(0,ncol(M)),1)-1e-7)&&near_ref(sum(y*hdual$rhs),p$hull_payoff,1e-7),"REF32_HULL_DUAL")
   }else check(p$hull_status=="PAIR_FALLBACK"&&nrow(h)<=2&&near_ref(U0,max(0,ref_pair_opt31(M)),1e-9),"REF32_PAIR_FALLBACK")
   lp<-max(0,5-s$payoff_upper);lo<-max(lp,max(const$lower));hi<-min(U0,r$upper)
   check(near_ref(p$lp_lower,lp,1e-9),"REF32_LP_LOWER")
   if(p$upper_source=="HULL")check(identical(w$candidate_id,h$candidate_id)&&near_ref(w$lambda,h$lambda,1e-12)&&near_ref(U0,hi,1e-9),"REF32_HULL_WITNESS")
   else check(p$upper_source=="ROOT"&&nrow(w)==1&&w$candidate_id==rk&&near_ref(w$lambda,1,1e-12)&&near_ref(r$upper,hi,1e-9),"REF32_ROOT_WITNESS")
  }
  check(near_ref(c(p$lower,p$upper,p$gap),c(lo,hi,hi-lo),1e-9)&&p$gap>=-2e-7&&p$status==if(p$gap<=2e-7)"CLOSED_NUMERIC"else"BOUNDED","REF32_POSTERIOR_INTERVAL")
 }
 cat("II-M32 independent",id,"8 globally priced unions + 8 root equivalences PASS\n");flush.console();rm(g,master);invisible(gc())
}
cat("II-M32 independent global pricing / inherited full-bound witness correspondence PASS\n")
