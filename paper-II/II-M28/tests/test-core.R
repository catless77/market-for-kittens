options(warn=2)
source("R/design28.R")
# Construct two policies with opposite career endpoints, common utility and cap.
# Vertex optima are 6/7 for E and J, zero for C/T. A 50:50 mixture has
# exact sacrifice 3/7, strictly below either deterministic policy's 6/7.
b<-vertices28("p01");b$lower<-b$upper<-c(6/7,6/7,0,0)
g<-list(W=1L,env="w")
s<-spec28(g,b,.1)
V<-matrix(0,2,length(MET11),dimnames=list(NULL,MET11));V[1,"E"]<-1;V[2,"J"]<-1
A<-t(V[,s$index,drop=FALSE])*s$sgn;A[1,]<-1
z<-lp28(cbind(A,s$aux),s$b,c(0,0,s$obj),s)
gate9(near9(z$x[1:2],c(.5,.5),1e-8)&&near9(z$value,5-3/7,1e-8),"M28_ANALYTIC_MIX")
# Interior preference benchmark is convex (not affine). Equal weighting of
# E and J has exact benchmark 3/7, and mixture's sacrifice there is zero.
a<-weightmat28(b);mid<-(a[1,]+a[2,])/2;u<-as.numeric(V[,min27]%*%mid)
gate9(near9(max(u),3/7,1e-12)&&near9(max(u)-mean(u),0,1e-12),"M28_INTERIOR")
# Expand to pure career endpoints. Exact sacrifice grows to .5.
b2<-vertices28("p02");b2$lower<-b2$upper<-c(6/7,6/7,0,0,1,1,0,0)
s<-spec28(g,b2,.1);A<-t(V[,s$index,drop=FALSE])*s$sgn;A[1,]<-1
z<-lp28(cbind(A,s$aux),s$b,c(0,0,s$obj),s)
gate9(near9(z$x[1:2],c(.5,.5),1e-8)&&near9(z$value,4.5,1e-8),"M28_EXPANDED_MIX")
# One common optimizer: no preference sacrifice.
G<-c(E=1,J=1,C=1,T=1,U=.5);b2$lower<-b2$upper<-as.numeric(weightmat28(b2)%*%G)
gate9(near9(regret28(G,b2),c(0,0),1e-12),"M28_COMMON_OPTIMIZER")
# Preserve uncertainty in benchmark values rather than using upper or lower alone.
b2$upper<-b2$upper+1e-8;gate9(near9(regret28(G,b2),c(0,1e-8),1e-12),"M28_INTERVAL")
# LP seed rows include metric bounds even though their objective coefficient is zero.
# Force row generation with 7 identical worlds. The old positive-coefficient-only
# initialization would be unbounded; this must reproduce the analytic answer.
b2$lower<-b2$upper<-c(6/7,6/7,0,0,1,1,0,0);g<-list(W=7L,env=paste0("w",1:7))
s<-spec28(g,b2,.1);V<-V[,rep(seq_len(ncol(V)),each=7L),drop=FALSE]
A<-t(V[,s$index,drop=FALSE])*s$sgn;A[1,]<-1;z<-lp28(cbind(A,s$aux),s$b,c(0,0,s$obj),s)
gate9(near9(z$value,4.5,1e-8),"M28_ROW_GENERATION")
cat("II-M28 analytic preference convexity, mixture, nested sets, common optimizer, interval propagation and row initialization PASS\n")
# The computational shift and t>=0 do not truncate the true optimum.
# Lower-bound every possible realized path by the least period reward
# (including adverse outcomes) plus the least terminal reward.
d<-read11("baseline/m11/config");a<-d$dyn;B<-anchors28();D<-design27()
for(i in seq_len(nrow(D))){
 ca<-D[i,];basic<-d$a$effort[d$a$action=="basic"];ev<-d$slices$cost[1]
 rr<-c(a$wait_reward,a$train_reward,a$build_reward,
       a$wait_reward-basic,a$wait_reward-basic-d$p$worker_flag,
       a$wait_reward-ev,a$wait_reward-ev-d$p$worker_flag,
       a$stop_reward,ca$bridge_reward,-a$default_loss,d$p$wage,
       d$p$wage-d$p$worker_separation,ca$outside_reward,
       -a$distress_loss,-a$recovery_loss)
 terminal<-c(a$terminal_distress,a$terminal_outside,
   as.vector(outer(c(0,a$terminal_job),as.vector(outer(c(0,a$terminal_skill),c(0,a$terminal_evidence),"+")),"+")))
 min_path<-sum(a$discount^(0:(ca$H-1))*min(rr))+a$discount^ca$H*min(terminal)
 stop<-stop26(d,ca);b<-target28(ca$context_id,"p02",B)
 gate9(min_path>=LOW11&&ca$cash>=a$stop_tokens&&min(min_path,stop)>=LOW11&&max(b$upper-b$weight_U*stop)<K28,"M28_OFFSET_NONTRUNCATION")
}
cat("II-M28 utility shift and payoff offset: all 36 contexts path-bound and feasible-stop certificate PASS\n")
