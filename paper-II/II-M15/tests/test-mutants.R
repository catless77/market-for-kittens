options(warn=2)
source("tests/report-reference15.R")
n<-0L;kill<-function(label,expr){
  err<-tryCatch({force(expr);NULL},error=function(e)conditionMessage(e));check(!is.null(err),paste("SURVIVED",label));n<<-n+1L;cat("killed",label,"=>",err,"\n")
}
X<-ref_design15();D<-X$D;d<-read_ref11("baseline/m11/config")
# The full independent verifier reconstructs this bank from primitives;
# focused mutation witnesses use its canonical, separately verified tables.
A<-setNames(lapply(c("worlds","demand","kernels"),function(k)readt("expected",k)),c("worlds","demand","kernels"))
ca<-D[D$context_id=="k004",];g<-ref_graph15(d,A,ca,"flat","hidden")
T<-setNames(lapply(c("solutions","certificates","support","dual","columns","rules","path_metrics","first_actions","oracle","transfers"),function(k)readt("expected",k)),c("solutions","certificates","support","dual","columns","rules","path_metrics","first_actions","oracle","transfers"))
o<-T$oracle[T$oracle$context_id==ca$context_id,];or<-o$known_world_optimum[match(g$env,o$environment)]
q<-lapply(T[setdiff(names(T),c("oracle","transfers"))],function(t)t[t$context_id==ca$context_id&t$information=="revealed"&t$group=="flat"&t$menu=="flex",])
ids<-unique(q$support$column);V<-matrix(0,length(ids),g$W*length(MET),dimnames=list(ids,NULL));F<-list()
for(id in ids){r<-ref_replay15(g,q$rules[q$rules$column==id,],"flex");V[id,]<-r$v;F[[id]]<-r$first}
take<-function(t)t[t$objective=="regret",];s<-take(q$solutions);c<-take(q$certificates);du<-take(q$dual);sup<-take(q$support)
cert<-function(S=s,C=c,D=du,H=sup,VV=V,FF=F,O=or)ref_phase15(g,"flex",O,S,C,D,H,VV,FF)
cert()
a<-sup;a$lambda[1]<-a$lambda[1]+.05;kill("support mass",cert(H=a))
a<-sup;a$lambda[1]<- -abs(a$lambda[1]);kill("negative support",cert(H=a))
a<-sup;a$column[1]<-"nonexistent";kill("unknown column",cert(H=a))
a<-du[-2,];kill("missing dual row",cert(D=a))
a<-du;a$row[2]<-a$row[1];kill("duplicate dual row",cert(D=a))
a<-du;a$rhs[2]<-.2;kill("cap RHS",cert(D=a))
a<-du;a$multiplier[2]<- -.01;kill("negative dual",cert(D=a))
a<-du;a$multiplier[startsWith(a$row,"target:")]<-0;kill("auxiliary underprice",cert(D=a))
a<-du;a$multiplier[a$row=="sum"]<-a$multiplier[a$row=="sum"]-.1;kill("global intercept",cert(D=a))
a<-c;a$price<-a$price-.1;kill("pricing claim",cert(C=a))
a<-s;a$employment<-a$employment+.01;kill("employment",cert(S=a))
a<-s;a$distress<-a$distress+.01;kill("distress",cert(S=a))
a<-s;a$utility<-a$utility+.01;kill("utility",cert(S=a))
a<-s;a$regret<-a$regret+.01;kill("regret",cert(S=a))
a<-s;a$lower<-a$lower+.01;kill("primal value",cert(S=a))
a<-s;a$upper<-a$upper-.01;kill("dual value",cert(S=a))
a<-s;a$gap<-a$gap+.01;kill("gap",cert(S=a))
a<-or;a[1]<-a[1]+.3;kill("oracle corruption",cert(O=a))
a<-q;a$columns$apply1[1]<-a$columns$apply1[1]+.1;kill("changed first-application indicator",ref_audit_pool15(g,"flex",or,a))
a<-q;a$path_metrics$max_bridge_ever[1]<-a$path_metrics$max_bridge_ever[1]+.1;kill("changed path bridge metric",ref_audit_pool15(g,"flex",or,a))
a<-q;a$first_actions$probability[1]<-a$first_actions$probability[1]+.1;kill("first action claim",ref_audit_pool15(g,"flex",or,a))
a<-q;a$solutions<-a$solutions[-1,];kill("missing required problem",ref_audit_pool15(g,"flex",or,a))
# Root action restrictions and explicit history-state replay.
id<-q$support$column[q$support$objective=="employment_ten"][1];r<-q$rules[q$rules$column==id,];root<-r$action[r$t==1]
wrong<-if(root=="stop")"enter_now"else"exit_first"
kill("violated root category",ref_replay15(g,r,wrong))
a<-r[-1,];kill("missing root history",ref_replay15(g,a,"flex"))
a<-r;a$node_cash[1]<-a$node_cash[1]+1;kill("wrong public state",ref_replay15(g,a,"flex"))
a<-r;a$action[1]<-"distress";kill("unavailable root action",ref_replay15(g,a,"flex"))
a<-rbind(r,r[1,]);kill("duplicate rule",ref_replay15(g,a,"flex"))
# Current observation support: remove the actual J observation from a
# reached rule rather than substituting a hidden path identity.
h<-ref_graph15(d,A,ca,PATHS15_REF,"current")
id<-T$support$column[T$support$context_id==ca$context_id&T$support$information=="current"&T$support$menu=="flex"&T$support$objective=="employment_ten"][1]
r<-T$rules[T$rules$context_id==ca$context_id&T$rules$information=="current"&T$rules$menu=="flex"&T$rules$column==id,]
ref_replay15(h,r,"flex");a<-r;j<-which(grepl("@J",a$path))[1];a$path[j]<-sub("@J[0-9]+","@HIDDEN_PATH",a$path[j]);kill("hidden-path label in public rule",ref_replay15(h,a,"flex"))
R<-ref_report15(T,D)
for(nm in names(R)){
  obs<-readt("expected",nm);compare(obs,R[[nm]],REPORT_KEYS15[[nm]],nm)
  field<-switch(nm,timing_comparison="classification",best_first_category="best_categories",information_comparison="classification",path_order="pulse_minus_middle_lower",transfer_comparison="classification",timing_summary="max_bridge_ever")
  a<-obs;a[[field]][1]<-if(is.numeric(a[[field]]))a[[field]][1]+.01 else "FALSE_GAIN"
  kill(paste(nm,field),compare(a,R[[nm]],REPORT_KEYS15[[nm]],nm))
}
cat("II-M15 semantic mutations:",n,"killed\n")
