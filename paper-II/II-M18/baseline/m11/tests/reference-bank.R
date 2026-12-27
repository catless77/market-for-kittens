# No production source is imported. Frozen M09 forward-prefix queue is an
# independent algorithm relative to the backward Bellman queue in production.
source("baseline/m10-oracle-m09.R")
ACTIONS<-c("wait","basic","evidence","train","build","probe","stop","work","outside","default","distress","recover")
MET<-c("U","E","D","X","O","H","V","P","R")
MENUS<-c("basic","evidence","full","full_no_exit")
MODES<-c("none","probe","free","probe_relative","free_relative")
TOL<-1e-7;LOW<- -20
read_ref11<-function(conf){
  nm<-c("populations","markets","actions","types","regimes","screen","retention","payoff","worlds")
  d<-setNames(lapply(nm,function(n)readt("baseline/m10-config",n)),nm)
  d$eq<-readt("baseline","m10-equilibria");d$p<-readt("baseline","m10-profiles");d$sc<-readt("baseline","m10-scenarios");d$samples<-readt("baseline","m10-samples")
  d$slices<-readt(conf,"slices");d$dyn<-readt(conf,"dynamics");d$mandate<-readt(conf,"mandate")
  d$cases<-unique(rbind(expand.grid(scenario=d$sc$scenario,cash=readt(conf,"cash")$cash,stringsAsFactors=FALSE),readt(conf,"extra_cases")))
  d$cases<-d$cases[order(match(d$cases$scenario,d$sc$scenario),d$cases$cash),];d
}
ref_t11<-function(d,w,g){
  t<-make_term(d,g);inc<-act=="inaccurate";ev<-act=="evidence"
  base<-if(w$exposure_equal==1)rep(1,6)else t$tickets
  priority<-if(w$priority_neutral==1)1 else g$priority
  t$weight<-base*ifelse(ev|inc,priority,1)
  t$load<-if(w$intake_equal==1)rep(1,6)else t$tickets
  t$time<-if(g$technology=="strict"&&w$strict_fast==1)d$regimes$eval_tokens[match("light",d$regimes$technology)]else g$eval_tokens
  if(w$screen_parity==1)for(j in which(inc)){
    k<-which(typ==typ[j]&ev);t$pass[j]<-t$pass[k];t$flag[j]<-t$flag[k]
  }
  t
}
ref_bpool<-function(maxJ){
  env<-new.env(parent=emptyenv())
  function(t){
    s<-paste(c(t$weight,t$pass),collapse=":")
    q<-get0(s,env,inherits=FALSE)
    if(is.null(q)){q<-prefix_oracle(t$weight,t$pass,maxJ);assign(s,q,env)}
    q
  }
}
ref_queue11<-function(n,sc,t,p,q){
  X<-n[-c(1,5)];app<-sum(X*t$tickets);load<-sum(X*t$load)
  B<-max(0,floor((sc$budget-p$intake_tokens*load)/t$time))
  S<-q(X,sc$vacancies,B);H<-S*t$pass;F<-S*t$flag
  check(all(S>=-tol&S<=X+tol)&&sum(H)<=sc$vacancies+tol&&sum(S)<=B+tol,"REF_TAG_CAPACITY")
  list(S=S,H=H,F=F,slots=B,applications=app,intake=load)
}
ref_bank11<-function(d){
  # Validate frozen count/profile universe against separately enumerated weak
  # compositions, and compare the selected pure-slice counts to M10 samples.
  compare(d$p,profiles(d$populations),c("population","profile"),"M10 frozen profiles")
  slices<-orig<-envs<-kern<-list();pool<-ref_bpool(max(d$sc$vacancies))
  for(si in seq_len(nrow(d$sc))){
    sc<-d$sc[si,];signatures<-list()
    for(i in seq_len(nrow(d$slices))){
      w<-d$slices[i,];a<-d$eq[d$eq$scenario==sc$scenario&d$eq$world==w$world&d$eq$lambda==w$lambda&d$eq$scope=="all"&d$eq$lo<=w$cost&d$eq$hi>=w$cost,]
      s<-d$samples[d$samples$scenario==sc$scenario&d$samples$world==w$world&d$samples$lambda==w$lambda&d$samples$scope=="all"&d$samples$cost==w$cost,]
      check(nrow(s)==1&&s$pure==nrow(a),"REF_M10_SLICE")
      slices[[length(slices)+1]]<-cbind(sc["scenario"],w,pure=nrow(a),status=if(nrow(a))"ADMITTED_PURE"else "NO_PURE_EXCLUDED")
      for(j in seq_len(nrow(a))){
        x<-a[j,];p<-d$p[match(x$profile,d$p$profile),];n<-as.numeric(p[cols])
        t<-ref_t11(d,d$worlds[d$worlds$world==w$world,],d$regimes[d$regimes$regime==x$regime,])
        q<-pool(t);y<-ref_queue11(n,sc,t,d$payoff,q)
        rr<-t$retain;for(k in which(act=="inaccurate")){
          e<-which(typ==typ[k]&act=="evidence");rr[k]<-rr[e]+w$lambda*(rr[k]-rr[e])
        }
        check(all(rr>=0&rr<=1)&&max(abs(c(sum(y$H),sum(y$H*rr),sum(y$F),sum(y$F[act!="inaccurate"]),sum(y$H[act=="inaccurate"]),y$slots,y$applications,y$intake)-
          as.numeric(x[c("hires","retained","flags","false_flags","inaccurate_hires","screen_slots","applications","intake")])))<2e-8,"REF_M10_REPLAY")
        for(tag in which(n[1:4]>0)){
          rivals<-n;rivals[tag]<-rivals[tag]-1
          v<-as.numeric(c(rivals,t$weight,t$pass,t$flag,t$load,t$time))
          # Compare exact primitive vectors rather than compare any rounded
          # outcome probabilities. Structural dedup only.
          hit<-which(vapply(signatures,identical,logical(1),y=v))
          fresh<-length(hit)==0
          if(fresh){signatures[[length(signatures)+1]]<-v;hit<-length(signatures)}
          id<-sprintf("w%03d",hit[1])
          orig[[length(orig)+1]]<-data.frame(scenario=sc$scenario,world=w$world,lambda=w$lambda,cost=w$cost,profile=x$profile,regime=x$regime,tag=C[tag],environment=id)
          if(fresh){
            envs[[length(envs)+1]]<-data.frame(scenario=sc$scenario,environment=id,source_world=w$world,source_lambda=w$lambda,source_profile=x$profile,source_regime=x$regime,
              source_tag=C[tag],setNames(as.list(rivals),paste0("r_",C)))
            for(k in c(2,3,6,7)){
              nn<-rivals;nn[k]<-nn[k]+1;ans<-ref_queue11(nn,sc,t,d$payoff,q);u<-match(C[k],A)
              pr<-ans$H[u]/nn[k];fl<-ans$F[u]/nn[k]
              kern[[length(kern)+1]]<-data.frame(scenario=sc$scenario,environment=id,skill=substr(C[k],1,1),action=sub("^..","",C[k]),hire=pr,flag=fl,reject=1-pr-fl,
                retain=t$retain[u],screen=ans$S[u]/nn[k],slots=ans$slots,applications=ans$applications,intake=ans$intake)
            }
          }
        }
      }
    }
    check(length(signatures)>0,"REF_EMPTY_MARKET")
  }
  out<-list(slices=bnd(slices),origins=bnd(orig),worlds=bnd(envs),kernels=bnd(kern))
  out$worlds$source_count<-vapply(seq_len(nrow(out$worlds)),function(i)sum(out$origins$scenario==out$worlds$scenario[i]&out$origins$environment==out$worlds$environment[i]),integer(1))
  out$diagnostics<-bnd(lapply(d$sc$scenario,function(s){
    a<-out$kernels[out$kernels$scenario==s&out$kernels$skill=="L"&out$kernels$action=="basic",]
    h<-a$hire;mid<-mean(range(h));acc<-d$dyn$signal_accuracy;lev<-d$dyn$high_threshold
    data.frame(scenario=s,environment=a$environment,basic_hire=h,level_threshold=lev,relative_threshold=mid,
      p_high_level=ifelse(h>=lev,acc,1-acc),p_high_relative=ifelse(h>=mid,acc,1-acc))
  }))
  out
}
