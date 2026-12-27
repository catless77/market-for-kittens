# Rigorous coupling bounds for the FULL layered closure, not the selector panel.
# All probability differences are evaluated at reachable marginal endpoints,
# never weighted by constructed path counts.
options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("R/design17.R");source("R/envelope17.R")
X<-read17();d<-X$d
rd<-function(n)rd11(dir,n);wr<-function(x,n)write.csv(x,file.path(dir,paste0(n,".csv")),row.names=FALSE,na="NA")
W<-rd("worlds");M<-rd("marginal");K<-rd("kernels");V<-rd("columns");S<-rd("solutions");O<-rd("oracle");L<-rd("support")
basekey<-c("scenario","base_environment","path_id");pk<-c(basekey,"t","skill","action")
cw<-W[W$feedback_id=="closure",c(basekey,"environment")]
k<-merge(K[startsWith(K$environment,"closure:"),],cw,by=c("scenario","environment"))
j<-merge(k[c(pk,"environment","hire","flag","reject")],M[c(pk,"hire","flag","reject")],by=pk,suffixes=c(".ref",".other"))
j$tv<-.5*(abs(j$hire.ref-j$hire.other)+abs(j$flag.ref-j$flag.other)+abs(j$reject.ref-j$reject.other))
a<-aggregate(tv~scenario+environment+t,j,max);a<-a[order(a$scenario,a$environment,a$t),];a$eta<-ave(a$tv,paste(a$scenario,a$environment),FUN=function(x)1-cumprod(1-x))
gate9(nrow(a)==4*nrow(cw)&&all(a$tv>=0&a$tv<=1+1e-10),"M17_TV_DOMAIN");wr(a,"coupling")
# The range of rewards is deliberately overinclusive; employment/ever-distress
# indicators have range one. Coupling bounds apply to every lawful completion
# of a panel policy after an off-panel history.
range17<-function(d,ca){
 a<-as.list(d$dyn);a$outside_reward<-ca$outside_reward;a$bridge_reward<-ca$bridge_reward
 basic<-d$a$effort[d$a$action=="basic"];ev<-d$slices$cost[1]
 r<-c(a$wait_reward,a$train_reward,a$build_reward,a$wait_reward-basic,a$wait_reward-ev,a$wait_reward-basic-d$p$worker_flag,a$wait_reward-ev-d$p$worker_flag,a$stop_reward,a$bridge_reward,-a$default_loss,d$p$wage,d$p$wage-d$p$worker_separation,a$outside_reward,-a$distress_loss,-a$recovery_loss)
 t<-expand.grid(job=0:1,skill=0:1,evidence=0:1);term<-c(a$terminal_distress,a$terminal_outside,t$job*a$terminal_job+t$skill*a$terminal_skill+t$evidence*a$terminal_evidence)
 list(flow=diff(range(r))*a$discount^(0:3),terminal=diff(range(term))*a$discount^4,umin=min(r)*sum(a$discount^(0:3))+min(term)*a$discount^4,stop=a$stop_reward+sum(a$outside_reward*a$discount^(1:3))+a$terminal_outside*a$discount^4)
}
out<-EW<-final<-list();rules<-rd("rules");bank<-envelope_bank17(W,M);bank$demand<-rd("demand")
for(i in seq_len(nrow(X$D))){
 ca<-X$D[i,];id<-ca$context_id;rg<-range17(d,ca);z<-a[a$scenario==ca$scenario,];bb<-aggregate((eta*rg$flow[t])~environment,z,sum)
 names(bb)[2]<-"deltaU";bb<-merge(bb,z[z$t==4,c("environment","eta")],by="environment");bb$deltaU<-bb$deltaU+bb$eta*rg$terminal
 oo<-O[O$context_id==id,];ww<-W[W$scenario==ca$scenario,]
 oo<-merge(oo,ww[c("environment","base_environment","path_id")],by="environment",suffixes=c("",".w"));gate9(all(oo$path_id==oo$path_id.w),"M17_TV_PATH")
 oo$path_id.w<-NULL;ref<-merge(oo[oo$feedback_id=="closure",],bb,by="environment")
 # Upper bound on known-world utility oracle across every closure trajectory:
 # each reference bounds it, so take the tightest within each source/path.
 upperOracle<-aggregate((known_world_optimum+deltaU)~base_environment+path_id,ref,min)
 maxOracle<-max(oo$known_world_optimum[oo$feedback_id!="closure"],upperOracle[[3]])
 stopR<-max(0,maxOracle-rg$stop)
 g<-graph16(d,bank,ca,X$paths$path_id,"hidden");lp<-envelope_prob17(g,bank,ca$scenario)
 er<-rules[rules$context_id==id&rules$group=="joint",];env<-list()
 for(col in unique(er$column)){
  e<-envelope_eval17(g,er[er$column==col,],lp,rg$umin);e$base_environment<-g$worlds$base_environment;e$path_id<-g$worlds$path_id
  env[[as.character(col)]]<-e;EW[[length(EW)+1]]<-cbind(context_id=id,column=col,e)
 }

 for(j in which(S$context_id==id&S$group=="joint")){
  s<-S[j,];key<-s[c("context_id","objective","cap","floor")]
  if(s$status!="OPTIMAL_CERTIFIED"){
   out[[length(out)+1]]<-cbind(key,data.frame(status=if(s$status=="INFEASIBLE_CERTIFIED")"FULL_INFEASIBLE_CERTIFIED"else"FULL_UNRESOLVED",panel_upper=NA_real_,witness_lower=NA_real_,gap=NA_real_,panel_weight=NA_real_,employment_lower=NA_real_,distress_upper=NA_real_,utility_lower=NA_real_,regret_upper=NA_real_));next
  }
  sup<-L[L$context_id==id&L$group=="joint"&L$objective==s$objective,];v<-V[V$context_id==id&V$group=="joint"&V$column%in%sup$column,c("column","environment","E","D","U")]
  v$lambda<-sup$lambda[match(v$column,sup$column)];for(n in c("E","D","U"))v[[n]]<-v[[n]]*v$lambda
  m<-aggregate(cbind(E,D,U)~environment,v,sum);m<-merge(m,oo,by="environment");fin<-m[m$feedback_id!="closure",];cl<-merge(m[m$feedback_id=="closure",],bb,by="environment")
  cl$elo<-pmax(0,cl$E-cl$eta);cl$dhi<-pmin(1,cl$D+cl$eta);cl$ulo<-cl$U-cl$deltaU;cl$rhi<-pmax(0,cl$known_world_optimum-cl$U+2*cl$deltaU)
  # Uniform inequalities hold for each panel reference, hence choose tightest
  # independently within each exact base/path before taking worst case.
  # Mixture-specific marginal-product bounds, independent of the TV
  # coupling, are also uniform over the exact layered trajectories.
  ee<-Reduce("+",Map(function(col,lam)as.matrix(env[[as.character(col)]][c("employment_lower","distress_upper","utility_lower")])*lam,sup$column,sup$lambda))
  xx<-data.frame(base_environment=g$worlds$base_environment,path_id=g$worlds$path_id,ee)
  for(q in list(c("elo","employment_lower"),c("dhi","distress_upper"),c("ulo","utility_lower"),c("rhi","regret_upper"))){
   # Aggregate the coupling over panel references, then join on exact base/path.
   f<-if(q[1]%in%c("elo","ulo"))max else min
   tmp<-aggregate(cl[[q[1]]],cl[c("base_environment","path_id")],f);names(tmp)[3]<-q[1]
   xx<-merge(xx,tmp,by=c("base_environment","path_id"))
  }
  xx<-merge(xx,upperOracle,by=c("base_environment","path_id"));names(xx)[ncol(xx)]<-"oracle_upper"
  e<-min(fin$E,pmax(xx$elo,xx$employment_lower))
  dd<-max(fin$D,pmin(xx$dhi,xx$distress_upper))
  u<-min(fin$U,pmax(xx$ulo,xx$utility_lower))
  r<-max(fin$known_world_optimum-fin$U,pmin(xx$rhi,pmax(0,xx$oracle_upper-xx$utility_lower)))
  wt<-if(dd<=s$cap+1e-10)1 else s$cap/dd
  # Mixing with outside-stop (deterministically available) is an admissible
  # ex-ante lottery. If the original or scaled witness fails the floor, no
  # lower bound for the mandated optimization is certified here.
  if(s$floor==0&&s$objective=="utility"&&u<rg$stop-1e-10)wt<-0
  if(s$floor==0&&s$objective=="regret"&&r>stopR+1e-10)wt<-0
  E<-wt*e;D1<-wt*dd;U<-wt*u+(1-wt)*rg$stop;R<-wt*r+(1-wt)*stopR
  status<-if(E+1e-10>=s$floor&&D1<=s$cap+1e-10)"FULL_BOUNDED"else"FULL_LOWER_UNRESOLVED"
  val<-if(status=="FULL_BOUNDED")switch(s$objective,employment_zero=E,employment_ten=E,utility=U,regret=-R,mandate=U)else NA_real_
  gate9(is.na(val)||val<=s$upper+1e-6,"M17_FULL_BOUND_NESTING")
  out[[length(out)+1]]<-cbind(key,data.frame(status=status,panel_upper=s$upper,witness_lower=val,gap=s$upper-val,panel_weight=wt,employment_lower=E,distress_upper=D1,utility_lower=U,regret_upper=R))
 }
 # Cross-objective witness reuse: an employment optimizer can prove mandate
 # feasibility even when the panel mandated-utility optimizer fails its bound.
 cs<-bind9(out);cs<-cs[cs$context_id==id,];fs<-cbind(cs,witness_objective=cs$objective)
 ix<-which(fs$objective=="mandate")
 if(!is.na(fs$panel_upper[ix])){
  cand<-which(cs$status=="FULL_BOUNDED"&cs$employment_lower>=.15-1e-10&cs$distress_upper<=.1+1e-10)
  for(k in cand){
   x<-cs[k,];f<-if(x$utility_lower<rg$stop-1e-10)min(1,.15/x$employment_lower)else 1
   U<-f*x$utility_lower+(1-f)*rg$stop
   if(is.na(fs$witness_lower[ix])||U>fs$witness_lower[ix]+1e-10){
    fs$status[ix]<-"FULL_BOUNDED";fs$witness_lower[ix]<-U;fs$gap[ix]<-fs$panel_upper[ix]-U;fs$panel_weight[ix]<-f*x$panel_weight
    fs$employment_lower[ix]<-f*x$employment_lower;fs$distress_upper[ix]<-f*x$distress_upper;fs$utility_lower[ix]<-U;fs$regret_upper[ix]<-f*x$regret_upper+(1-f)*stopR;fs$witness_objective[ix]<-x$objective
   }
  }
  gate9(is.na(fs$witness_lower[ix])||fs$witness_lower[ix]<=fs$panel_upper[ix]+1e-6,"M17_MANDATE_RESCUE")
 }
 final[[length(final)+1]]<-fs
 rm(g,lp,env);invisible(gc())
}
wr(bind9(EW),"envelope_witnesses");wr(bind9(out),"candidate_bounds");wr(bind9(final),"full_bounds");cat("II-M17 full closure coupling bounds: 30 objective rows\n")
