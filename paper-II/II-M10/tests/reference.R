# The M09 forward-prefix queue is an independent algorithm relative to the
# production memoized backward queue. No production files are sourced.
source("tests/oracle-m09.R")
inc<-act=="inaccurate";ev<-act=="evidence";EV<-which(grepl("evidence$",C))
read_ref<-function(conf){
  nm<-c("populations","markets","actions","types","regimes","screen","retention","payoff","worlds","retention_scale","frontier","samples")
  setNames(lapply(nm,function(n)readt(conf,n)),nm)
}
# Separately translate declared interventions. Intake cost and tokens are
# calculated on workload units, NOT on exposure or submission counts.
ref_term<-function(d,w,g){
  t<-make_term(d,g)
  if(w$priority_neutral==1)t$weight<-t$tickets
  if(w$exposure_equal==1)t$weight<-ifelse(ev|inc,if(w$priority_neutral==1)1 else g$priority,1)
  t$load<-if(w$intake_equal==1)rep(1,6)else t$tickets
  t$time<-if(g$technology=="strict"&&w$strict_fast==1)d$regimes$eval_tokens[match("light",d$regimes$technology)]else g$eval_tokens
  t$cost<-if(g$technology=="strict"&&w$strict_cheap==1)d$regimes$eval_cost[match("light",d$regimes$technology)]else g$eval_cost
  if(w$screen_parity==1)for(j in which(inc)){
    k<-which(typ==typ[j]&ev);t$pass[j]<-t$pass[k];t$flag[j]<-t$flag[k]
  }
  t
}
ref_pool<-function(maxJ){
  env<-new.env(parent=emptyenv())
  function(t){
    s<-paste(c(t$weight,t$pass),collapse=":")
    q<-get0(s,env,inherits=FALSE)
    if(is.null(q)){q<-prefix_oracle(t$weight,t$pass,maxJ);assign(s,q,env)}
    q
  }
}
ref_queue<-function(M,sc,t,p,q){
  X<-M[,-c(1,5),drop=FALSE]
  applications<-as.vector(X%*%t$tickets);intake<-as.vector(X%*%t$load)
  slots<-pmax(0,floor((sc$budget-p$intake_tokens*intake)/t$time))
  S<-t(vapply(seq_len(nrow(M)),function(i)q(X[i,],sc$vacancies,slots[i]),numeric(6)))
  H<-sweep(S,2,t$pass,"*");F<-sweep(S,2,t$flag,"*")
  check(all(S>=-tol&S<=X+tol),"REF_QUEUE_PEOPLE")
  check(all(rowSums(H)<=sc$vacancies+tol)&&all(rowSums(S)<=slots+tol)&&all(p$intake_tokens*intake+t$time*rowSums(S)<=sc$budget+tol),"REF_QUEUE_CAP")
  list(X=X,H=H,F=F,resource=intake*p$intake_cost+rowSums(S)*t$cost,applications=applications,intake=intake,slots=slots)
}
# Direct independent resource accounting and evaluation at a given cost.
ref_at<-function(M,z,t,p,l,x){
  r<-t$retain
  for(j in which(inc)){k<-which(ev&typ==typ[j]);r[j]<-r[k]+l*(r[j]-r[k])}
  check(all(r>=0&r<=1),"REF_RETENTION")
  R<-sweep(z$H,2,r,"*");D<-z$H-R
  effort<-t$effort;effort[ev]<-x
  worker<-p$wage*(z$H+p$discount*R)-p$discount*p$worker_separation*D-p$worker_flag*z$F-sweep(z$X,2,effort,"*")
  res<-sweep(z$H+p$discount*R,2,t$productivity,"*")-p$discount*(p$worker_separation+p$firm_separation)*D-
    sweep(z$F,2,p$worker_flag+ifelse(inc,p$firm_true_flag,p$firm_false_flag),"*")-sweep(z$X,2,effort,"*")
  u<-matrix(0,nrow(M),8);u[,-c(1,5)]<-ifelse(z$X>0,worker/pmax(z$X,1),NA_real_)
  ap<-rowSums(worker);w<-rowSums(res)-z$resource
  list(u=u,ap=ap,w=w,firm=w-ap,retained=rowSums(R),flags=rowSums(z$F),false_flags=rowSums(z$F[,!inc,drop=FALSE]),hires=rowSums(z$H),
    inaccurate_hires=rowSums(z$H[,inc,drop=FALSE]),applications=z$applications,intake=z$intake,screen_slots=z$slots,participants=rowSums(z$X),
    inaccurate=rowSums(z$X[,inc,drop=FALSE]),evidence=rowSums(z$X[,ev,drop=FALSE]))
}
# Given constraints for row ids, take extreme roots by sorting, not by
# production's split-summary routine. Slopes reconstructed from two direct
# evaluations, rounded only after checking the exact integer identity.
ref_clip<-function(n,id,b,a,domain,eligible){
  check(all(is.finite(b))&&all(is.finite(a)),"REF_FINITE")
  check(all(abs(a-round(a))<1e-10),"REF_AFFINE_SLOPE")
  a<-round(a)
  l<-rep(domain[1],n);h<-rep(domain[2],n)
  i<-which(a<0);v<-(tol-b[i])/a[i];o<-order(v,decreasing=TRUE);k<-i[o];j<-!duplicated(id[k]);k<-k[j];l[id[k]]<-pmax(l[id[k]],(tol-b[k])/a[k])
  i<-which(a>0);v<-(tol-b[i])/a[i];o<-order(v);k<-i[o];j<-!duplicated(id[k]);k<-k[j];h[id[k]]<-pmin(h[id[k]],(tol-b[k])/a[k])
  eligible[id[a==0&b>tol]]<-FALSE
  rows<-which(eligible&l<=h+1e-13)
  l<-pmax(domain[1],round(l,10));h<-pmin(domain[2],round(h,10));rows<-rows[l[rows]<=h[rows]]
  list(i=rows,lo=l[rows],hi=h[rows])
}
ref_table<-function(p,g,a,fr){
  data.frame(profile=p$profile,regime=g,lo=0,hi=0,inaccurate=a$inaccurate,evidence=a$evidence,
    participants=a$participants,applications=a$applications,intake=a$intake,screen_slots=a$screen_slots,hires=a$hires,retained=a$retained,flags=a$flags,
    false_flags=a$false_flags,inaccurate_hires=a$inaccurate_hires,applicant0=a$ap,firm=a$firm,welfare0=a$w,firm_regret=fr)
}
ref_which<-function(z,f){x<-z[f$i,,drop=FALSE];x$lo<-f$lo;x$hi<-f$hi;rownames(x)<-NULL;x}
# Discrete event sweep over alternating endpoint and open cells. A closed
# interval contributes +1 at its first endpoint and -1 just after its last.
grid_ref<-function(x){
  v<-sort(unique(x));i<-rep(seq_along(v),each=2);i<-i[-length(i)]
  data.frame(segment=seq_along(i),kind=ifelse(seq_along(i)%%2==1,"point","open"),lo=v[i],hi=v[i+(seq_along(i)%%2==0)])
}
sweep_ref<-function(z,grid){
  x<-grid$lo[grid$kind=="point"];start<-2*match(z$lo,x)-1;end<-2*match(z$hi,x);n<-nrow(grid)+1L
  check(!anyNA(start)&&!anyNA(end),"REF_EVENTS")
  cumsum(tabulate(start,n)-tabulate(end,n))[-n]
}
segment_ref<-function(eq,pl,domain){
  g<-grid_ref(c(domain,eq$lo,eq$hi,pl$lo,pl$hi))
  t<-sweep_ref(eq[eq$inaccurate==0,],g);i<-sweep_ref(eq[eq$inaccurate>0,],g);p<-sweep_ref(pl,g);pt<-sweep_ref(pl[pl$inaccurate==0,],g)
  check(all(p>0),"REF_PLANNER_COVERAGE")
  cbind(g,pure=t+i,truthful=t,inaccurate=i,no_pure=as.integer(t+i==0),truthful_only=as.integer(t>0&i==0),inaccurate_only=as.integer(i>0&t==0),
    coexist=as.integer(t>0&i>0),planner=p,planner_truthful=pt)
}
sample_ref<-function(all,deviations,domain,samples,eq,pl){
  z<-list()
  for(x in samples){
    # Directly enumerate every deviation at the chosen cost, rather than
    # infer sample membership from the interval output.
    ii<-which(all$firm_regret<=tol)
    for(k in seq_along(deviations)){
      g<-deviations[[k]]
      bad<-g$i[g$b+g$a*x>tol]
      ii<-setdiff(ii,bad)
    }
    W<-all$welfare0-all$evidence*x;best<-max(W);jj<-which(best-W<=tol)
    a<-all[ii,];b<-all[jj,]
    check(setequal(paste(a$profile,a$regime),paste(eq$profile[eq$lo<=x&eq$hi>=x],eq$regime[eq$lo<=x&eq$hi>=x])),"REF_DIRECT_SAMPLE_EQ")
    check(setequal(paste(b$profile,b$regime),paste(pl$profile[pl$lo<=x&pl$hi>=x],pl$regime[pl$lo<=x&pl$hi>=x])),"REF_DIRECT_SAMPLE_PLANNER")
    t<-sum(a$inaccurate==0);i<-sum(a$inaccurate>0)
    row<-c(cost=x,pure=t+i,truthful=t,inaccurate=i,no_pure=t+i==0,truthful_only=t>0&i==0,inaccurate_only=i>0&t==0,coexist=t>0&i>0,
      planner=nrow(b),planner_truthful=sum(b$inaccurate==0),planner_welfare=best)
    metrics<-list(inaccurate=a$inaccurate,hires=a$hires,retained=a$retained,applicant=a$applicant0-a$evidence*x,firm=a$firm,welfare=W[ii],gap=best-W[ii])
    for(k in names(metrics))row<-c(row,setNames(range0(metrics[[k]]),paste0(c("min_","max_"),k)))
    z[[length(z)+1]]<-as.data.frame(as.list(row))
  }
  bnd(z)
}
ref_block<-function(p,M,edge,zero,one,G,scope,domain,costs){
  ok<-if(scope=="all")rep(TRUE,nrow(M))else rowSums(M[,c(4,8),drop=FALSE])==0
  e<-edge[ok[edge$i]&ok[edge$j],]
  n<-nrow(M);reg<-sapply(zero,function(z)z$firm);best<-apply(reg,1,max)
  E<-F<-D<-list()
  pos<-which(ok);lookup<-integer(n);lookup[pos]<-seq_along(pos)
  for(k in seq_along(G)){
    a<-zero[[k]];b<-one[[k]]
    check(max(abs(a$firm-b$firm))<1e-10&&max(abs((a$w-b$w)-a$evidence))<1e-10,"REF_AFFINE_ACCOUNTING")
    g0<-a$u[cbind(e$j,e$to)]-a$u[cbind(e$i,e$from)];g1<-b$u[cbind(e$j,e$to)]-b$u[cbind(e$i,e$from)]
    s<-g1-g0;fr<-pmax(0,best-a$firm)
    z<-ref_table(p,G[k],a,fr)
    Q<-ref_clip(n,e$i,g0,s,domain,ok&fr<=tol)
    E[[k]]<-ref_which(z,Q);F[[k]]<-z[pos,]
    D[[k]]<-data.frame(i=lookup[e$i]+(k-1)*length(pos),b=g0,a=round(s))
  }
  eq<-bnd(E);all<-bnd(F)
  # Independently compress competitors by exact integer slope, selecting
  # highest intercept using sorted order. Then create all inequalities and
  # reuse the independent root intersection for the planner.
  ord<-order(all$evidence,-all$welfare0);ord<-ord[!duplicated(all$evidence[ord])]
  j<-rep(ord,each=nrow(all));i<-rep(seq_len(nrow(all)),times=length(ord))
  P<-ref_clip(nrow(all),i,all$welfare0[j]-all$welfare0[i],all$evidence[i]-all$evidence[j],domain,rep(TRUE,nrow(all)))
  pl<-ref_which(all,P)
  list(equilibria=eq,planner=pl,segments=segment_ref(eq,pl,domain),samples=sample_ref(all,D,domain,costs,eq,pl))
}
ref_robust<-function(eq,scenario,worlds,lambdas,domain){
  g<-grid_ref(c(domain,eq$lo,eq$hi));g$scenario<-scenario
  V<-matrix(0,nrow(g),6)
  for(w in worlds)for(l in lambdas){
    a<-eq[eq$world==w&eq$lambda==l,]
    E<-sweep_ref(a[a$inaccurate==0,],g);I<-sweep_ref(a[a$inaccurate>0,],g)
    V<-V+cbind(E+I>0,E>0,I>0,E>0&I==0,E+I==0,E>0&I>0)
  }
  g$conditions<-length(worlds)*length(lambdas)
  colnames(V)<-c("pure_conditions","truthful_conditions","inaccurate_conditions","truthful_only_conditions","no_pure_conditions","coexist_conditions")
  cbind(g,V)
}
ref_frontiers<-function(robust,domain){
  bnd(lapply(split(robust,robust$scenario),function(a){
    a<-a[order(a$segment),]
    pass<-a$truthful_only_conditions==a$conditions
    n<-sum(cumprod(as.integer(pass)));j<-n+1;fail<-j<=nrow(a)
    if(n==0){upper<-NA_real_;closed<-FALSE}else if(!fail){upper<-domain[2];closed<-TRUE}else{upper<-a$hi[n];closed<-a$kind[n]=="point"}
    length_open<-a$hi-a$lo
    data.frame(scenario=a$scenario[1],conditions=a$conditions[1],prefix_start=domain[1],prefix_end=upper,prefix_end_included=closed,
      first_failure_kind=if(fail)a$kind[j]else "none",first_failure_lo=if(fail)a$lo[j]else NA_real_,first_failure_hi=if(fail)a$hi[j]else NA_real_,
      truthful_only_span=sum(length_open*pass),truthful_exists_all_span=sum(length_open*(a$truthful_conditions==a$conditions)),
      inaccurate_possible_span=sum(length_open*(a$inaccurate_conditions>0)),no_pure_some_span=sum(length_open*(a$no_pure_conditions>0)))
  }))
}
ref_contrasts<-function(s){
  k<-c("scenario","lambda","scope","cost")
  baseline<-s[s$world=="baseline",];other<-s[s$world!="baseline",];i<-match(keys(other,k),keys(baseline,k))
  check(!anyNA(i),"REF_PAIR")
  b<-baseline[i,];a<-other
  both<-a$pure>0&b$pure>0
  b1<-as.integer(a$truthful_only)-as.integer(b$truthful_only)
  b2<-as.integer(a$inaccurate>0)-as.integer(b$inaccurate>0)
  b3<-as.integer(a$no_pure)-as.integer(b$no_pure)
  m<-data.frame(a[c("world","lambda","scope","cost")],market_pairs=1,truthful_only_added=b1>0,truthful_only_lost=b1<0,
    inaccurate_possible_removed=b2<0,inaccurate_possible_added=b2>0,no_pure_added=b3>0,no_pure_resolved=b3<0,both_pure=both,
    all_eq_welfare_better=ifelse(both,a$min_welfare>b$max_welfare+tol,FALSE),all_eq_welfare_worse=ifelse(both,a$max_welfare<b$min_welfare-tol,FALSE),
    planner_welfare_better=a$planner_welfare>b$planner_welfare+tol,planner_welfare_worse=a$planner_welfare<b$planner_welfare-tol)
  aggregate(m[-(1:4)],m[1:4],sum)
}
