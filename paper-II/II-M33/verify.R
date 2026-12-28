options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected";filter<-if(length(args)>1)args[2]else NULL;shard<-length(args)>2&&args[3]=="shard"
source("tests/reference33.R")
old<-function(n)readt("baseline/m32/expected",n);p31<-function(n)readt("baseline/m31/expected",n);p30<-function(n)readt("baseline/m30/expected",n)
names0<-c("design","preference_design","vertex_design","question_design","cell_design","anchor_decomposition","tree_design","leaf_design","imprecision_design","probability_design","cost_design","probability_cost_design","coverage","regimes","budget","master","tree","anchors","solves","solve_support","dual","imprecision_posteriors","hull_support","hull_dual","witness_support","policy_catalog","policy_rules")
T<-setNames(lapply(names0,function(n)readt(dest,n)),names0);D<-T$design
for(n in c("design","preference_design","question_design","tree_design","leaf_design","regimes","coverage"))check(identical(T[[n]],old(n)),paste0("REF33_BASELINE_",n))
check(nrow(T$budget)==1&&near_ref(as.numeric(T$budget[1,]),c(60,0,2,2e-7,1e-6),1e-12),"REF33_BUDGET")
check(identical(T$imprecision_design$noise_id,sprintf("I%02d",0:4))&&near_ref(T$imprecision_design$delta,c(0,.1,.25,.5,1),1e-12)&&identical(T$probability_design$noise_id,sprintf("P%02d",0:6))&&near_ref(T$probability_design$epsilon,c(0,.025,.05,.1,.25,.5,1),1e-12),"REF33_UNCERTAINTY_DESIGN")
C<-ref_profiles33();check(identical(T$cost_design[c("profile_id","cost_id")],C[c("profile_id","cost_id")])&&near_ref(as.matrix(T$cost_design[-c(1,2)]),as.matrix(C[-c(1,2)]),1e-12),"REF33_COST_DESIGN")
Pc<-C[C$scale%in%c(0,.0001,.001,.002,.004,.008),];rownames(Pc)<-NULL;check(identical(T$probability_cost_design[c("profile_id","cost_id")],Pc[c("profile_id","cost_id")])&&near_ref(as.matrix(T$probability_cost_design[-c(1,2)]),as.matrix(Pc[-c(1,2)]),1e-12),"REF33_PROB_COST_DESIGN")
V<-T$vertex_design;W<-as.matrix(V[paste0("weight_",ra28)]);r0<-ref_vertices31()
check(nrow(V)==202&&!anyDuplicated(V$objective_id)&&identical(V$objective_id[1:18],r0$objective_id)&&near_ref(W[1:18,],as.matrix(r0[paste0("weight_",ra28)]),1e-12)&&all(V$source[1:18]=="INHERITED")&&all(V$source[-(1:18)]=="NEW")&&all(W>=-1e-12)&&near_ref(rowSums(W),rep(1,nrow(W)),1e-12)&&near_ref(rowSums(W[,1:4]),V$w,1e-12),"REF33_VERTEX")
CD<-ref_geom33(V);check(nrow(CD)==828&&nrow(T$cell_design)==828&&!anyDuplicated(keys(T$cell_design,names(CD)))&&setequal(keys(T$cell_design,names(CD)),keys(CD,names(CD)))&&all(V$objective_id[V$source=="NEW"]%in%CD$objective_id),"REF33_CELL_GEOMETRY")
De<-T$anchor_decomposition;check(setequal(De$objective_id,V$objective_id[V$source=="NEW"])&&all(De$parent%in%V$objective_id[1:18])&&!anyDuplicated(keys(De,c("objective_id","parent")))&&all(De$lambda>0),"REF33_DECOMPOSITION_SCOPE")
for(id in unique(De$objective_id)){d0<-De[De$objective_id==id,];check(abs(sum(d0$lambda)-1)<1e-10&&near_ref(as.numeric(crossprod(d0$lambda,W[match(d0$parent,V$objective_id),])),W[match(id,V$objective_id),],1e-10),"REF33_DECOMPOSITION")}
if(shard)D<-D[D$context_id==filter|D$panel==filter,]
for(n in setdiff(names0,c("design","preference_design","vertex_design","question_design","cell_design","anchor_decomposition","tree_design","leaf_design","imprecision_design","probability_design","cost_design","probability_cost_design","coverage","regimes","budget")))check(setequal(T[[n]]$context_id,D$context_id),paste0("REF33_SCOPE_",n))
cells<-unique(CD[c("noise_id","preference_id","cell_id")]);pk<-keys(cells,c("noise_id","cell_id"))
check(nrow(T$imprecision_posteriors)==78*nrow(D)&&!anyDuplicated(keys(T$imprecision_posteriors,c("context_id","noise_id","cell_id")))&&setequal(keys(T$imprecision_posteriors,c("context_id","noise_id","cell_id")),as.vector(outer(D$context_id,pk,paste,sep="|"))),"REF33_POSTERIOR_SCOPE")
prev<-setNames(lapply(c("master","tree","policy_rules","policy_catalog","anchors"),old),c("master","tree","policy_rules","policy_catalog","anchors"))
cc0<-p30("candidate_catalog");cs0<-p30("candidate_support");pb<-p30("prior_bindings");root<-readt("baseline/m28/expected","queries");P0<-p30("posteriors");P1<-p31("pair_posteriors")
x<-ref_input22(read_ref19(),"low_heavy_J3_B26","full");B<-x$B;ids<-x$ids;bank<-ref_bank23(x$A,B);reg<-ref_reg23();d<-read_ref11("baseline/m11/config")
sig<-function(r){i<-order(r$t,r$path);paste(paste(r$t[i],r$path[i],r$action[i],sep="="),collapse="|")}
for(di in seq_len(nrow(D))){
 ca<-D[di,];id<-ca$context_id;if(!is.null(filter)&&!filter%in%c(id,ca$panel))next
 get<-function(n)T[[n]][T[[n]]$context_id==id,];pr0<-function(n)prev[[n]][prev[[n]]$context_id==id,]
 seed<-pr0("master")$environment;check(identical(seed,get("master")$environment),"REF33_MASTER")
 master<-NULL
 for(e in seed){r<-strsplit(e,"|",fixed=TRUE)[[1]];z<-ref_world23(x$A,B,bank,reg[match(r[1],reg$regime),],r[2]);if(is.null(master))master<-z else{master$worlds<-rbind(master$worlds,z$worlds);master$kernels<-rbind(master$kernels,z$kernels)}}
 g<-ref_graph27(d,master,ca,ids,"hidden");tr<-get("tree");tr0<-pr0("tree");rownames(tr)<-rownames(tr0)<-NULL;check(identical(tr,tr0)&&near_ref(tr$histories,vapply(g$paths,length,1L),1e-12),"REF33_HISTORY")
 pc<-get("policy_catalog");pr<-get("policy_rules");p0<-pr0("policy_rules");check(!anyDuplicated(pc$policy_id)&&!anyDuplicated(keys(pr,c("policy_id","t","path")))&&setequal(pc$policy_id,pr$policy_id)&&all(p0$policy_id%in%pc$policy_id),"REF33_RULE_SCOPE")
 rules<-split(pr,pr$policy_id);sigs<-vapply(rules,sig,"");check(!anyDuplicated(sigs)&&all(sigs[names(split(p0,p0$policy_id))]==vapply(split(p0,p0$policy_id),sig,"")),"REF33_WARM_RULE")
 val<-list();for(k in pc$policy_id){r<-rules[[k]];p<-pc[pc$policy_id==k,];v<-ref_replay15(g,r,"flex")$v;check(near_ref(as.numeric(p[RMET27]),ref_ext27(mat_ref(v,g$W)),1e-9)&&nrow(r)==p$rule_count&&p$first_action==r$action[r$t==1],"REF33_RULE_METRICS");val[[k]]<-v}
 cc<-cc0[cc0$context_id==id,];cs<-cs0[cs0$context_id==id,];mix<-split(cs,cs$candidate_id);G<-as.matrix(cc[RMET27]);rownames(G)<-cc$candidate_id
 check(setequal(cc$candidate_id,cs$candidate_id),"REF33_CANDIDATE_SCOPE")
 for(k in cc$candidate_id){m<-mix[[k]];check(all(m$lambda>0)&&abs(sum(m$lambda)-1)<1e-10,"REF33_BASE_MIX");v<-ref_ext27(mat_ref(ref_mix30(m,val),g$W));check(all(G[k,RMIN27]<=v[RMIN27]+1e-8)&&all(G[k,setdiff(RMET27,RMIN27)]>=v[setdiff(RMET27,RMIN27)]-1e-8),"REF33_BASE_EXTREMA")}
 elig<-cc$candidate_id[cc$feasible];check(identical(cc$feasible,as.logical(G[,"D"]<=ca$cap+1e-8)),"REF33_FEASIBILITY")
 aa<-get("anchors");a0<-pr0("anchors");check(identical(aa$objective_id,V$objective_id)&&near_ref(as.matrix(aa[paste0("weight_",ra28)]),W,1e-12)&&near_ref(aa$lower[1:18],a0$lower,1e-12)&&near_ref(aa$upper[1:18],a0$upper,1e-12)&&identical(aa$lower_candidate[1:18],a0$lower_candidate)&&all(aa$method[1:18]=="INHERITED"),"REF33_ANCHOR_INHERIT")
 S<-get("solves");sup<-get("solve_support");dual<-get("dual");check(!anyDuplicated(S$solve_id)&&setequal(S$solve_id,sup$solve_id)&&setequal(S$solve_id,dual$solve_id),"REF33_SOLVE_SCOPE")
 for(i in 19:nrow(aa)){
  a<-aa[i,];q<-De[De$objective_id==a$objective_id,];cu<-sum(q$lambda*aa$upper[match(q$parent,aa$objective_id)]);v<-as.numeric(G[elig,ra28,drop=FALSE]%*%W[i,]);lo<-max(v)
  check(near_ref(c(a$lower,a$convex_upper),c(lo,cu),1e-9)&&a$lower_candidate%in%elig&&near_ref(sum(G[a$lower_candidate,ra28]*W[i,]),lo,1e-9),"REF33_ANCHOR_BOUNDS")
  s<-S[S$kind=="ANCHOR"&S$target==a$objective_id,]
  if(a$method=="PRICED"){
   check(nrow(s)==1&&cu-lo>2e-7-1e-10,"REF33_ANCHOR_PRICE_GATE");b<-a;b$lower<-b$upper<-0;ref_lp33(g,s,sup[sup$solve_id==s$solve_id,],dual[dual$solve_id==s$solve_id,],b,val,ca$cap);hi<-min(cu,s$payoff_upper-5);check(near_ref(a$lp_upper,s$payoff_upper-5,1e-9),"REF33_ANCHOR_LP_UPPER")
  }else{if(a$method=="NUMERIC_BOUND")check(nrow(s)==0&&is.na(a$lp_upper)&&cu-lo>2e-7-1e-10&&grepl("M27_RETRY_|M06_SIMPLEX_|singular",a$pricing_issue),"REF33_ANCHOR_NUMERIC_BOUND")else check(a$method=="CONVEX_ONLY"&&nrow(s)==0&&is.na(a$lp_upper)&&cu-lo<=2e-7+1e-10,"REF33_ANCHOR_SKIP_GATE");hi<-cu}
  check(near_ref(a$upper,hi,1e-9),"REF33_ANCHOR_UPPER")
 }
 check(near_ref(aa$gap,aa$upper-aa$lower,1e-10)&&all(aa$gap>=-2e-7)&&all(aa$status==ifelse(aa$gap<=2e-7,"CLOSED_NUMERIC","BOUNDED"))&&max(aa$upper)+20/7<5,"REF33_ANCHOR_STATUS")
 P<-get("imprecision_posteriors");hs<-get("hull_support");ws<-get("witness_support");hd<-get("hull_dual");f<-c("noise_id","cell_id")
 check(setequal(keys(P,f),keys(hs,f))&&setequal(keys(P,f),keys(ws,f))&&setequal(keys(P[P$hull_status=="HULL_LP",],f),keys(hd,f)),"REF33_HULL_SCOPE")
 check(setequal(S$target[S$kind=="ANCHOR"],aa$objective_id[aa$method=="PRICED"])&&setequal(S$target[S$kind=="CELL"],keys(P[P$method=="PRICED",],f))&&all(S$kind%in%c("ANCHOR","CELL"))&&nrow(S)==sum(aa$method=="PRICED")+sum(P$method=="PRICED"),"REF33_PRICE_SCOPE")
 pp<-rbind(P0[P0$context_id==id,c("cell_id","lower")],P1[P1$context_id==id,c("cell_id","lower")]);prlo<-setNames(pp$lower,pp$cell_id)
 # Verify in declared increasing-delta order, one-answer before pairs.
 for(k in sprintf("I%02d",1:3)){
  spec<-cells[cells$noise_id==k,];spec<-spec[order(nchar(spec$cell_id)),];up<-list();store<-list()
  for(i in seq_len(nrow(spec))){
   a<-spec[i,];p<-P[P$noise_id==k&P$cell_id==a$cell_id,];check(nrow(p)==1&&identical(p$preference_id,a$preference_id),"REF33_CELL_KEY")
   b<-aa[match(T$cell_design$objective_id[T$cell_design$noise_id==k&T$cell_design$cell_id==a$cell_id],aa$objective_id),];check(nrow(b)==p$vertices,"REF33_CELL_VERTEX_COUNT")
   r<-root[root$context_id==id&root$preference_id==a$preference_id,];rk<-pb$candidate_id[pb$context_id==id&pb$source=="M28"&pb$source_id==r$query_id&pb$witness_ref==r$witness_run];check(length(rk)==1&&rk%in%elig&&near_ref(p$root_upper,r$upper,1e-10),"REF33_ROOT_BIND")
   select<-function(z)z[z$noise_id==k&z$cell_id==a$cell_id,]
   h<-select(hs);w<-select(ws);check(all(h$candidate_id%in%elig)&&all(h$lambda>0)&&!anyDuplicated(h$candidate_id)&&abs(sum(h$lambda)-1)<1e-10,"REF33_HULL_MASS")
   GG<-setNames(as.numeric(crossprod(h$lambda,G[h$candidate_id,,drop=FALSE])),RMET27);U0<-ref_loss28(GG,b)["upper"]
   M<-sweep(-as.matrix(b[paste0("weight_",ra28)])%*%t(G[elig,ra28,drop=FALSE]),1,b$upper,"+");off<-max(0,max(M))+.01
   check(near_ref(c(p$hull_upper,p$hull_payoff,p$hull_offset),c(U0,off-U0,off),1e-9)&&GG["D"]<=ca$cap+1e-8,"REF33_HULL_VALUE")
   if(p$hull_status=="HULL_LP"){
    dd<-select(hd);check(nrow(dd)==nrow(b)+1L&&identical(dd$row,c("sum",b$objective_id))&&near_ref(dd$rhs,c(1,rep(off,nrow(M))),1e-12),"REF33_HULL_DUAL_ROWS")
    y<-dd$multiplier;AA<-rbind(c(rep(1,ncol(M)),0),cbind(M,1));check(all(y[-1]>=-1e-8)&&all(as.numeric(crossprod(y,AA))>=c(rep(0,ncol(M)),1)-1e-7)&&near_ref(sum(y*dd$rhs),p$hull_payoff,1e-7),"REF33_HULL_DUAL")
   }else check(p$hull_status=="PAIR_FALLBACK"&&nrow(h)<=2&&near_ref(U0,max(0,ref_pair_opt31(M)),1e-9),"REF33_PAIR_FALLBACK")
   z<-strsplit(a$cell_id,":",fixed=TRUE)[[1]];parents<-if(length(z)==5)c(paste(z[1:3],collapse=":"),paste(z[c(1,4,5)],collapse=":"))else character()
   valup<-c(U0,r$upper,unlist(up[parents]));hi<-min(valup);lo<-prlo[a$cell_id];check(near_ref(p$inherited_lower,lo,1e-9),"REF33_NESTED_LOWER")
   s<-S[S$kind=="CELL"&S$target==paste(k,a$cell_id,sep="|"),]
   if(p$method=="PRICED"){check(nrow(s)==1&&hi-lo>2e-7-1e-10,"REF33_CELL_PRICE_GATE");ref_lp33(g,s,sup[sup$solve_id==s$solve_id,],dual[dual$solve_id==s$solve_id,],b,val,ca$cap);v<-max(0,5-s$payoff_upper);check(near_ref(p$lp_lower,v,1e-9),"REF33_CELL_LP_LOWER");lo<-max(lo,v)}
   else if(p$method=="NUMERIC_BOUND")check(nrow(s)==0&&is.na(p$lp_lower)&&hi-lo>2e-7-1e-10&&grepl("M27_RETRY_|M06_SIMPLEX_|singular",p$pricing_issue),"REF33_CELL_NUMERIC_BOUND")else check(p$method=="INHERITED_ONLY"&&nrow(s)==0&&is.na(p$lp_lower)&&hi-lo<=2e-7+1e-10,"REF33_CELL_SKIP_GATE")
   check(near_ref(c(p$lower,p$upper,p$gap),c(lo,hi,hi-lo),1e-9)&&p$gap>=-2e-7&&p$status==if(p$gap<=2e-7)"CLOSED_NUMERIC"else"BOUNDED","REF33_POSTERIOR_INTERVAL")
   check(all(w$candidate_id%in%elig)&&all(w$lambda>0)&&!anyDuplicated(w$candidate_id)&&abs(sum(w$lambda)-1)<1e-10,"REF33_WITNESS_MASS")
   if(p$upper_source=="HULL")check(identical(w$candidate_id,h$candidate_id)&&near_ref(w$lambda,h$lambda,1e-12)&&near_ref(U0,hi,1e-9),"REF33_HULL_WITNESS")
   else if(p$upper_source=="ROOT")check(nrow(w)==1&&w$candidate_id==rk&&near_ref(w$lambda,1,1e-12)&&near_ref(r$upper,hi,1e-9),"REF33_ROOT_WITNESS")
   else {j<-p$parent_cell;check(p$upper_source=="PARENT"&&j%in%parents&&identical(w$candidate_id,store[[j]]$candidate_id)&&near_ref(w$lambda,store[[j]]$lambda,1e-12)&&near_ref(up[[j]],hi,1e-9),"REF33_PARENT_WITNESS")}
   prlo[a$cell_id]<-lo;up[[a$cell_id]]<-hi;store[[a$cell_id]]<-w
  }
 }
 cat("II-M33 independent",id,sum(aa$method=="PRICED"),"priced anchors,",sum(P$method=="PRICED"),"priced cells; 78 posterior intervals PASS\n");flush.console();rm(g,master);invisible(gc())
}
cat("II-M33 independent global pricing / inherited candidate witness correspondence PASS\n")
