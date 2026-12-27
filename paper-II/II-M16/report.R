options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
rd<-function(n)read.csv(file.path(dir,paste0(n,".csv")),stringsAsFactors=FALSE)
wr<-function(x,n)write.csv(x,file.path(dir,paste0(n,".csv")),row.names=FALSE,na="NA")
s<-rd("solutions");t<-rd("trace");p<-rd("transfers");D<-read.csv("config/feedback-contexts.csv",stringsAsFactors=FALSE)
out<-list()
for(id in D$context_id)for(o in unique(s$objective)){
  x<-s[s$context_id==id&s$objective==o,];x<-x[match(c("frozen","worker_first","firm_first","joint"),x$group),]
  stopifnot(nrow(x)==4,!anyNA(x$group))
  v<-x$lower;u<-x$upper;j<-x[4,];f<-x[1,];tr<-p[p$context_id==id&p$objective==o,]
  if(j$status=="OPTIMAL_CERTIFIED")stopifnot(all(x$status=="OPTIMAL_CERTIFIED"),j$lower<=min(u[1:3])+1e-6)
  feasible<-all(x$status[1:3]=="OPTIMAL_CERTIFIED")
  minreveal<-if(feasible)min(v[1:3])else NA_real_
  # Positive regret-objective scores are negative worst regret, as in M15.
  out[[length(out)+1]]<-data.frame(context_id=id,objective=o,frozen=v[1],worker_first=v[2],firm_first=v[3],joint=v[4],joint_status=j$status,
    worker_minus_frozen=v[2]-v[1],firm_minus_frozen=v[3]-v[1],joint_minus_frozen=v[4]-v[1],
    revealed_rule_lower=minreveal,revealed_rule_gain=minreveal-v[4],transfer_status=tr$status,
    transfer_employment=tr$employment,transfer_distress=tr$distress,transfer_utility=tr$utility,transfer_regret=tr$regret,
    transfer_cap_excess=if(tr$status=="REPLAYED")max(0,tr$distress-f$cap)else NA_real_,
    transfer_floor_shortfall=if(tr$status=="REPLAYED")max(0,f$floor-tr$employment)else NA_real_)
}
wr(do.call(rbind,out),"feedback_comparison")
# Counts are coordinates in the constructed world-period set, not frequencies.
parts<-list()
for(f in c("frozen","worker_first","firm_first"))for(sc in unique(t$scenario)){
  x<-t[t$feedback_id==f&t$scenario==sc,];a<-x[x$activated,];parts[[length(parts)+1]]<-data.frame(feedback_id=f,scenario=sc,rows=nrow(x),activated=nrow(a),worker_moves=sum(a$worker_from!="none"),firm_moves=sum(a$initial_regime!=a$regime),stationary_after=sum(a$stationary),worker_only_residual=sum(a$worker_residual>1e-8&a$firm_residual<=1e-8),firm_only_residual=sum(a$worker_residual<=1e-8&a$firm_residual>1e-8),both_residual=sum(a$worker_residual>1e-8&a$firm_residual>1e-8))
}
wr(do.call(rbind,parts),"adjustment_summary")
# Paired order contrast. Count different final portfolios/regimes, not people.
a<-t[t$feedback_id=="worker_first"&t$activated,];b<-t[t$feedback_id=="firm_first"&t$activated,];key<-function(x)paste(x$scenario,sub("^[^:]+:","",x$environment),x$t)
b<-b[match(key(a),key(b)),];stopifnot(identical(key(a),key(b)))
count<-grep("^after_",names(a),value=TRUE);parts<-list()
for(sc in unique(a$scenario)){
  ix<-a$scenario==sc;na<-rowSums(a[ix,count]!=b[ix,count])>0;ng<-a$regime[ix]!=b$regime[ix]
  parts[[length(parts)+1]]<-data.frame(scenario=sc,paired_rows=sum(ix),portfolio_different=sum(na),regime_different=sum(ng),any_different=sum(na|ng))
}
wr(do.call(rbind,parts),"order_comparison")
