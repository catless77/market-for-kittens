gate9<-function(ok,msg)if(!isTRUE(ok))stop(msg,call.=FALSE)
near9<-function(a,b,tol=1e-9)length(a)==length(b)&&all(abs(a-b)<=tol*pmax(1,abs(b)))
nonneg9<-function(x)all(is.finite(x)&x>=0)
int9<-function(x)nonneg9(x)&&all(x==trunc(x))
prob9<-function(x)nonneg9(x)&&all(x<=1)
rd9<-function(dir,n)read.csv(file.path(dir,paste0(n,".csv")),stringsAsFactors=FALSE,check.names=FALSE)
key9<-function(d,cs)do.call(paste,c(lapply(d[cs],as.character),sep="|"))
bind9<-function(z){x<-do.call(rbind,z);rownames(x)<-NULL;x}
T9<-c("L","H");A9<-c("out","basic","evidence","inaccurate")
CAT9<-as.vector(sapply(T9,function(t)paste(t,A9,sep="_")))
ACTIVE9<-which(!grepl("_out$",CAT9));AC9<-CAT9[ACTIVE9]
TYPE9<-rep(T9,each=4);ACT9<-rep(A9,2)
TOL9<-1e-9
read9<-function(conf="config"){
  po<-rd9(conf,"populations");m<-rd9(conf,"markets");a<-rd9(conf,"actions");t<-rd9(conf,"types")
  g<-rd9(conf,"regimes");s<-rd9(conf,"screen");r<-rd9(conf,"retention");p<-rd9(conf,"payoff")
  gate9(nrow(po)>0&&!anyDuplicated(po$population)&&int9(c(po$low,po$high))&&all(po$low+po$high<=10)&&all(po$low>0&po$high>0),"M09_POPULATION")
  gate9(nrow(m)>0&&!anyDuplicated(m$market)&&int9(c(m$vacancies,m$budget))&&all(m$budget>0)&all(m$vacancies<=max(po$low+po$high)),"M09_MARKET")
  gate9(identical(a$action,A9)&&identical(a$claim,c("out","basic","enhanced","enhanced"))&&int9(a$tickets)&&a$tickets[1]==0&&all(a$tickets[-1]>0)&&a$tickets[3]==a$tickets[4]&&
    nonneg9(a$effort)&&a$effort[1]==0&&identical(t$type,T9)&&nonneg9(t$productivity),"M09_ACTIONS")
  gate9(nrow(g)>0&&!anyDuplicated(g$regime)&&all(g$technology%in%c("light","strict"))&&nonneg9(g$priority)&&all(g$priority>0)&&int9(g$eval_tokens)&&all(g$eval_tokens>0)&&nonneg9(g$eval_cost),"M09_REGIMES")
  sk<-as.vector(sapply(c("light","strict"),function(te)paste(te,AC9,sep="|")));ss<-paste(s$technology,paste(s$type,s$action,sep="_"),sep="|")
  gate9(!anyDuplicated(ss)&&setequal(ss,sk)&&prob9(s$pass)&&prob9(s$flag)&&all(s$pass+s$flag<=1)&&!anyDuplicated(paste(r$type,r$action,sep="_"))&&
    setequal(paste(r$type,r$action,sep="_"),AC9)&&prob9(r$retention),"M09_PROBABILITIES")
  gate9(nrow(p)==1&&nonneg9(as.numeric(p[1,]))&&p$discount<=1&&int9(p$intake_tokens)&&p$intake_tokens>0,"M09_PAYOFF")
  # Committed hiring market: reserve enough budget for all possible intake
  # overhead in canonical/admitted cases; no arbitrary uncaptured overflow.
  gate9(all(m$budget>=max(po$low+po$high)*max(a$tickets)*p$intake_tokens),"M09_INTAKE_COVERAGE")
  list(po=po,m=m,a=a,t=t,g=g,s=s,r=r,p=p)
}
# Enumerate all weak compositions using explicit loops, deterministic order.
comps9<-function(n){
  z<-list()
  for(i in 0:n)for(j in 0:(n-i))for(k in 0:(n-i-j))z[[length(z)+1L]]<-c(i,j,k,n-i-j-k)
  do.call(rbind,z)
}
profiles9<-function(d){
  bind9(lapply(seq_len(nrow(d$po)),function(i){
    p<-d$po[i,];a<-comps9(p$low);b<-comps9(p$high)
    M<-cbind(a[rep(seq_len(nrow(a)),each=nrow(b)),,drop=FALSE],b[rep(seq_len(nrow(b)),times=nrow(a)),,drop=FALSE])
    colnames(M)<-paste0("n_",CAT9)
    data.frame(population=p$population,profile=sprintf("%s_p%05d",p$population,seq_len(nrow(M))),as.data.frame(M))
  }))
}
scenarios9<-function(d){
  bind9(lapply(seq_len(nrow(d$po)),function(i){
    p<-d$po[i,];cbind(data.frame(scenario=paste(p$population,d$m$market,sep="_"),population=p$population,
       low=p$low,high=p$high,N=p$low+p$high),d$m)
  }))
}
terms9<-function(d,reg){
  s<-d$s[d$s$technology==reg$technology,];s<-s[match(AC9,paste(s$type,s$action,sep="_")),]
  r<-d$r[match(AC9,paste(d$r$type,d$r$action,sep="_")),]
  a<-d$a[match(ACT9[ACTIVE9],d$a$action),];t<-d$t[match(TYPE9[ACTIVE9],d$t$type),];p<-d$p
  w<-a$tickets*ifelse(a$claim=="enhanced",reg$priority,1)
  # Common unit accounting: wages are transfers; effort, assessment,
  # separation and flag costs are real disutilities in this constructed game.
  private_hire<-p$wage+p$discount*(r$retention*p$wage-(1-r$retention)*p$worker_separation)
  firm_hire<-(t$productivity-p$wage)+p$discount*(r$retention*(t$productivity-p$wage)-(1-r$retention)*p$firm_separation)
  flagcost<-ifelse(a$action=="inaccurate",p$firm_true_flag,p$firm_false_flag)
  list(weight=w,pass=s$pass,flag=s$flag,retain=r$retention,tickets=a$tickets,effort=a$effort,
    private_hire=private_hire,firm_hire=firm_hire,flagcost=flagcost)
}
