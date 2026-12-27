options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
rd<-function(n)read.csv(file.path(dir,paste0(n,".csv")),stringsAsFactors=FALSE)
wr<-function(x,n)write.csv(x,file.path(dir,paste0(n,".csv")),row.names=FALSE,na="NA")
G<-rd("stage_graphs");R<-rd("reach");T<-rd("closure_trace");W<-rd("worlds");LC<-rd("layers");S<-rd("solutions");P<-rd("transfers");D<-read.csv("config/equilibrium-contexts.csv",stringsAsFactors=FALSE)
out<-list()
for(sc in unique(G$scenario))for(J in sort(unique(G$vacancies[G$scenario==sc]))){
 z<-G[G$scenario==sc&G$vacancies==J,]
 out[[length(out)+1]]<-data.frame(scenario=sc,vacancies=J,graphs=nrow(z),states=sum(z$states),edges=sum(z$edges),graphs_without_pure=sum(z$pure==0),graphs_with_cycles=sum(z$cyclic_components>0),graphs_with_cyclic_sink=sum(z$cyclic_sinks>0),min_pure=min(z$pure),max_pure=max(z$pure),pure_states=sum(z$pure),cyclic_sinks=sum(z$cyclic_sinks))
}
wr(do.call(rbind,out),"stage_summary")
out<-list()
for(sc in unique(R$scenario)){
 z<-R[R$scenario==sc&R$activated,]
 out[[length(out)+1]]<-data.frame(scenario=sc,active_starts=nrow(z),no_reachable_pure=sum(z$pure_reachable==0),multiple_endpoints=sum(z$endpoints>1),reachable_cycles=sum(z$cycle_states>0),reachable_cyclic_sinks=sum(z$cyclic_sink_states>0),max_endpoints=max(z$endpoints),max_reachable=max(z$reachable))
}
wr(do.call(rbind,out),"reach_summary")
out<-list()
for(sc in unique(W$scenario))for(path in unique(W$path_id)){
 z<-W[W$scenario==sc&W$path_id==path,];q<-T[T$scenario==sc&T$path_id==path&T$activated,];cy<-q$size>1
 out[[length(out)+1]]<-data.frame(scenario=sc,path_id=path,source_worlds=sum(z$feedback_id=="frozen"),panel_worlds=sum(z$feedback_id=="closure"),exact_trajectories=sum(LC$prefixes[LC$scenario==sc&LC$path_id==path&LC$t==4]),active_endpoints=nrow(q),cyclic_endpoints=sum(cy),worlds_with_cycle=length(unique(q$environment[cy])))
}
wr(do.call(rbind,out),"trajectory_summary")
out<-list()
for(id in D$context_id)for(o in unique(S$objective)){
 x<-S[S$context_id==id&S$objective==o,];v<-setNames(x$lower,x$group);u<-setNames(x$upper,x$group);st<-setNames(x$status,x$group)
 stopifnot(length(v)==6,!anyDuplicated(names(v)))
 if(st["joint"]=="OPTIMAL_CERTIFIED")stopifnot(all(st=="OPTIMAL_CERTIFIED"),v["joint"]<=min(u[names(u)!="joint"])+1e-6)
 p<-P[P$context_id==id&P$objective==o&P$source_group=="finite_joint",];j<-x[x$group=="joint",]
 out[[length(out)+1]]<-data.frame(context_id=id,objective=o,frozen=v[["frozen"]],worker_first=v[["worker_first"]],firm_first=v[["firm_first"]],finite_joint=v[["finite_joint"]],closure=v[["closure"]],joint=v[["joint"]],closure_status=st[["closure"]],joint_status=st[["joint"]],
  closure_minus_finite=v[["closure"]]-v[["finite_joint"]],joint_minus_finite=v[["joint"]]-v[["finite_joint"]],transfer_status=p$status,transfer_employment=p$employment,transfer_distress=p$distress,transfer_utility=p$utility,transfer_regret=p$regret,transfer_cap_excess=if(p$status=="REPLAYED")max(0,p$distress-j$cap)else NA_real_,transfer_floor_shortfall=if(p$status=="REPLAYED")max(0,j$floor-p$employment)else NA_real_)
}
wr(do.call(rbind,out),"career_comparison")
cat("II-M17 reports: 4 tables\n")
