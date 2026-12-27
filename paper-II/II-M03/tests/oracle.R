# Independent canonical oracle. No production source imports.
# Explicit enumeration of all 16 contingent rules, numerical bisection,
# independently constructed mass matrices and branch-valuation dot products.
oracle<-function(conf="config",base="baseline") {
  chk<-function(ok,msg)if(!isTRUE(ok))stop(msg,call.=FALSE)
  equal<-function(x,y,msg)chk(isTRUE(all.equal(x,y,tolerance=1e-12,check.attributes=FALSE)),msg)
  read<-function(n)read.csv(file.path(conf,paste0(n,".csv")),stringsAsFactors=FALSE)
  strategies<-c("P","V","F");signals<-c("plain","documented","claim")
  K<-c(0,0,1,1); D<-c(0,1,0,1)
  retention<-c(.60,.45,.92,.82); A<-c(-1,-1.9,1,.1); R<-c(0,0,-.15,0)
  competencies<-c(.5,.75,.6); claims<-c(0,0,1)
  ss<-matrix(c(.8,.05,.15,.6,.25,.15,.35,.30,.35,.15,.65,.20,.2,.1,.7,.1,.3,.6),6,3,byrow=TRUE)
  mix<-c(0,60,100,150,200,240,300);costs<-c(.03,.12,.35);Js<-c(0,20,40,100)
  control<-list(cohort=data.frame(strategy=strategies,competent=competencies,inaccurate=claims),
    signals=data.frame(strategy=rep(strategies,each=2),K=rep(0:1,3),plain=ss[,1],documented=ss[,2],claim=ss[,3]),
    states=data.frame(K=K,D=D,retention=retention,accept=A,reject=R),
    test=data.frame(pass_sensitivity=.8,pass_specificity=.8,flag_sensitivity=.8,flag_specificity=.9),
    market=data.frame(total=300,stale_F=100),mix=data.frame(F=mix),cost=data.frame(cost=costs),capacity=data.frame(J=Js))
  for(n in names(control)) {
    actual<-read(n);chk(identical(names(actual),names(control[[n]])),paste0("CONFIG_SCHEMA_",n))
    equal(actual,control[[n]],paste0("CONFIG_VALUE_",n))
  }
  reach<-c(.15,.24,.30)
  fun<-read.csv(file.path(base,"m01-funnel.csv")); f<-fun[fun$world=="W1",]
  equal(f$opportunity_bp[match(strategies,f$strategy)]/10000,reach,"BASELINE_REACH")
  # Matrix row = strategy and latent state, column = signal; independent from expanded data.frame.
  poolmat<-function(F){
    n<-c((300-F)/2,(300-F)/2,F); x<-matrix(0,12,3)
    for(i in 1:3)for(j in 1:4)if(claims[i]==D[j]){
      h<-if(K[j])competencies[i] else 1-competencies[i]
      x[(i-1)*4+j,]<-n[i]*reach[i]*h*ss[(i-1)*2+K[j]+1,]
    }
    x
  }
  posterior<-function(mat) {
    sums<-rowsum(mat,rep(1:4,3),reorder=TRUE); sweep(sums,2,colSums(sums),"/")
  }
  # The four columns are (pass,clear), (pass,flag), (fail,clear), (fail,flag).
  L<-matrix(c(.18,.02,.72,.08, .04,.16,.16,.64, .72,.08,.18,.02, .16,.64,.04,.16),4,4,byrow=TRUE)
  policies<-as.matrix(expand.grid(rep(list(c(0,1)),4)))
  # Each candidate bit vector is an acceptance rule for the four observations.
  alpha_all<-L%*%t(policies)
  pick<-function(pr,c) {
    ua<-sum(pr*A); ur<-sum(pr*R)
    vals<-as.numeric(crossprod(pr,(A-R)*alpha_all))+ur
    g<-max(vals)
    # First maximizing rule is branch-wise reject-on-tie in binary enumeration.
    # Branch tie tolerance is applied to unnormalized values, as in the specification.
    bit<-as.numeric(crossprod(pr*(A-R),L)>1e-12)
    alpha<-as.numeric(L%*%bit)
    if(g-c>max(ua,ur)+1e-12) { name<-"test"; t<-1 }
    else { name<-if(ua>ur+1e-12)"accept" else "reject"; t<-0; alpha<-rep(as.numeric(name=="accept"),4) }
    net<-sum(pr*(R+(A-R)*alpha))-t*c
    chk(net>=max(ua,ur,g-c)-1e-10,"ORACLE_ENUMERATION")
    list(name=name,t=t,bit=bit,alpha=alpha,ua=ua,ur=ur,g=g,net=net,w=1+max(net-ur,0))
  }
  # Monotone numerical inversion, not the production knot formula.
  alloc<-function(E,w,pass,J,mode) {
    h<-if(mode=="refill")pass else rep(1,3)
    if(J==0)return(rep(0,3))
    if(J>sum(E*h))return(E)
    lo<-0;hi<-max(1/w)
    for(i in 1:100) {
      mid<-(lo+hi)/2
      if(sum(E*pmin(1,w*mid)*h)>=J)hi<-mid else lo<-mid
    }
    E*pmin(1,w*hi)
  }
  b<-s<-a<-m<-z<-list()
  for(F in mix)for(belief in c("adaptive","stale")) {
    assumed_F<-if(belief=="adaptive")F else 100
    actual<-poolmat(F); E<-colSums(actual)
    p<-posterior(actual); q<-posterior(poolmat(assumed_F))
    for(j in 1:3)b[[length(b)+1]]<-data.frame(F=F,belief=belief,assumed_F=assumed_F,signal=signals[j],K=K,D=D,actual=p[,j],perceived=q[,j])
    for(cost in costs) {
      rules<-lapply(1:3,function(j)pick(q[,j],cost))
      al<-sapply(rules,function(t)t$alpha); test<-sapply(rules,function(t)t$t); w<-sapply(rules,function(t)t$w)
      pass<-colSums(p*al); rr<-ifelse(pass>0,colSums(p*al*retention)/pass,0)
      for(j in 1:3){
        t<-rules[[j]]; o<-ifelse(as.numeric(crossprod(q[,j],L))==0,"unreachable",ifelse(t$bit==1,"accept","reject"))
        s[[length(s)+1]]<-data.frame(F=F,belief=belief,cost=cost,signal=signals[j],eligible=E[j],
          actual_K=sum(p[,j]*K),actual_D=sum(p[,j]*D),perceived_K=sum(q[,j]*K),perceived_D=sum(q[,j]*D),
          policy=t$name,A=t$ua,R=t$ur,test_gross=t$g,EVSI=max(0,t$g-max(t$ua,t$ur)),perceived_net=t$net,
          realized_net=sum(p[,j]*(R+(A-R)*t$alpha))-cost*t$t,test=t$t,weight=w[j],pass=pass[j],retention=rr[j],
          pass_clear=o[1],pass_flag=o[2],fail_clear=o[3],fail_flag=o[4],
          alpha00=al[1,j],alpha01=al[2,j],alpha10=al[3,j],alpha11=al[4,j])
      }
      for(mode in c("no_refill","refill"))for(J in Js) {
        x<-alloc(E,w,pass,J,mode)
        screened<-sweep(actual,2,x/E,"*"); started<-screened*al[rep(1:4,3),]
        rejected<-screened-started; kept<-started*rep(retention,3)
        tests<-sweep(screened,2,test,"*")
        gain<-started*rep(A,3)+rejected*rep(R,3)-cost*tests
        ns<-c(rep((300-F)/2,2),F)
        # independent tally over row subsets, not the generator's microcell aggregator
        totals<-function(idx,N) {
          e<-sum(actual[idx,]); h<-sum(started[idx,]); r<-sum(kept[idx,]); x<-sum(screened[idx,])
          kd<-((idx-1)%%4)+1
          data.frame(N=N,eligible=e,screened=x,none=N-x,rejected=sum(rejected[idx,]),started=h,early_exit=h-r,
            retained=r,tested=sum(tests[idx,]),test_cost=cost*sum(tests[idx,]),employer_net=sum(gain[idx,]),
            qualified_accurate_screened=sum(screened[idx[kd==3],,drop=FALSE]),
            wrongful_rejected=sum(rejected[idx[kd==3],,drop=FALSE]),
            inaccurate_screened=sum(screened[idx[kd%in%c(2,4)],,drop=FALSE]),
            inaccurate_started=sum(started[idx[kd%in%c(2,4)],,drop=FALSE]),
            low_comp_started=sum(started[idx[kd%in%c(1,2)],,drop=FALSE]))
        }
        uv<-numeric(3)
        for(i in 1:3) {
          r<-totals((i-1)*4+1:4,ns[i])
          # Hard-coded and independently checked against the exact inherited M01 payoffs.
          reward<-if(i==3)c(0,-.15,-.15,1) else c(0,0,.1,1)
          fixed<-c(.01,.07,.02)[i];skill<-c(0,.06,0)[i]
          r$sustain_prob<-if(ns[i]>0)r$retained/ns[i] else NA_real_
          r$net_utility<-if(ns[i]>0)sum(c(r$none,r$rejected,r$early_exit,r$retained)*reward)/ns[i]-fixed+skill else NA_real_
          uv[i]<-if(ns[i]>0)r$net_utility else 0
          z[[length(z)+1]]<-cbind(data.frame(F=F,belief=belief,cost=cost,mode=mode,J=J,strategy=strategies[i]),r)
        }
        r<-totals(1:12,300)
        r$consumed<-if(mode=="refill")sum(started) else sum(screened)
        r$unused_capacity<-max(0,J-r$consumed);r$unfilled<-max(0,J-r$started)
        r$wrongful_rejection_rate<-if(r$qualified_accurate_screened>0)r$wrongful_rejected/r$qualified_accurate_screened else NA_real_
        r$inaccurate_acceptance_rate<-if(r$inaccurate_screened>0)r$inaccurate_started/r$inaccurate_screened else NA_real_
        r$net_per_entrant<-sum(ns*uv)/300
        m[[length(m)+1]]<-cbind(data.frame(F=F,belief=belief,cost=cost,mode=mode,J=J),r)
        a[[length(a)+1]]<-data.frame(F=F,belief=belief,cost=cost,mode=mode,J=J,signal=signals,eligible=E,
          screened=x,rejected=colSums(rejected),started=colSums(started),retained=colSums(kept),weight=w)
      }
    }
  }
  pay<-read.csv(file.path(base,"m01-payoffs.csv")); pay<-pay[pay$objective=="constructed_net",]
  pay<-pay[match(strategies,pay$strategy),]
  equal(as.matrix(pay[,3:8]),matrix(c(10,0,0,0,100,1000,70,60,0,0,100,1000,20,0,0,-150,-150,1000),3,byrow=TRUE),"BASELINE_PAY")
  lapply(list(beliefs=b,screening=s,strata=z,market=m,allocation=a),function(l){x<-do.call(rbind,l);rownames(x)<-NULL;x})
}
keys<-list(beliefs=c("F","belief","signal","K","D"),screening=c("F","belief","cost","signal"),
  strata=c("F","belief","cost","mode","J","strategy"),market=c("F","belief","cost","mode","J"),
  allocation=c("F","belief","cost","mode","J","signal"))
verify_table<-function(name,x,ref) {
  fail<-function(s)stop(paste(name,s,sep=":"),call.=FALSE)
  if(!identical(names(x),names(ref)))fail("SCHEMA")
  key<-function(d)do.call(paste,c(lapply(d[keys[[name]]],as.character),sep="|"))
  k<-key(x);rk<-key(ref)
  if(anyDuplicated(k)||length(k)!=length(rk)||!setequal(k,rk))fail("KEY")
  x<-x[match(rk,k),,drop=FALSE]
  for(n in names(ref)) {
    a<-x[[n]];b<-ref[[n]]
    if(!identical(is.na(a),is.na(b)))fail(paste0("NA_",n))
    good<-!is.na(b)
    if(is.numeric(b)) {
      if(!is.numeric(a)||any(!is.finite(a[good]))||any(abs(a[good]-b[good])>2e-9*pmax(1,abs(b[good]))))fail(paste0("VALUE_",n))
    } else if(!identical(as.character(a[good]),as.character(b[good])))fail(paste0("VALUE_",n))
  }
  nrow(ref)*ncol(ref)
}
