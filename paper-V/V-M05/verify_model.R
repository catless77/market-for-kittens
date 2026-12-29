#!/usr/bin/env Rscript
# Independent direct-state recursive oracle. No count-state reuse, Python imports,
# or cache; every signal updates a posterior and explicit resources/time/skills.
options(warn=2)
args<-commandArgs(trailingOnly=TRUE);stopifnot(length(args)==1)
root<-args[[1]]
read<-function(file)read.csv(file.path(root,file),check.names=FALSE,stringsAsFactors=FALSE)
near<-function(a,b,tol=2e-9)stopifnot(length(a)==length(b),all(is.na(a)==is.na(b)),all(abs(a[!is.na(a)]-b[!is.na(b)])<=tol))
theta<-rbind(c(0,0),c(0,1),c(1,0),c(1,1))
ss<-c("REDIRECT","DIRECT_TECH","DIRECT_ADJ")
cc<-c("TRIAL","TRAIN","MENTOR","ADJ_TRAIN")
aa<-c(ss,cc)
resources<-c(TRIAL=1,TRAIN=2,MENTOR=3,ADJ_TRAIN=2)
direct<-c(TRIAL=.12,TRAIN=.30,MENTOR=.48,ADJ_TRAIN=.26)
share<-c(TRIAL=.10,TRAIN=.35,MENTOR=.40,ADJ_TRAIN=.30)
inc<-rbind(TRIAL=c(1,0),TRAIN=c(2,0),MENTOR=c(3,1),ADJ_TRAIN=c(0,2))
signal_d<-c(TRIAL=.50,TRAIN=.30,MENTOR=.60,ADJ_TRAIN=.40)
base<-list(p_T=.35,p_S=.45,w=.2,H=3,B=5,o=1.18,cost_scale=1,market=0,reliability=1,mentor_info=1,beta=.97,C=12)
pkeys<-names(base)
pars<-function(row)modifyList(base,as.list(row[intersect(pkeys,names(row))]))
prior<-function(p){
  u=p$p_T;v=p$p_S;z=u*v
  if(p$w>=0)z=(1-p$w)*z+p$w*min(u,v)
  else z=(1+p$w)*z+(-p$w)*max(0,u+v-1)
  b<-pmax(0,c(1-u-v+z,v-z,u-z,z));b/sum(b)
}
lk<-function(p,a,ni=FALSE){
  if(ni)return(rep(.5,4))
  d<-min(1,max(0,signal_d[[a]]*p$reliability*if(a=="MENTOR")p$mentor_info else 1))
  j<-if(a=="ADJ_TRAIN")2 else 1
  .5+(theta[,j]-.5)*d
}
cost<-function(p,a)p$cost_scale*(direct[[a]]+share[[a]]*p$o)
terminal<-function(p,b,k,t,a){
  if(a=="REDIRECT")return(0)
  if(a=="DIRECT_TECH"){
    j=1;pr=c(.18,.43);flow=c(.92,1.82);slope=.085;fee=.55;loss=.55
  }else{
    j=2;pr=c(.30,.52);flow=c(1.12,1.54);slope=.065;fee=.40;loss=.35
  }
  s<-theta[,j]+1
  probability<-pmin(1,pmax(0,pr[s]+slope*k[j]+p$market))
  A<-sum(p$beta^(0:(p$C-t-1)))
  sum(b*(probability*(flow[s]-p$o)*A-fee-(1-probability)*loss))
}
qfun<-function(p,b=prior(p),k=c(0,0),t=0,B=p$B,ni=FALSE,ban=character()){
  v<-c(REDIRECT=0)
  if(B>=1)for(a in ss[-1])v[a]<-terminal(p,b,k,t,a)
  if(t<p$H)for(a in setdiff(cc,ban)){
    if(B<resources[[a]])next
    z<-lk(p,a,ni);k2<-pmin(4,k+inc[a,])
    e<-0
    if(ni){
      e<-max(qfun(p,b,k2,t+1,B-resources[[a]],ni,ban))
    }else{
      for(y in c(TRUE,FALSE)){
        mass<-b*if(y)z else (1-z)
        m<-sum(mass)
        if(m>0)e<-e+m*max(qfun(p,mass/m,k2,t+1,B-resources[[a]],ni,ban))
      }
    }
    v[a]<- -cost(p,a)+p$beta*e
  }
  v
}
classify<-function(v){
  ops<-names(v)[max(v)-v<=1e-10]
  if(all(ops%in%cc))return("TRY")
  if(identical(ops,"REDIRECT"))return("REDIRECT")
  if(all(ops%in%ss[-1]))return("COMMIT")
  "MIXED"
}
# Full numeric guards + actual action availability on independent boundary grid.
w<-read("oracle-cases.csv")
for(i in seq_len(nrow(w))){
  r<-w[i,];p<-pars(r);q<-qfun(p)
  for(a in aa)near(if(a%in%names(q))unname(q[a]) else NA_real_,r[[paste0("Q_",a)]])
  near(max(q),r$value);stopifnot(classify(q)==r$classification)
  near(max(qfun(p,ni=TRUE)),r$no_info)
  near(max(qfun(p,ban="TRIAL")),r$no_trial)
  near(max(qfun(p,ban="MENTOR")),r$no_mentor)
}
cat("PASS direct-state oracle boundary/reference/witness cases:",nrow(w),"\n")
# All 4000 preregistered root rows independently reconstructed.
g<-read("scenario-grid.csv")
for(i in seq_len(nrow(g))){
  r<-g[i,];p<-pars(r);q<-qfun(p)
  st<-max(q[intersect(ss,names(q))]);tr<-max(q[intersect(cc,names(q))])
  near(max(q),r$adaptive);near(max(q)-st,r$gain_over_immediate);near(tr-st,r$first_action_margin)
  stopifnot(classify(q)==r$classification,r$best_action%in%names(q)[max(q)-q<=1e-10])
}
cat("PASS direct-state oracle full scenario grid:",nrow(g),"\n")
# Independent one-shot posterior branch method (not joint-positive formula).
one<-read("one-shot-grid.csv")
for(i in seq_len(nrow(one))){
  r<-one[i,];p=r$p
  now<-max(0,p*r$g-(1-p)*r$l);post<-0
  b<-c(p,1-p);z<-c(r$q_high,r$q_low)
  for(y in c(TRUE,FALSE)){
    m<-b*if(y)z else (1-z);s<-sum(m)
    if(s>0)post<-post+s*max(0,(m[1]*r$g-m[2]*r$l)/s)
  }
  evsi<-post-now;v=r$beta*post-r$cost
  near(evsi,r$gross_evsi);near(v,r$trial_value);near(v-now,r$net_advantage)
}
cat("PASS one-shot posterior witnesses/grid:",nrow(one),"\n")
# Independent grouping of scenario rows into robust categories and extrema.
checkmap<-function(m,cond=FALSE){
  for(i in seq_len(nrow(m))){
    r<-m[i,];x<-g[g$p_T==r$p_T & g$p_S==r$p_S & (if(cond) g$envelope=="broad" & g$o==r$o else g$envelope==r$envelope),]
    cats<-unique(x$classification);tag<-if(length(cats)==1 && cats%in%c("TRY","REDIRECT","COMMIT"))paste0("ROBUST_",cats) else "SENSITIVE"
    stopifnot(tag==r$robust_class,nrow(x)==r$n_scenarios)
    for(a in c("try","redirect","commit","mixed"))stopifnot(sum(x$classification==toupper(a))==r[[paste0(a,"_count")]])
    near(min(x$adaptive),r$min_value);near(max(x$adaptive),r$max_value)
    near(min(x$first_action_margin),r$min_try_margin);near(max(x$first_action_margin),r$max_try_margin)
    near(min(x$gain_over_immediate),r$min_gain_over_immediate);near(max(x$gain_over_immediate),r$max_gain_over_immediate)
  }
  cat("PASS robust grouping cells:",nrow(m),"\n")
}
checkmap(read("robust-map.csv"));checkmap(read("conditional-outside-map.csv"),TRUE)
# Commitment/trial/adaptive policy under a possibly incorrect assumed model:
# true and assumed beliefs updated separately, same observed y.
policyvalue<-function(p,name,b=prior(p),b0=prior(base),k=c(0,0),t=0,B=p$B){
  if(name%in%c("redirect","direct_tech","direct_adj")){
    a<-toupper(name);return(terminal(p,b,k,t,a))
  }
  if(name=="central_one_trial"){
    if(t==0)a<-"TRIAL"
    else{
      q<-qfun(base,b0,k,t,B)
      sq<-q[intersect(ss,names(q))];a<-names(sq)[which.max(sq)]
    }
  }else{
    ni<-name=="central_no_info"
    q<-qfun(base,b0,k,t,B,ni=ni);a<-names(q)[which.max(q)]
  }
  if(a%in%ss){stopifnot(a=="REDIRECT"||B>=1);return(terminal(p,b,k,t,a))}
  stopifnot(t<p$H,B>=resources[[a]])
  e<-0;z=lk(p,a);z0=lk(base,a,ni=name=="central_no_info")
  for(y in c(TRUE,FALSE)){
    m<-b*if(y)z else (1-z);prob<-sum(m)
    m0<-b0*if(y)z0 else (1-z0)
    if(prob>0){stopifnot(sum(m0)>0);e<-e+prob*policyvalue(p,name,m/prob,m0/sum(m0),pmin(4,k+inc[a,]),t+1,B-resources[[a]])}
  }
  -cost(p,a)+p$beta*e
}
st<-read("policy-stress.csv")
for(i in seq_len(nrow(st))){
  r<-st[i,];p<-pars(r);value<-policyvalue(p,r$policy);opt<-max(qfun(p))
  near(value,r$value);near(opt,r$oracle);near(max(0,opt-value),r$regret)
}
cat("PASS independently evaluated misspecified policies:",nrow(st),"\n")
ssum<-read("policy-stress-summary.csv")
for(i in seq_len(nrow(ssum))){
  r<-ssum[i,];z<-st[st$policy==r$policy,]
  stopifnot(nrow(z)==r$n_scenarios);near(max(z$regret),r$max_regret);near(mean(z$regret),r$mean_regret)
  near(min(z$value),r$worst_value);near(mean(z$value),r$mean_value)
}
cat("PASS policy regret summary and all comparison calculations\n")
for(file in c("horizon-budget.csv","one-at-a-time.csv")){
  tbl<-read(file)
  for(i in seq_len(nrow(tbl))){
    r<-tbl[i,];p<-pars(r);q<-qfun(p)
    near(max(q),r$adaptive);near(max(q[intersect(ss,names(q))]),r$best_immediate)
    near(max(qfun(p,ni=TRUE)),r$no_info)
    near(max(q)-max(qfun(p,ni=TRUE)),r$adaptive_premium)
    near(max(q)-max(qfun(p,ban="TRIAL")),r$option_value_trial)
    near(max(q)-max(qfun(p,ban="MENTOR")),r$option_value_mentor)
    if("TRIAL"%in%names(q)){
      z<-lk(p,"TRIAL");b<-prior(p);v<-0
      for(y in c(TRUE,FALSE)){
        mass<-b*if(y)z else (1-z);pr<-sum(mass)
        if(pr>0){
          v<-v+pr*max(qfun(p,mass/pr,c(1,0),1,p$B-1,ban=cc))
        }
      }
      near(-cost(p,"TRIAL")+p$beta*v,r$one_trial_stop)
    }else stopifnot(is.na(r$one_trial_stop),is.na(r$first_action_margin)||any(cc%in%names(q)))
  }
  cat("PASS independent supplementary contrasts:",file,nrow(tbl),"\n")
}
# Reference policy helper uses 'base' as assumed model in its closure.
# Substitute predetermined secondary witness model; actual scenario contains identical
# prior but independently varied cost/market/outside/reliability.
saved_base<-base
base<-pars(read("witness-stress-assumed.csv")[1,])
wt<-read("witness-policy-stress.csv")
for(i in seq_len(nrow(wt))){
  r<-wt[i,];p<-pars(r);name<-sub("^witness_","central_",r$policy)
  v<-policyvalue(p,name);opt<-max(qfun(p))
  near(v,r$value);near(opt,r$oracle);near(max(0,opt-v),r$regret)
}
for(i in seq_len(nrow(wsum<-read("witness-policy-stress-summary.csv")))){
  r<-wsum[i,];z<-wt[wt$policy==r$policy,]
  stopifnot(nrow(z)==r$n_scenarios);near(max(z$regret),r$max_regret);near(mean(z$regret),r$mean_regret)
  near(min(z$value),r$worst_value);near(mean(z$value),r$mean_value)
}
base<-saved_base
cat("PASS secondary contingent-policy stress:",nrow(wt),"\n")
