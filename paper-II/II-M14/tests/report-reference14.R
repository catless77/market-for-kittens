# Independent report calculations from verified core tables.
source("tests/reference14.R")
ref_report14<-function(T,D){
  S<-T$solutions;F<-T$feasibility;DU<-T$dual
  E<-S[S$objective=="employment",];K<-c(pk14,"cap")
  capdu<-DU[DU$objective=="employment"&grepl("^cap:",DU$row),]
  bycap<-tapply(capdu$multiplier,keys(capdu,K),sum);E$slope<-as.numeric(bycap[keys(E,K)])
  check(all(is.finite(E$slope)&E$slope>=-1e-10),"M14_REF_SLOPE")
  lines<-E[c(pk14,"cap","distress","lower","upper","slope")]
  # Independent scalar hull algorithm: for each requested cap, examine
  # all feasible single policies and pairwise lotteries on the boundary.
  hull<-function(a,x){
    d<-pmax(0,pmin(a$cap,a$distress));b<-a$lower;lo<-max(b[d<=x+1e-10])
    below<-which(d<x);above<-which(d>x)
    for(i in below)for(j in above)if(d[j]-d[i]>=1e-12){
      q<-(x-d[i])/(d[j]-d[i]);lo<-max(lo,b[i]+q*(b[j]-b[i]))
    }
    hi<-min(1,a$upper+a$slope*(x-a$cap));c(lower=lo,upper=hi,gap=hi-lo)
  }
  envelope<-bnd(lapply(split(E,keys(E,pk14)),function(a){
    x<-(0:200)/200;v<-t(vapply(x,function(q)hull(a,q),numeric(3)))
    check(all(v[,"gap"]>=-1e-7),"M14_REF_HULL")
    data.frame(a[rep(1,length(x)),pk14],cap=x,v)
  }))
  f<-F[F$group=="hidden",]
  counts<-bnd(lapply(split(f,keys(f,c("menu","cap","floor"))),function(q){
    v<-table(factor(q$status,levels=c("FEASIBLE_WITNESS","INFEASIBLE_CERTIFIED","BOUNDARY_UNRESOLVED")))
    data.frame(q[1,c("menu","cap","floor")],contexts=sum(v),feasible=as.integer(v[1]),infeasible=as.integer(v[2]),unresolved=as.integer(v[3]))
  }))
  classify<-function(l,u)if(l>EP14)"STRICT_GAIN"else if(u<=EP14)"NO_MATERIAL_GAIN"else"UNRESOLVED"
  a<-E[E$group=="hidden",]
  menu<-list()
  for(id in D$context_id)for(cap in CAP14){
    b<-a[a$context_id==id&a$cap==cap,]
    for(p in list(c("basic","evidence"),c("evidence","full"),c("full_no_exit","full"))){
      x<-b[b$menu==p[1],];y<-b[b$menu==p[2],];l<-y$lower-x$upper;u<-y$upper-x$lower
      check(u>=-1e-7,"M14_REF_MENU_NEST")
      menu[[length(menu)+1]]<-data.frame(context_id=id,cap=cap,from=p[1],to=p[2],lower_gain=l,upper_gain=u,classification=classify(l,u))
    }
  }
  dis<-list()
  for(id in D$context_id[D$panel=="central"])for(cap in CAP14)for(obj in c("employment",if(cap%in%MAND14)c("utility","regret")))for(floor in if(obj=="employment")0 else FLOOR14){
    q<-S[S$context_id==id&S$menu=="full"&S$cap==cap&S$objective==obj&S$floor==floor,]
    f<-F[F$context_id==id&F$menu=="full"&F$cap==cap&F$floor==floor,]
    h<-f$status[f$group=="hidden"];p<-f$status[f$group!="hidden"];kh<-q[q$group=="hidden",];kr<-q[q$group!="hidden",]
    r<-c("INFEASIBLE_CERTIFIED","BOUNDARY_UNRESOLVED","FEASIBLE_WITNESS")[min(match(p,c("INFEASIBLE_CERTIFIED","BOUNDARY_UNRESOLVED","FEASIBLE_WITNESS")))]
    l<-u<-rl<-ru<-hl<-hu<-NA_real_;class<-"NOT_COMPARABLE"
    if(h=="FEASIBLE_WITNESS"){hl<-kh$lower;hu<-kh$upper}
    if(r=="FEASIBLE_WITNESS"){rl<-min(kr$lower);ru<-min(kr$upper)}
    if(h=="FEASIBLE_WITNESS"&&r=="FEASIBLE_WITNESS"){l<-rl-hu;u<-ru-hl;check(u>=-1e-7,"M14_REF_REVELATION");class<-classify(l,u)}
    if(h=="INFEASIBLE_CERTIFIED"&&r=="FEASIBLE_WITNESS")class<-"FEASIBILITY_RESCUE"
    dis[[length(dis)+1]]<-data.frame(context_id=id,cap=cap,floor=floor,objective=obj,hidden_status=h,revealed_status=r,hidden_lower=hl,hidden_upper=hu,revealed_lower=rl,revealed_upper=ru,lower_gain=l,upper_gain=u,classification=class)
  }
  k<-c(pk14,"cap","floor")
  u<-S[S$objective=="utility",];r<-S[S$objective=="regret",]
  trade<-bnd(lapply(split(r,keys(r,k)),function(b){
    a<-u[keys(u,k)==keys(b,k),];check(nrow(a)==1,"M14_REF_TRADE_PAIR")
    x<-a$utility-b$utility;y<-a$regret-b$regret
    check(x>=-1e-7&&y>=-1e-7,"M14_REF_TRADE")
    data.frame(a[k],utility_opt=a$utility,regret_at_utility_opt=a$regret,utility_at_regret_opt=b$utility,regret_opt=b$regret,
      utility_sacrifice=x,regret_reduction=y,employment_utility=a$employment,employment_regret=b$employment,distress_utility=a$distress,distress_regret=b$distress)
  }))
  z<-S[S$objective=="balanced",]
  pareto<-bnd(lapply(seq_len(nrow(z)),function(i){
    a<-z[i,];g<-max(0,a$upper-a$lower)
    data.frame(a[k],a[c("employment","distress","utility","regret","lower","upper","gap")],
       max_dominating_E_improvement=g,max_dominating_D_improvement=g,max_dominating_U_improvement=4*g,max_dominating_R_improvement=4*g)
  }))
  list(supporting_lines=lines,envelope=envelope,feasibility_counts=counts,menu_gains=bnd(menu),disclosure=bnd(dis),tradeoffs=trade,pareto=pareto)
}
report_keys14<-list(supporting_lines=c(pk14,"cap"),envelope=c(pk14,"cap"),feasibility_counts=c("menu","cap","floor"),menu_gains=c("context_id","cap","from","to"),disclosure=c("context_id","cap","floor","objective"),tradeoffs=c(pk14,"cap","floor"),pareto=c(pk14,"cap","floor"))
