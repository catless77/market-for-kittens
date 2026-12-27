options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("baseline/m15/tests/reference15.R")
S<-readt(dir,"solutions");T<-readt(dir,"trace");P<-readt(dir,"transfers")
C<-readt(dir,"feedback_comparison");A<-readt(dir,"adjustment_summary");O<-readt(dir,"order_comparison")
# Direct keyed reduction of independently qualified raw tables.
check(!anyDuplicated(keys(C,c("context_id","objective")))&&nrow(C)==nrow(S)/4,"M16_REPORT_KEYS")
for(i in seq_len(nrow(C))){
  a<-C[i,];s<-S[S$context_id==a$context_id&S$objective==a$objective,];t<-P[P$context_id==a$context_id&P$objective==a$objective,]
  v<-setNames(s$lower,s$group);check(nrow(s)==4&&nrow(t)==1,"M16_REPORT_DOMAIN")
  for(f in names(v))check(isTRUE(all.equal(a[[f]],unname(v[f]),tolerance=1e-10)),"M16_REPORT_VALUE")
  for(f in c("worker","firm","joint")){
    k<-if(f=="joint")"joint"else paste0(f,"_first")
    check(isTRUE(all.equal(a[[paste0(f,"_minus_frozen")]],unname(v[k]-v["frozen"]),tolerance=1e-10)),"M16_REPORT_CHANGE")
  }
  j<-s[s$group=="joint",];check(a$joint_status==j$status&&a$transfer_status==t$status,"M16_REPORT_STATUS")
  b<-min(v[c("frozen","worker_first","firm_first")]);check(isTRUE(all.equal(a$revealed_rule_lower,b,tolerance=1e-10))&&isTRUE(all.equal(a$revealed_rule_gain,b-v[["joint"]],tolerance=1e-10)),"M16_REPORT_REVELATION")
  if(j$status=="OPTIMAL_CERTIFIED")check(j$lower<=min(s$upper[s$group!="joint"])+1e-6,"M16_REPORT_NESTING")
  for(k in c("employment","distress","utility","regret"))check(isTRUE(all.equal(a[[paste0("transfer_",k)]],t[[k]],tolerance=1e-10)),"M16_REPORT_TRANSFER")
  if(t$status=="REPLAYED")check(near_ref(c(a$transfer_cap_excess,a$transfer_floor_shortfall),c(max(0,t$distress-j$cap),max(0,j$floor-t$employment)),1e-10),"M16_REPORT_TRANSFER_CONSTRAINT")
}
check(!anyDuplicated(keys(A,c("feedback_id","scenario")))&&nrow(A)==length(unique(T$feedback_id))*length(unique(T$scenario)),"M16_REPORT_ADJ_KEYS")
for(i in seq_len(nrow(A))){
  r<-A[i,];x<-T[T$scenario==r$scenario&T$feedback_id==r$feedback_id,];y<-x[x$activated,];w<-y$worker_residual>1e-8;f<-y$firm_residual>1e-8
  z<-c(nrow(x),nrow(y),length(which(y$worker_from!="none")),length(which(y$initial_regime!=y$regime)),length(which(!w&!f)),length(which(w&!f)),length(which(!w&f)),length(which(w&f)))
  check(all(z==as.numeric(r[c("rows","activated","worker_moves","firm_moves","stationary_after","worker_only_residual","firm_only_residual","both_residual")])),"M16_REPORT_ADJUSTMENT")
}
check(nrow(O)==length(unique(T$scenario))&&!anyDuplicated(O$scenario),"M16_REPORT_ORDER_KEYS")
for(i in seq_len(nrow(O))){
  r<-O[i,];x<-T[T$scenario==r$scenario&T$feedback_id=="worker_first"&T$activated,];pc<-gc<-both<-0
  for(j in seq_len(nrow(x))){
    y<-T[T$scenario==r$scenario&T$environment==sub("^worker_first:","firm_first:",x$environment[j])&T$t==x$t[j],]
    check(nrow(y)==1&&y$activated,"M16_REPORT_PAIR");p<-any(as.numeric(x[j,grep("^after_",names(x))])!=as.numeric(y[grep("^after_",names(y))]));g<-x$regime[j]!=y$regime
    pc<-pc+p;gc<-gc+g;both<-both+(p|g)
  }
  check(all(c(nrow(x),pc,gc,both)==as.numeric(r[c("paired_rows","portfolio_different","regime_different","any_different")])),"M16_REPORT_ORDER")
}
cat("II-M16 derived-report independent keyed verification: 3 tables PASS\n")
