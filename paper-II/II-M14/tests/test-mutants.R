options(warn=2)
source("tests/report-reference14.R")
n<-0L
kill<-function(label,expr){
  err<-tryCatch({force(expr);NULL},error=function(e)conditionMessage(e))
  check(!is.null(err),paste("SURVIVED",label));n<<-n+1L;cat("killed",label,"=>",err,"\n")
}
X<-ref_design13();D<-X$D;P<-X$P;d<-read_ref11("baseline/m11/config");A<-ref_augment13(ref_bank12(d),P)
ca<-D[D$context_id=="j030",];g<-ref_graph13(d,A,ca,P$parameter_id,"none")
T<-setNames(lapply(c("solutions","certificates","support","dual","columns","rules","feasibility","oracle"),function(k)readt("expected",k)),c("solutions","certificates","support","dual","columns","rules","feasibility","oracle"))
o<-T$oracle[T$oracle$context_id=="j030",];or<-o$known_world_optimum[match(g$env,o$environment)]
q<-lapply(T[setdiff(names(T),"oracle")],function(t)t[t$context_id=="j030"&t$group=="hidden"&t$menu=="full",])
ids<-unique(q$support$column);V<-matrix(0,length(ids),g$W*length(MET),dimnames=list(ids,NULL));F<-list()
for(id in ids){r<-ref_replay11(g,q$rules[q$rules$column==id,],"full");V[id,]<-r$v;F[[id]]<-r$first}
take<-function(t)t[t$cap==.1&t$floor==.15&t$objective=="balanced",]
s<-take(q$solutions);c<-take(q$certificates);du<-take(q$dual);sup<-take(q$support)
cert<-function(S=s,C=c,D=du,H=sup,VV=V,FF=F,O=or)ref_phase14(g,"full",O,S,C,D,H,VV,FF)
cert()
a<-sup;a$lambda[1]<-a$lambda[1]+.05;kill("support mass",cert(H=a))
a<-sup;a$lambda[1]<- -abs(a$lambda[1]);kill("negative mixture weight",cert(H=a))
a<-sup;a$column[1]<-"nonexistent";kill("unknown support column",cert(H=a))
a<-du[-2,];kill("missing dual row",cert(D=a))
a<-du;a$row[2]<-a$row[1];kill("duplicate dual row",cert(D=a))
a<-du;a$rhs[2]<-.2;kill("cap RHS corruption",cert(D=a))
a<-du;a$multiplier[2]<- -.01;kill("negative inequality multiplier",cert(D=a))
a<-du;a$multiplier[startsWith(a$row,"R:")]<-0;kill("regret auxiliary underpriced",cert(D=a))
a<-du;a$multiplier[a$row=="sum"]<-a$multiplier[a$row=="sum"]-.1;kill("global price intercept lowered",cert(D=a))
a<-c;a$price<-a$price-.1;kill("global pricing claim",cert(C=a))
a<-s;a$employment<-a$employment+.01;kill("employment claim",cert(S=a))
a<-s;a$distress<-a$distress+.01;kill("distress claim",cert(S=a))
a<-s;a$utility<-a$utility+.01;kill("utility claim",cert(S=a))
a<-s;a$regret<-a$regret+.01;kill("regret claim",cert(S=a))
a<-s;a$floor<-.25;kill("infeasible tightened employment floor",cert(S=a))
a<-s;a$lower<-a$lower+.01;kill("primal objective claim",cert(S=a))
a<-s;a$upper<-a$upper-.01;kill("dual objective claim",cert(S=a))
a<-s;a$gap<-a$gap+.01;kill("gap claim",cert(S=a))
a<-q;a$columns$U[1]<-a$columns$U[1]+1;pool0<-readt("expected","pools");pool0<-pool0[pool0$context_id=="j030"&pool0$group=="hidden"&pool0$menu=="full",];kill("column utility corruption",ref_audit_pool14(g,"full",or,a,pool0,TRUE))
a<-or;a[1]<-a[1]+.3;kill("changed common oracle",cert(O=a))
r<-q$rules[q$rules$column==sup$column[1],]
a<-r[-1,];kill("missing reachable history",ref_replay11(g,a,"full"))
a<-r;a$node_cash[1]<-a$node_cash[1]+1;kill("wrong public state",ref_replay11(g,a,"full"))
a<-r;a$action[1]<-"distress";kill("unavailable action",ref_replay11(g,a,"full"))
a<-rbind(r,r[1,]);kill("duplicate history",ref_replay11(g,a,"full"))
pool<-readt("expected","pools");pool<-pool[pool$context_id=="j030"&pool$group=="hidden"&pool$menu=="full",]
a<-q;a$feasibility$status[1]<-"INFEASIBLE_CERTIFIED";kill("false feasibility",ref_audit_pool14(g,"full",or,a,pool,TRUE))
a<-q;a$solutions<-a$solutions[-1,];kill("missing required frontier problem",ref_audit_pool14(g,"full",or,a,pool,TRUE))
# All derived report witnesses checked against independently reconstructed tables.
R<-ref_report14(T,D)
for(nm in names(R)){
  obs<-readt("expected",nm);compare(obs,R[[nm]],report_keys14[[nm]],nm)
  field<-switch(nm,supporting_lines="slope",envelope="upper",feasibility_counts="feasible",menu_gains="lower_gain",disclosure="classification",tradeoffs="regret_reduction",pareto="max_dominating_U_improvement")
  a<-obs;a[[field]][1]<-if(is.numeric(a[[field]]))a[[field]][1]+.01 else "FALSE_GAIN"
  kill(paste(nm,field),compare(a,R[[nm]],report_keys14[[nm]],nm))
}
cat("II-M14 semantic mutations:",n,"killed\n")
