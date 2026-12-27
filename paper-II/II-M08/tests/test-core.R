source("R/design.R");source("R/graph.R");source("R/solve.R")
n<-0L;ck<-function(x){gate(x,paste("CORE",n+1));n<<-n+1L}
d<-read8()
ck(close(colSums(d$Q),rep(1,4)))
for(j in 1:4){
  market<-(0:3)%%2==(j-1)%%2;bundle<-(0:3)%/%2==(j-1)%/%2
  ck(close(sum(d$Q[market,j]),d$info$market_accuracy))
  ck(close(sum(d$Q[bundle,j]),d$info$bundle_accuracy))
  ck(identical(as.numeric(sprintf("%a",d$Q[,j])),unname(d$Q[,j])))
}
for(ix in split(seq_len(nrow(d$ev)),key(d$ev,c("context","t","state","action")))){
  ck(close(colSums(d$ev[ix,W8]),rep(1,4)))
}
# Root conditional mass and posterior, including uninformative root merger.
ctx<-d$ctx[1,];ctx$H<-1
for(f in c("none","probe","free","perfect")){
  r<-roots8(d,ctx,4,f);ck(close(colSums(r$R),rep(1,4)))
  ck(close(as.numeric(as.matrix(r$n[P8])),as.numeric(r$R/rowSums(r$R))))
}
d0<-d;d0$Q[,]<-.25;r<-roots8(d0,ctx,4,"free")
ck(nrow(r$n)==1&&close(as.numeric(r$R),rep(1,4)))
# Independent analytical toy: two opposed search actions, four worlds.
# Rewards common on each event; world only changes chance of terminal career E.
toy<-function(d,H){
  d$ctx<-d$ctx[1,];d$ctx$H<-H;z<-list()
  for(t in seq_len(H))for(a in c("wait","learn",SEARCH8)){
    up<-if(a%in%c("search","evidence_search")&&H==2&&t==1)9 else 1
    if(a%in%c("search","evidence_search")){
      good<-if(a=="search")c(1,0,1,0)else c(0,1,0,1)
      v<-data.frame(context="matched",t=t,state="U0",action=a,observation=c("hit","miss"),to=c("E1_11","U0"),reward=0,upfront=up,cash_delta=-up)
      v<-cbind(v,setNames(as.data.frame(rbind(good,1-good)),W8))
    }else{
      v<-cbind(data.frame(context="matched",t=t,state="U0",action=a,observation="none",to="U0",reward=if(a=="wait").12 else 0,upfront=up,cash_delta=-up),setNames(as.data.frame(matrix(1,1,4)),W8))
    }
    z[[length(z)+1L]]<-v
  }
  d$ev<-bind(z);d
}
w<-c(rep(.25,4),rep(0,20));gamma<-d$g$discount;vE<-d$tv$value[d$tv$state=="E1_11"]
x<-toy(d,1);vals<-sapply(c("none","probe","free","perfect"),function(f){g<-graph8(x,x$ctx,2,f);price8(g,w,"truthful","off",0)$value})
ck(close(vals,c(.5,.5,.8,1)*gamma*vE))
# Free uninformative signal is value-equivalent to no information.
x0<-x;x0$Q[,]<-.25;ck(close(price8(graph8(x0,x0$ctx,2,"free"),w,"truthful","off",0)$value,vals[1]))
# In the two-period toy only wait/diagnosis is worthwhile at t=1. The
# information option is actually valuable and a utility fee reduces that gain.
x<-toy(d,2);g0<-graph8(x,x$ctx,2,"none");gp<-graph8(x,x$ctx,2,"probe");gf<-graph8(x,x$ctx,2,"free");gi<-graph8(x,x$ctx,2,"perfect")
v0<-.12+.5*gamma^2*vE;vf<-.12+.8*gamma^2*vE;vi<-.12+gamma^2*vE
ck(close(price8(g0,w,"truthful","off",0)$value,v0))
ck(close(price8(gp,w,"truthful","off",0)$value,vf))
ck(close(price8(gp,w,"truthful","off",.03)$value,vf-.03))
ck(close(price8(gf,w,"truthful","off",0)$value,vf))
ck(close(price8(gi,w,"truthful","off",0)$value,vi))
ck(close(price8(gp,w,"truthful","off",1)$value,v0))
p<-price8(gp,w,"truthful","off",0);ev<-eval8(gp,p$choice,0);ck(all(ev$rules$action[ev$rules$t==1]=="probe")&&close(ev$v[21:24],rep(1,4)))
for(t in seq_len(gp$H)){a<-gp$L[[t]]$a;nn<-gp$N[[t]];ck(all(nn$probed[a$node[a$action=="probe"]]==0))}
P<-diag(4);rownames(P)<-W8
for(f in list(g0,gp,gf,gi)){
  pool<-seed8(f,"truthful","off",0);s<-solve8(pool,P,0,1)
  ck(s$status=="OPTIMAL_CERTIFIED"&&close(s$b$primal,price8(f,w,"truthful","off",0)$value))
}
# Direct stop trajectory: exit is not target career employment.
ctx<-d$ctx[1,];g<-graph8(d,ctx,1,"none");choice<-lapply(seq_len(g$H),function(t){
  a<-g$L[[t]]$a;n0<-g$N[[t]]
  desired<-ifelse(n0$state=="O","outside_work",ifelse(n0$state=="X","distress",ifelse(startsWith(n0$state,"E"),"work",ifelse(n0$cash>=1,"stop","default"))))
  match(paste(seq_len(nrow(n0)),desired),paste(a$node,a$action))
})
ev<-eval8(g,choice,0);val<-d$o$activation_reward+sum(gamma^(1:3))*d$o$flow_reward+gamma^4*d$o$terminal_value
ck(close(ev$v,c(rep(val,4),rep(0,12),rep(1,4),rep(0,4))))
ck(all(ev$rules$action[ev$rules$t==1]=="stop"))
ck(all(ev$rules$action[ev$rules$t>1]=="outside_work"))
ck(price8(g,w,"truthful","on",0)$value>=price8(g,w,"truthful","off",0)$value)
# Phase I ever-distress, not terminal distress or outside employment.
P<-diag(4);rownames(P)<-W8
M<-rbind(c(rep(1,4),rep(.4,4),rep(.8,4),rep(0,12)),c(rep(.2,4),rep(0,20)))
master_toy<-function(P,M,e,d,phase){s<-spec8(P,e,d,phase);A<-s$W%*%t(M);A[1,]<-1;small_lp(cbind(A,s$aux),s$b,c(rep(0,nrow(M)),s$obj))}
a<-master_toy(P,M,.2,.4,2);ck(close(a$x[1:2],c(.5,.5))&&close(a$value+LOW8,.6))
a<-master_toy(P,M,.3,.2,1);ck(close(a$value,-2/15))
a<-master_toy(P,M[1,,drop=FALSE],.2,0,1);ck(close(a$value,-.8))
cat("CORE PASS:",n,"checks; signal marginals/exact encoding, event masses, analytical information and fee controls, stopping and robust LP\n")
