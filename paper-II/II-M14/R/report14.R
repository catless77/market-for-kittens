# Derived reports from already-certified per-pool solutions and duals.
join_key14<-function(x,k)do.call(paste,c(unname(as.list(x[k])),sep="|"))
bind14<-function(z){x<-do.call(rbind,z);rownames(x)<-NULL;x}
interval14<-function(a,b){c(lower=b$lower-a$upper,upper=b$upper-a$lower)}
gain14<-function(lo,hi)if(lo>1e-6)"STRICT_GAIN"else if(hi<=1e-6)"NO_MATERIAL_GAIN"else"UNRESOLVED"
report14<-function(T,D){
  S<-T$solutions;F<-T$feasibility;DU<-T$dual
  E<-S[S$objective=="employment",];pk<-c("context_id","group","menu")
  # Sum of cap-row duals = globally valid upper-line slope; RHS only cap changes.
  capdual<-DU[DU$objective=="employment"&startsWith(DU$row,"cap:"),]
  a<-aggregate(multiplier~context_id+group+menu+cap,capdual,sum)
  E$slope<-a$multiplier[match(join_key14(E,c(pk,"cap")),join_key14(a,c(pk,"cap")))]
  stopifnot(all(is.finite(E$slope)&E$slope>=-1e-10))
  lines<-E[c(pk,"cap","distress","lower","upper","slope")]
  z<-split(seq_len(nrow(E)),join_key14(E,pk))
  # Mix any pair of actual-distress witnesses; each dual is an upper support
  # line for every cap in [0,1]. No linear interpolation of upper estimates.
  curves<-bind14(lapply(z,function(i){
    a<-E[i,];a<-a[order(a$cap),];x<-seq(0,1,by=.005)
    # Convex hull of witnessed (D,E) guarantees; use realized worst D,
    # not merely the cap. A two-column lottery suffices on this hull.
    D0<-pmax(0,pmin(a$cap,a$distress))
    lo<-rep(-Inf,length(x))
    for(j in seq_len(nrow(a)))lo<-pmax(lo,ifelse(x>=D0[j]-1e-10,a$lower[j],-Inf))
    for(j in seq_len(nrow(a)-1))for(k in (j+1):nrow(a)){
      d0<-D0[j];d1<-D0[k]
      if(abs(d0-d1)<1e-12)next
      t<-(x-d0)/(d1-d0)
      lo<-pmax(lo,ifelse(t>=0&t<=1,(1-t)*a$lower[j]+t*a$lower[k],-Inf))
    }
    stopifnot(all(is.finite(lo)))
    hi<-pmin(1,apply(outer(x,a$slope,"*")+matrix(a$upper-a$slope*a$cap,nrow=length(x),ncol=nrow(a),byrow=TRUE),1,min))
    stopifnot(all(lo<=hi+1e-7))
    cbind(a[rep(1,length(x)),pk],cap=x,lower=lo,upper=hi,gap=hi-lo)
  }))
  a<-F[F$group=="hidden",]
  counts<-bind14(lapply(split(seq_len(nrow(a)),join_key14(a,c("menu","cap","floor"))),function(i){b<-a[i,];data.frame(b[1,c("menu","cap","floor")],contexts=nrow(b),feasible=sum(b$status=="FEASIBLE_WITNESS"),infeasible=sum(b$status=="INFEASIBLE_CERTIFIED"),unresolved=sum(b$status=="BOUNDARY_UNRESOLVED"))}))
  A<-E[E$group=="hidden",]
  menu<-bind14(lapply(list(c("basic","evidence"),c("evidence","full"),c("full_no_exit","full")),function(pair){
    a<-A[A$menu==pair[1],];b<-A[A$menu==pair[2],];b<-b[match(join_key14(a,c("context_id","cap")),join_key14(b,c("context_id","cap"))),]
    lo<-b$lower-a$upper;hi<-b$upper-a$lower;stopifnot(all(hi>=-1e-7))
    data.frame(a[c("context_id","cap")],from=pair[1],to=pair[2],lower_gain=lo,upper_gain=hi,classification=mapply(gain14,lo,hi))
  }))
  # Exact parameter revelation: for a single objective choose a policy in
  # each observed group; max min across groups decomposes as min of optima.
  # Do NOT aggregate balanced weighted-score optima by this formula.
  central<-D$context_id[D$panel=="central"]
  H<-S[S$context_id%in%central&S$group=="hidden"&S$menu=="full"&S$objective!="balanced",]
  keys<-c("context_id","cap","floor","objective")
  out<-list()
  # Every cap's E frontier, plus utility/regret at EVERY declared target,
  # including cases which fail in hidden or any revealed group.
  for(id in central)for(cap in unique(F$cap)){
    oo<-list(c("employment",0))
    if(cap%in%c(0,.1,.25))for(floor in unique(F$floor))for(obj in c("utility","regret"))oo[[length(oo)+1]]<-c(obj,floor)
    for(q in oo){
      obj<-q[1];floor<-as.numeric(q[2]);hh<-H[H$context_id==id&H$cap==cap&H$floor==floor&H$objective==obj,]
      rr<-S[S$context_id==id&S$group!="hidden"&S$menu=="full"&S$cap==cap&S$floor==floor&S$objective==obj,]
      ff<-F[F$context_id==id&F$menu=="full"&F$cap==cap&F$floor==floor,]
      hs<-ff$status[ff$group=="hidden"];gs<-ff$status[ff$group!="hidden"]
      rs<-if(any(gs=="INFEASIBLE_CERTIFIED"))"INFEASIBLE_CERTIFIED"else if(all(gs=="FEASIBLE_WITNESS"))"FEASIBLE_WITNESS"else"BOUNDARY_UNRESOLVED"
      stopifnot(length(hs)==1,length(gs)==6,nrow(hh)==as.integer(hs=="FEASIBLE_WITNESS"),nrow(rr)==sum(gs=="FEASIBLE_WITNESS"))
      hl<-hu<-rl<-ru<-lo<-hi<-NA_real_;class<-"NOT_COMPARABLE"
      if(nrow(hh)){hl<-hh$lower;hu<-hh$upper}
      if(rs=="FEASIBLE_WITNESS"){rl<-min(rr$lower);ru<-min(rr$upper)}
      if(hs=="FEASIBLE_WITNESS"&&rs=="FEASIBLE_WITNESS"){lo<-rl-hu;hi<-ru-hl;stopifnot(hi>=-1e-7);class<-gain14(lo,hi)}
      if(hs=="INFEASIBLE_CERTIFIED"&&rs=="FEASIBLE_WITNESS")class<-"FEASIBILITY_RESCUE"
      out[[length(out)+1]]<-data.frame(context_id=id,cap=cap,floor=floor,objective=obj,hidden_status=hs,revealed_status=rs,hidden_lower=hl,hidden_upper=hu,revealed_lower=rl,revealed_upper=ru,lower_gain=lo,upper_gain=hi,classification=class)
    }
  }
  dis<-bind14(out)
  a<-S[S$objective=="utility",];b<-S[S$objective=="regret",];k<-c(pk,"cap","floor")
  b<-b[match(join_key14(a,k),join_key14(b,k)),]
  trade<-data.frame(a[k],utility_opt=a$utility,regret_at_utility_opt=a$regret,utility_at_regret_opt=b$utility,regret_opt=b$regret,
      utility_sacrifice=a$utility-b$utility,regret_reduction=a$regret-b$regret,
      employment_utility=a$employment,employment_regret=b$employment,distress_utility=a$distress,distress_regret=b$distress)
  stopifnot(all(trade$utility_sacrifice>=-1e-7&trade$regret_reduction>=-1e-7))
  # For positive weights (1,1,.25,.25), a dominating policy can improve no
  # coordinate by more than gap/weight, conditional on numerical tolerances.
  a<-S[S$objective=="balanced",]
  pareto<-data.frame(a[k],a[c("employment","distress","utility","regret","lower","upper","gap")],
       max_dominating_E_improvement=pmax(0,a$gap),max_dominating_D_improvement=pmax(0,a$gap),max_dominating_U_improvement=4*pmax(0,a$gap),max_dominating_R_improvement=4*pmax(0,a$gap))
  list(supporting_lines=lines,envelope=curves,feasibility_counts=counts,menu_gains=menu,disclosure=dis,tradeoffs=trade,pareto=pareto)
}
