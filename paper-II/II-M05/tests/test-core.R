source("R/core.R");source("R/model.R")
near<-function(a,b,tol=1e-9)stopifnot(length(a)==length(b),all(abs(a-b)<=tol*pmax(1,abs(b))))
bad<-function(expr,code){
  err<-tryCatch({force(expr);NULL},error=identity)
  stopifnot(inherits(err,"error"),grepl(code,conditionMessage(err),fixed=TRUE))
}
near(bayes(.5,.8,.2),c(.5,.8))
near(bayes(.8,.2,.8),c(.32,.5))
near(bayes(.3,.4,.4),c(.4,.3))
near(bayes(.3,1,0),c(.3,1))
near(bayes(.3,0,1),c(.7,0))
stopifnot(is.na(bayes(.5,0,0)["posterior"]),is.na(bayes(1,0,1)["posterior"]))
bad(bayes(1.1,.2,.2),"M05_BAYES_DOMAIN");bad(bayes(.2,-.1,.8),"M05_BAYES_DOMAIN")
stopifnot(identical(nondominated(c(1,1,1,2),c(.3,.3,.2,.1),c(.1,.1,.2,.3)),c(TRUE,TRUE,FALSE,TRUE)))
# M04 observations are exact before cash costs, including search event identities.
d<-read_design();ev<-events(d)
stopifnot(nrow(ev$bridge)==400,max(ev$bridge$transition_error)<1e-9,max(ev$bridge$reward_error)<1e-9)
x<-ev$table[ev$table$pair=="matched"&ev$table$t<=2,]
near(x$p_left,x$p_right)
# Actual zero/one prior, impossible evidence paths omitted; conditional expectations
# of supported world match adaptive forecast. Cash timing and absorbing default.
s<-make_solver(d,ev,"matched",1,"adaptive")
i<-match("u.all",s$pol$policy);f<-match("fixed.inaccurate_search",s$pol$policy)
z<-s$query(1,"U0",0,.5);stopifnot(z$action[i]=="default")
near(z$f[1:3,i],c(-1,0,1));near(z$f["cash_end",i],0)
z<-s$query(1,"U0",1,.5);stopifnot(z$action[i]=="wait")
near(z$f[c("employment","distress","cash_end"),i],c(0,0,0))
z<-s$query(1,"E0_00",0,.5);stopifnot(z$action[i]=="work");near(z$f["cash_end",i],3)
z<-s$query(1,"U0",2,.5);q<-ev$templates[["matched|1|U0|inaccurate_search"]]
pdist<-sum((q$p_left+q$p_right)[q$observation%in%c("rejected","early_exit")])/2
near(z$f["distress",f],pdist);stopifnot(z$action[f]=="inaccurate_search")
s2<-make_solver(d,ev,"matched",2,"adaptive");z<-s2$query(1,"U0",1,.5)
near(z$f["distress",i],1)
near(z$f["utility",i],.12-.96)
# Independent exhaustive two-period persistent-world information game.
# Probe (learn) produces a hint with P(hint L|L)=.8 and P(hint L|R)=.2,
# and costs .10. A subsequent guess pays 1 in the correct persistent world.
# Build a toy event kernel for the very same production DP, not a second solver.
toy<-list(templates=list())
row<-function(to,pL,pR,r,obs)data.frame(observation=obs,to=to,p_left=pL,p_right=pR,reward=r,upfront=0,cash_delta=0)
for(t in 1:2)for(a in A[1:6]){
  if(t==1&&a=="wait")q<-row("U0",1,1,0,"empty")
  else if(t==1&&a=="learn")q<-row(c("U0","U0"),c(.8,.2),c(.2,.8),c(-.1,-.1),c("hint_L","hint_R"))
  else if(t==2&&a=="search")q<-row(c("E0_00","U0"),c(1,0),c(0,1),c(0,0),c("entry","none"))
  else if(t==2&&a=="evidence_search")q<-row(c("U0","E0_00"),c(1,0),c(0,1),c(0,0),c("none","entry"))
  else q<-row("U0",1,1,-100,"bad")
  toy$templates[[paste("toy",t,"U0",a,sep="|")]]<-q
}
d0<-d;d0$g$discount<-1;d0$tv$value[]<-0;d0$tv$value[d0$tv$state=="E0_00"]<-1
# Exhaust complete conditional guess rules for the two possible hints.
rules<-expand.grid(left_hint=c("L","R"),right_hint=c("L","R"));v<-numeric(nrow(rules))
for(j in seq_len(nrow(rules))){
  r<-rules[j,];v[j]<-.5*(.8*(r$left_hint=="L")+.2*(r$right_hint=="L"))+
    .5*(.2*(r$left_hint=="R")+.8*(r$right_hint=="R"))-.1
}
ref<-max(.5,v);near(ref,.7)
a<-make_solver(d0,toy,"toy",2,"adaptive");f0<-make_solver(d0,toy,"toy",2,"frozen")
aa<-a$query(1,"U0",0,.5);ff<-f0$query(1,"U0",0,.5)
near(aa$score[i],ref);near(ff$score[i],.5);stopifnot(aa$action[i]=="learn",ff$action[i]=="wait")
near(aa$l["utility",i],.7);near(aa$r["utility",i],.7)
# Noncanonical control: all-action solver must be capable of a strictly superior
# inaccurate action when its terminal probability is made greater in a toy kernel.
t2<-toy;t2$templates[["toy|2|U0|inaccurate_search"]]<-row("E0_00",1,1,0,"entry")
q<-make_solver(d0,t2,"toy",2,"adaptive")$query(1,"U0",0,.5)
j<-match("u.truthful",s$pol$policy);stopifnot(q$score[i]>q$score[j]+1e-8)
cat("PASS Bayes support, sequential odds, dominance, 400 M04 rows, cash/default/penalty timing, exhaustive probe-game conditional rules, unrestricted-set counterexample\n")
# Canonical structural checks and published-result consistency. The independent
# full graph verifier checks exact rows separately.
e<-read.csv("expected/evaluation.csv");inf<-read.csv("expected/information.csv");sets<-read.csv("expected/action_sets.csv");m<-read.csv("expected/mandates.csv")
stopifnot(all(e$employment+e$distress<=1+1e-9),all(e$cash_end>=0),
  all(is.na(e$left_utility[e$prior_left==0])),all(is.na(e$right_utility[e$prior_left==1])),
  all(inf$adaptive>=inf$frozen-1e-9),all(inf$perfect>=inf$adaptive-1e-9),all(sets$gap>=0))
aa<-e[e$mode=="adaptive"&e$rule=="opt"&e$set=="all",];tt<-e[e$mode=="adaptive"&e$rule=="opt"&e$set=="truthful",]
idx<-match(key(aa,c("pair","H","cash","initial","prior_left","weight")),key(tt,c("pair","H","cash","initial","prior_left","weight")))
stopifnot(!anyNA(idx),all(aa$score>=tt$score[idx]-1e-9))
yes<-m$status=="FEASIBLE_MENU";no<-!yes
stopifnot(all(m$n_feasible[yes]>0),all(m$employment[yes]>=m$min_employment[yes]-1e-10),
  all(m$distress[yes]<=m$max_distress[yes]+1e-10),all(m$n_feasible[no]==0),all(is.na(m$utility[no])))
cat("PASS",nrow(aa),"all-prior action-set comparisons,",nrow(inf),"information comparisons,",nrow(m),"restricted-mandate checks\n")
