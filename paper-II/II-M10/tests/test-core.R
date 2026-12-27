options(warn=2)
source("R/design.R");source("R/frontier.R")
count<-0L
assert<-function(x,msg){gate9(x,msg);count<<-count+1L}
d<-rd10();D<-d$domain
# Analytic gain constraints, including empty and constant-obstruction cases.
e<-data.frame(i=c(1,1,2,3,4,5),j=1,from=1,to=2,slope=c(-1,1,0,1,-1,0))
g<-c(.12,-.29,1e-3,-.08,.41,0)
f<-interval10(6,e,g,D,rep(TRUE,6),rep(TRUE,6))
assert(identical(f$i,c(1L,3L,5L,6L)),"ANALYTIC_ELIGIBLE") # 2 constant violation, 4 lower bound above domain
assert(near9(f$lo,c(.12-TOL9,0,0,0))&&near9(f$hi,c(.29+TOL9,.08+TOL9,.4,.4)),"ANALYTIC_ROOTS")
# Actually row 5 has zero constraint, row 6 no edges, row4 impossible.
# Check every deterministic fixture against direct affine inequalities.
for(k in 1:15){
  n<-7;id<-rep(1:n,each=5);ss<-rep(c(-1,1,0,-1,1),n)
  b<-sin(seq_along(id)+k)*.15
  ex<-data.frame(i=id,slope=ss)
  fit<-interval10(n,ex,b,D,rep(TRUE,n),rep(TRUE,n))
  for(x in seq(0,.4,length.out=61)){
    direct<-setdiff(seq_len(n),unique(id[b+ss*x>TOL9]))
    covered<-fit$i[fit$lo<=x&fit$hi>=x]
    assert(identical(direct,covered),"DIRECT_AFFINE_FIXTURE")
  }
}
# Planner comparison of every line to brute pointwise maxima.
for(k in 1:10){
  y<-cos(seq_len(21)+k)*3;ev<-rep(0:6,3)
  a<-planner10(y,ev,D)
  for(x in seq(0,.4,length.out=61)){
    v<-y-ev*x;truth<-which(max(v)-v<=TOL9)
    assert(identical(truth,a$i[a$lo<=x&a$hi>=x]),"DIRECT_PLANNER_FIXTURE")
  }
}
# Explicit closed point tie, open cells, undefined (no-equilibrium) sample.
eq<-data.frame(lo=c(.05,.2),hi=c(.2,.3),inaccurate=c(0,1),hires=1,retained=.5,evidence=c(1,0),applicant0=1,firm=1,welfare0=2)
pl<-data.frame(lo=0,hi=.4,inaccurate=0,welfare0=3,evidence=0)
seg<-segments10(eq,pl,D)
assert(seg$coexist[seg$lo==.2&seg$hi==.2]==1,"CLOSED_BOUNDARY_COEXIST")
assert(seg$truthful_only[seg$lo==.05&seg$hi==.2]==1,"OPEN_LEFT")
assert(seg$inaccurate_only[seg$lo==.2&seg$hi==.3]==1,"OPEN_RIGHT")
s<-sample10(eq,pl,c(0,.2,.4))
assert(s$no_pure[1]==1&&is.na(s$min_welfare[1])&&s$coexist[2]==1&&s$no_pure[3]==1,"NO_PURE_VALUE")
# Intervention invariants: E/I priority always pooled. Each named intervention
# changes only its declared primitive in comparison with fixed baseline.
terms<-lapply(seq_len(nrow(d$worlds)),function(i)lapply(seq_len(nrow(d$g)),function(j)term10(d,d$worlds[i,],d$g[j,])))
names(terms)<-d$worlds$world
for(w in names(terms))for(j in seq_along(d$g$regime)){
  z<-terms[[w]][[j]];b<-terms$baseline[[j]]
  assert(all(z$weight[INC10]==z$weight[EV10])&&all(z$intake[INC10]==z$intake[EV10]),"OBSERVABLE_PARITY")
  changed<-names(z)[!vapply(names(z),function(k)identical(z[[k]],b[[k]]),logical(1))]
  allowed<-switch(w,baseline=character(),neutral_priority="weight",equal_exposure="weight",equal_intake="intake",faster_strict="eval_tokens",cheaper_strict="eval_cost",screen_parity=c("pass","flag"))
  assert(all(changed%in%allowed),"SINGLE_INTERVENTION")
}
for(l in d$lambda){
  r<-retain10(d,l)
  assert(all(r>=0&r<=1)&&near9(r[EV10]-r[INC10],l*(retain10(d,1)[EV10]-retain10(d,1)[INC10])),"RETENTION_SCALE")
}
assert(near9(retain10(d,0)[EV10],retain10(d,0)[INC10]),"RETENTION_PARITY")
# New queue workload control retains submission/exposure but changes
# capacity. Compare baseline arithmetic to the frozen M09 outcome routine.
M<-rbind(c(0,0,5,0,0,0,3,0),c(0,0,0,5,0,0,0,3),c(2,1,1,1,0,1,1,1),c(5,0,0,0,3,0,0,0))
sc<-scenarios9(d)[2,];Q<-queue_cache10();r<-retain10(d,1)
for(j in seq_along(d$g$regime)){
  t<-terms$baseline[[j]];z<-static10(M,sc,t,d$p,Q(t));a<-affine10(M,z,t,d$p,r)
  b<-terms$equal_intake[[j]];h<-static10(M,sc,b,d$p,Q(b))
  assert(near9(z$applications,h$applications)&&all(h$slots>=z$slots)&&all(h$intake<=z$intake),"INTAKE_MATCHED_CONTROL")
  old<-terms9(d,d$g[j,]);oldq<-queue9(old$weight,old$pass)$eval
  for(i in seq_len(nrow(M))){
    y<-outcome9(M[i,],sc$vacancies,sc$budget,d$g[j,],old,d$p,oldq)
    assert(near9(c(a$hires[i],a$retained[i],a$firm[i],a$w0[i]-.22*a$ev[i]),
      y[c("expected_hires","expected_retained","firm_payoff","welfare")]),"M09_EXACT_FIXTURE")
  }
}
cat("II-M10 core:",count,"checks\n")
