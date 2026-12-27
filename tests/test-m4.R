#!/usr/bin/env Rscript
options(warn=2)
for(f in c("R/model.R","R/pipeline.R","R/m2.R","R/m3.R","R/m4.R")) source(f,encoding="UTF-8")
n<-0L;check<-function(x,s){if(!isTRUE(x)) stop("FAIL: ",s,call.=FALSE);n<<-n+1L};near<-function(x,y,s)check(isTRUE(all.equal(x,y,tolerance=1e-10,check.attributes=FALSE)),s);err<-function(e,s)check(tryCatch({force(e);FALSE},error=function(e) TRUE),s)
x<-load_m4();check(nrow(x$design)==384,"factorial cardinality");check(nrow(x$tariffs)==5,"advertised tariff register")
tr<-x$tariffs
near(tr$upfront_rub,c(50000,70000,150000,100000,150000),"published upfront");near(tr$rate_each_salary,c(.5,.5,.1,.5,.5),"published rates");near(tr$number_salaries,c(3,2,3,4,2),"published installment counts")
near(m4_tariff_choice(tr,c(TRUE,TRUE,TRUE,FALSE,FALSE,FALSE),c(50000,150000,150000,50000,150000,150000),c(.5,.25,.5,.25,.1,.5),"menu"),c(1,2,3,0,4,5),"budget and all five tariffs")
near(m4_tariff_choice(tr,c(TRUE,FALSE),c(150000,150000),c(.5,.5),"contingent"),c(1,4),"contingent strategy")
near(m4_tariff_choice(tr,c(TRUE,FALSE),c(150000,150000),c(.1,.1),"upfront"),c(3,5),"upfront strategy")
near(m4_visibility(c(2,1),c(1,2),c(TRUE,TRUE),0),c(2/3,1/3),"organic M2 witness")
near(m4_visibility(c(2,1),c(1,2),c(TRUE,TRUE),1),c(1/3,2/3),"paid M2 witness")
near(m4_visibility(c(2,1),c(0,0),c(TRUE,TRUE),1),c(2/3,1/3),"zero bid organic fallback")
near(m4_visibility(c(2,1),c(1,2),c(FALSE,FALSE),1),c(0,0),"no eligible supply")
p<-x$params
b<-m4_bid(c(20000,40000),c(20000,40000),c(1000,-1000),c(2,2),c(TRUE,TRUE),1,c(TRUE,TRUE),c(1e6,1e6),c(10000,10000),1,p)
near(b$requested,c(25000,32000),"adaptive up and down")
b<-m4_bid(c(20000,40000),c(20000,40000),c(1000,-1000),c(2,2),c(TRUE,TRUE),1,c(TRUE,FALSE),c(20000,1e6),c(10000,10000),1,p)
near(b$actual,c(2000,0),"liquidity and eligibility bound")
b<-m4_bid(c(20000,40000),c(20000,40000),c(1000,-1000),c(2,2),c(TRUE,TRUE),1,c(TRUE,TRUE),c(1e6,1e6),c(10000,10000),0,p);near(b$actual,c(0,0),"organic no auction fee")
# Exact installment branches; missed collection does not cancel later payment.
s<-m4_salary_event(c(150,150,150),c(3,2,1),c(1,2,3),c(.99,.99,.1),c(.1,.1,.99),.9,.8)
near(s$due,c(150,0,150),"earned salary due");near(s$collected,c(150,0,0),"collection");near(s$cancelled,c(0,300,0),"interruption cancels remainder");near(s$next_remaining,c(2,0,0),"next schedule")
# Controlled one-lead fixture: 50k upfront + 50% x 3 x 300k paid after lag.
p$intake_months<-1;p$leads<-1;p$training_months<-1;p$max_providers<-2;p$experience_share<-1;p$low_budget_share<-0;p$dropout_hazard<-0;p$ability_spread<-0;p$risk<-0;p$start_probability<-1;p$salary_survival<-1;p$job_slots<-1
c<-x$design[1,,drop=FALSE];c$world_id<-"incumbent";c$policy_id<-"intensive_contingent";c$paid_weight<-0;c$capital<-1500000;c$start_lag<-2;c$collection<-1;c$entry_open<-0;c$adaptive<-0
u<-m4_tape(p,1);u[,]<-0;u[,"refund"]<-.99
r<-m4_simulate(x,c,p,1,u,TRUE);z<-r$result;t<-r$trace
check(z$enrolled==1 && z$offers==1 && z$starts==1 && z$dropouts==0,"one engagement to salary")
near(sum(t$upfront),50000,"upfront once");near(sum(t$potential_booked),450000,"booked obligation");near(sum(t$collected),450000,"three actual installments");near(t$month[t$due>0],4:6,"salary delay months");near(t$due[t$due>0],rep(150000,3),"equal salary installments")
near(sum(t$royalty),50000,"royalty only cash");near(z$mentor_net,330000,"operating cash witness");near(z$terminal_cash,3330000,"capital balance witness");near(z$late_postpay,450000,"postpay after intake")
check(z$enroll_B_GO_EXP_1==1,"exact tariff usage")
# Schedule cancels or is unpaid; no start means no obligation.
p2<-p;p2$salary_survival<-0;r2<-m4_simulate(x,c,p2,1,u,TRUE);near(r2$result$postpay_cancelled,300000,"cancel after first salary");near(r2$result$postpay_collected,150000,"first salary collected")
c2<-c;c2$collection<-0;r2<-m4_simulate(x,c2,p,1,u,TRUE);near(r2$result$postpay_unpaid,450000,"uncollected installment ledger");near(r2$result$postpay_collected,0,"zero collection")
p2<-p;p2$start_probability<-0;r2<-m4_simulate(x,c,p2,1,u);check(r2$result$offers==1&&r2$result$starts==0&&r2$result$postpay_booked==0,"offer without employment")
u2<-u;u2[,"refund"]<-0;r2<-m4_simulate(x,c,p,1,u2,TRUE);near(sum(r2$trace$refund),50000,"refund");near(sum(r2$trace$royalty),45000,"upfront royalty reversal")
# Cash-limited intake; enter/exit with retained receivables.
c2<-c;c2$capital<-50000;r2<-m4_simulate(x,c2,p,1,u);check(r2$result$enrolled==0&&r2$result$cash_denied==1,"cash rationing")
p2<-p;p2$intake_months<-3;u2<-m4_tape(p2,2);u2[,]<-0;u2[,"refund"]<-.99;u2[2:3,"purchase"]<-.99;c2<-c;c2$capital<-65000
r2<-m4_simulate(x,c2,p2,2,u2,TRUE);t2<-r2$trace;check(sum(t2$exit[t2$provider==1])==1,"underfunded mentor exits");check(all(t2$operating[t2$provider==1&t2$due>0]==0)&&sum(t2$collected[t2$provider==1])==450000,"exited mentor receives existing installments")
c2<-c;c2$capital<-5000;r2<-m4_simulate(x,c2,p,1,u);check(r2$result$exits==2&&r2$result$enrolled==0,"unaffordable subscription exit")
p2<-p;p2$intake_months<-4;p2$max_providers<-4;p2$entry_start<-2;p2$entry_threshold<--1e9;c2<-c;c2$entry_open<-1
r2<-m4_simulate(x,c2,p2,2,keep_trace=TRUE);check(r2$result$entries==2,"responsive entry and identity cap");c2$entry_open<-0;check(m4_simulate(x,c2,p2,2)$result$entries==0,"closed entry")
# Mutation witnesses: independent conservation and lifecycle gates reject each.
base<-x$m3$m2$base$providers
bad<-t;bad$cash[1]<-bad$cash[1]+1;err(m4_invariants(bad,p,c,base),"cash mutant")
bad<-t;bad$outstanding[1]<-1;err(m4_invariants(bad,p,c,base),"obligation mutant")
bad<-t;bad$due_n[1]<-1;err(m4_invariants(bad,p,c,base),"installment count mutant")
bad<-t;bad$exit[1]<-1;err(m4_invariants(bad,p,c,base),"exit mutant")
bad<-t;bad$actual_bid[1]<-100;err(m4_invariants(bad,p,c,base),"bid mutant")
bad<-t;bad$capital_in[1]<-bad$capital_in[1]+1;err(m4_invariants(bad,p,c,base),"capital mutant")
bad<-t;bad$enrolled[1]<-0;err(m4_invariants(bad,p,c,base),"admission mutant")
bad<-t;bad$starts[1]<-1;err(m4_invariants(bad,p,c,base),"unbooked start mutant")
# Explicit domain and tape rejection, deterministic replay.
p2<-p;p2$salary_survival<-1.1;err(m4_simulate(x,c,p2,1),"invalid survival");c2<-c;c2$start_lag<-0;err(m4_simulate(x,c2,p,1),"invalid lag")
u2<-u;u2[1,1]<-1;err(m4_simulate(x,c,p,1,u2),"invalid tape")
set.seed(123);old<-.Random.seed;tt<-m4_tape(p,8);check(identical(old,.Random.seed),"RNG restore");check(identical(tt,m4_tape(p,8))&&!identical(tt,m4_tape(p,9)),"seed replay and difference")
check(identical(r,m4_simulate(x,c,p,1,u,TRUE)),"full ledger replay")
# Mini factorial retains all paid/adaptive/entry/delay contrasts, two fixed seeds.
y<-x;y$params$intake_months<-3;y$params$leads<-12;y$params$replicates<-2;y$params$max_providers<-4
keep<-with(y$design,world_id=="incumbent"&policy_id=="both_menu"&capital==300000&collection==.8);y$design<-y$design[keep,,drop=FALSE]
a<-run_m4_design(y);aa<-run_m4_design(y);check(nrow(a$runs)==32&&identical(a,aa),"mini experiment replay")
check(nrow(a$summary)==16*length(M4_METRICS),"cell summary inventory");check(nrow(a$sensitivity)==8*length(M4_METRICS),"sensitivity inventory")
for(k in c("paid","adaptive","entry","delay"))check(nrow(a[[k]])==8*length(M4_METRICS)&&all(a[[k]]$replicates==2),paste("paired",k))
err(m4_paired(a$runs[-1,],"paid_weight",0,1),"unpaired replicate rejected");err(m4_summary(a$runs[-1,],c("cell_id",M4_FACTORS)),"incomplete panel rejected")
q<-a$sensitivity[!is.na(a$sensitivity$total_order),];check(all(q$first_order>=-1e-10&q$total_order<=1+1e-10&q$first_order<=q$total_order+1e-10),"sensitivity domain")
check(all(a$runs$interpretation==M4_MARK),"scenario labels")
out<-tempfile();dir.create(out);writeLines("protected",file.path(out,"x"));err(write_m4(".",out,FALSE),"no overwrite");unlink(out,recursive=TRUE)
cat("PASS:",n,"M4 assertions; adaptive synthetic market checks complete.\n")
