# Independent frozen reference. No generator or M01 model code is sourced.
# Numerical inversion by bisection of the cumulative charged mass, rather
# than the segment interpolation used by the production allocator.
die<-function(code,detail="")stop(paste0(code,": ",detail),call.=FALSE)
must<-function(ok,code,detail="")if(!isTRUE(ok))die(code,detail)
eps<-1e-8
A<-c("P","V","F");Ws<-c("W1","W2");Ms<-c("no_refill","refill")
ref_C<-data.frame(strategy=A,N=rep(100L,3))
ref_J<-data.frame(J=c(0L,10L,20L,30L,40L,50L,57L,60L,70L,80L,100L))
ref_I<-data.frame(scenario=c("reference","V_priority","F_priority","V_reach","V_retention","V_reach_retention"),
 focal=c("none","V","F","V","V","V"),P_weight_milli=rep(1000L,6),V_weight_milli=c(1000L,2000L,1000L,1000L,1000L,1000L),
 F_weight_milli=c(1000L,1000L,2000L,1000L,1000L,1000L),V_pool_delta_bp=c(0L,0L,0L,1000L,0L,1000L),
 V_retention_delta_bp=c(0L,0L,0L,0L,500L,500L))
ref_F<-data.frame(world=rep(Ws,each=3),strategy=rep(A,2),
 opportunity_bp=rep(c(1500L,2400L,3000L),2),rejection_bp=c(500L,500L,500L,500L,500L,2500L),
 retention_bp=c(8500L,9000L,9000L,8500L,9000L,7000L))
ref_P<-data.frame(objective=rep(c("sustain_only","constructed_net"),each=3),strategy=rep(A,2),
 cost_milli=c(0L,0L,0L,10L,70L,20L),skill_milli=c(0L,0L,0L,0L,60L,0L),
 none_milli=rep(0L,6),rejected_milli=c(0L,0L,0L,0L,0L,-150L),
 early_exit_milli=c(0L,0L,0L,100L,100L,-150L),sustained_milli=rep(1000L,6))
