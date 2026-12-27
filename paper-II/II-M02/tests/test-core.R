source("baseline/m01-model.R");source("R/core.R");source("R/scenarios.R")
source("tests/oracle.R")
near<-function(a,b,tol=1e-8)isTRUE(all.equal(a,b,tolerance=tol,check.attributes=FALSE))
must0<-function(ok,msg)if(!isTRUE(ok))stop(msg,call.=FALSE)
reject<-function(expr,code){
 e<-tryCatch({force(expr);NULL},error=identity)
 must0(inherits(e,"error")&&startsWith(conditionMessage(e),paste0(code,":")),paste("expected",code))
}
# Direct allocation witness grid, independent bisection oracle including
# zero pool, zero charge, equality, complete saturation, and scarcity.
n<-0L
for(e1 in 0:2)for(e2 in 0:2)for(w1 in 1:2)for(w2 in 1:2)
for(g1 in c(0,.5,1))for(g2 in c(0,.5,1))for(J in c(0,.5,1,2,4)){
 E<-c(e1,e2);w<-c(w1,w2);g<-c(g1,g2)
 a<-allocate_screen(E,w,g,J);b<-ref_alloc(E,w,g,J)
 must0(near(a,b),"allocation versus independent bisection")
 must0(all(a>=0)&&all(a<=E+1e-9)&&abs(sum(a*g)-min(J,sum(E*g)))<1e-8,"charged mass conservation")
 n<-n+1L
}
# Entire market grid: paired policies; never interpret these as observations.
ng<-0L
for(p1 in c(0,.5,1))for(p2 in c(0,.5,1))for(q1 in c(0,.5,1))for(q2 in c(0,.5,1))
for(r1 in c(0,1))for(r2 in c(0,1))for(w1 in 1:2)for(w2 in 1:2)for(J in c(0,1,3,7)){
 N<-c(3,4);p<-c(p1,p2);q<-c(q1,q2);r<-c(r1,r2);w<-c(w1,w2)
 a<-market(N,p,q,r,w,J,"no_refill");b<-market(N,p,q,r,w,J,"refill")
 must0(near(sum(a$screened),min(J,sum(N*p))),"no-refill screens")
 must0(near(sum(b$started),min(J,sum(N*p*(1-q)))),"refill starts")
 for(z in list(a,b)) {
   must0(all(z$screened>=-1e-9)&&all(z$screened<=N*p+1e-9)&&sum(z$started)<=J+1e-9,
     "finite capacity and candidate bounds")
   must0(near(z$none+z$rejected+z$early_exit+z$retained,N),"per-stratum conservation")
   must0(all(z$retained<=z$started+1e-9)&&all(z$started<=z$screened+1e-9),"nested stages")
   if(J>sum(N*p))must0(near(z$screened,N*p)&&near(z$retained,N*p*(1-q)*r),"slack M01 reduction")
 }
 must0(all(b$screened+1e-9>=a$screened)&&all(b$started+1e-9>=a$started)&&
   all(b$retained+1e-9>=a$retained),"refill weakly expands fixed-input masses")
 ng<-ng+1L
}
must0(near(allocate_screen(c(1,1),c(2,1),c(1,0),1),c(1,.5)),"stop at exact capacity before zero-charge tail")
must0(near(allocate_screen(c(1,1),c(2,1),c(1,0),1.1),c(1,1)),"slack exhausts pool")
must0(near(allocate_screen(c(1,1),c(2,1),c(0,0),1),c(1,1)),"all rejected exhaust reachable pool when J>0")
must0(near(allocate_screen(c(1,1),c(2,1),c(0,0),0),c(0,0)),"zero slots no screening")
must0(near(market(c(0,3),c(.5,1),c(0,.5),c(1,1),c(1,1),1,"refill")$started,c(0,1)),"zero cohort")
must0(is.na(candidate_value(0,0,1,1,data.frame())),"zero cohort utility undefined")
reject(market(c(1,1),c(1,1),c(1.1,0),c(1,1),c(1,1),1,"refill"),"M02_DOMAIN")
reject(market(c(1,1),c(1,1),c(1,0),c(1,1),c(0,1),1,"refill"),"M02_DOMAIN")
reject(market(c(1,1),c(1,1),c(1,0),c(1,1),c(1,1),-1,"refill"),"M02_DOMAIN")
reject(market(c(1,1),c(1,1),c(1,0),c(1,1),c(1,1),1,"unknown"),"M02_DOMAIN")
reject(allocate_screen(c(1,1),c(1,1),c(.5,NA),1),"M02_ALLOCATION_DOMAIN")
# Named scenario invariants, continuous roots and conditional M01 bridge.
a<-generate_m02(read_design())
de<-a[["decomposition.csv"]];z<-de$mode=="no_refill"&de$scenario%in%c("V_priority","F_priority")
must0(all(abs(de$delta_market_screened[z])<1e-8),"priority-only no-refill conserves total screening")
z<-de$scenario=="V_retention"
must0(all(abs(de$delta_market_screened[z])<1e-8)&&all(abs(de$delta_market_started[z])<1e-8)&&
 all(abs(de$delta_other_retained[z])<1e-8),"pure retention changes neither screening nor starts nor other retained")
b<-a[["m01_bridge.csv"]]
must0(near(b$m01_opportunity,b$m02_opportunity)&&near(b$m01_sustained,b$m02_sustained)&&near(b$m01_net,b$m02_net),"slack bridge")
f<-a[["capacity_frontiers.csv"]]
x<-subset(f,world=="W1"&scenario=="V_priority"&a=="V"&b=="F"&status=="INTERIOR_TIE")
must0(near(x$tie_J[match(c("no_refill","refill"),x$mode)],c(60,57)),"constructed exact V/F crossings")
# Equal priority no refill reduces to a common multiplier, not a rank change.
d<-read_design();q<-params(d,"W1","reference")
for(J in seq(1,69,by=.5)) {
 z<-market(q$N,q$p,q$q,q$r,q$w,J,"no_refill")
 must0(near(z$screened/q$N,q$p*min(1,J/sum(q$N*q$p))),"equal-priority common scale bridge")
}
cat("PASS:",n,"independent allocation grid cases and",ng,"paired policy market cases (",2*ng,"market evaluations).\n")
cat("PASS: domains, conservation, zero-charge boundary, zero mass, refill monotonicity on fixed inputs, slack M01 reduction, displacement, retention-only, exact roots.\n")
