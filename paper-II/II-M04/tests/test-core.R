source("R/core.R");source("R/model.R")
near<-function(a,b,tol=1e-9)stopifnot(length(a)==length(b),all(abs(a-b)<=tol*pmax(1,abs(b))))
bad<-function(expr,code){
  err<-tryCatch({force(expr);NULL},error=identity)
  stopifnot(inherits(err,"error"),grepl(code,conditionMessage(err),fixed=TRUE))
}
near(funnel(.3,c(.2,.3,.5),rep(0,3),rep(1,3),.9),c(1,0,0,0))
near(funnel(.3,c(.2,.3,.5),rep(1,3),rep(1,3),.9),c(.7,0,.03,.27))
near(funnel(.3,c(.2,.3,.5),rep(1,3),rep(0,3),.9),c(.7,.3,0,0))
bad(funnel(1.1,c(.2,.3,.5),rep(1,3),rep(1,3),.9),"M04_FUNNEL_DOMAIN")
bad(funnel(.3,c(.2,.3,.4),rep(1,3),rep(1,3),.9),"M04_FUNNEL_DOMAIN")
bad(funnel(.3,c(.2,.3,.5),rep(1,3),rep(1,3),-1),"M04_FUNNEL_DOMAIN")
# Create explicit tiny transition rows, embedded in a 10-state model.
toy<-function(world,action,reward,prob){
  p<-setNames(c(prob,1-prob,rep(0,8)),S)
  data.frame(world=world,action=action,reward=reward,as.list(p),check.names=FALSE)
}
r<-rbind(toy("A","wait",0,0),toy("B","wait",1,1))
v<-c(0,1,rep(0,8))
b<-bellman(r,v,1,c("A","B"),"wait")
# Both joint rows have value 1; minimizing reward and continuation separately would yield 0.
near(b$value,1);stopifnot(b$worst=="A;B",is.na(b$margin))
r2<-rbind(r,transform(r,action="learn"))
b<-bellman(r2,v,1,c("A","B"),c("wait","learn"))
stopifnot(b$action=="wait",sum(b$best)==2);near(b$margin,0)
bad(bellman(r[-1,],v,1,c("A","B"),"wait"),"M04_BELLMAN_KEY")
bad(bellman(transform(r,U0=1),v,1,c("A","B"),"wait"),"M04_BELLMAN_ROWS")
# A genuinely rectangular adversary can switch world. Fixed A and fixed B both
# yield 10 across two periods; the stagewise adversary yields 0.
q1<-rbind(toy("A","wait",0,1),toy("B","wait",10,1))
q2<-rbind(toy("A","wait",10,1),toy("B","wait",0,1))
last<-bellman(q2,rep(0,10),1,c("A","B"),"wait")$value
near(bellman(q1,rep(last,10),1,c("A","B"),"wait")$value,0)
for(w in c("A","B")){
  last<-bellman(q2,rep(0,10),1,w,"wait")$value
  near(bellman(q1,rep(last,10),1,w,"wait")$value,10)
}
# Exhaust all deterministic state-time policies and all deterministic state-time
# world assignments of a 2-state, 2-action, 2-world, 3-stage game.
# Once the player's policy is fixed, nature's state-time assignment suffices,
# since it knows the policy's action.
tab<-array(0,c(3,2,2,2,3))
for(t in 1:3)for(i in 1:2)for(a in 1:2)for(w in 1:2){
  prob<-((4*t+3*i+2*a+w)%%9+1)/10
  tab[t,i,a,w,]<-c((2*t+i-2*a+3*w)%%7/5-.5,prob,1-prob)
}
pols<-as.matrix(expand.grid(rep(list(1:2),6)));count<-0
# Vectorized value computation for all 64 nature assignments per fixed policy.
ref<-matrix(NA_real_,nrow(pols),2)
for(j in seq_len(nrow(pols))){
  vv<-matrix(rep(c(.1,.8),each=nrow(pols)),nrow(pols),2)
  for(t in 3:1){
    vnew<-vv
    for(i in 1:2){
      slot<-(t-1)*2+i;a<-pols[j,slot]
      for(w in 1:2){
        z<-tab[t,i,a,w,];ii<-pols[,slot]==w
        vnew[ii,i]<-z[1]+.91*(z[2]*vv[ii,1]+z[3]*vv[ii,2])
      }
    }
    vv<-vnew
  }
  ref[j,]<-apply(vv,2,min);count<-count+nrow(pols)
}
v<-c(.1,.8,rep(0,8))
for(t in 3:1){
  vnew<-v
  for(i in 1:2){
    rr<-list()
    for(a in 1:2)for(w in 1:2)rr[[length(rr)+1]]<-toy(c("A","B")[w],c("wait","learn")[a],tab[t,i,a,w,1],tab[t,i,a,w,2])
    vnew[i]<-bellman(bind(rr),v,.91,c("A","B"),c("wait","learn"))$value
  }
  v<-vnew
}
near(v[1:2],apply(ref,2,max))
cat("PASS explicit",count,"policy/adversary pairs; joint-row minimization, switching nature, tie and domain checks\n")
# Rebuild full M03 bridge and verify the one-shot candidate stages.
d<-read_design();br<-bridge(d);stopifnot(nrow(br)==1008,max(br$max_abs_error)<1e-8)
ker<-kernel(d);near(rowSums(ker[S]),rep(1,nrow(ker)))
stopifnot(all(ker$search==ker$none+ker$rejected+ker$early_exit+ker$entry | abs(ker$search-ker$none-ker$rejected-ker$early_exit-ker$entry)<1e-12))
s<-ker[ker$state=="U0"&ker$action=="learn"&ker$world=="contraction"&ker$t==1,]
near(c(s$U0,s$U1,s$reward),c(.55,.45,0))
s<-ker[ker$state=="E0_00"&ker$world=="contraction"&ker$t==1,]
near(as.numeric(s[c("U0","U1","E1_00","E1_10")]),c(.08,.02,.72,.18))
stopifnot(s$wage==.65)
s<-ker[ker$state=="E1_10"&ker$world=="contraction"&ker$t==1,]
near(c(s$wage,s$U1,s$E1_10),c(1.30,.04,.96))
near(terminal(d),c(0,.25,.325,.325,.75,.75,.425,.425,.9,.9))
# No jobs available: no search entry and terminal employment for an unemployed
# initial state exactly zero. Training may still have continuation value.
d0<-d;d0$w<-d0$w[1,];d0$w[c("J_early","J_middle","J_late")]<-0;d0$h<-1
k0<-kernel(d0)
stopifnot(all(k0$entry==0),all(k0$none[k0$search==1]==1))
k0$reward<-0
p0<-solve(k0,as.numeric(E),1,1,"zero","all",d0$w$world,"employment")
near(p0$value[1,c("U0","U1")],c(0,0))
# Noncanonical support-boundary counterexample: F cohort absent in M03 and
# the single marginal candidate's F action is an extrapolation, not observed.
# Demonstrates that the unrestricted action is not silently disabled.
d1<-d;d1$h<-1;d1$w<-d1$w[1,];d1$w$F<-0;d1$w$cost<-.35;d1$w$J_early<-100
k1<-kernel(d1);k1$reward<-0
p1<-solve(k1,as.numeric(E),1,1,"witness.all","all",d1$w$world,"employment")
p2<-solve(k1,as.numeric(E),1,1,"witness.truthful","truthful",d1$w$world,"employment")
stopifnot(p1$act[1,"U1"]=="inaccurate_search",p1$value[1,"U1"]>p2$value[1,"U1"]+1e-6)
cat("PASS 1008 M03 strata bridges, 1200 transition rows, wage/skill/retention timing, zero capacity and noncanonical support-boundary witness\n")
# Canonical structural checks, not observations.
p<-read.csv("expected/policy.csv");q<-read.csv("expected/evaluation.csv");b<-read.csv("expected/bounds.csv")
a<-p[p$set=="all",];tr<-p[p$set=="truthful",];a$key<-sub("[.]all$","",a$policy);tr$key<-sub("[.]truthful$","",tr$policy)
idx<-match(key(a,c("H","key","t","state")),key(tr,c("H","key","t","state")))
stopifnot(!anyNA(idx),all(a$action==tr$action[idx]),!any(grepl("inaccurate_search",a$ties)))
near(a$value,tr$value[idx])
rb<-q[!is.na(q$rectangular_bound),];value<-ifelse(rb$objective=="utility",rb$value,rb$employed_end)
stopifnot(all(value>=rb$rectangular_bound-1e-9),all(q$regret_utility>=0),all(q$regret_employment>=0))
stopifnot(all(q$employed_end>=-1e-12&q$employed_end<=1+1e-12))
cat("PASS",nrow(a),"matched unrestricted/truthful decisions, no canonical inaccurate action tie, fixed-world robust bound and state probabilities\n")
