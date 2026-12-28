options(warn=2)
source("R/design29.R")
# Tiny history-price fixture with two root actions. Basic generates two
# histories, bridge one. Each terminal-stage history has two legal actions.
# Explicit enumeration checks the price for every assignment, including
# a restriction on a history that the bridge policy never reaches.
g<-list(H=2L,W=1L)
g$N<-list(data.frame(path="root"),data.frame(path=c("root/basic:hire","root/basic:reject","root/bridge:bridge")),data.frame(path=paste0("leaf",1:6)))
g$M<-list(matrix(1,1,1),matrix(c(.4,.6,1),3,1),matrix(rep(c(.4,.6,1),each=2),6,1))
lk<-function(node,ac,n){
 z<-matrix(0L,n,length(ACTION11));z[cbind(node,match(ac,ACTION11))]<-seq_along(node);z
}
a<-data.frame(node=c(1L,1L),action=c("basic","bridge"))
g$G<-list(list(a=a,e=data.frame(a=c(1L,1L,2L),target=1:3),im=matrix(0,2,1),lookup=lk(a$node,a$action,1)))
a<-data.frame(node=rep(1:3,each=2),action=rep(c("wait","stop"),3))
g$G[[2]]<-list(a=a,e=data.frame(a=1:6,target=1:6),im=matrix(0,6,1),lookup=lk(a$node,a$action,3))
g$F<-matrix(0,6,length(MET11));g$F[,1]<-c(3,1,-1,2,1.8,1.2)
w<-c(1,rep(0,length(MET11)-1))
# Best basic value 3*.4+2*.6=2.4; bridge best 1.8.
gate9(near9(price29(g,w,list())$value,2.4,1e-12),"M29_PRICE_FIXTURE")
root<-splitmask29(g,list(),"root","basic","FIX");other<-splitmask29(g,list(),"root","basic","EXCLUDE")
gate9(near9(price29(g,w,root)$value,2.4,1e-12)&&near9(price29(g,w,other)$value,1.8,1e-12),"M29_ROOT_PARTITION")
h<-"root/basic:hire";a<-splitmask29(g,list(),h,"wait","FIX");b<-splitmask29(g,list(),h,"wait","EXCLUDE")
gate9(near9(price29(g,w,a)$value,2.4,1e-12)&&near9(price29(g,w,b)$value,1.8,1e-12),"M29_HISTORY_PARTITION")
# Explicitly check coverage and overlap for all 16 full prescriptions.
for(i in 1:2)for(j in 1:2)for(k in 1:2)for(l in 1:2){
 r<-if(i==1)data.frame(path=c("root",h,"root/basic:reject"),action=c("basic",c("wait","stop")[j],c("wait","stop")[k]))else data.frame(path=c("root","root/bridge:bridge"),action=c("bridge",c("wait","stop")[l]))
 gate9(compatible29(r,a)||compatible29(r,b),"M29_COMPLETE_PARTITION")
 if(i==2)gate9(compatible29(r,a)&&compatible29(r,b),"M29_UNREACHED_OVERLAP")
}
# Objective-level analytic deterministic vs randomized separation:
# two pure alternatives with conflicting endpoint scores. Both have
# sacrifice 6/7; mixing at .5 produces 3/7. This is an algebra fixture,
# not a physically realizable M27 endpoint specification.
b<-vertices28("p01");b$lower<-b$upper<-c(6/7,6/7,0,0)
G1<-c(E=1,J=0,C=0,T=0,U=0);G2<-c(E=0,J=1,C=0,T=0,U=0)
r1<-regret28(G1,b);r2<-regret28(G2,b);rm<-regret28((G1+G2)/2,b)
gate9(near9(r1,c(6/7,6/7),1e-12)&&near9(r2,r1,1e-12)&&near9(rm,c(3/7,3/7),1e-12),"M29_ANALYTIC_COST")
# t>=0 in EVERY branch, not just branches containing the stop policy.
# Upper bound max vertex B_U - a.s using the inherited global path
# lower bound on utility and nonnegative career endpoints.
d<-read11("baseline/m11/config");a<-d$dyn;B<-anchors28();D<-design27()
for(i in seq_len(nrow(D))){
 ca<-D[i,];basic<-d$a$effort[d$a$action=="basic"];ev<-d$slices$cost[1]
 rr<-c(a$wait_reward,a$train_reward,a$build_reward,a$wait_reward-basic,a$wait_reward-basic-d$p$worker_flag,a$wait_reward-ev,a$wait_reward-ev-d$p$worker_flag,a$stop_reward,ca$bridge_reward,-a$default_loss,d$p$wage,d$p$wage-d$p$worker_separation,ca$outside_reward,-a$distress_loss,-a$recovery_loss)
 terminal<-c(a$terminal_distress,a$terminal_outside,as.vector(outer(c(0,a$terminal_job),as.vector(outer(c(0,a$terminal_skill),c(0,a$terminal_evidence),"+")),"+")))
 min_path<-sum(a$discount^(0:(ca$H-1))*min(rr))+a$discount^ca$H*min(terminal);b<-target28(ca$context_id,"p02",B)
 gate9(min_path>=LOW11&&max(b$upper-b$weight_U*LOW11)<K28,"M29_ALL_BRANCH_OFFSET")
}
cat("II-M29 analytic pricing, root/history partition, unreachable-history overlap, randomization gap, all-branch payoff offset PASS\n")
