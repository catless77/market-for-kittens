source("R/m5.R",encoding="UTF-8");source("R/m6.R",encoding="UTF-8");source(Sys.getenv("M7_CODE","R/m7.R"),encoding="UTF-8")
n<-0L;ck<-function(x,msg){if(!isTRUE(x))stop(paste("FAIL M7:",msg),call.=FALSE);n<<-n+1L}
eq<-function(a,b,tol=1e-7)isTRUE(all.equal(a,b,tolerance=tol,check.attributes=FALSE))
cfg<-m7_config();c<-cfg$constants;pol<-cfg$policies;ref<-pol[1,];organic<-ref;organic$visibility<-"organic";organic$entry<-"closed"
mat<-function(x)matrix(x,nrow=1,dimnames=list(NULL,M7_CLASSES))
pay<-function(f,q,d,l=rep(0,3))list(fixed=mat(f),post=mat(q),delivery=mat(d),loss=mat(l),pi=mat(f+q-d-l))
trace<-function(s,t,k)s$trace[s$trace$month==t&s$trace$practice==k,]
# Proportional allocation must redistribute a saturated group, preserve demand, and handle zero weights.
cap<-rbind(c(.1,.8,.8),c(0,.3,.2),c(0,0,0));w<-rbind(c(.9,.05,.05),c(0,0,0),c(0,0,0))
a<-m7_allocate(cap,w);ck(eq(a[1,],c(.1,.45,.45)),"redistribution after saturation");ck(eq(rowSums(a),c(1,.5,0)),"allocation conservation")
set.seed(270507);for(i in 1:100){cap<-matrix(runif(21,0,.9),7,3);w<-matrix(runif(21),7,3);r<-m7_allocate(cap,w);ck(all(r>=0&r<=cap+1e-8)&&eq(rowSums(r),pmin(rowSums(cap),1)),"randomized allocation conservation")}
# Symmetric economics, symmetric initial condition and rule: no endogenous labeling bias.
s<-m7_sim(pay(rep(80000,3),rep(40000,3),rep(50000,3)),ref,c,1L)
ck(eq(s$share,mat(rep(1/3,3))),"symmetric practices remain symmetric")
ck(eq(rowSums(s$entries),.6)&&eq(rowSums(s$K),1.6),"responsive capacity cap")
ck(all(s$trace$due_post[s$trace$month<=3]==0),"no premature contingent cash")
ck(eq(trace(s,4,"W")$due_post,trace(s,1,"W")$enrolled*40000),"lagged cohort settles at exact month")
ck(all(s$trace$entry[s$trace$month<4]==0),"no early entry")
ck(all(s$trace$enrolled[s$trace$phase=="drain"]==0)&&all(s$trace$subscription[s$trace$phase=="drain"]==0)&&all(s$trace$bid[s$trace$phase=="drain"]==0),"settlement drain closes intake")
ck(eq(sum(s$trace$due_post),sum(s$enrolled)*40000),"all booked postpayments settle")
ck(eq(rowSums(s$enrolled),12),"monthly demand not exceeded")
# Closed entry is an independent institution, not no exit.
o<-m7_sim(pay(rep(80000,3),rep(40000,3),rep(50000,3)),organic,c,1L)
ck(all(o$entries==0)&&eq(rowSums(o$K),1),"closed entry no capital expansion")
ck(all(o$trace$bid==0),"organic no bidding")
# Negative immediate service contribution must respect available cash.
low<-organic;low$capital<-100000
x<-m7_sim(pay(rep(0,3),rep(60000,3),rep(200000,3)),low,c,1L)
ck(eq(trace(x,1,"W")$enrolled,(100000-4000)/3/200000),"cash constrained enrollment")
ck(trace(x,2,"W")$capacity==0&&x$empty,"hard exit before unfinanced subscription")
ck(trace(x,4,"W")$due_post>0&&trace(x,4,"W")$capacity==0,"settlement after exit")
ck(eq(sum(x$trace$due_post),sum(x$enrolled)*60000),"exited obligations drained")
ck(all(is.na(x$share)),"empty market share undefined")
# Soft exit and withdrawal: positive but low reserve following two negative operating months.
x<-m7_sim(pay(rep(0,3),rep(0,3),rep(40000,3)),low,c,1L)
ck(eq(trace(x,3,"W")$exit,(1/3)*c$exit_fraction)&&trace(x,3,"W")$withdraw>0,"soft exit with proportional withdrawal")
# Expected loss is a cost, not a transfer improving cash; no settlement before lag.
x<-m7_sim(pay(rep(80000,3),rep(10000,3),rep(20000,3),c(0,100000,100000)),organic,c,1L)
ck(eq(trace(x,4,"G")$due_loss,trace(x,1,"G")$enrolled*100000)&&trace(x,4,"G")$operating<trace(x,4,"W")$operating,"accountability loss deducted at maturity")
# Different lag gives different liquidity under same static contribution, not a change in eventual unit amounts.
p1<-low;p1$lag<-1;p3<-low;p3$lag<-3
u<-pay(rep(0,3),rep(80000,3),rep(40000,3));a<-m7_sim(u,p1,c,1);b<-m7_sim(u,p3,c,1)
ck(trace(a,2,"W")$due_post>0&&trace(b,2,"W")$due_post==0,"lag stress changes liquidity timing")
ck(sum(a$enrolled)>sum(b$enrolled),"liquidity timing changes fulfilled intake")
# Adaptive bid and affordability checked at every actual trace month.
s<-m7_sim(pay(c(100000,20000,60000),c(40000,10000,80000),c(40000,20000,30000)),ref,c,1L)
for(k in M7_CLASSES)for(t in 2:ref$months) {
  cur<-trace(s,t,k);pr<-trace(s,t-1,k);expected<-min(c$bid_max,max(c$bid_min,pr$request*if(pr$operating>=0&&pr$utilization<c$bid_utilization)c$bid_up else c$bid_down))
  ck(eq(cur$request,expected),"adaptive request correspondence")
  available<-cur$cash_open+cur$due_post-cur$due_loss-cur$withdraw+cur$inject-cur$subscription
  ck(cur$bid<=c$bid_cash_fraction*max(available,0)+1e-7,"bid reserve cap")
}
# Independent joint feasibility of all M6 assumptions; static endpoint bridge on exact same worlds.
z<-data.frame(F=c(100,50,0),A=c(300,0,0),C=c(100,0,0),D=c(200,20,10),V=c(200,50,0),q0=c(1/3,NA,NA),royalty=c(.1,0,.25),defined=TRUE)
cf<-m6_config();for(i in seq_len(nrow(cf$grid))) {
  b<-m6_bounds(z,m6_pars(cf,cf$grid[i,]));L<-b$limits
  for(w in M7_WITNESSES) {
    j<-m7_joint(z,L,w);p<-m7_pay(z,j,b)
    ck(all(j$q>=0&j$q<=1),"joint fraction feasibility")
    if(L$ordered)ck(all(j$q[,"G"]<=j$q[,"W"]&j$q[,"B"]<=j$q[,"W"]),"joint shared order")
    if(L$coupled)ck(all(j$k[,"W"]==j$k[,"G"]&j$k[,"W"]==j$k[,"B"]),"joint shared parity")
    for(k in names(M6_PAIRS)){ij<-M6_PAIRS[[k]];delta<-p$pi[,ij[1]]-p$pi[,ij[2]];ck(all(delta>=b$pair[[k]]$lo-1e-7&delta<=b$pair[[k]]$hi+1e-7),"joint payoff inside partial bounds")}
  }
}
# Incomplete seed-cell and empty market are not promoted to shares or robust displacement.
z<-data.frame(defined=c(TRUE,TRUE,TRUE,TRUE,FALSE,TRUE));lay<-data.frame(scope="main",cell=1,market="X")
sim<-list(K=matrix(rep(c(0,.5,.5),each=6),6,3,dimnames=list(NULL,M7_CLASSES)),share=matrix(rep(c(0,.5,.5),each=6),6,3,dimnames=list(NULL,M7_CLASSES)),served=rep(1,6),enrolled=m7_zero(6),entries=m7_zero(6),exits=m7_zero(6),cash=m7_zero(6),op=m7_zero(6),empty=c(TRUE,FALSE,FALSE,FALSE,FALSE,FALSE))
a<-m7_cell(z,lay,sim,ref,1,"center",rep(TRUE,6),rep(FALSE,6),c)
ck(a$defined==5&&a$nonempty==4&&a$empty==1&&a$W_disp_count==4,"empty and undefined not displaced")
d<-rbind(a,transform(a,scope="stress",cell=97));m<-m7_market(d);ck(all(is.na(m$W_displacement_all))&&all(is.na(m$coexistence_all)),"incomplete not promoted")
cat("PASS:",n,"M7 dynamic, joint-feasibility and accounting assertions\n")
