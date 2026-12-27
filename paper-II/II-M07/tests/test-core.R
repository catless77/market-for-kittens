source("R/design.R");source("R/graph.R");source("R/solve.R")
n<-0L;ck<-function(x){gate(x,paste("CORE",n+1));n<<-n+1L}
d<-read7()
for(i in seq_len(nrow(d$contexts))){
  ctx<-d$contexts[i,];z<-transform_events(d,ctx);o<-d$ev[d$ev$pair==ctx$pair&d$ev$t<=ctx$H,]
  ck(identical(z$base_L,o$p_left)&&identical(z$base_R,o$p_right))
  ck(all(z$upfront==o$upfront+ctx$search_extra_tokens*(z$action%in%search_actions)))
  ck(close(z$reward,o$reward-ctx$search_extra_loss*(z$action%in%search_actions)))
  ck(all(z$cash_delta==o$cash_delta-ctx$search_extra_tokens*(z$action%in%search_actions)))
  for(ix in split(seq_len(nrow(z)),key(z,c("t","state","action")))){
    ck(close(colSums(z[ix,WORLDS]),rep(1,4)))
    for(w in WORLDS)ck(identical(as.numeric(sprintf("%a",z[ix,w])),z[ix,w]))
  }
}
# Exact closed-form three-period recovery trajectory with one attempt.
ctx<-d$contexts[1,];ctx$H<-3;z<-transform_events(d,ctx);g<-graph7(d,ctx,z,0)
choice<-lapply(seq_len(g$H),function(t){
  a<-g$L[[t]]$a;nn<-g$N[[t]];desired<-ifelse(nn$state=="X",ifelse(nn$used==0&t==2,"recover","distress"),ifelse(nn$cash>=1,"wait","default"))
  match(paste(seq_len(nrow(nn)),desired),paste(a$node,a$action))
})
# Only active nodes need valid selected actions.
v<-eval7(g,choice)$v;q<-rep(d$bundles$recovery_success,each=2);gamma<-d$g$discount
want<-c(rep(-d$l$distress_entry_loss-gamma*d$rec$attempt_loss,4)+gamma^2*(q*.12-(1-q)*d$l$distress_flow),
  rep(0,4),rep(1,4),1-q)
ck(close(v,want))
for(t in seq_len(g$H)){
  a<-g$L[[t]]$a;nn<-g$N[[t]]
  ck(all(nn$state[a$node[a$action=="recover"]]=="X"&nn$used[a$node[a$action=="recover"]]==0))
  ck(all(nn$ever[nn$state=="X"]==1))
}
w<-c(rep(.25,4),rep(0,12));on<-price7(g,w,"truthful","on");off<-price7(g,w,"truthful","off")
ck(on$value>=off$value-1e-10)
ck(all(eval7(g,off$choice)$rules$action!="recover"))
ck(close(on$value,sum(w*eval7(g,on$choice)$v)))
# Cost sensitivity and one-period mask: intentionally constructed high payoff
# action (negative control: the all-action solver must not secretly mask it).
ctx<-d$contexts[1,];ctx$H<-1;z<-transform_events(d,ctx);z$reward[z$action=="inaccurate_search"]<-3
g<-graph7(d,ctx,z,6)
a<-price7(g,w,"all","off");b<-price7(g,w,"truthful","off")
ck(eval7(g,a$choice)$rules$action[1]=="inaccurate_search"&&a$value>b$value)
ck(eval7(g,b$choice)$rules$action[1]!="inaccurate_search")
# Analytical master examples independently specified in metrics.
P<-diag(4);rownames(P)<-WORLDS
M<-rbind(c(rep(1,4),rep(.4,4),rep(.8,4),rep(0,4)),c(rep(.2,4),rep(0,12)))
solve_toy<-function(M,P,e,d,phase){
  s<-spec7(P,e,d,phase);A<-s$W%*%t(M);A[1,]<-1
  small_lp(cbind(A,s$aux),s$b,c(rep(0,nrow(M)),s$obj))
}
a<-solve_toy(M,P,.2,.4,2)
ck(a$status=="OPTIMAL"&&close(a$x[1:2],c(.5,.5))&&close(a$value+LOW7,.6))
a<-solve_toy(M,P,.3,.2,1);ck(close(a$value,-2/15))
# Zero terminal distress does NOT make high ever-distress feasible.
a<-solve_toy(M[1,,drop=FALSE],P,.2,0,1);ck(close(a$value,-.8))
# Opposed structural-world utilities favor interior randomization.
M<-rbind(c(1,1,0,0,rep(0,12)),c(0,0,1,1,rep(0,12)))
a<-solve_toy(M,P,0,1,2);ck(close(a$x[1:2],c(.5,.5))&&close(a$value+LOW7,.5))
cat("CORE PASS:",n,"checks; all event groups, exact hex, accounting and recovery, action masks, analytical robust mixtures\n")
