# Only the general small-row LP from M06 is used; its exact source is frozen.
source("baseline/m06-core.R")
WORLDS<-c("base_L","base_R","adverse_L","adverse_R")
MET7<-as.vector(outer(c("U","E","D","X"),WORLDS,paste,sep="_") |> t())
# outer then transpose and column-major flattens by metric.
AB<-c("off","on");SETS<-c("all","truthful")
tol7<-1e-7
LOW7<- -10
search_actions<-c("search","search_more","evidence_search","inaccurate_search")
rd7<-function(dir,n)read.csv(file.path(dir,paste0(n,".csv")),stringsAsFactors=FALSE,check.names=FALSE)
read7<-function(conf="config"){
  c0<-rd7(conf,"contexts");bu<-rd7(conf,"bundles");rec<-rd7(conf,"recovery");pri<-rd7(conf,"priors");m<-rd7(conf,"mandates")
  ev<-rd7("baseline","m05-events");g<-rd7("baseline","m04-general");l<-rd7("baseline","m05-liquidity");tv<-rd7("baseline","m04-terminal");pa<-rd7("baseline","m05-world-pairs")
  gate(identical(names(c0),c("context","pair","initial","H","cash_max","search_extra_tokens","search_extra_loss"))&&
    nrow(c0)>0&&!anyDuplicated(c0$context)&&all(c0$pair%in%pa$pair)&&all(c0$initial%in%c("U0","U1"))&&integers(c0$H)&&all(c0$H>=1&c0$H<=4)&&
    integers(c0$cash_max)&&all(c0$cash_max<=20)&&integers(c0$search_extra_tokens)&&nn(c0$search_extra_loss),"M07_CONTEXT")
  gate(identical(bu$bundle,c("base","adverse"))&&all(as.matrix(bu[-1])>=0&as.matrix(bu[-1])<=1)&&all(as.numeric(bu[1,2:4])==1)&&
    nrow(rec)==1&&integers(rec$grant_tokens)&&rec$grant_tokens>0&&nn(rec$attempt_loss),"M07_BUNDLE")
  P<-as.matrix(pri[WORLDS]);gate(nrow(pri)>0&&pv(as.numeric(P))&&all(abs(rowSums(P)-1)<1e-12)&&!anyDuplicated(key(pri,c("ambiguity","vertex"))),"M07_PRIOR")
  gate(nrow(m)>0&&!anyDuplicated(m$mandate)&&pv(m$min_employment)&&pv(m$max_distress),"M07_MANDATES")
  gate(!anyDuplicated(key(ev,c("pair","t","state","action","observation")))&&pv(ev$p_left)&&pv(ev$p_right)&&all(is.finite(ev$reward))&&
    integers(ev$upfront)&&all(is.finite(ev$cash_delta)&ev$cash_delta==trunc(ev$cash_delta))&&
    pv(g$discount)&&min(c(ev$reward-max(c0$search_extra_loss)-l$distress_entry_loss,-l$distress_entry_loss,-l$distress_flow,-rec$attempt_loss,0))*max(c0$H)+min(c(0,tv$value))>LOW7,"M07_BASE")
  list(contexts=c0,bundles=bu,rec=rec,pri=pri,mand=m,ev=ev,g=g,l=l,tv=tv)
}
# Structural world is fixed along with market world. No observable costs
# differ across these hidden worlds. The known expense scenario is a separate context.
transform_events<-function(d,ctx){
  z<-d$ev[d$ev$pair==ctx$pair&d$ev$t<=ctx$H,]
  z<-z[c("t","state","action","observation","to","reward","upfront","cash_delta","p_left","p_right")]
  p<-as.matrix(z[c("p_left","p_right")]);q<-p;b<-d$bundles[2,]
  groups<-split(seq_len(nrow(z)),key(z,c("t","state","action")))
  for(ix in groups){
    a<-z$action[ix[1]];s<-z$state[ix[1]]
    if(a=="learn"&&s=="U0"){
      hit<-ix[z$to[ix]=="U1"];other<-ix[z$to[ix]=="U0"]
      gate(length(hit)==1&&length(other)==1,"M07_LEARN_BRANCH")
      q[hit,]<-p[hit,]*b$learn_multiplier;q[other,]<-p[other,]+p[hit,]-q[hit,]
    }else if(a%in%search_actions){
      hit<-ix[z$observation[ix]!="none"];other<-ix[z$observation[ix]=="none"]
      gate(length(other)==1,"M07_SEARCH_BRANCH")
      q[hit,]<-p[hit,]*b$opportunity_multiplier
      q[other,]<-p[other,]+colSums(p[hit,,drop=FALSE]-q[hit,,drop=FALSE])
    }else if(a=="work"){
      hit<-ix[startsWith(z$to[ix],"E")];other<-ix[startsWith(z$to[ix],"U")]
      gate(length(other)>0&&length(hit)>0,"M07_WORK_BRANCH")
      q[hit,]<-p[hit,]*b$retention_multiplier
      for(j in 1:2){
        mass<-sum(p[hit,j]-q[hit,j]);r<-p[other,j]
        w<-if(sum(r)>0)r/sum(r) else c(1,rep(0,length(other)-1))
        q[other,j]<-r+mass*w
      }
    }
  }
  hit<-z$action%in%search_actions
  z$upfront[hit]<-z$upfront[hit]+ctx$search_extra_tokens
  z$cash_delta[hit]<-z$cash_delta[hit]-ctx$search_extra_tokens
  z$reward[hit]<-z$reward[hit]-ctx$search_extra_loss
  z<-cbind(z[1:8],setNames(as.data.frame(cbind(p,q)),WORLDS))
  gate(all(as.matrix(z[WORLDS])>=-1e-12&as.matrix(z[WORLDS])<=1+1e-12)&&
    all(vapply(groups,function(ix)max(abs(colSums(z[ix,WORLDS])-1))<1e-10,logical(1))),"M07_TRANSFORM_MASS")
  z$context<-ctx$context;z<-z[c("context",setdiff(names(z),"context"))]
  z
}
