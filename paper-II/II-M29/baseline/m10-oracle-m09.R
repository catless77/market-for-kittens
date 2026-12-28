# Independent forward-prefix oracle. No production code is loaded.
C<-c("L_out","L_basic","L_evidence","L_inaccurate","H_out","H_basic","H_evidence","H_inaccurate")
A<-C[-c(1,5)];act<-sub("^..","",A);typ<-substr(A,1,1);cols<-paste0("n_",C)
paycols<-paste0("pay_",C)
tol<-1e-9
check<-function(ok,msg)if(!isTRUE(ok))stop(msg,call.=FALSE)
readt<-function(dir,n)read.csv(file.path(dir,paste0(n,".csv")),stringsAsFactors=FALSE,check.names=FALSE)
keys<-function(d,k)do.call(paste,c(unname(as.list(d[k])),sep="|"))
countkey<-function(x)paste(x,collapse=",")
bnd<-function(z){x<-do.call(rbind,z);rownames(x)<-NULL;x}
compare<-function(obs,exp,key,label){
  check(setequal(names(obs),names(exp)),paste(label,"schema"))
  x<-keys(obs,key);y<-keys(exp,key)
  check(!anyDuplicated(x)&&!anyDuplicated(y)&&setequal(x,y),paste(label,"key coverage"))
  obs<-obs[match(y,x),,drop=FALSE]
  for(k in names(exp)){
    a<-obs[[k]];b<-exp[[k]]
    ok<-if(is.numeric(b))identical(is.na(a),is.na(b))&&all(abs(a-b)<=2e-8*pmax(1,abs(b)),na.rm=TRUE) else {
      a<-as.character(a);b<-as.character(b);a[is.na(a)]<-"";b[is.na(b)]<-"";identical(a,b)}
    check(ok,paste(label,k))
  }
}
comp<-function(n){m<-as.matrix(expand.grid(rep(list(0:n),4)));m<-m[rowSums(m)==n,,drop=FALSE];m[do.call(order,as.data.frame(m)),,drop=FALSE]}
profiles<-function(p){
  bnd(lapply(seq_len(nrow(p)),function(i){
    a<-comp(p$low[i]);b<-comp(p$high[i])
    m<-cbind(a[rep(seq_len(nrow(a)),each=nrow(b)),],b[rep(seq_len(nrow(b)),nrow(a)),])
    colnames(m)<-cols;data.frame(population=p$population[i],profile=sprintf("%s_p%05d",p$population[i],seq_len(nrow(m))),m)
  }))
}
# For a hypothetical full order, mass(m) is the probability that its first
# sum(m) distinct people have category counts m. Conditional on m, the number
# of successful assessments has a Poisson-binomial distribution. The next
# person is actually assessed iff this total has not reached the vacancy cap.
prefix_oracle<-function(weight,pass,maxJ){
  memo<-new.env(hash=TRUE,parent=emptyenv())
  tails<-new.env(hash=TRUE,parent=emptyenv())
  tailp<-function(m){
    k<-countkey(m);p<-get0(k,tails,inherits=FALSE)
    if(!is.null(p))return(p)
    pmf<-1
    for(i in seq_along(m))for(j in seq_len(m[i]))pmf<-c(pmf*(1-pass[i]),0)+c(0,pmf*pass[i])
    check(abs(sum(pmf)-1)<1e-10,"ORACLE_PMF_MASS")
    p<-vapply(seq_len(maxJ),function(j)sum(head(pmf,j)),0.0)
    assign(k,p,tails);p
  }
  function(n,J,B){
    if(sum(n)==0||J==0||B==0)return(numeric(6))
    k<-countkey(n);s<-get0(k,memo,inherits=FALSE)
    if(is.null(s)){
      m<-as.matrix(expand.grid(lapply(n,function(i)0:i)))
      stages<-rowSums(m);N<-sum(n);stride<-c(1,cumprod((n+1)[-length(n)]))
      mass<-numeric(nrow(m));mass[1]<-1
      s<-array(0,c(6,maxJ,N))
      for(step in 0:(N-1)){
        ix<-which(stages==step)
        check(abs(sum(mass[ix])-1)<1e-10,"ORACLE_PREFIX_MASS")
        for(i in ix){
          w<-(n-m[i,])*weight;q<-w/sum(w);pos<-which(q>0)
          mass[i+stride[pos]]<-mass[i+stride[pos]]+mass[i]*q[pos]
          s[,,step+1]<-s[,,step+1]+outer(mass[i]*q,tailp(m[i,]))
        }
      }
      check(abs(sum(mass[stages==N])-1)<1e-10,"ORACLE_TERMINAL_MASS")
      if(N>1)for(i in 2:N)s[,,i]<-s[,,i-1]+s[,,i]
      assign(k,s,memo)
    }
    s[,J,min(B,sum(n))]
  }
}
sf<-c("participants","applications","screen_slots","expected_hires","expected_retained","expected_flags","expected_false_flags",
      "expected_inaccurate_hires","inaccurate_count","inaccurate_share","enhanced_accuracy","enhanced_high_skill","applicant_payoff","firm_payoff","welfare")
