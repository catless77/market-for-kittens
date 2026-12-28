options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected";filter<-if(length(args)>1)args[2]else NULL;shard<-length(args)>2&&args[3]=="shard"
source("tests/reference31.R")
old<-function(n)readt("baseline/m30/expected",n)
names0<-c("design","preference_design","vertex_design","question_design","pair_design","tree_design","leaf_design","cost_design","budget","regimes","coverage","master","tree","solves","solve_support","dual","anchors","pair_posteriors","hull_support","hull_dual","witness_support","policy_catalog","policy_rules")
T<-setNames(lapply(names0,function(n)readt(dest,n)),names0);D<-T$design
for(n in c("design","preference_design","question_design","regimes","coverage"))check(identical(T[[n]],old(n)),paste0("REF31_BASELINE_",n))
check(nrow(T$budget)==1&&near_ref(as.numeric(T$budget[1,]),c(60,0,2,2e-7,1e-6),1e-12),"REF31_BUDGET")
V<-ref_vertices31();vv<-T$vertex_design
check(identical(vv$objective_id,V$objective_id)&&near_ref(as.matrix(vv[names(V)[-1]]),as.matrix(V[-1]),1e-12),"REF31_VERTEX")
check(identical(vv$parent1[17:18],c("m01","m02"))&&identical(vv$parent2[17:18],c("m03","m04")),"REF31_PARENT")
C<-ref_pairs31();check(nrow(C)==nrow(T$pair_design)&&!anyDuplicated(keys(T$pair_design,names(C)))&&setequal(keys(C,names(C)),keys(T$pair_design,names(C))),"REF31_PAIR_GEOMETRY")
RT<-ref_trees31();check(nrow(T$tree_design)==37&&nrow(RT$trees)==37&&setequal(keys(RT$trees,names(RT$trees)),keys(T$tree_design,names(RT$trees))),"REF31_TREE_DESIGN")
check(nrow(RT$leaves)==nrow(T$leaf_design)&&setequal(keys(RT$leaves,names(RT$leaves)),keys(T$leaf_design,names(RT$leaves)))&&!anyDuplicated(keys(T$leaf_design,c("tree_id","path"))),"REF31_LEAF_DESIGN")
check(near_ref(T$cost_design$cost,c(0,.000025,.0001,.00025,.0005,.001,.002,.003,.004,.006,.008,.016,.032),1e-12)&&identical(T$cost_design$cost_id,sprintf("c%02d",1:13)),"REF31_COST_DESIGN")
cells<-unique(C[c("preference_id","q1","a1","q2","a2","cell_id")])
if(shard)D<-D[D$context_id==filter|D$panel==filter,]
for(n in setdiff(names0,c("design","preference_design","vertex_design","question_design","pair_design","tree_design","leaf_design","cost_design","budget","regimes","coverage")))check(setequal(T[[n]]$context_id,D$context_id),paste0("REF31_SCOPE_",n))
check(nrow(T$pair_posteriors)==16*nrow(D)&&!anyDuplicated(keys(T$pair_posteriors,c("context_id","cell_id")))&&setequal(keys(T$pair_posteriors,c("context_id","cell_id")),as.vector(outer(D$context_id,cells$cell_id,paste,sep="|"))),"REF31_PAIR_SCOPE")
# Every original world and rule is bound to the frozen M30 files.
prev<-setNames(lapply(c("master","tree","policy_rules","policy_catalog","candidate_catalog","candidate_support","anchors","posteriors"),old),c("master","tree","policy_rules","policy_catalog","candidate_catalog","candidate_support","anchors","posteriors"))
x<-ref_input22(read_ref19(),"low_heavy_J3_B26","full");A<-x$A;B<-x$B;ids<-x$ids;bank<-ref_bank23(A,B);reg<-ref_reg23();d<-read_ref11("baseline/m11/config")
sig<-function(r){i<-order(r$t,r$path);paste(paste(r$t[i],r$path[i],r$action[i],sep="="),collapse="|")}
for(di in seq_len(nrow(D))){
 ca<-D[di,];id<-ca$context_id
 if(!is.null(filter)&&!filter%in%c(id,ca$panel))next
 get<-function(n)T[[n]][T[[n]]$context_id==id,];pr0<-function(n)prev[[n]][prev[[n]]$context_id==id,]
 seed<-pr0("master")$environment;check(identical(seed,get("master")$environment),"REF31_MASTER")
 master<-NULL
 for(e in seed){r<-strsplit(e,"|",fixed=TRUE)[[1]];z<-ref_world23(A,B,bank,reg[match(r[1],reg$regime),],r[2]);if(is.null(master))master<-z else{master$worlds<-rbind(master$worlds,z$worlds);master$kernels<-rbind(master$kernels,z$kernels)}}
 g<-ref_graph27(d,master,ca,ids,"hidden");tr<-get("tree");tr0<-pr0("tree");rownames(tr)<-rownames(tr0)<-NULL;check(identical(tr,tr0)&&near_ref(tr$histories,vapply(g$paths,length,1L),1e-12),"REF31_HISTORY")
 pc<-get("policy_catalog");pr<-get("policy_rules");p0<-pr0("policy_rules");check(!anyDuplicated(pc$policy_id)&&!anyDuplicated(keys(pr,c("policy_id","t","path")))&&setequal(pc$policy_id,pr$policy_id)&&all(p0$policy_id%in%pc$policy_id),"REF31_RULE_SCOPE")
 rules<-split(pr,pr$policy_id);sigs<-vapply(rules,sig,"");check(!anyDuplicated(sigs)&&all(sigs[names(split(p0,p0$policy_id))]==vapply(split(p0,p0$policy_id),sig,"")),"REF31_WARM_RULE")
 val<-list();for(k in pc$policy_id){r<-rules[[k]];p<-pc[pc$policy_id==k,];v<-ref_replay15(g,r,"flex")$v;check(near_ref(as.numeric(p[RMET27]),ref_ext27(mat_ref(v,g$W)),1e-9)&&nrow(r)==p$rule_count&&p$first_action==r$action[r$t==1],"REF31_RULE_METRICS");val[[k]]<-v}
 cc<-pr0("candidate_catalog");cs<-pr0("candidate_support");mix<-split(cs,cs$candidate_id);G<-as.matrix(cc[RMET27]);rownames(G)<-cc$candidate_id
 check(setequal(cc$candidate_id,cs$candidate_id),"REF31_CANDIDATE_SCOPE")
 for(k in cc$candidate_id){m<-mix[[k]];check(all(m$lambda>0)&&abs(sum(m$lambda)-1)<1e-10,"REF31_BASE_MIX");v<-ref_ext27(mat_ref(ref_mix30(m,val),g$W));check(all(G[k,RMIN27]<=v[RMIN27]+1e-8)&&all(G[k,setdiff(RMET27,RMIN27)]>=v[setdiff(RMET27,RMIN27)]-1e-8),"REF31_BASE_EXTREMA")}
 elig<-cc$candidate_id[cc$feasible];check(identical(cc$feasible,as.logical(G[,"D"]<=ca$cap+1e-8)),"REF31_FEASIBILITY")
 S<-get("solves");sup<-get("solve_support");dual<-get("dual");aa<-get("anchors");a0<-pr0("anchors");check(identical(aa$objective_id,V$objective_id)&&near_ref(as.matrix(aa[names(V)[-1]]),as.matrix(V[-1]),1e-12)&&near_ref(aa$lower[1:16],a0$lower,1e-12)&&near_ref(aa$upper[1:16],a0$upper,1e-12)&&identical(aa$lower_candidate[1:16],a0$lower_candidate),"REF31_ANCHOR_INHERIT")
 check(nrow(S)==18&&!anyDuplicated(S$solve_id)&&setequal(S$solve_id,sup$solve_id)&&setequal(S$solve_id,dual$solve_id),"REF31_SOLVE_SCOPE")
 for(i in 17:18){a<-aa[i,];s<-S[S$kind=="ANCHOR"&S$target==a$objective_id,];check(nrow(s)==1,"REF31_ANCHOR_SOLVE");b<-a;b$lower<-b$upper<-0;ref_lp30(g,s,sup[sup$solve_id==s$solve_id,],dual[dual$solve_id==s$solve_id,],b,val,ca$cap);w<-as.numeric(a[paste0("weight_",ra28)]);score<-as.numeric(G[elig,ra28,drop=FALSE]%*%w);u<-s$payoff_upper-5;cu<-mean(a0$upper[match(c(a$parent1,a$parent2),a0$objective_id)]);check(near_ref(c(a$lower,a$upper,a$lp_upper,a$convex_upper),c(max(score),min(u,cu),u,cu),1e-9)&&a$lower_candidate%in%elig&&near_ref(sum(G[a$lower_candidate,ra28]*w),a$lower,1e-9),"REF31_ANCHOR_BOUNDS")}
 check(near_ref(aa$gap,aa$upper-aa$lower,1e-10)&&all(aa$gap>=-2e-7)&&all(aa$status==ifelse(aa$gap<=2e-7,"CLOSED_NUMERIC","BOUNDED"))&&max(aa$upper)+20/7<5,"REF31_ANCHOR_STATUS")
 P<-get("pair_posteriors");P0<-pr0("posteriors");hs<-get("hull_support");ws<-get("witness_support");hd<-get("hull_dual")
 check(setequal(P$cell_id,hs$cell_id)&&setequal(P$cell_id,ws$cell_id)&&setequal(P$cell_id[P$hull_status=="HULL_LP"],hd$cell_id),"REF31_HULL_SCOPE")
 for(i in seq_len(nrow(cells))){
  c0<-cells[i,];p<-P[P$cell_id==c0$cell_id,];check(nrow(p)==1&&identical(as.character(unlist(p[names(c0)])),as.character(unlist(c0))),"REF31_CELL_KEY")
  s<-S[S$kind=="CELL"&S$target==p$cell_id,];check(nrow(s)==1,"REF31_CELL_SOLVE");cid<-T$pair_design$objective_id[T$pair_design$cell_id==p$cell_id];b<-aa[match(cid,aa$objective_id),]
  ref_lp30(g,s,sup[sup$solve_id==s$solve_id,],dual[dual$solve_id==s$solve_id,],b,val,ca$cap)
  h<-hs[hs$cell_id==p$cell_id,];w<-ws[ws$cell_id==p$cell_id,];check(all(h$candidate_id%in%elig)&&all(h$lambda>0)&&!anyDuplicated(h$candidate_id)&&abs(sum(h$lambda)-1)<1e-10,"REF31_HULL_MASS")
  GG<-setNames(as.numeric(crossprod(h$lambda,G[h$candidate_id,,drop=FALSE])),RMET27);U<-ref_loss28(GG,b)["upper"]
  M<-sweep(-as.matrix(b[paste0("weight_",ra28)])%*%t(G[elig,ra28,drop=FALSE]),1,b$upper,"+");off<-max(0,max(M))+.01
  check(near_ref(as.numeric(p[RMET27]),GG,1e-9)&&near_ref(c(p$hull_upper,p$hull_payoff,p$hull_offset),c(U,off-U,off),1e-9)&&GG["D"]<=ca$cap+1e-8,"REF31_HULL_VALUE")
  if(p$hull_status=="HULL_LP"){
   dd<-hd[hd$cell_id==p$cell_id,];check(nrow(dd)==nrow(b)+1L&&identical(dd$row,c("sum",b$objective_id))&&near_ref(dd$rhs,c(1,rep(off,nrow(M))),1e-12),"REF31_HULL_DUAL_ROWS")
   y<-dd$multiplier;AA<-rbind(c(rep(1,ncol(M)),0),cbind(M,1));check(all(y[-1]>=-1e-8)&&all(as.numeric(crossprod(y,AA))>=c(rep(0,ncol(M)),1)-1e-7)&&near_ref(sum(y*dd$rhs),p$hull_payoff,1e-7),"REF31_HULL_DUAL")
  }else check(p$hull_status=="PAIR_FALLBACK"&&nrow(h)<=2&&near_ref(U,max(0,ref_pair_opt31(M)),1e-9),"REF31_PAIR_FALLBACK")
  ps<-P0[match(c(paste(p$preference_id,p$q1,p$a1,sep=":"),paste(p$preference_id,p$q2,p$a2,sep=":")),P0$cell_id),]
  lo<-max(0,5-s$payoff_upper);hi<-min(U,ps$upper)
  check(near_ref(c(p$lower,p$upper,p$gap,p$parent1_upper,p$parent2_upper),c(lo,hi,hi-lo,ps$upper),1e-9)&&p$gap>=-2e-7&&p$status==if(p$gap<=2e-7)"CLOSED_NUMERIC"else"BOUNDED","REF31_PAIR_INTERVAL")
  check(all(w$candidate_id%in%elig)&&all(w$lambda>0)&&abs(sum(w$lambda)-1)<1e-10,"REF31_WITNESS_MASS")
  if(p$upper_source=="HULL")check(identical(w$candidate_id,h$candidate_id)&&near_ref(w$lambda,h$lambda,1e-12)&&near_ref(U,hi,1e-9),"REF31_HULL_WITNESS")
  else{j<-match(p$upper_source,c("PARENT1","PARENT2"));check(!is.na(j)&&nrow(w)==1&&w$candidate_id==ps$witness_candidate[j]&&near_ref(w$lambda,1,1e-12)&&near_ref(ps$upper[j],hi,1e-9),"REF31_PARENT_WITNESS")}
 }
 cat("II-M31 reference context",id,"18 globally priced LPs and 16 full-support witness bounds PASS\n");flush.console();rm(g,master);invisible(gc())
}
cat("II-M31 independent global pricing / inherited full-bound witness correspondence PASS\n")
