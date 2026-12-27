# Canonical experiment design. The M01 fixture is preserved as a local input.
S<-c("P","V","F")
W<-c("W1","W2")
M<-c("no_refill","refill")
I<-c("reference","V_priority","F_priority","V_reach","V_retention","V_reach_retention")
bind<-function(x){d<-do.call(rbind,x);rownames(d)<-NULL;d}
mkkey<-function(d,cs)do.call(paste,c(lapply(d[cs],as.character),sep="|"))
integers<-function(x,lo,hi)is.numeric(x)&&all(is.finite(x))&&all(x==trunc(x))&&all(x>=lo&x<=hi)
get_unique<-function(d,cols,vals) {
  mask<-rep(TRUE,nrow(d));for(i in seq_along(cols))mask<-mask & d[[cols[i]]]==vals[i]
  m02_gate(sum(mask)==1,"M02_LOOKUP",paste(vals,collapse=":"));d[mask,,drop=FALSE]
}
read_design<-function(conf="config",base="baseline") {
  rd<-function(folder,name)read.csv(file.path(folder,name),stringsAsFactors=FALSE,check.names=FALSE)
  c0<-rd(conf,"cohort.csv");cs<-rd(conf,"capacity.csv");inter<-rd(conf,"interventions.csv")
  f<-rd(base,"m01-funnel.csv");pay<-rd(base,"m01-payoffs.csv")
  m02_gate(identical(names(c0),c("strategy","N"))&&identical(names(cs),"J")&&
    identical(names(inter),c("scenario","focal","P_weight_milli","V_weight_milli","F_weight_milli","V_pool_delta_bp","V_retention_delta_bp")),"M02_DESIGN_SCHEMA")
  m02_gate(!anyDuplicated(c0$strategy)&&setequal(c0$strategy,S)&&!anyDuplicated(inter$scenario)&&
    setequal(inter$scenario,I)&&!anyDuplicated(cs$J)&&length(cs$J)>0,"M02_DESIGN_KEYS")
  m02_gate(integers(c0$N,1,1e6)&&integers(cs$J,0,3e6)&&all(vapply(inter[3:5],integers,logical(1),lo=1,hi=1e6))&&
    all(vapply(inter[6:7],integers,logical(1),lo=-10000,hi=10000)),"M02_DESIGN_DOMAIN")
  # Anchor the pure-control roles rather than silently relabeling treatments.
  inter<-inter[match(I,inter$scenario),]
  m02_gate(identical(inter$focal,c("none","V","F","V","V","V"))&&
    all(as.numeric(inter[1,3:5])==1000)&&all(as.numeric(inter[1,6:7])==0)&&
    all(as.numeric(inter[2,3:5])==c(1000,2000,1000))&&
    all(as.numeric(inter[3,3:5])==c(1000,1000,2000))&&
    all(as.matrix(inter[2:3,6:7])==0)&&all(as.matrix(inter[4:6,3:5])==1000)&&
    inter$V_retention_delta_bp[4]==0&&inter$V_pool_delta_bp[5]==0&&
    inter$V_pool_delta_bp[4]>0&&inter$V_retention_delta_bp[5]>0&&
    inter$V_pool_delta_bp[6]==inter$V_pool_delta_bp[4]&&
    inter$V_retention_delta_bp[6]==inter$V_retention_delta_bp[5],"M02_CONTROL_ROLES")
  # Baseline hash checks performed by Makefile; structural input check here.
  m02_gate(identical(names(f),c("world","strategy","opportunity_bp","rejection_bp","retention_bp"))&&
    setequal(mkkey(f,c("world","strategy")),as.vector(outer(W,S,paste,sep="|")))&&
    nrow(f)==6&&!anyDuplicated(mkkey(f,c("world","strategy")))&&all(vapply(f[3:5],integers,logical(1),lo=0,hi=10000)),"M02_BASELINE_FUNNEL")
  m02_gate(identical(names(pay),c("objective","strategy","cost_milli","skill_milli","none_milli","rejected_milli","early_exit_milli","sustained_milli"))&&
    setequal(mkkey(pay,c("objective","strategy")),as.vector(outer(c("sustain_only","constructed_net"),S,paste,sep="|")))&&nrow(pay)==6&&!anyDuplicated(mkkey(pay,c("objective","strategy")))&&
    all(vapply(pay[3:4],integers,logical(1),lo=0,hi=1e6))&&all(vapply(pay[5:8],integers,logical(1),lo=-1e6,hi=1e6)),"M02_BASELINE_PAYOFF")
  list(N=c0$N[match(S,c0$strategy)],capacity=sort(cs$J),inter=inter,f=f,pay=pay,base=base)
}
params<-function(d,w,i) {
  f<-d$f[d$f$world==w,];f<-f[match(S,f$strategy),]
  s<-get_unique(d$inter,"scenario",i)
  p<-f$opportunity_bp/10000; q<-f$rejection_bp/10000; r<-f$retention_bp/10000
  p[2]<-p[2]+s$V_pool_delta_bp/10000;r[2]<-r[2]+s$V_retention_delta_bp/10000
  weights<-as.numeric(s[1,c("P_weight_milli","V_weight_milli","F_weight_milli")])/1000
  m02_gate(is_vec(p,3,0,1)&&is_vec(r,3,0,1),"M02_INTERVENTION_DOMAIN")
  list(N=d$N,p=p,q=q,r=r,w=weights)
}
generate_m02<-function(d) {
  groups<-list();aggs<-list();fronts<-list()
  for(w in W)for(i in I)for(m in M) {
    z<-params(d,w,i);N<-z$N;E<-N*z$p
    gamma<-if(m=="no_refill")rep(1,3)else 1-z$q
    for(J in d$capacity) {
      a<-market(N,z$p,z$q,z$r,z$w,J,m)
      net<-vapply(seq_along(S),function(k)candidate_value(N[k],a$screened[k],z$q[k],z$r[k],
          get_unique(d$pay,c("objective","strategy"),c("constructed_net",S[k]))),numeric(1))
      groups[[length(groups)+1L]]<-data.frame(world=w,scenario=i,mode=m,J=J,strategy=S,N=N,
        pool_p=z$p,q=z$q,r=z$r,weight=z$w,eligible=a$eligible,screened=a$screened,
        none=a$none,rejected=a$rejected,started=a$started,early_exit=a$early_exit,retained=a$retained,
        opportunity=a$screened/N,sustain_prob=a$retained/N,net_utility=net)
      aggs[[length(aggs)+1L]]<-data.frame(world=w,scenario=i,mode=m,J=J,N=sum(N),
        eligible=sum(E),screened=sum(a$screened),rejected=sum(a$rejected),started=sum(a$started),
        retained=sum(a$retained),consumed=a$consumed,unused_capacity=a$unused_capacity,
        unfilled=a$unfilled,net_per_entrant=sum(N*net)/sum(N))
    }
    # Analytic continuous capacity frontiers for strictly positive canonical
    # masses and pass rates. The pure core separately supports zero-pass strata.
    m02_gate(all(E>0)&&all(gamma>0),"M02_FRONTIER_POSITIVE_DOMAIN")
    knots<-sort(unique(c(0,1/z$w)))
    for(k in seq_len(length(knots)-1L)) {
      xl<-at_lambda(E,z$w,knots[k]);xh<-at_lambda(E,z$w,knots[k+1L])
      jl<-sum(xl*gamma);jh<-sum(xh*gamma)
      sl<-xl*(1-z$q)*z$r/N;sh<-xh*(1-z$q)*z$r/N
      for(pair in combn(seq_along(S),2,simplify=FALSE)) {
        l<-sl[pair[1]]-sl[pair[2]];h<-sh[pair[1]]-sh[pair[2]]
        t<-segment_tie(jl,jh,l,h)
        fronts[[length(fronts)+1L]]<-data.frame(world=w,scenario=i,mode=m,segment=k,
          a=S[pair[1]],b=S[pair[2]],lambda_lo=knots[k],lambda_hi=knots[k+1L],
          J_lo=jl,J_hi=jh,delta_lo=l,delta_hi=h,tie_J=t$tie,status=t$status)
      }
    }
    # Slack tail: no new screens, probabilities constant at the M01 rates
    # (or the constructed reach/retention perturbation).
    s<-E*(1-z$q)*z$r/N
    for(pair in combn(seq_along(S),2,simplify=FALSE)) {
      dd<-s[pair[1]]-s[pair[2]]
      fronts[[length(fronts)+1L]]<-data.frame(world=w,scenario=i,mode=m,segment=length(knots),
        a=S[pair[1]],b=S[pair[2]],lambda_lo=max(knots),lambda_hi=NA_real_,
        J_lo=sum(E*gamma),J_hi=NA_real_,delta_lo=dd,delta_hi=dd,tie_J=NA_real_,
        status=if(abs(dd)<=1e-12)"SLACK_ALL_TIE" else "SLACK_NO_TIE")
    }
  }
  g<-bind(groups);a<-bind(aggs);dec<-list();pol<-list()
  for(w in W)for(i in I[I!="reference"])for(m in M)for(J in d$capacity) {
    j<-get_unique(d$inter,"scenario",i)$focal
    pick<-function(b)g[g$world==w & g$scenario==b & g$mode==m & g$J==J,]
    n<-pick(i);b<-pick("reference")
    stopifnot(identical(n$strategy,b$strategy))
    delta<-n$screened-b$screened;focal<-n$strategy==j
    dec[[length(dec)+1L]]<-data.frame(world=w,scenario=i,mode=m,J=J,focal=j,
      delta_focal_screened=sum(delta[focal]),delta_other_screened=sum(delta[!focal]),
      delta_market_screened=sum(delta),delta_focal_started=sum((n$started-b$started)[focal]),
      delta_other_started=sum((n$started-b$started)[!focal]),delta_market_started=sum(n$started-b$started),
      delta_focal_retained=sum((n$retained-b$retained)[focal]),
      delta_other_retained=sum((n$retained-b$retained)[!focal]),delta_market_retained=sum(n$retained-b$retained))
  }
  for(w in W)for(i in I)for(J in d$capacity) {
    z<-get_unique(a,c("world","scenario","mode","J"),c(w,i,"refill",J))
    b<-get_unique(a,c("world","scenario","mode","J"),c(w,i,"no_refill",J))
    pol[[length(pol)+1L]]<-data.frame(world=w,scenario=i,J=J,
      extra_screened=z$screened-b$screened,extra_started=z$started-b$started,
      extra_retained=z$retained-b$retained,delta_unfilled=z$unfilled-b$unfilled,
      delta_net_per_entrant=z$net_per_entrant-b$net_per_entrant)
  }
  # Compare exactly to the frozen M01 fixture for a verified slack capacity.
  mf<-read.csv(file.path(d$base,"m01-expected-funnel.csv"));mu<-read.csv(file.path(d$base,"m01-expected-utility.csv"))
  Jmax<-max(d$capacity);bridge<-list()
  for(w in W)for(m in M)for(j in S) {
    x<-get_unique(g,c("world","scenario","mode","J","strategy"),c(w,"reference",m,Jmax,j))
    b<-get_unique(mf,c("world","strategy"),c(w,j))
    u<-get_unique(mu,c("objective","world","strategy"),c("constructed_net",w,j))
    m02_gate(Jmax>=sum(g$eligible[g$world==w&g$scenario=="reference"&g$mode==m&g$J==Jmax]),"M02_BRIDGE_SLACK")
    bridge[[length(bridge)+1L]]<-data.frame(world=w,mode=m,strategy=j,J=Jmax,
      m01_opportunity=b$opportunity,m02_opportunity=x$opportunity,m01_sustained=b$sustained,m02_sustained=x$sustain_prob,
      m01_net=u$utility,m02_net=x$net_utility)
  }
  list("strata.csv"=g,"market.csv"=a,"decomposition.csv"=bind(dec),"refill_comparison.csv"=bind(pol),
       "capacity_frontiers.csv"=bind(fronts),"m01_bridge.csv"=bind(bridge))
}