make_term<-function(d,g){
  a<-d$actions[match(act,d$actions$action),];t<-d$types[match(typ,d$types$type),];s<-d$screen[d$screen$technology==g$technology,]
  s<-s[match(A,paste(s$type,s$action,sep="_")),];r<-d$retention[match(A,paste(d$retention$type,d$retention$action,sep="_")),]$retention
  list(tickets=a$tickets,effort=a$effort,productivity=t$productivity,pass=s$pass,flag=s$flag,retain=r,weight=a$tickets*ifelse(a$claim=="enhanced",g$priority,1))
}
oracle_out<-function(n,J,B,g,t,p,q){
  n<-n[-c(1,5)];N<-sum(n);apps<-sum(n*t$tickets);tokens<-apps*p$intake_tokens
  slots<-max(0,floor((B-tokens)/g$eval_tokens))
  s<-q(n,J,slots);h<-s*t$pass;r<-h*t$retain;f<-s*t$flag;exit<-h-r
  inc<-act=="inaccurate";enh<-act!="basic";high<-typ=="H"
  worker<-p$wage*(h+p$discount*r)-p$discount*p$worker_separation*exit-p$worker_flag*f-n*t$effort
  ic<-apps*p$intake_cost;sc<-sum(s)*g$eval_cost
  # Resource accounting: production minus all real costs, omitting transfers.
  total<-sum(t$productivity*(h+p$discount*r)-p$discount*(p$worker_separation+p$firm_separation)*exit-
    f*(p$worker_flag+ifelse(inc,p$firm_true_flag,p$firm_false_flag))-n*t$effort)-ic-sc
  pp<-ifelse(n>0,worker/n,NA_real_)
  ec<-sum(n[enh]);inacc<-sum(n[inc])
  x<-c(participants=N,applications=apps,intake_tokens=tokens,screen_slots=slots,expected_screened=sum(s),expected_hires=sum(h),
    expected_retained=sum(r),expected_flags=sum(f),expected_false_flags=sum(f[!inc]),expected_inaccurate_hires=sum(h[inc]),expected_high_hires=sum(h[high]),
    vacancy_fill=if(J>0)sum(h)/J else NA,expected_screen_tokens=sum(s)*g$eval_tokens,intake_cost=ic,screen_cost=sc,
    applicant_payoff=sum(worker),firm_payoff=total-sum(worker),welfare=total,inaccurate_count=inacc,inaccurate_share=if(N>0)inacc/N else NA,
    enhanced_count=ec,enhanced_accuracy=if(ec>0)sum(n[enh&!inc])/ec else NA,enhanced_high_skill=if(ec>0)sum(n[enh&high])/ec else NA,
    setNames(s,paste0("screen_",A)),setNames(h,paste0("hire_",A)),setNames(c(0,pp[1:3],0,pp[4:6]),paycols))
  check(all(s<=n+tol)&&sum(s)<=slots+tol&&sum(h)<=J+tol&&tokens+sum(s)*g$eval_tokens<=B+tol,"ORACLE_CAPACITY")
  x
}
# Vectorized independent edge construction: for every ordered within-type
# action pair, take the occupied origin rows and look up the changed vectors.
edges<-function(M,allowed){
  id<-apply(M,1,countkey)
  z<-list()
  for(a in allowed)for(b in setdiff(allowed,a))if((a-1)%/%4==(b-1)%/%4){
    i<-which(M[,a]>0);if(!length(i))next
    n<-M[i,,drop=FALSE];n[,a]<-n[,a]-1;n[,b]<-n[,b]+1
    j<-match(apply(n,1,countkey),id)
    check(!anyNA(j),"ORACLE_EDGE")
    z[[length(z)+1]]<-data.frame(i=i,j=j,from=a,to=b)
  }
  bnd(z)
}
range0<-function(v)if(!length(v)||all(is.na(v)))c(NA_real_,NA_real_)else range(v,na.rm=TRUE)
