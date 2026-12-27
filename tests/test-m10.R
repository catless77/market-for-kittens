for(f in c("m5","m6","m9"))source(paste0("R/",f,".R"),encoding="UTF-8")
source(Sys.getenv("M10_CODE","R/m10.R"))
n<-0L;ck<-function(x,msg){if(!isTRUE(x))stop("FAIL M10: ",msg,call.=FALSE);n<<-n+1L};eq<-m9_near
c9<-m9_config()$constants;c10<-m10_config();co<-c10$constants;pol<-c10$policies
ad<-list(catalog=m9_catalog(m9_config()))
ct<-m10_catalog(ad,c10);p<-ct$parameters[ct$contexts$context=="baseline_adaptive",];p$horizon<-20
w<-data.frame(world=1,scope="main",cell=1,market="GO",seed=270501,enrolled=100,royalty=.1,F=50000,A=30000,D=40000,V=65000,q0=.6,completed=80,placed=25,monthly_offer_cap=1,anchor=200000,salary_scale=1,salary=200000,complete=.8,vac=.25,due=120000,q=.6)
s<-m9_states();z<-m10_prepare(w,p,c9);x<-m10_initial(z,p,TRUE,co)
ck(nrow(ct$contexts)==403&&sum(ct$contexts$design=="core")==384,"exact settings")
ck(eq(sum(z$m0),w$complete*(1+p$out_ratio))&&eq(sum(z$delta),0)&&all(z$m0[,s$Fstar==1]==0),"latent population partition")
ck(all(z$delta[,s$Fstar==1&s$experience==1]==0)&&eq(sum(z$delta[,s$Fstar==1]),w$complete*(1-p$exp_m)),"binary experience restriction")
ck(eq(x[1,],c(co$a_high,co$o_init,co$trust_init,p$audit_floor,p$test_floor,w$vac)),"initial state")
r<-m10_step(x,z,p,co,1,FALSE,pol);v<-r$v;nx<-r$x
ck(eq(v[,"false_applicants"],w$complete*(1-p$exp_m)*co$a_high),"actual claims from prophecy and support")
ck(eq(v[,"novice_pool"],w$complete*p$out_ratio*(1-p$exp_o)*co$o_init),"outside participation")
ck(eq(v[,"inflation"],v[,"false_applicants"]/v[,"applicants"]),"inflation definition")
ck(eq(v[,"hires"],v[,"retained"]+v[,"fail"]+v[,"discovery_sep"]),"separation partition")
ck(eq(v[,"hires"],v[,"outside_hires"]+v[,"mentored_hires"])&&eq(v[,"retained"],v[,"outside_retained"]+v[,"mentored_retained"]),"group conservation")
ck(eq(v[,"novice_access"],v[,"novice_retained"]/z$novice_potential),"fixed potential denominator")
ck(eq(v[,"resource_balance"],v[,"employer_surplus"]+v[,"mentee_cash"]+v[,"outside_wages"]+v[,"mentor_contribution"]+v[,"royalty"]),"transfer cancellation fixture")
ck(eq(v[,"post"],(v[,"mentored_retained"]+(v[,"mentored_hires"]-v[,"mentored_retained"])*p$post_fail)*w$due*w$q/w$salary),"post collection")
ck(eq(nx[,"vacancy"],w$vac+p$reopen*(v[,"fail"]+v[,"discovery_sep"])),"replacement recursion")
f<-v[,"high_flags"]/v[,"high_verified"];rate<-v[,"novice_retained"]/v[,"novice_pool"]
ta<-plogis(co$bias+p$peer*(v[,"declared_high"]/v[,"applicants"]-.5)+p$pressure*(co$opp_ref-rate)-co$deterrence*f)
ck(eq(nx[,"a"],(1-p$a_rate)*x[,"a"]+p$a_rate*ta),"public candidate feedback")
ck(eq(nx[,"o"],(1-p$entry_rate)*x[,"o"]+p$entry_rate*plogis(co$entry_bias+co$entry_beta*(rate-co$opp_ref))),"truthful participation feedback")
ck(eq(nx[,"trust"],(1-co$trust_rate)*x[,"trust"]+co$trust_rate*(1-f)),"observed trust update")
re<-min(1,p$response*(1-nx[,"trust"]+(v[,"fail"]+v[,"discovery_sep"])/v[,"hires"]))
ck(eq(nx[,"audit"],(1-p$policy_rate)*x[,"audit"]+p$policy_rate*(p$audit_floor+(p$audit_cap-p$audit_floor)*re)),"adaptive employer audit")
ck(eq(nx[,"test"],(1-p$policy_rate)*x[,"test"]+p$policy_rate*(p$test_floor+(p$test_cap-p$test_floor)*re)),"adaptive employer assessment")
ck(eq(v[,"test_cost"],v[,"interviewed"]*p$test_c*(1+co$test_multiplier*x[,"test"])),"assessment intensity cost")
rt<-m10_step(x,z,p,co,1,TRUE,pol)
ck(all(rt$v[,c("false_applicants","false_hires","discovery_sep","inflation")]==0)&&eq(rt$v[,"applicants"],v[,"applicants"]),"truth intervention same initial pool")
p0<-p;p0$fac<-0
a<-m10_sim(w,p0,TRUE,FALSE,co,c9,pol,TRUE);b<-m10_sim(w,p0,TRUE,TRUE,co,c9,pol,TRUE)
ck(eq(as.matrix(a$trace),as.matrix(b$trace)),"no support identical trajectories")
p0<-p;p0$entry_rate<-0;p0$a_rate<-0;p0$policy_rate<-0
a<-m10_sim(w,p0,TRUE,FALSE,co,c9,pol,TRUE)
ck(all(a$trace$a==co$a_high&a$trace$o==co$o_init&a$trace$audit==p$audit_floor&a$trace$test==p$test_floor),"frozen behavior boundaries")
w0<-w;w0$vac<-0;w0$due<-NA;w0$q<-0
a<-m10_sim(w0,p,TRUE,FALSE,co,c9,pol,TRUE)
ck(all(a$trace[,c("screened","verified","interviewed","hires","nonwage_cost","post")]==0)&&eq(a$start,a$end)&&a$drift==0,"zero capacity no action or learning")
p0<-p;p0$pulse<-1
for(t in c(20,21,40,41)){q<-m10_policy(p0,t,co,pol);ck(q$cred_weight==if(t%in%21:40)0 else p$cred_weight,"pulse window restoration")}
a<-m10_sim(w,p,TRUE,FALSE,co,c9,pol,TRUE)
ck(eq(a$end,as.numeric(as.matrix(a$trace[nrow(a$trace),paste0("next_",M10_STATE)]))),"terminal state correspondence")
ck(eq(a$late,colMeans(tail(a$trace[M10_MET],co$window)))&&eq(a$mean,colMeans(a$trace[M10_MET])),"terminal window and cumulative average")
delta<-abs(as.matrix(a$trace[paste0("next_",M10_STATE)])-as.matrix(a$trace[M10_STATE]));delta[,6]<-delta[,6]/max(1,w$vac)
ck(eq(a$drift,max(tail(delta,co$window))),"late drift max")
# Explicit false equilibrium guard, then actual active-market candidate.
d<-data.frame(scenario=1:2,world=1:2,context_id=1:2);aa<-list(cfg=c10,up=list(worlds=rbind(w0,w)),catalog=list(parameters=data.frame(a_rate=c(.35,.35))));e<-matrix(c(.9,.9,.2,.2),2,dimnames=list(NULL,c("basin_gap","inflation_gap")));dr<-list(drift=matrix(0,2,4))
q<-m10_equilibria(aa,d,dr,e)
ck(identical(q$distinct,c(FALSE,TRUE)),"inactive worlds not distinct market endpoints")
dr$drift[2,2]<-.001;q<-m10_equilibria(aa,d,dr,e);ck(!any(q$distinct),"nonstationary not equilibrium")
dr$drift[2,2]<-0;aa$catalog$parameters$a_rate[2]<-0;q<-m10_equilibria(aa,d,dr,e);ck(!any(q$distinct),"frozen propensity not endogenous multiplicity")
# Known two-factor tensor and constant.
lev<-expand.grid(a=0:1,b=0:1);y<-cbind(main=lev$a,interaction=(2*lev$a-1)*(2*lev$b-1),constant=1);ss<-m9_indices(y,lev)
ck(eq(ss$first_order[ss$metric=="main"&ss$factor=="a"],1)&&eq(ss$total_order[ss$metric=="interaction"],c(1,1))&&all(is.na(ss$first_order[ss$metric=="constant"])),"factorial sensitivity")
# Paired end-state and loss direction.
xx<-list(end=array(0,c(2,4,6),dimnames=list(NULL,M10_SIDES,M10_STATE)),late=array(0,c(2,4,length(M10_MET)),dimnames=list(NULL,M10_SIDES,M10_MET)))
xx$end[,2,"a"]<-.8;xx$end[,1,"a"]<-.3;xx$late[,2,"novice_retained"]<-.1;xx$late[,4,"novice_retained"]<-.4
ef<-m10_effects(NULL,xx);ck(eq(ef[,"basin_gap"],c(.5,.5))&&eq(ef[,"novice_loss"],c(.3,.3)),"signed paired effects")
cat("PASS:",n,"M10 behavioral, screening, accounting, equilibrium and semantic assertions\n")