getrow<-function(d,cs,v) {
  take<-rep(TRUE,nrow(d));for(j in seq_along(cs))take<-take & d[[cs[j]]]==v[j]
  must(sum(take)==1,"M02_ORACLE_KEY",paste(v,collapse=":"));d[take,,drop=FALSE]
}
rows<-function(x){d<-do.call(rbind,x);rownames(d)<-NULL;d}
ref_alloc<-function(E,w,g,J) {
  if(J==0||sum(E)==0)return(rep(0,length(E)))
  total<-sum(E*g)
  if(J>total)return(E)
  # Small relative tolerance at attainment avoids floating-point plateaus
  # only when comparing charged mass, so the first attaining schedule is chosen.
  lo<-0;hi<-max(1/w[E>0])
  for(k in seq_len(85)) {
    t<-(lo+hi)/2
    m<-sum(g*E*pmin(w*t,1))
    if(m<J-1e-13*max(1,J))lo<-t else hi<-t
  }
  E*pmin(w*hi,1)
}
ref_net<-function(x,N,q,r) {
  cst<-c(.01,.07,.02);skill<-c(0,.06,0)
  rr<-c(0,0,-.15);ee<-c(.1,.1,-.15)
  # Nested conditional expectation, independent of production mass-vector utility.
  (x/N)*(q*rr+(1-q)*(r+(1-r)*ee))-cst+skill
}
ref_build<-function() {
  gs<-list();ag<-list();fr<-list()
  for(wi in seq_along(Ws))for(ii in seq_len(nrow(ref_I)))for(mi in seq_along(Ms)) {
    w<-Ws[wi];i<-ref_I$scenario[ii];m<-Ms[mi]
    N<-rep(100,3);p<-c(.15,.24,.30);q<-if(wi==1)c(.05,.05,.05)else c(.05,.05,.25)
    r<-if(wi==1)c(.85,.90,.90)else c(.85,.90,.70)
    p[2]<-p[2]+ref_I$V_pool_delta_bp[ii]/10000;r[2]<-r[2]+ref_I$V_retention_delta_bp[ii]/10000
    weight<-c(1,ref_I$V_weight_milli[ii]/1000,ref_I$F_weight_milli[ii]/1000)
    E<-N*p;charge<-if(mi==1)c(1,1,1)else 1-q
    for(J in ref_J$J) {
      x<-ref_alloc(E,weight,charge,J);h<-x-x*q;s<-h*r;net<-ref_net(x,N,q,r)
      gs[[length(gs)+1L]]<-data.frame(world=w,scenario=i,mode=m,J=J,strategy=A,N=N,
        pool_p=p,q=q,r=r,weight=weight,eligible=E,screened=x,none=N-x,rejected=x-h,
        started=h,early_exit=h-s,retained=s,opportunity=x/N,sustain_prob=s/N,net_utility=net)
      ag[[length(ag)+1L]]<-data.frame(world=w,scenario=i,mode=m,J=J,N=sum(N),
        eligible=sum(E),screened=sum(x),rejected=sum(x)-sum(h),started=sum(h),retained=sum(s),
        consumed=if(mi==1)sum(x)else sum(h),unused_capacity=J-if(mi==1)sum(x)else sum(h),
        unfilled=J-sum(h),net_per_entrant=mean(net))
    }
    # Derive the endpoint costs from independent direct saturation schedules;
    # interior crossing roots checked using numerical inversion at J.
    ks<-sort(unique(c(0,ifelse(weight==1,1,0.5))))
    cap<-vapply(ks,function(k)sum(E*charge*pmin(weight*k,1)),numeric(1))
    for(k in seq_along(ks)) for(pair in combn(1:3,2,simplify=FALSE)) {
      dif<-function(J) {
        v<-ref_alloc(E,weight,charge,J)*(1-q)*r/N
        v[pair[1]]-v[pair[2]]
      }
      lo<-cap[k];hi<-if(k<length(ks))cap[k+1]else NA_real_
      # slack branch explicitly uses full pool; finite endpoint independent bisection.
      d0<-dif(lo);d1<-if(is.na(hi))d0 else dif(hi)
      tie<-NA_real_
      if(is.na(hi))state<-if(abs(d0)<=1e-12)"SLACK_ALL_TIE"else"SLACK_NO_TIE"
      else if(abs(d0)<=1e-12&&abs(d1)<=1e-12)state<-"ALL_TIE"
      else if(abs(d0)<=1e-12){tie<-lo;state<-"LEFT_TIE"}
      else if(abs(d1)<=1e-12){tie<-hi;state<-"RIGHT_TIE"}
      else if(d0*d1<0){tie<-uniroot(dif,c(lo,hi),tol=1e-10)$root;state<-"INTERIOR_TIE"}
      else state<-"NO_TIE"
      fr[[length(fr)+1L]]<-data.frame(world=w,scenario=i,mode=m,segment=k,
        a=A[pair[1]],b=A[pair[2]],lambda_lo=ks[k],lambda_hi=if(k<length(ks))ks[k+1]else NA_real_,
        J_lo=lo,J_hi=hi,delta_lo=d0,delta_hi=d1,tie_J=tie,status=state)
    }
  }
  g<-rows(gs);a<-rows(ag);de<-list();rp<-list();br<-list()
  for(w in Ws)for(i in ref_I$scenario[-1])for(m in Ms)for(J in ref_J$J) {
    focus<-ref_I$focal[ref_I$scenario==i]
    sig<-function(s,act) getrow(g,c("world","scenario","mode","J","strategy"),c(w,s,m,J,act))
    b<-getrow(a,c("world","scenario","mode","J"),c(w,"reference",m,J))
    z<-getrow(a,c("world","scenario","mode","J"),c(w,i,m,J))
    f0<-sig("reference",focus);f1<-sig(i,focus)
    ds<-z$screened-b$screened;dh<-z$started-b$started;dr<-z$retained-b$retained
    fs<-f1$screened-f0$screened;fh<-f1$started-f0$started;ff<-f1$retained-f0$retained
    de[[length(de)+1L]]<-data.frame(world=w,scenario=i,mode=m,J=J,focal=focus,
      delta_focal_screened=fs,delta_other_screened=ds-fs,delta_market_screened=ds,
      delta_focal_started=fh,delta_other_started=dh-fh,delta_market_started=dh,
      delta_focal_retained=ff,delta_other_retained=dr-ff,delta_market_retained=dr)
  }
  for(w in Ws)for(i in ref_I$scenario)for(J in ref_J$J) {
    x<-getrow(a,c("world","scenario","mode","J"),c(w,i,"refill",J))
    y<-getrow(a,c("world","scenario","mode","J"),c(w,i,"no_refill",J))
    rp[[length(rp)+1L]]<-data.frame(world=w,scenario=i,J=J,extra_screened=x$screened-y$screened,
        extra_started=x$started-y$started,extra_retained=x$retained-y$retained,delta_unfilled=x$unfilled-y$unfilled,
        delta_net_per_entrant=x$net_per_entrant-y$net_per_entrant)
  }
  mf<-read.csv("baseline/m01-expected-funnel.csv");mu<-read.csv("baseline/m01-expected-utility.csv")
  for(w in Ws)for(m in Ms)for(s in A) {
    z<-getrow(g,c("world","scenario","mode","J","strategy"),c(w,"reference",m,100,s))
    b<-getrow(mf,c("world","strategy"),c(w,s))
    u<-getrow(mu,c("objective","world","strategy"),c("constructed_net",w,s))
    must(abs(b$opportunity-z$opportunity)<eps&&abs(b$sustained-z$sustain_prob)<eps&&
      abs(u$utility-z$net_utility)<eps,"M02_ORACLE_M01_BRIDGE")
    br[[length(br)+1L]]<-data.frame(world=w,mode=m,strategy=s,J=100L,
      m01_opportunity=b$opportunity,m02_opportunity=z$opportunity,m01_sustained=b$sustained,m02_sustained=z$sustain_prob,
      m01_net=u$utility,m02_net=z$net_utility)
  }
  list("strata.csv"=g,"market.csv"=a,"decomposition.csv"=rows(de),"refill_comparison.csv"=rows(rp),
    "capacity_frontiers.csv"=rows(fr),"m01_bridge.csv"=rows(br))
}
rd<-function(path){must(file.exists(path),"M02_VERIFY_MISSING",path);read.csv(path,stringsAsFactors=FALSE,check.names=FALSE,na.strings="NA")}
key<-function(d,cs)do.call(paste,c(lapply(d[cs],as.character),sep="|"))
match_table<-function(g,e,ks,tag) {
  must(identical(names(g),names(e)),paste0(tag,"_SCHEMA"))
  kg<-key(g,ks);ke<-key(e,ks)
  must(length(kg)==length(ke)&&!anyDuplicated(kg)&&!anyNA(g[ks])&&setequal(kg,ke),paste0(tag,"_KEYS"))
  g<-g[match(ke,kg),,drop=FALSE]
  for(n in names(e)) {
    a<-g[[n]];b<-e[[n]];code<-paste0(tag,"_",n)
    must(identical(is.na(a),is.na(b)),code,"NA role")
    keep<-!is.na(b)
    if(is.numeric(b))must(is.numeric(a)&&all(is.finite(a[keep]))&&all(abs(a[keep]-b[keep])<=eps),code,"numeric")
    else must(identical(a[keep],b[keep]),code,"non-numeric")
  }
  nrow(e)*ncol(e)
}
verify_design<-function(conf="config") {
  match_table(rd(file.path(conf,"cohort.csv")),ref_C,"strategy","M02_CONFIG_COHORT")+
  match_table(rd(file.path(conf,"capacity.csv")),ref_J,"J","M02_CONFIG_CAPACITY")+
  match_table(rd(file.path(conf,"interventions.csv")),ref_I,"scenario","M02_CONFIG_INTERVENTIONS")+
  match_table(rd("baseline/m01-funnel.csv"),ref_F,c("world","strategy"),"M02_CONFIG_M01F")+
  match_table(rd("baseline/m01-payoffs.csv"),ref_P,c("objective","strategy"),"M02_CONFIG_M01P")
}
verify_results<-function(out,expected) {
  must(dir.exists(out)&&setequal(list.files(out,all.files=TRUE,no..=TRUE),names(expected)),"M02_VERIFY_INVENTORY")
  ks<-list(c("world","scenario","mode","J","strategy"),c("world","scenario","mode","J"),
    c("world","scenario","mode","J","focal"),c("world","scenario","J"),
    c("world","scenario","mode","segment","a","b"),c("world","mode","strategy"))
  tags<-c("STRATA","MARKET","DECOMP","REFILL","FRONTIER","BRIDGE")
  counts<-vapply(seq_along(expected),function(j)match_table(rd(file.path(out,names(expected)[j])),
    expected[[j]],ks[[j]],paste0("M02_VERIFY_",tags[j])),numeric(1))
  setNames(counts,names(expected))
}
