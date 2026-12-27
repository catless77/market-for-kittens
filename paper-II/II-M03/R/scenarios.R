S<-c("P","V","F"); G<-c("plain","documented","claim")
B<-c("adaptive","stale"); M<-c("no_refill","refill")
bind<-function(x){d<-do.call(rbind,x);rownames(d)<-NULL;d}
clip<-function(x)pmin(1,pmax(0,x))
read_design<-function(conf="config",base="baseline") {
  rd<-function(f,n)read.csv(file.path(f,n),check.names=FALSE,stringsAsFactors=FALSE)
  co<-rd(conf,"cohort.csv"); si<-rd(conf,"signals.csv"); st<-rd(conf,"states.csv")
  te<-rd(conf,"test.csv"); ma<-rd(conf,"market.csv"); mx<-rd(conf,"mix.csv")
  cs<-rd(conf,"cost.csv"); ca<-rd(conf,"capacity.csv")
  fu<-rd(base,"m01-funnel.csv"); pa<-rd(base,"m01-payoffs.csv")
  schemas<-list(co=c("strategy","competent","inaccurate"),si=c("strategy","K",G),
    st=c("K","D","retention","accept","reject"),te=c("pass_sensitivity","pass_specificity","flag_sensitivity","flag_specificity"),
    ma=c("total","stale_F"),mx="F",cs="cost",ca="J")
  values<-list(co=co,si=si,st=st,te=te,ma=ma,mx=mx,cs=cs,ca=ca)
  m03_gate(all(vapply(names(schemas),function(n)identical(names(values[[n]]),schemas[[n]]),logical(1))),"M03_SCHEMA")
  key<-function(a,b)paste(a,b,sep=":")
  m03_gate(nrow(co)==3&&setequal(co$strategy,S)&&pv(co$competent)&&
    nrow(si)==6&&setequal(key(si$strategy,si$K),as.vector(outer(S,0:1,key)))&&
    all(vapply(si[G],pv,logical(1)))&&all(abs(rowSums(si[G])-1)<1e-12)&&
    nrow(st)==4&&setequal(key(st$K,st$D),as.vector(outer(0:1,0:1,key)))&&pv(st$retention)&&
    all(is.finite(c(st$accept,st$reject)))&&nrow(te)==1&&pv(as.numeric(te[1,]))&&
    nrow(ma)==1&&all(is.finite(as.numeric(ma)))&&ma$total>0&&ma$total<=1e6&&ma$stale_F>=0&&ma$stale_F<=ma$total&&
    all(vapply(list(mx$F,cs$cost,ca$J),function(v)is.numeric(v)&&length(v)>0&&all(is.finite(v))&&all(v>=0)&&!anyDuplicated(v),logical(1)))&&
    all(mx$F<=ma$total),"M03_DESIGN_DOMAIN")
  co<-co[match(S,co$strategy),]; st<-st[order(st$K,st$D),]
  m03_gate(all(co$inaccurate==c(0,0,1)),"M03_CONSTRUCT")
  f<-fu[fu$world=="W1",]; f<-f[match(S,f$strategy),]
  p<-f$opportunity_bp/10000
  pa<-pa[pa$objective=="constructed_net",];pa<-pa[match(S,pa$strategy),]
  m03_gate(length(p)==3&&pv(p)&&all(p>0)&&identical(pa$strategy,S),"M03_BASELINE")
  cells<-expand.grid(KD=seq_len(4),signal=G,strategy=S,stringsAsFactors=FALSE)
  cells$K<-st$K[cells$KD];cells$D<-st$D[cells$KD]
  cells$reach<-p[match(cells$strategy,S)]
  ix<-match(cells$strategy,S)
  cells$conditional<-ifelse(cells$K==1,co$competent[ix],1-co$competent[ix])*
    (cells$D==co$inaccurate[ix])*vapply(seq_len(nrow(cells)),function(i)
      si[si$strategy==cells$strategy[i]&si$K==cells$K[i],cells$signal[i]],numeric(1))
  list(co=co,st=st,L=test_likelihood(st$K,st$D,as.numeric(te[1,])),
    total=ma$total,stale=ma$stale_F,mix=sort(mx$F),cost=sort(cs$cost),J=sort(ca$J),p=p,pay=pa,cells=cells)
}
pool<-function(d,F) {
  N<-setNames(c(rep((d$total-F)/2,2),F),S)
  z<-d$cells; z$mass<-unname(N[z$strategy])*z$reach*z$conditional
  z
}
signal_pi<-function(z,g) post(vapply(1:4,function(k)sum(z$mass[z$signal==g&z$KD==k]),numeric(1)))
generate_m03<-function(d) {
  beliefs<-list(); screening<-list(); strata<-list(); markets<-list(); allocation<-list()
  st<-d$st; uA<-st$accept;uR<-st$reject
  acc<-function(l,x){l[[length(l)+1L]]<-x;l}
  for(F in d$mix)for(b in B) {
    z<-pool(d,F); assumed_F<-if(b=="adaptive")F else d$stale
    zp<-pool(d,assumed_F); actual<-lapply(G,function(g)signal_pi(z,g)); assumed<-lapply(G,function(g)signal_pi(zp,g))
    E<-vapply(G,function(g)sum(z$mass[z$signal==g]),numeric(1))
    # Canonical design requires positive signal support under all actual and assumed mixtures.
    m03_gate(all(E>0)&&all(vapply(assumed,function(pi)all(is.finite(pi)),logical(1))),"M03_SIGNAL_SUPPORT")
    for(j in seq_along(G)) beliefs<-acc(beliefs,data.frame(F=F,belief=b,assumed_F=assumed_F,signal=G[j],
      K=st$K,D=st$D,actual=actual[[j]],perceived=assumed[[j]]))
    for(cost in d$cost) {
      pol<-lapply(assumed,screen_policy,L=d$L,uA=uA,uR=uR,cost=cost)
      pass<-ret<-wt<-numeric(3)
      for(j in seq_along(G)) {
        pi<-actual[[j]]; ap<-assumed[[j]]; p<-pol[[j]]
        pass[j]<-clip(sum(pi*p$alpha));ret[j]<-if(pass[j]>0)clip(sum(pi*p$alpha*st$retention)/pass[j]) else 0
        wt[j]<-p$weight
        screening<-acc(screening,data.frame(F=F,belief=b,cost=cost,signal=G[j],eligible=E[j],
          actual_K=sum(pi*st$K),actual_D=sum(pi*st$D),perceived_K=sum(ap*st$K),perceived_D=sum(ap*st$D),
          policy=p$policy,A=p$A,R=p$R,test_gross=p$gross,EVSI=p$evsi,perceived_net=p$net,
          realized_net=sum(pi*(p$alpha*uA+(1-p$alpha)*uR))-p$test*cost,
          test=p$test,weight=wt[j],pass=pass[j],retention=ret[j],
          pass_clear=p$branch[1],pass_flag=p$branch[2],fail_clear=p$branch[3],fail_flag=p$branch[4],
          alpha00=p$alpha[1],alpha01=p$alpha[2],alpha10=p$alpha[3],alpha11=p$alpha[4]))
      }
      for(mode in M)for(J in d$J) {
        a<-market(E,rep(1,3),1-pass,ret,wt,J,mode)
        j<-match(z$signal,G); k<-z$KD
        x<-z$mass*a$screened[j]/E[j]
        alpha<-vapply(seq_len(nrow(z)),function(i)pol[[j[i]]]$alpha[k[i]],numeric(1))
        tested<-vapply(j,function(i)pol[[i]]$test,numeric(1))
        starts<-x*alpha; kept<-starts*st$retention[k]; rejs<-x-starts
        ev<-starts*uA[k]+rejs*uR[k]-x*tested*cost
        qual<-z$K==1&z$D==0; bad<-z$D==1; low<-z$K==0
        aggregate_row<-function(ix,N) {
          screen<-sum(x[ix]); H<-sum(starts[ix]); R<-sum(kept[ix]); e<-sum(z$mass[ix]); rej<-sum(rejs[ix])
          data.frame(N=N,eligible=e,screened=screen,none=N-screen,rejected=rej,started=H,early_exit=H-R,
            retained=R,tested=sum(x[ix]*tested[ix]),test_cost=sum(x[ix]*tested[ix])*cost,
            employer_net=sum(ev[ix]),qualified_accurate_screened=sum(x[ix&qual]),
            wrongful_rejected=sum(rejs[ix&qual]),inaccurate_screened=sum(x[ix&bad]),
            inaccurate_started=sum(starts[ix&bad]),low_comp_started=sum(starts[ix&low]))
        }
        ns<-c(rep((d$total-F)/2,2),F); rows<-list()
        for(i in 1:3) {
          r<-aggregate_row(z$strategy==S[i],ns[i]); N<-r$N
          pay<-d$pay[i,]
          r$sustain_prob<-if(N>0)r$retained/N else NA_real_
          r$net_utility<-if(N>0)sum(c(r$none,r$rejected,r$early_exit,r$retained)/N*
            as.numeric(pay[1,c("none_milli","rejected_milli","early_exit_milli","sustained_milli")])/1000)-
            pay$cost_milli/1000+pay$skill_milli/1000 else NA_real_
          rows[[i]]<-r
          strata<-acc(strata,cbind(data.frame(F=F,belief=b,cost=cost,mode=mode,J=J,strategy=S[i]),r))
        }
        r<-aggregate_row(rep(TRUE,nrow(z)),d$total)
        r$consumed<-a$consumed;r$unused_capacity<-a$unused_capacity;r$unfilled<-a$unfilled
        r$wrongful_rejection_rate<-if(r$qualified_accurate_screened>0)r$wrongful_rejected/r$qualified_accurate_screened else NA_real_
        r$inaccurate_acceptance_rate<-if(r$inaccurate_screened>0)r$inaccurate_started/r$inaccurate_screened else NA_real_
        rr<-bind(rows);r$net_per_entrant<-sum(rr$N[rr$N>0]*rr$net_utility[rr$N>0])/d$total
        m03_gate(abs(r$started-sum(a$started))<1e-8&&abs(r$retained-sum(a$retained))<1e-8&&
          abs(r$none+r$rejected+r$early_exit+r$retained-d$total)<1e-8,"M03_BRIDGE_CONSERVATION")
        markets<-acc(markets,cbind(data.frame(F=F,belief=b,cost=cost,mode=mode,J=J),r))
        allocation<-acc(allocation,data.frame(F=F,belief=b,cost=cost,mode=mode,J=J,signal=G,eligible=E,
          screened=a$screened,rejected=a$rejected,started=a$started,retained=a$retained,weight=wt))
      }
    }
  }
  list(beliefs=bind(beliefs),screening=bind(screening),strata=bind(strata),market=bind(markets),allocation=bind(allocation))
}
