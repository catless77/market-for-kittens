args<-commandArgs(TRUE);out<-if(length(args))args[1] else "expected"
source("tests/oracle.R")
names0<-c("signals","graphs","columns","rules","solutions","certificates","dual","support","runway","comparison")
tables<-setNames(lapply(names0,function(n)rd(out,n)),names0);invisible(list2env(tables,environment()))
cases<-rd("config","cases");info<-rd("config","information");outside<-rd("config","outside")
ctxs<-rd("baseline","m07-contexts");bundles<-rd("baseline","m07-bundles");rec<-rd("baseline","m07-recovery")
pri<-rd("baseline","m07-priors");mand<-rd("baseline","m07-mandates")
events<-read_events();liq<-rd("baseline","m05-liquidity");tv<-rd("baseline","m04-terminal");gamma<-rd("baseline","m04-general")$discount
sig<-signal_check(signals,info);modes<-c("none","probe_fee","probe","free","perfect")
C<-c("context","cash");B<-c(C,"set","stop","information");K<-c(B,"ambiguity","mandate");P0<-c(K,"phase")
unique_keys<-function(a,b,cs,msg)assert(!anyDuplicated(keys(a,cs))&&!anyDuplicated(keys(b,cs))&&setequal(keys(a,cs),keys(b,cs)),msg)
graph_design<-merge(cases,data.frame(family=c("none","probe","free","perfect")),by=NULL)
base<-merge(merge(merge(cases,data.frame(set=c("all","truthful")),by=NULL),data.frame(stop=c("off","on")),by=NULL),data.frame(information=modes),by=NULL)
design<-merge(merge(base,data.frame(ambiguity=unique(pri$ambiguity)),by=NULL),mand["mandate"],by=NULL)
unique_keys(graphs,graph_design,c(C,"family"),"GRAPH_COVERAGE");unique_keys(solutions,design,K,"SOLUTION_COVERAGE")
needphase<-rbind(transform(solutions[K],phase=1L),transform(solutions[solutions$status=="OPTIMAL_CERTIFIED",K],phase=2L))
unique_keys(certificates,needphase,P0,"CERT_COVERAGE")
assert(setequal(keys(dual,P0),keys(needphase,P0))&&setequal(keys(support,P0),keys(needphase,P0)),"CERT_DETAIL_COVERAGE")
assert(setequal(keys(columns,B),keys(base,B))&&!anyDuplicated(keys(columns,c(B,"column")))&&setequal(keys(columns,c(B,"column")),keys(rules,c(B,"column"))),"COLUMN_COVERAGE")
assert(!anyDuplicated(keys(rules,c(B,"column","t","state","node_cash","ever","used","probed","belief"))),"RULE_KEYS")
tree_total<-0
for(i in seq_len(nrow(cases))){
  ca<-cases[i,];ctx<-ctxs[ctxs$context==ca$context,];ev<-events[events$context==ca$context,]
  sub<-function(d)d[d$context==ca$context&d$cash==ca$cash,]
  c0<-sub(columns);r0<-sub(rules);s0<-sub(solutions);q0<-sub(certificates);d0<-sub(dual);p0<-sub(support);gr<-sub(graphs)
  for(family in c("none","probe","free","perfect")){
    g<-tree8(ctx,ca$cash,family,ev,bundles,rec,liq,tv,gamma,outside,sig)
    tree_total<-tree_total+g$tree_nodes
    assert(near(num(gr[gr$family==family,],c("nodes","actions","edges","terminal","roots")),g$counts),"GRAPH_COUNTS")
    cache<-new.env(parent=emptyenv())
    for(mode in if(family=="probe")c("probe_fee","probe")else family)for(set in c("all","truthful"))for(stopflag in c("off","on")){
      fee<-if(mode=="probe_fee")info$probe_utility_fee else 0
      sel<-function(d)d[d$information==mode&d$set==set&d$stop==stopflag,]
      cc<-sel(c0);rr<-sel(r0);ss<-sel(s0);qq<-sel(q0);dd<-sel(d0);pp<-sel(p0)
      assert(identical(cc$column,sprintf("g%04d",seq_len(nrow(cc)))),"COLUMN_IDS")
      for(j in seq_len(nrow(cc))){
        r<-rr[rr$column==cc$column[j],];v<-refpolicy(g,r,set,stopflag,fee)
        assert(near(v,num(cc[j,],MET)),"COLUMN_METRICS")
      }
      for(j in seq_len(nrow(ss))){
        s<-ss[j,];pr<-pri[pri$ambiguity==s$ambiguity,];P<-as.matrix(pr[W]);rownames(P)<-pr$vertex;m<-mand[mand$mandate==s$mandate,]
        q<-qq[qq$ambiguity==s$ambiguity&qq$mandate==s$mandate,]
        check<-function(ph){
          c<-q[q$phase==ph,];d<-dd[dd$ambiguity==s$ambiguity&dd$mandate==s$mandate&dd$phase==ph,];p<-pp[pp$ambiguity==s$ambiguity&pp$mandate==s$mandate&pp$phase==ph,]
          phase_check(s,c,d,p,cc,g,P,m,fee,cache)
        }
        a<-check(1);c1<-q[q$phase==1,]
        assert(near(s$min_violation,a$slack),"SOLUTION_SLACK")
        if(s$status=="INFEASIBLE_CERTIFIED"){
          assert(a$slack>1e-7&&c1$upper< -1e-7&&all(is.na(num(s,c("lower","upper","gap",MET,EN)))),"SOLUTION_INFEASIBLE")
        }else{
          assert(s$status=="OPTIMAL_CERTIFIED"&&a$slack<=1e-7,"SOLUTION_STATUS")
          b<-check(2);c2<-q[q$phase==2,]
          assert(near(num(s,MET),b$v)&&near(num(s,EN),b$e)&&near(c(s$lower,s$upper,s$gap),c(c2$primal,c2$upper,c2$gap)),"SOLUTION_OPTIMUM")
        }
      }
    }
    cat("history-tree replay/pricing:",ca$context,ca$cash,family,"PASS;",g$tree_nodes,"nodes;",length(ls(cache)),"unique prices\n");flush.console()
    rm(g,cache);invisible(gc(FALSE))
  }
}
# Policy set inclusions and information dominance via emulation:
# free signal can be ignored until a wait (same physical event as diagnostic);
# perfect revelation can generate the noisy signal by independent draw.
dominance<-function(a,b,cs,msg){
  b<-b[match(keys(a,cs),keys(b,cs)),]
  assert(all(a$min_violation<=b$min_violation+1e-7)&&all(is.na(b$lower)|(!is.na(a$lower)&a$lower+1e-7>=b$lower)),msg)
}
dominance(subset(solutions,set=="all"),subset(solutions,set=="truthful"),setdiff(K,"set"),"TRUTH_NESTING")
dominance(subset(solutions,stop=="on"),subset(solutions,stop=="off"),setdiff(K,"stop"),"STOP_NESTING")
for(i in seq_len(length(modes)-1L))dominance(subset(solutions,information==modes[i+1]),subset(solutions,information==modes[i]),setdiff(K,"information"),"INFORMATION_NESTING")
a<-subset(solutions,information=="probe");b<-subset(solutions,information=="probe_fee");b<-b[match(keys(a,setdiff(K,"information")),keys(b,setdiff(K,"information"))),]
assert(identical(a$status,b$status)&&near(a$min_violation,b$min_violation,1e-7),"PROBE_FEE_FEASIBILITY")
for(i in 1:3){a<-c("point","market","structural","full");dominance(subset(solutions,ambiguity==a[i]),subset(solutions,ambiguity==a[i+1]),setdiff(K,"ambiguity"),"PRIOR_NESTING")}
# Independent exhaustive-or-sparse runway aggregation.
RK<-setdiff(K,"cash");designR<-unique(design[RK]);unique_keys(runway,designR,RK,"RUNWAY_COVERAGE")
for(j in seq_len(nrow(runway))){
  r<-runway[j,];s<-solutions[keys(solutions,RK)==keys(r,RK),];s<-s[order(s$cash),];ok<-s$status=="OPTIMAL_CERTIFIED"
  want<-if(any(ok))min(s$cash[ok])else NA_integer_
  assert(r$cash_min==min(s$cash)&&r$cash_max==max(s$cash)&&r$exhaustive==identical(as.integer(s$cash),seq.int(0,max(s$cash)))&&near(r$first_feasible,want)&&
    r$feasible_count==sum(ok)&&identical(r$tested_cash,paste(s$cash,collapse=";"))&&identical(r$feasible_cash,paste(s$cash[ok],collapse=";")),"RUNWAY_VALUE")
}
# Verify every comparison row with independent joins, all expected transitions.
J<-c(K,"axis","from","to")
cmp_want<-list()
pair<-function(axis,low,high){
  a<-solutions[solutions[[axis]]==low,];b<-solutions[solutions[[axis]]==high,];cs<-setdiff(K,axis)
  b<-b[match(keys(a,cs),keys(b,cs)),]
  z<-a[K];z[[axis]]<-"";z$axis<-axis;z$from<-low;z$to<-high
  z$from_status<-a$status;z$to_status<-b$status;z$value_gain<-b$lower-a$lower
  z$violation_reduction<-a$min_violation-b$min_violation;z$rescued<-a$status!="OPTIMAL_CERTIFIED"&b$status=="OPTIMAL_CERTIFIED";z
}
for(i in seq_len(length(modes)-1))cmp_want[[length(cmp_want)+1L]]<-pair("information",modes[i],modes[i+1])
cmp_want[[length(cmp_want)+1L]]<-pair("information","none","free")
cmp_want[[length(cmp_want)+1L]]<-pair("information","none","perfect")
cmp_want[[length(cmp_want)+1L]]<-pair("stop","off","on")
want<-do.call(rbind,cmp_want);unique_keys(comparison,want,J,"COMPARE_COVERAGE");comparison<-comparison[match(keys(want,J),keys(comparison,J)),]
assert(identical(comparison$from_status,want$from_status)&&identical(comparison$to_status,want$to_status)&&
  near(comparison$value_gain,want$value_gain)&&near(comparison$violation_reduction,want$violation_reduction)&&identical(comparison$rescued,want$rescued),"COMPARE_VALUE")
# M07 correspondence. Same context/cash, no information option, no stopping,
# recovery available. All 4 prior hulls × 5 mandates × 2 action sets.
prev<-rd("baseline","m07-solutions");s<-subset(solutions,information=="none"&stop=="off")
p<-prev[prev$recovery=="on",];cs<-c("context","cash","set","ambiguity","mandate")
p<-p[match(keys(s,cs),keys(p,cs)),]
assert(nrow(s)==40*nrow(cases)&&identical(s$status,p$status)&&near(s$min_violation,p$min_violation,1e-7)&&near(s$lower,p$lower,1e-7),"M07_CORRESPONDENCE")
cat("VERIFIED:",nrow(signals),"signals;",nrow(graphs),"graphs;",tree_total,"unmerged history-tree nodes;",nrow(columns),"policy columns;",nrow(rules),"rules;",
  nrow(solutions),"solutions;",nrow(certificates),"certificates;",nrow(runway),"runway summaries;",nrow(comparison),"comparisons;",nrow(s),"M07 correspondence rows\n")
