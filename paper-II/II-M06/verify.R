args<-commandArgs(TRUE);out<-if(length(args))args[1] else "expected"
source("tests/oracle.R")
tables<-setNames(lapply(c("graphs","columns","rules","menu_columns","solutions","certificates","support","dual","comparison"),function(n)rd(out,n)),c("graphs","columns","rules","menu_columns","solutions","certificates","support","dual","comparison"))
list2env(tables,environment())
cases<-rd("config","cases");pri<-rd("config","priors");mand<-rd("config","mandates")
events<-rd("baseline","m05-events");liquidity<-rd("baseline","m05-liquidity");terminal<-rd("baseline","m04-terminal");disc<-rd("baseline","m04-general")$discount;menu0<-rd("baseline","m05-evaluation")
C<-c("case","set","interval","mandate");K<-c(C,"scope");P<-c(K,"phase")
getkey<-function(d,cs)do.call(keys,c(list(d),as.list(cs)))
matchset<-function(a,b,cs,msg)assert(!anyDuplicated(getkey(a,cs))&&!anyDuplicated(getkey(b,cs))&&setequal(getkey(a,cs),getkey(b,cs)),msg)
design<-merge(merge(merge(cases["case"],data.frame(set=c("all","truthful")),by=NULL),pri,by=NULL),mand,by=NULL)
design2<-merge(design,data.frame(scope=c("global","menu")),by=NULL)
matchset(graphs,cases,"case","GRAPH_COVERAGE");matchset(solutions,design2,K,"SOLUTION_COVERAGE");matchset(comparison,design,C,"COMPARISON_COVERAGE")
needphase<-rbind(transform(solutions[K],phase=1L),transform(solutions[solutions$status=="OPTIMAL_CERTIFIED",K],phase=2L))
matchset(certificates,needphase,P,"CERT_COVERAGE")
assert(setequal(getkey(support,P),getkey(needphase,P))&&setequal(getkey(dual,P),getkey(needphase,P)),"CERT_DETAIL_COVERAGE")
assert(setequal(keys(columns,"case","set","column"),keys(rules,"case","set","column")),"RULE_COVERAGE")
assert(!anyDuplicated(keys(columns,"case","set","column"))&&!anyDuplicated(keys(menu_columns,"case","set","column")),"COLUMN_KEYS")
assert(all(columns$case%in%cases$case)&all(columns$set%in%c("all","truthful"))&all(menu_columns$case%in%cases$case)&all(menu_columns$set%in%c("all","truthful")),"COLUMN_COVERAGE")
for(i in seq_len(nrow(cases))){
  ca<-cases[i,];g<-ref_graph(ca,events,liquidity,terminal,disc)
  gg<-graphs[graphs$case==ca$case,];assert(all(as.character(gg[names(ca)])==as.character(ca))&&near(asnum(gg,c("nodes","actions","edges","terminal")),g$counts),"GRAPH_COUNTS")
  rr<-rules[rules$case==ca$case,];nodemap<-unique(rr[c("node","t","state","cash","belief")])
  assert(!anyDuplicated(nodemap$node)&&!anyDuplicated(keys(nodemap,"t","state","cash","belief"))&&all(nodemap$node%in%seq_len(g$counts[1])),"RULE_NODE_INDEX")
  for(set in c("all","truthful")){
    cc<-columns[columns$case==ca$case&columns$set==set,];r<-rr[rr$set==set,]
    assert(identical(cc$column,sprintf("g%04d",seq_len(nrow(cc)))),"GLOBAL_IDS")
    for(j in seq_len(nrow(cc))){
      rule<-r[r$column==cc$column[j],];v<-ref_policy(g,rule,set)
      assert(near(v,asnum(cc[j,],metric))&&identical(rule$action[rule$t==1],cc$root_action[j]),"COLUMN_METRIC")
    }
    mc<-menu_columns[menu_columns$case==ca$case&menu_columns$set==set,]
    z<-menu0[menu0$pair==ca$pair&menu0$H==ca$H&menu0$cash==ca$cash&menu0$initial==ca$initial&menu0$prior_left>0&menu0$prior_left<1&(set=="all"|menu0$set=="truthful"),]
    M<-as.matrix(z[c("left_utility","right_utility","left_employment","right_employment","left_distress","right_distress")]);keep<-!duplicated(data.frame(M));z<-z[keep,];M<-M[keep,,drop=FALSE]
    assert(near(as.numeric(as.matrix(mc[metric])),as.numeric(M))&&identical(mc$source,paste(z$prior_left,z$mode,z$policy,sep=":"))&&identical(mc$root_action,z$action)&&identical(mc$column,sprintf("m%04d",seq_len(nrow(M)))),"MENU_RECONSTRUCTION")
    ss<-solutions[solutions$case==ca$case&solutions$set==set,]
    for(j in seq_len(nrow(ss))){
      s<-ss[j,];dk<-getkey(s,K);dd<-design2[getkey(design2,K)==dk,]
      assert(near(asnum(s,c("p_lo","p_hi","min_employment","max_distress")),asnum(dd,c("p_lo","p_hi","min_employment","max_distress"))),"SOLUTION_DESIGN")
      c0<-certificates[getkey(certificates,K)==dk,];cs<-if(s$scope=="menu")mc else cc
      check<-function(ph){q<-c0[c0$phase==ph,];pk<-getkey(q,P);verify_phase(s,q,dual[getkey(dual,P)==pk,],support[getkey(support,P)==pk,],cs,g)}
      a<-check(1);c1<-c0[c0$phase==1,]
      assert(near(s$min_violation,c1$aux),"SOLUTION_VIOLATION")
      if(s$status=="INFEASIBLE_CERTIFIED"){
        assert(c1$aux>1e-7&&c1$upper< -1e-7&&all(is.na(asnum(s,c("lower","upper","gap",metric,endnames)))),"SOLUTION_INFEASIBLE")
      }else{
        assert(s$status=="OPTIMAL_CERTIFIED"&&c1$aux<=1e-7,"SOLUTION_STATUS")
        b<-check(2);c2<-c0[c0$phase==2,]
        assert(near(asnum(s,metric),b$v)&&near(asnum(s,endnames),b$e)&&near(c(s$lower,s$upper,s$gap),c(b$e[1],c2$upper,c2$upper-b$e[1])),"SOLUTION_OPTIMUM")
      }
    }
    bb<-comparison[comparison$case==ca$case&comparison$set==set,]
    for(j in seq_len(nrow(bb))){
      b<-bb[j,];sk<-getkey(b,C);u<-ss[getkey(ss,C)==sk,];m<-u[u$scope=="menu",];f<-u[u$scope=="global",]
      assert(near(asnum(b,c("p_lo","p_hi","min_employment","max_distress")),asnum(m,c("p_lo","p_hi","min_employment","max_distress"))),"COMPARE_DESIGN")
      ep<-t(apply(M,1,endpoint,l=b$p_lo,h=b$p_hi));ix<-which(ep[,2]>=b$min_employment-1e-10&ep[,3]<=b$max_distress+1e-10)
      id<-if(length(ix))ix[which.max(ep[ix,1])]else integer()
      val<-if(length(id))ep[id,1]else NA_real_
      assert(identical(b$discrete_status,if(length(id))"FEASIBLE_MENU"else "NO_MENU_POLICY")&&near(b$discrete_value,val)&&identical(b$discrete_column,if(length(id))mc$column[id]else NA_character_),"COMPARE_DISCRETE")
      assert(identical(b$mixture_menu_status,m$status)&&identical(b$global_status,f$status)&&near(asnum(b,c("mixture_menu_value","global_value","global_upper","menu_violation","global_violation")),c(m$lower,f$lower,f$upper,m$min_violation,f$min_violation)),"COMPARE_CERT")
      assert(near(b$mixing_gain,if(is.na(val)||is.na(m$lower))NA_real_ else max(0,m$lower-val))&&near(b$expansion_gain,if(is.na(m$lower)||is.na(f$lower))NA_real_ else max(0,f$lower-m$lower)),"COMPARE_GAIN")
      assert((is.na(val)||!is.na(m$lower)&&m$lower+1e-7>=val)&&(is.na(m$lower)||!is.na(f$lower)&&f$lower+1e-7>=m$lower)&&f$min_violation<=m$min_violation+1e-7,"COMPARE_NESTING")
    }
  }
  cat("independent graph/columns/prices/certificates:",ca$case,"PASS\n");flush.console()
}
a<-solutions[solutions$set=="all",];b<-solutions[solutions$set=="truthful",];cs<-c("case","interval","mandate","scope");b<-b[match(getkey(a,cs),getkey(b,cs)),]
assert(all(a$min_violation<=b$min_violation+1e-7)&&all(is.na(b$lower)|(!is.na(a$lower)&a$lower+1e-7>=b$lower)),"TRUTHFUL_NESTING")
# Known-prior unconstrained result must agree with the optimal inherited M05
# adaptive scalarized utility in the same model, and robust sets must nest.
point<-solutions[solutions$scope=="global"&solutions$interval=="point"&solutions$mandate=="unconstrained",]
for(i in seq_len(nrow(point))){
  p<-point[i,];ca<-cases[cases$case==p$case,];m<-menu0[menu0$pair==ca$pair&menu0$H==ca$H&menu0$cash==ca$cash&menu0$initial==ca$initial&menu0$prior_left==.5&menu0$mode=="adaptive"&menu0$set==p$set,]
  assert(nrow(m)>0&&near(p$lower,max(m$utility)),"M05_POINT_OPTIMUM")
}
for(j in seq_len(nrow(solutions))){
  s<-solutions[j,];z<-solutions[solutions$case==s$case&solutions$scope==s$scope&solutions$set==s$set&solutions$mandate==s$mandate&solutions$p_lo<=s$p_lo&solutions$p_hi>=s$p_hi,]
  assert(all(z$min_violation>=s$min_violation-1e-7)&&all(is.na(z$lower)|(!is.na(s$lower)&z$lower<=s$lower+1e-7)),"PRIOR_NESTING")
}
cat("VERIFIED:",nrow(graphs),"graphs;",nrow(columns),"global columns;",nrow(rules),"reachable rules;",nrow(menu_columns),"menu columns;",nrow(solutions),"solutions;",nrow(certificates),"certificates;",nrow(comparison),"comparisons\n")
