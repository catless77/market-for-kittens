for(f in c("m5","m6","m7"))source(paste0("R/",f,".R"),encoding="UTF-8");source(Sys.getenv("M8_CODE","R/m8.R"),encoding="UTF-8")
n<-0L;ck<-function(x,msg){if(!isTRUE(x))stop(paste("FAIL M8:",msg),call.=FALSE);n<<-n+1L};eq<-function(x,y,tol=1e-8)isTRUE(all.equal(x,y,tolerance=tol,check.attributes=FALSE))
ck(eq(vapply(1:4,function(i)m8_halton(i,2),numeric(1)),c(.5,.25,.75,.125)),"radical inverse")
ck(eq(vapply(1:4,function(i)m8_halton(i,3),numeric(1)),c(1/3,2/3,1/9,4/9)),"radical inverse base three")
conf<-m8_config();mc<-m7_config();cfg<-m6_config();pol<-mc$policies[mc$policies$design=="policy",];ctx<-conf$contexts[1,]
z<-data.frame(scope="main",cell=1:3,market="X",seed=270501,F=c(15000,100,0),A=c(300000,300,0),C=c(200000,100,0),D=c(100000,100,0),V=c(215000,200,0),q0=c(2/3,1/3,NA),royalty=c(.1,0,.25),defined=TRUE)
set.seed(270508)
for(i in seq_len(nrow(cfg$grid))) {
  b<-m6_bounds(z,m6_pars(cfg,cfg$grid[i,]));L<-b$limits
  for(w in c(M8_POINTS,"H07","H08","random")) {
    U<-if(w=="random")matrix(runif(nrow(z)*12),nrow(z),12,dimnames=list(NULL,M8_U))else m8_u(w,L);j<-m8_joint(U,L)
    if(w%in%M7_WITNESSES)ck(identical(j,m7_joint(z,L,w)),"exact M7 joint point replay")
    ck(all(j$q>=0&j$q<=1),"feasible fractions")
    if(L$ordered)ck(all(j$q[,2]<=j$q[,1]&j$q[,3]<=j$q[,1]),"joint order feasibility")
    if(L$coupled)ck(all(j$k[,2]==j$k[,1]&j$k[,3]==j$k[,1]),"joint cost equality")
    pi<-m7_pay(z,j,b)$pi
    for(k in names(M6_PAIRS)){ij<-M6_PAIRS[[k]];d<-pi[,ij[1]]-pi[,ij[2]];ck(all(d>=b$pair[[k]]$lo-1e-6&d<=b$pair[[k]]$hi+1e-6),"M6 sharp static correspondence")}
  }
}
b<-m6_bounds(z,m6_pars(cfg,cfg$grid[1,]));bad<-m8_u("center",b$limits);bad[1,1]<-1.1;ck(grepl("coordinate domain",tryCatch({m8_joint(bad,b$limits);""},error=function(e)conditionMessage(e))),"reject out of box")
# Raw absence is structurally absorbing under M7; a seed is different from spontaneous class entry.
u<-m8_u("center",b$limits);zero<-conf$contexts[conf$contexts$context=="w_zero",];seed<-conf$contexts[conf$contexts$context=="w_seed",]
a<-m8_run(z,b,u,pol[16,],mc$constants,zero);ck(all(a$v[,"Wcap"]==0&a$v[,"Wserved"]==0),"zero initial class absorbing")
a<-m8_run(z,b,u,pol[16,],mc$constants,seed);ck(any(a$v[,"Wserved"]>0),"positive seed permits participation")
# Separate physical outcomes from conditional share: collapse cannot be a favorable share objective.
v<-cbind(Wcap=c(0,.1,.4),Wserved=c(0,.1,.4),served=c(0,.6,.7),Wshare=c(NA,.1,.5),capacity=c(0,1,1));st<-cbind(weak=c(TRUE,FALSE,TRUE),strict=c(TRUE,FALSE,FALSE))
ck(eq(m8_score(v,st,rep("weak_share",3)),c(Inf,Inf,.5)),"weak share guards absent and non-dominant")
ck(eq(m8_score(v,st,rep("strict_share",3)),rep(Inf,3)),"strict share guards absent and weak only")
# Matched regret and Pareto equality/strictness, not a weighted composite.
x<-rbind(c(.1,.4,.7),c(.5,.2,.3));ck(eq(m8_regret(x),rbind(c(.6,.3,0),c(0,.3,.2))),"matched nonnegative regret")
ck(identical(m8_front(rbind(c(0,1,1),c(1,0,1),c(1,1,1),c(0,1,1))),c(TRUE,TRUE,FALSE,TRUE)),"Pareto strict improvement with ties")
# Explicit proposition and domain guard, paid/organic paired on identical scenario settings.
meta<-data.frame(id=c("a","b","c"),market="X",weak=TRUE,strict=TRUE,init_W=c(1/3,1/3,0));v<-array(.5,c(3,16,5),dimnames=list(NULL,pol$policy,M8_METRICS));v[1,,"Wshare"]<-.05;v[2,,"Wshare"]<-NA;v[2,,"capacity"]<-0;v[3,,"Wshare"]<-0
v[,pol$policy[pol$visibility=="organic"],"served"]<-.9;v[,pol$policy[pol$visibility=="paid"],"served"]<-.4
f<-m8_falsify(meta,v,"fixture",pol);ck(f$eligible[f$target=="F1"]==16&&f$counterexamples[f$target=="F1"]==16,"initially absent and collapse excluded from displacement")
ck(f$counterexamples[f$target=="F4"]==16&&f$scenario[f$target=="F4"]=="b","collapse distinct strict dominance risk")
ck(f$counterexamples[f$target=="F5"]==24&&eq(f$largest_violation[f$target=="F5"],.5),"matched paid direction")
ck(f$status[f$target=="F8"]=="NOT_FALSIFIED_IN_FINITE_SEARCH","absence not certificate")
r<-m8_policy_roll(meta,v,"adaptive");rb<-transform(r,domain="boundary",min_Wcap=-1,regret_Wcap=100);c0<-m8_combine_roll(rbind(r,rb));ck(eq(c0$min_Wcap,r$min_Wcap)&&all(c0$regret_Wcap<100),"boundary excluded from preservation robustness")
# Projected local search on actual production simulator using a single fixed policy and broad M6 box.
zs<-z[1,,drop=FALSE];zs$F<-50000;zs$D<-150000;zs$V<-250000;a<-list(z=zs,m6=cfg,m7=mc,m8=conf,pol=pol[1,,drop=FALSE]);row<-data.frame(world=1L,regime=66L,market="X",point="W_corner",target="Wserved",anchor_score=0,origin="reference_anchor",source_policy="p16");row<-m8_add_u(a,row)
search<-m8_local(a,row);ck(search$attempted>0&&search$accepted>0&&search$final_score<search$initial_score-M8_EPS,"local strictly adverse witness")
ck(all(as.matrix(search[M8_U])>=0&as.matrix(search[M8_U])<=1),"local projected feasibility")
# Actual tensor sensitivity on one market with constant and incomplete outcomes, analytically known policy factor.
a<-list(z=data.frame(market="X",scope="main",cell=1:96),m5=list(grids=list(main=m5_grid())),m6=cfg,pol=pol)
base<-array(0,c(96,99,3,16,5),dimnames=list(NULL,as.character(cfg$grid$regime),M8_BASE,pol$policy,M8_METRICS));for(i in 1:16)base[,,,i,"Wcap"]<-as.numeric(pol$visibility[i]=="paid");base[1,1,1,1,"Wshare"]<-NA
ss<-m8_sensitivity(a,list(base=base,base_ids=1:96));w<-ss[ss$metric=="Wcap"&ss$factor=="M7_visibility",];ck(eq(w$first_order,1)&&eq(w$total_order,1),"finite tensor main factor")
ck(all(ss$status[ss$metric=="served" ]=="undefined_constant"),"constant sensitivity undefined")
ck(all(ss$status[ss$metric=="Wshare"]=="undefined_empty_share"),"conditional share incomplete sensitivity undefined")
cat("PASS:",n,"M8 feasible-coordinate, dynamic-boundary, search, pairing, regret and sensitivity assertions\n")
