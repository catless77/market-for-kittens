# M10: conditional dynamic expected-cohort model; no empirical calibration or individual classification.
M10_MARK<-"CONDITIONAL_FINITE_FEEDBACK_NOT_EMPIRICAL_OR_CAUSAL"
M10_AXES<-c("peer","pressure","participation","facilitation","integrity","quality","outside")
M10_POL<-c("legacy","adaptive","skills")
M10_SIDES<-c("actual_low","actual_high","truth_low","truth_high")
M10_STATE<-c("a","o","trust","audit","test","vacancy")
M10_MET<-c("applicants","novice_pool","outside_pool","mentored_pool","declared_high","false_applicants","inflation","screened","verified","flags","high_verified","high_flags","interviewed","passed","hires","retained","fail","discovery_sep","false_hires","outside_hires","outside_retained","novice_hires","novice_retained","novice_rate","novice_access","mentored_hires","mentored_retained","wages","product","review_cost","audit_cost","test_cost","hire_cost","separation_cost","nonwage_cost","employer_surplus","fixed_net","post","delivery","royalty","mentor_contribution","mentee_cash","outside_wages","resource_balance")
M10_EFFECT<-c("a_end","inflation","novice_access","novice_retained","employer_surplus","nonwage_cost","retained","mentor_contribution","basin_gap","inflation_gap","novice_loss","employer_loss","cost_excess","resource_gain")
M10_SENS<-c("a_end","inflation","novice_access","employer_surplus","nonwage_cost","basin_gap","novice_loss","employer_loss","cost_excess")
m10_assert<-function(ok,msg)if(!isTRUE(ok))stop("M10 invariant: ",msg,call.=FALSE)
m10_eq<-m9_near
m10_key<-m6_key
m10_config<-function(root="."){
  read<-function(n)m9_read(file.path(root,"config",paste0("m10-",n,".csv")))
  f<-read("factors");p<-read("policies");c<-read("constants");s<-read("stress")
  m10_assert(identical(unique(f$factor),M10_AXES)&&!anyNA(f)&&!anyDuplicated(m10_key(f,c("factor","level","parameter")))&&all(is.finite(f$value)),"factor registry")
  schema<-list(peer="peer",pressure="pressure",participation="entry_rate",facilitation="fac",integrity="c1",quality=c("qC1","qC0"),outside="out_ratio")
  m10_assert(all(vapply(M10_AXES,function(k)identical(unique(f$parameter[f$factor==k]),schema[[k]]),logical(1))),"factor parameter schema")
  lev<-lapply(M10_AXES,function(k)unique(f$level[f$factor==k]));names(lev)<-M10_AXES
  m10_assert(all(lengths(lev)==2)&&all(vapply(M10_AXES,function(k){x<-split(f$parameter[f$factor==k],f$level[f$factor==k]);identical(x[[1]],x[[2]])},logical(1))),"factor level coverage")
  m10_assert(identical(p$policy,M10_POL)&&!anyNA(p)&&all(p$audit_floor>=0&p$audit_floor<=p$audit_cap&p$audit_cap<=1&p$test_floor>=0&p$test_floor<=p$test_cap&p$test_cap<=1&p$response>=0&p$cred_weight>=0),"policy domain")
  con<-setNames(c$value,c$parameter)
  want<-c(horizon=80,stress_horizon=120,window=10,tol=1e-5,gap=.1,a_low=.02,a_high=.98,o_init=.9,trust_init=.8,bias=-1.5,a_rate=.35,entry_bias=1,entry_beta=12,opp_ref=.25,deterrence=4,trust_rate=.35,policy_rate=.3,test_multiplier=1,pulse_first=21,pulse_last=40,chunk=480)
  m10_assert(identical(names(con),names(want))&&identical(as.numeric(con),as.numeric(want)),"frozen constant registry")
  m10_assert(!anyNA(s)&&!anyDuplicated(m10_key(s,c("context","parameter")))&&identical(unique(s$context),c("base","no_support","no_adoption_response","no_peer","no_pressure","no_exit","low_knowledge","low_delivery","reverse_quality","small_outside","strong_verification","weak_verification","no_reopening","no_discovery","costly_screening","slow_adaptation")),"structural stress registry")
  list(factors=f,policies=p,constants=as.list(con),stress=s,levels=lev)
}
m10_catalog<-function(ad,cfg){
  base<-c(peer="strong",pressure="strong",participation="adaptive",facilitation="universal",integrity="high",quality="equal",outside="moderate")
  g<-expand.grid(c(cfg$levels,list(policy=M10_POL)),KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE)
  columns<-c(M10_AXES,"policy")
  make<-function(n,ctx,policy){d<-as.data.frame(matrix(rep(base,each=length(ctx)),nrow=length(ctx),dimnames=list(NULL,M10_AXES)),stringsAsFactors=FALSE);d$policy<-policy;data.frame(design=n,context=ctx,d,stringsAsFactors=FALSE)}
  cat<-rbind(data.frame(design="core",context=sprintf("core%03d",seq_len(nrow(g))),g),make("sweep",c("baseline_adaptive","baseline_skills"),c("adaptive","skills")),make("stress",unique(cfg$stress$context),"adaptive"),make("pulse","temporary_skills","adaptive"))
  cat$context_id<-seq_len(nrow(cat));m10_assert(nrow(g)==384L,"complete factorial")
  pp<-ad$catalog$parameters[rep(which(ad$catalog$contexts$context=="p01"),nrow(cat)),,drop=FALSE];rownames(pp)<-NULL
  co<-cfg$constants
  for(k in M10_AXES){v<-cfg$factors[cfg$factors$factor==k,];for(param in unique(v$parameter)){z<-v[v$parameter==param,];pp[[param]]<-z$value[match(cat[[k]],z$level)]}}
  for(k in c("a_rate","policy_rate"))pp[[k]]<-co[[k]]
  for(k in setdiff(names(cfg$policies),c("policy","meaning")))pp[[k]]<-cfg$policies[[k]][match(cat$policy,cfg$policies$policy)]
  pp$horizon<-ifelse(cat$design%in%c("stress","pulse"),co$stress_horizon,co$horizon);pp$pulse<-as.integer(cat$design=="pulse")
  for(i in seq_len(nrow(cfg$stress))){z<-cfg$stress[i,];if(z$parameter=="none")next;m10_assert(z$parameter%in%names(pp),"stress override name");pp[cat$design=="stress"&cat$context==z$context,z$parameter]<-z$value}
  prob<-c("fac","c0","c1","kB","qC0","qC1","lC0","lC1","entry_rate","a_rate","policy_rate","verify_sens","verify_fp","reopen","post_detect","audit_floor","audit_cap","test_floor","test_cap")
  m10_assert(!anyNA(pp)&&all(is.finite(as.matrix(pp)))&&all(as.matrix(pp)>=0)&&all(as.matrix(pp[prob])<=1)&&all(pp$out_ratio>0)&all(pp$reopen<1),"parameter domain and contracting vacancy bound")
  list(contexts=cat,parameters=pp)
}
m10_admit<-function(root=".",m5="results-m5"){
  ad<-m9_admit(root,m5);cfg<-m10_config(root);ct<-m10_catalog(ad,cfg);w<-ad$worlds
  blocks<-lapply(c("core","sweep","stress","pulse"),function(n){
    ww<-if(n=="sweep")w$world else if(n=="core")w$world[w$cell%in%c(1,48,96)&w$seed==270501] else w$world[w$cell%in%c(1,48,96,101,103,109)&w$seed==270501]
    d<-expand.grid(world=ww,context_id=ct$contexts$context_id[ct$contexts$design==n],KEEP.OUT.ATTRS=FALSE);d$design<-n;d
  })
  d<-do.call(rbind,blocks);d$scenario<-seq_len(nrow(d));d$market<-w$market[d$world]
  m10_assert(identical(as.integer(table(factor(d$design,levels=c("core","sweep","stress","pulse")))),c(11520L,12720L,960L,60L))&&!anyDuplicated(m10_key(d,c("world","context_id"))),"exact scenario design coverage")
  list(up=ad,cfg=cfg,catalog=ct,scenarios=d)
}
# Maximum-adoption population from unchanged M9, then partition only binary inexperienced support group.
m10_prepare<-function(w,p,c9){
  n<-nrow(w);s<-m9_states();p$adopt<-1
  pop<-m9_population(w,p,c9,s);m0<-pop$m;delta<-m0*0
  ff<-which(s$Fstar==1);for(j in ff){k<-which(s$group==s$group[j]&s$experience==s$experience[j]&s$skill==s$skill[j]&s$Fstar==0)
    x<-m0[,j];m0[,k]<-m0[,k]+x;m0[,j]<-0
    if(s$experience[j]==0){delta[,k]<-delta[,k]-x;delta[,j]<-delta[,j]+x}
  }
  novice<-s$group=="O"&s$experience==0
  fixed<-pop$share*w$F;hidden<-fixed*m9_mat(n,c(0,0,1,1))*p$hidden
  net<-rowSums(fixed+hidden-fixed*(1-pop$L)*p$recover-hidden*p$recover)/w$salary
  delivery<-rowSums(pop$share*w$D*pop$L*(p$cost_base+pop$Q*p$cost_gain))/w$salary
  m10_assert(all(m0>=0)&&m10_eq(rowSums(delta),rep(0,n))&&all(net>=0&delivery>=0),"latent partition and fixed costs")
  list(s=s,m0=m0,delta=delta,novice=novice,novice_potential=rowSums(m0[,novice,drop=FALSE]),net=net,delivery=delivery,basevac=w$vac*p$vac_scale,
    due=ifelse(is.na(w$due),0,w$due/w$salary),q=w$q,royalty=w$royalty)
}
m10_initial<-function(z,p,high,c){
  n<-nrow(p);cbind(a=ifelse(high,c$a_high,c$a_low),o=rep(c$o_init,n),trust=rep(c$trust_init,n),audit=p$audit_floor,test=p$test_floor,vacancy=z$basevac)
}
m10_ratio<-function(n,d){n/ifelse(d>0,d,1)}
m10_policy<-function(p,t,c,pol){
  on<-p$pulse==1&t>=c$pulse_first&t<=c$pulse_last
  if(any(on)){j<-pol[pol$policy=="skills",];for(k in setdiff(names(j),c("policy","meaning")))p[[k]][on]<-j[[k]]}
  p
}
m10_step<-function(x,z,p,c,t,truth,pol,checks=TRUE){
  n<-nrow(x);s<-z$s;pp<-m10_policy(p,t,c,pol)
  active<-x[,"vacancy"]>0
  m<-z$m0+z$delta*(x[,"a"]*as.numeric(!truth));m[,z$novice]<-m[,z$novice,drop=FALSE]*x[,"o"]
  ff<-s$Fstar==1;hi<-s$experience==1|ff;sk<-s$skill==1;o<-s$group=="O";nov<-z$novice
  sumc<-function(a,i)rowSums(a[,i,drop=FALSE])
  pool<-rowSums(m);op<-sumc(m,o);np<-sumc(m,nov);mp<-sumc(m,!o)
  high<-sumc(m,hi);false<-sumc(m,ff)
  screened<-m*active;verified<-screened*x[,"audit"];flags<-verified*m9_mat(n,as.numeric(ff))*pp$verify_sens+verified*m9_mat(n,as.numeric(!ff))*pp$verify_fp
  elig<-screened-flags
  inter<-m9_interviews(elig,hi,x[,"vacancy"]*pp$interview_slots,x[,"trust"],pp$cred_weight)
  # M9 weak/strong technical assessment endpoints; intensity increases assessment cost.
  passhi<-.75+.15*x[,"test"];passlo<-.5-.35*x[,"test"]
  passed<-inter*(m9_mat(n,as.numeric(sk))*passhi+m9_mat(n,as.numeric(!sk))*passlo)
  pas<-rowSums(passed);hire<-passed*pmin(1,x[,"vacancy"]/ifelse(pas>0,pas,1));h<-rowSums(hire)
  fail<-hire*(1-m9_mat(n,as.numeric(sk))*pp$ret_hi-m9_mat(n,as.numeric(!sk))*pp$ret_lo)
  sep<-(hire-fail)*m9_mat(n,as.numeric(ff))*pp$post_detect*.5;ret<-hire-fail-sep
  rt<-rowSums(ret);bad<-rowSums(fail+sep);nr<-sumc(ret,nov)
  months<-ret*pp$tenure_ret+(fail+sep)*pp$tenure_sep
  wage<-rowSums(months);prod<-rowSums(months*(m9_mat(n,as.numeric(sk))*pp$prod_hi+m9_mat(n,as.numeric(!sk))*pp$prod_lo))
  scr<-rowSums(screened);ver<-rowSums(verified);iv<-rowSums(inter);vf<-sumc(verified,hi);hf<-sumc(flags,hi)
  reviewcost<-scr*pp$screen_c;acost<-ver*pp$verify_c;tcost<-iv*pp$test_c*(1+c$test_multiplier*x[,"test"]);hcost<-h*pp$hire_c;scost<-bad*pp$separate_c
  cost<-reviewcost+acost+tcost+hcost+scost
  mh<-sumc(hire,!o);mr<-sumc(ret,!o);ow<-sumc(months,o)
  post<-(mr+(mh-mr)*pp$post_fail)*z$due*z$q
  royalty<-(z$net+post)*z$royalty;contrib<-z$net+post-royalty-z$delivery;learner<-wage-ow-z$net-post
  rate<-m10_ratio(nr,np);access<-m10_ratio(nr,z$novice_potential)
  fshare<-m10_ratio(hf,vf)
  # Public signal uses aggregate declared-high share, not privileged true prevalence.
  target_a<-plogis(c$bias+pp$peer*(m10_ratio(high,pool)-.5)+pp$pressure*(c$opp_ref-rate)-c$deterrence*fshare)
  target_o<-plogis(c$entry_bias+c$entry_beta*(rate-c$opp_ref))
  nt<-m9_trust(x[,"trust"],vf,hf,rep(c$trust_rate,n))
  response<-pmin(1,pp$response*(1-nt+m10_ratio(bad,h)))
  target_v<-pp$audit_floor+(pp$audit_cap-pp$audit_floor)*response
  target_s<-pp$test_floor+(pp$test_cap-pp$test_floor)*response
  nx<-cbind(a=(1-pp$a_rate)*x[,"a"]+pp$a_rate*target_a,o=(1-pp$entry_rate)*x[,"o"]+pp$entry_rate*target_o,
    trust=nt,audit=(1-pp$policy_rate)*x[,"audit"]+pp$policy_rate*target_v,test=(1-pp$policy_rate)*x[,"test"]+pp$policy_rate*target_s,
    vacancy=z$basevac+pp$reopen*bad)
  nx[!active,]<-x[!active,,drop=FALSE]
  v<-cbind(applicants=pool,novice_pool=np,outside_pool=op,mentored_pool=mp,declared_high=high,false_applicants=false,inflation=m10_ratio(false,pool),screened=scr,verified=ver,flags=rowSums(flags),high_verified=vf,high_flags=hf,interviewed=iv,passed=pas,hires=h,retained=rt,fail=rowSums(fail),discovery_sep=rowSums(sep),false_hires=sumc(hire,ff),outside_hires=sumc(hire,o),outside_retained=sumc(ret,o),novice_hires=sumc(hire,nov),novice_retained=nr,novice_rate=rate,novice_access=access,mentored_hires=mh,mentored_retained=mr,wages=wage,product=prod,review_cost=reviewcost,audit_cost=acost,test_cost=tcost,hire_cost=hcost,separation_cost=scost,nonwage_cost=cost,employer_surplus=prod-wage-cost,fixed_net=z$net,post=post,delivery=z$delivery,royalty=royalty,mentor_contribution=contrib,mentee_cash=learner,outside_wages=ow,resource_balance=prod-cost-z$delivery)
  if(checks){
    eps<-1e-8
    m10_assert(identical(colnames(v),M10_MET)&&all(is.finite(v))&&all(is.finite(nx))&&all(nx[,1:5]>=-eps&nx[,1:5]<=1+eps)&&all(nx[,6]>=0),"finite state and output domain")
    m10_assert(all(m>=-eps&flags>=-eps&flags<=verified+eps&inter>=-eps&inter<=elig+eps&passed>=-eps&passed<=inter+eps&hire>=-eps&hire<=passed+eps&ret>=-eps&ret<=hire+eps)&&all(h<=x[,"vacancy"]+eps&iv<=x[,"vacancy"]*pp$interview_slots+eps),"physical flow bounds")
    m10_assert(m10_eq(pool,op+mp)&&m10_eq(h,rt+bad)&&m10_eq(h,sumc(hire,o)+mh)&&m10_eq(rt,sumc(ret,o)+mr)&&all(nr<=np+eps&np<=z$novice_potential+eps&post>=0&post<=mh*z$due+eps),"conservation and collection")
    m10_assert(m10_eq(v[,"resource_balance"],v[,"employer_surplus"]+learner+ow+contrib+royalty),"transfer cancellation")
    m10_assert(all(v[truth,c("false_applicants","false_hires","discovery_sep")]==0)&&all(v[!active,c("screened","verified","interviewed","hires","nonwage_cost","post")]==0)&&m10_eq(nx[!active,],x[!active,]),"truth and zero capacity")
  }
  list(x=nx,v=v)
}
m10_sim<-function(w,p,high,truth,c,c9,pol,trace=FALSE){
  z<-m10_prepare(w,p,c9);x<-m10_initial(z,p,high,c);start<-x
  h<-unique(p$horizon);m10_assert(length(h)==1,"common horizon")
  n<-nrow(p);late<-total<-matrix(0,n,length(M10_MET),dimnames=list(NULL,M10_MET));drift<-rep(0,n);rows<-list();scale<-pmax(1,z$basevac)
  for(t in seq_len(h)){
    r<-m10_step(x,z,p,c,t,truth,pol);v<-r$v;nx<-r$x;total<-total+v
    if(t>h-c$window){late<-late+v;d<-abs(nx-x);d[,6]<-d[,6]/scale;drift<-pmax(drift,apply(d,1,max))}
    if(trace)rows[[t]]<-data.frame(wave=t,x,setNames(as.data.frame(nx),paste0("next_",M10_STATE)),v)
    x<-nx
  }
  list(start=start,end=x,late=late/c$window,mean=total/h,drift=drift,trace=if(trace)do.call(rbind,rows)else NULL)
}
m10_evaluate<-function(a,d=a$scenarios){
  n<-nrow(d);c<-a$cfg$constants;pol<-a$cfg$policies
  arrays<-list(start=array(NA_real_,c(n,4,6),dimnames=list(NULL,M10_SIDES,M10_STATE)),end=array(NA_real_,c(n,4,6),dimnames=list(NULL,M10_SIDES,M10_STATE)),
    late=array(NA_real_,c(n,4,length(M10_MET)),dimnames=list(NULL,M10_SIDES,M10_MET)),mean=array(NA_real_,c(n,4,length(M10_MET)),dimnames=list(NULL,M10_SIDES,M10_MET)),drift=matrix(NA_real_,n,4,dimnames=list(NULL,M10_SIDES)))
  for(des in unique(d$design)){
    ii<-which(d$design==des);chunks<-split(ii,ceiling(seq_along(ii)/c$chunk))
    for(i in chunks){
      v<-rep(i,4);j<-rep(1:4,each=length(i));p<-a$catalog$parameters[d$context_id[v],,drop=FALSE];w<-a$up$worlds[d$world[v],,drop=FALSE]
      r<-m10_sim(w,p,j%%2==0,j>=3,c,a$up$cfg$constants,pol)
      for(k in 1:4){ix<-which(j==k);for(nm in c("start","end","late","mean"))arrays[[nm]][i,k,]<-r[[nm]][ix,,drop=FALSE];arrays$drift[i,k]<-r$drift[ix]}
      z<-which(a$catalog$parameters$fac[d$context_id[i]]==0)
      for(k in c("start","end","late","mean"))m10_assert(m10_eq(arrays[[k]][i[z],1,],arrays[[k]][i[z],3,])&&m10_eq(arrays[[k]][i[z],2,],arrays[[k]][i[z],4,]),"zero facilitation paired identity")
    }
    cat("M10 completed",des,length(ii),"setting-worlds\n");flush.console()
  }
  arrays
}
m10_effects<-function(a,x){
  h<-x$late;hi<-function(k)h[,2,k];lo<-function(k)h[,1,k];th<-function(k)h[,4,k]
  cbind(a_end=x$end[,2,"a"],inflation=hi("inflation"),novice_access=hi("novice_access"),novice_retained=hi("novice_retained"),employer_surplus=hi("employer_surplus"),nonwage_cost=hi("nonwage_cost"),retained=hi("retained"),mentor_contribution=hi("mentor_contribution"),
    basin_gap=x$end[,2,"a"]-x$end[,1,"a"],inflation_gap=hi("inflation")-lo("inflation"),novice_loss=th("novice_retained")-hi("novice_retained"),employer_loss=th("employer_surplus")-hi("employer_surplus"),cost_excess=hi("nonwage_cost")-th("nonwage_cost"),resource_gain=hi("resource_balance")-th("resource_balance"))
}
m10_equilibria<-function(a,d,x,e){
  tol<-a$cfg$constants$tol
  active<-a$up$worlds$vac[d$world]>0
  endogenous<-a$catalog$parameters$a_rate[d$context_id]>0
  stable<-x$drift<=tol
  data.frame(scenario=d$scenario,active_market=active,endogenous_propensity=endogenous,stationary_low=stable[,1],stationary_high=stable[,2],stationary_truth_low=stable[,3],stationary_truth_high=stable[,4],
    propensity_gap=e[,"basin_gap"],inflation_gap=e[,"inflation_gap"],distinct=active&endogenous&stable[,1]&stable[,2]&abs(e[,"basin_gap"])>=a$cfg$constants$gap&abs(e[,"inflation_gap"])>=.01,interpretation=M10_MARK)
}
m10_hulls<-function(a,d,e,q){
  ct<-a$catalog$contexts;ctx<-ct$context[d$context_id];ctx[d$design=="core"]<-ct$policy[d$context_id[d$design=="core"]]
  g<-data.frame(design=d$design,context=ctx,market=d$market);g2<-rbind(g,transform(g,market="ALL_SPECIALTIES"))
  groups<-split(rep(seq_len(nrow(d)),2),m10_key(g2,names(g)))
  do.call(rbind,lapply(groups,function(i){r<-g[i[1],];if(length(unique(d$market[i]))>1)r$market<-"ALL_SPECIALTIES"
    do.call(rbind,lapply(colnames(e),function(k)cbind(r,metric=k,m9_hull(e[i,k],d$scenario[i]),distinct=sum(q$distinct[i]),stationary_pairs=sum(q$active_market[i]&q$stationary_low[i]&q$stationary_high[i]),interpretation=M10_MARK)))
  }))
}
m10_sensitivity<-function(a,d,e){
  ct<-a$catalog$contexts;w<-a$up$worlds;rows<-list()
  for(m in sort(unique(d$market),method="radix")){
    i<-which(d$design=="core"&d$market==m);lev<-data.frame(M5_cell=w$cell[d$world[i]],ct[d$context_id[i],c(M10_AXES,"policy")])
    rows[[length(rows)+1]]<-cbind(design="core",context="ALL",market=m,m9_indices(e[i,M10_SENS,drop=FALSE],lev))
    for(k in c("baseline_adaptive","baseline_skills")){
      i<-which(d$market==m&ct$context[d$context_id]==k&w$scope[d$world]=="main")
      lev<-a$up$grids$main[match(w$cell[d$world[i]],a$up$grids$main$cell),M6_M5_AXES];lev$seed<-w$seed[d$world[i]]
      rows[[length(rows)+1]]<-cbind(design="sweep",context=k,market=m,m9_indices(e[i,M10_SENS,drop=FALSE],lev))
    }
  };do.call(rbind,rows)
}
m10_stress<-function(a,d,e,q){
  ctx<-a$catalog$contexts$context[d$context_id];base<-which(d$design=="stress"&ctx=="base")
  i<-which(d$design%in%c("stress","pulse"));b<-base[match(d$world[i],d$world[base])];m10_assert(!anyNA(b),"stress pair coverage")
  data.frame(scenario=d$scenario[i],base=d$scenario[b],context=ctx[i],market=d$market[i],e[i,,drop=FALSE]-e[b,,drop=FALSE],
    persistent_pulse=d$design[i]=="pulse"&q$active_market[i]&q$endogenous_propensity[i]&q$stationary_high[i]&q$stationary_high[b]&abs(e[i,"a_end"]-e[b,"a_end"])>=a$cfg$constants$gap&abs(e[i,"inflation"]-e[b,"inflation"])>=.01,interpretation=M10_MARK)
}
m10_policy_regret<-function(a,d,e){
  ct<-a$catalog$contexts;rows<-list();obj<-c("employer_surplus","novice_retained","retained")
  # matched on exact world, all non-policy factor levels within each domain.
  for(des in c("core","sweep")){
    i<-which(d$design==des);pol<-ct$policy[d$context_id[i]]
    k<-data.frame(world=d$world[i],ct[d$context_id[i],M10_AXES]);key<-m10_key(k,names(k))
    p<-unique(pol);ids<-sapply(p,function(z){j<-which(pol==z);i[j[match(unique(key),key[j])]]});colnames(ids)<-p
    m10_assert(!anyNA(ids)&&!anyDuplicated(ids),"matched policy bank")
    for(m in c(sort(unique(d$market),method="radix"),"ALL_SPECIALTIES")){
      ix<-if(m=="ALL_SPECIALTIES")seq_len(nrow(ids))else which(d$market[ids[,1]]==m);j<-ids[ix,,drop=FALSE]
      for(o in obj){v<-matrix(e[j,o],nrow(j),ncol(j));best<-apply(v,1,max)
        for(k in seq_along(p)){loss<-best-v[,k];rows[[length(rows)+1]]<-data.frame(design=des,market=m,policy=p[k],objective=o,records=nrow(j),max_regret=max(loss),witness=j[which.max(loss),k],minimum=min(v[,k]),interpretation=M10_MARK)}
      }
    }
  };do.call(rbind,rows)
}
m10_trace_ids<-function(a,d,e,q,st){
  i<-which(d$design=="sweep"&a$catalog$contexts$context[d$context_id]=="baseline_adaptive")
  sel<-c(1L,i[1],which(d$design=="stress"&a$catalog$contexts$context[d$context_id]=="no_support")[1],which(d$design=="pulse")[1],which(a$up$worlds$vac[d$world]==0)[1],
    i[which.max(e[i,"novice_loss"])],i[which.min(e[i,"novice_loss"])],i[which.max(e[i,"employer_loss"])],i[which.min(e[i,"employer_loss"])],which.max(abs(e[,"basin_gap"])),which.max(abs(e[,"inflation_gap"])),which.max(e[,"cost_excess"]))
  if(any(q$distinct)){j<-which(q$distinct);sel<-c(sel,j[1],j[which.max(abs(e[j,"inflation_gap"]))])};if(any(st$persistent_pulse))sel<-c(sel,st$scenario[which(st$persistent_pulse)[1]],st$base[which(st$persistent_pulse)[1]])
  sort(unique(sel[!is.na(sel)]))
}
m10_jacobian<-function(a,w,p,x,truth){
  z<-m10_prepare(w,p,a$up$cfg$constants);c<-a$cfg$constants
  f<-function(y)m10_step(y,z,p,c,p$horizon+1,truth,a$cfg$policies)$x
  y<-f(x);j<-matrix(0,6,6)
  for(k in 1:6){lo<-x;hi<-x;h<-1e-5*pmax(1,abs(x[1,k]));lo[1,k]<-max(0,x[1,k]-h);hi[1,k]<-if(k<=5)min(1,x[1,k]+h)else x[1,k]+h
    j[,k]<-as.numeric(f(hi)-f(lo))/(hi[1,k]-lo[1,k])}
  data.frame(residual=max(abs(y-x)/c(rep(1,5),max(1,z$basevac))),spectral_radius=max(Mod(eigen(j,only.values=TRUE)$values)),boundary=any(x[,1:5]<1e-5|x[,1:5]>1-1e-5)|x[,"vacancy"]<1e-5,interpretation="finite_difference_diagnostic_not_proof")
}
m10_write<-function(root=".",m5="results-m5",out="results-m10"){
  a<-m10_admit(root,m5);d<-a$scenarios;m10_assert(!dir.exists(out)||!length(list.files(out,all.files=TRUE,no..=TRUE)),"output destination must be empty")
  dir.create(out,recursive=TRUE,showWarnings=FALSE);x<-m10_evaluate(a);m10_publish(a,x,out,root)
}
m10_publish<-function(a,x,out,root="."){
  d<-a$scenarios;e<-m10_effects(a,x);q<-m10_equilibria(a,d,x,e);st<-m10_stress(a,d,e,q)
  wr<-function(v,n)write.csv(v,file.path(out,paste0(n,".csv")),row.names=FALSE,na="")
  wr(d,"scenarios");wr(a$up$worlds,"worlds");wr(a$up$receipt,"m5_input_receipt");wr(a$catalog$contexts,"contexts");wr(a$catalog$parameters,"parameters");wr(a$up$grids$main,"m5_factorial_grid");wr(a$up$grids$stress,"m5_stress_grid")
  for(k in c("factors","policies","stress"))wr(a$cfg[[k]],paste0("m10-",k))
  wr(m9_read(file.path(root,"config/m10-constants.csv")),"m10-constants");wr(m9_read(file.path(root,"data/m10-evidence.csv")),"m10-evidence")
  wr(data.frame(scenario=d$scenario,e),"effects");wr(q,"equilibria");wr(m10_hulls(a,d,e,q),"hulls");wr(m10_sensitivity(a,d,e),"sensitivity");wr(st,"stress_pairs");wr(m10_policy_regret(a,d,e),"policy_regret");saveRDS(x,file.path(out,"trajectories.rds"))
  ids<-m10_trace_ids(a,d,e,q,st);tr<-jj<-list()
  for(i in ids){
    w<-a$up$worlds[d$world[i],,drop=FALSE];p<-a$catalog$parameters[d$context_id[i],,drop=FALSE]
    for(k in 1:4){
      r<-m10_sim(w,p,k%%2==0,k>=3,a$cfg$constants,a$up$cfg$constants,a$cfg$policies,TRUE)
      m10_assert(m10_eq(r$end,x$end[i,k,])&&m10_eq(r$late,x$late[i,k,])&&m10_eq(r$mean,x$mean[i,k,])&&m10_eq(r$drift,x$drift[i,k]),"trace to complete bank")
      tr[[length(tr)+1]]<-data.frame(scenario=i,side=M10_SIDES[k],r$trace)
      if(w$vac>0)jj[[length(jj)+1]]<-cbind(scenario=i,side=M10_SIDES[k],stationary=x$drift[i,k]<=a$cfg$constants$tol,m10_jacobian(a,w,p,r$end,k>=3))
    }
  }
  wr(do.call(rbind,tr),"trace");wr(do.call(rbind,jj),"local_diagnostics")
  writeLines(c(M10_MARK,paste("Setting-worlds:",nrow(d)),paste("Trajectory sides:",4*nrow(d)),paste("Selected replay settings:",length(ids)),paste("Trace wave rows:",sum(vapply(tr,nrow,integer(1)))),paste("R:",R.version.string),"No real-market prevalence, causal impacts or equilibrium proof."),file.path(out,"SUMMARY.txt"))
}
