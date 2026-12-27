args<-commandArgs(TRUE);out<-if(length(args))args[1] else "expected"
source("tests/oracle.R")
names0<-c("events","graphs","columns","rules","solutions","certificates","dual","support","runway")
tables<-setNames(lapply(names0,function(n)rd(out,n)),names0);invisible(list2env(tables,environment()))
ctxs<-rd("config","contexts");bundles<-rd("config","bundles");rec<-rd("config","recovery");pri<-rd("config","priors");mand<-rd("config","mandates")
baseline<-rd("baseline","m05-events");liq<-rd("baseline","m05-liquidity");tv<-rd("baseline","m04-terminal");gamma<-rd("baseline","m04-general")$discount
C<-c("context","cash");B<-c(C,"set","recovery");K<-c(B,"ambiguity","mandate");P0<-c(K,"phase")
unique_keys<-function(a,b,cs,msg)assert(!anyDuplicated(keys(a,cs))&&!anyDuplicated(keys(b,cs))&&setequal(keys(a,cs),keys(b,cs)),msg)
cases<-do.call(rbind,lapply(seq_len(nrow(ctxs)),function(i)data.frame(context=ctxs$context[i],cash=0:ctxs$cash_max[i])))
base<-merge(merge(cases,data.frame(set=c("all","truthful")),by=NULL),data.frame(recovery=c("off","on")),by=NULL)
design<-merge(merge(base,data.frame(ambiguity=unique(pri$ambiguity)),by=NULL),mand["mandate"],by=NULL)
unique_keys(graphs,cases,C,"GRAPH_COVERAGE");unique_keys(solutions,design,K,"SOLUTION_COVERAGE")
needphase<-rbind(transform(solutions[K],phase=1L),transform(solutions[solutions$status=="OPTIMAL_CERTIFIED",K],phase=2L))
unique_keys(certificates,needphase,P0,"CERT_COVERAGE")
assert(setequal(keys(dual,P0),keys(needphase,P0))&&setequal(keys(support,P0),keys(needphase,P0)),"CERT_DETAIL_COVERAGE")
assert(setequal(keys(columns,B),keys(base,B))&&!anyDuplicated(keys(columns,c(B,"column")))&&setequal(keys(columns,c(B,"column")),keys(rules,c(B,"column"))),"COLUMN_COVERAGE")
assert(!anyDuplicated(keys(rules,c(B,"column","t","state","node_cash","ever","used","belief"))),"RULE_KEYS")
assert(setequal(events$context,ctxs$context),"EVENT_CONTEXT")
tree_total<-0
for(i in seq_len(nrow(ctxs))){
  ctx<-ctxs[i,];ev<-verify_events(events,baseline,ctx,bundles[2,])
  for(cash in 0:ctx$cash_max){
    sub<-function(d)d[d$context==ctx$context&d$cash==cash,]
    g<-tree(ctx,cash,ev,bundles,rec,liq,tv,gamma)
    tree_total<-tree_total+g$tree_nodes
    assert(near(num(sub(graphs),c("nodes","actions","edges","terminal")),g$counts),"GRAPH_COUNTS")
    c0<-sub(columns);r0<-sub(rules);s0<-sub(solutions);q0<-sub(certificates);d0<-sub(dual);p0<-sub(support)
    cache<-new.env(parent=emptyenv())
    for(set in c("all","truthful"))for(recovery in c("off","on")){
      sel<-function(d)d[d$set==set&d$recovery==recovery,]
      cc<-sel(c0);rr<-sel(r0);ss<-sel(s0);qq<-sel(q0);dd<-sel(d0);pp<-sel(p0)
      assert(identical(cc$column,sprintf("g%04d",seq_len(nrow(cc)))),"COLUMN_IDS")
      for(j in seq_len(nrow(cc))){
        r<-rr[rr$column==cc$column[j],];v<-refpolicy(g,r,set,recovery)
        assert(near(v,num(cc[j,],MET)),"COLUMN_METRICS")
      }
      for(j in seq_len(nrow(ss))){
        s<-ss[j,];pr<-pri[pri$ambiguity==s$ambiguity,];P<-as.matrix(pr[W]);rownames(P)<-pr$vertex;m<-mand[mand$mandate==s$mandate,]
        q<-qq[qq$ambiguity==s$ambiguity&qq$mandate==s$mandate,]
        check<-function(ph){
          c<-q[q$phase==ph,];d<-dd[dd$ambiguity==s$ambiguity&dd$mandate==s$mandate&dd$phase==ph,];p<-pp[pp$ambiguity==s$ambiguity&pp$mandate==s$mandate&pp$phase==ph,]
          phase_check(s,c,d,p,cc,g,P,m,cache)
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
    cat("history-tree replay/pricing:",ctx$context,cash,"PASS;",g$tree_nodes,"nodes;",length(ls(cache)),"unique prices\n");flush.console()
    rm(g,cache);invisible(gc(FALSE))
  }
}
# Nesting checks match fixed-policy sets or prior hulls, not monotonic cash.
dominance<-function(a,b,cs,msg){
  b<-b[match(keys(a,cs),keys(b,cs)),]
  assert(all(a$min_violation<=b$min_violation+1e-7)&&all(is.na(b$lower)|(!is.na(a$lower)&a$lower+1e-7>=b$lower)),msg)
}
dominance(subset(solutions,set=="all"),subset(solutions,set=="truthful"),setdiff(K,"set"),"TRUTH_NESTING")
dominance(subset(solutions,recovery=="on"),subset(solutions,recovery=="off"),setdiff(K,"recovery"),"RECOVERY_NESTING")
for(i in 1:3){a<-c("point","market","structural","full");dominance(subset(solutions,ambiguity==a[i]),subset(solutions,ambiguity==a[i+1]),setdiff(K,"ambiguity"),"PRIOR_NESTING")}
# Independent exhaustive runway aggregation, including no-witness and reversals.
RK<-setdiff(K,"cash");designR<-unique(design[RK]);unique_keys(runway,designR,RK,"RUNWAY_COVERAGE")
for(j in seq_len(nrow(runway))){
  r<-runway[j,];s<-solutions[keys(solutions,RK)==keys(r,RK),];s<-s[order(s$cash),];ok<-s$status=="OPTIMAL_CERTIFIED"
  want<-if(any(ok))min(s$cash[ok])else NA_integer_
  assert(identical(s$cash,0:r$cash_max)&&near(r$first_feasible,want)&&r$feasible_count==sum(ok)&&r$feasibility_reversals==sum(ok[-length(ok)]&!ok[-1])&&identical(r$feasible_cash,paste(s$cash[ok],collapse=";")),"RUNWAY_VALUE")
}
# Explicit baseline correspondence: same H, cash, initial state and base-only
# priors, without recovery or known added expense. Match M06 global optimum.
prev<-rd("baseline","m06-solutions");pc<-rd("baseline","m06-cases");nprev<-0L
for(i in seq_len(nrow(ctxs))){
  ct<-ctxs[i,];if(ct$search_extra_tokens!=0||ct$search_extra_loss!=0)next
  z<-pc[pc$pair==ct$pair&pc$initial==ct$initial&pc$H==ct$H&pc$cash<=ct$cash_max,]
  for(j in seq_len(nrow(z))){
    for(pr in c("point","market")){
      s<-subset(solutions,context==ct$context&cash==z$cash[j]&recovery=="off"&ambiguity==pr)
      b<-prev[prev$case==z$case[j]&prev$scope=="global"&prev$interval==if(pr=="point")"point"else "interior",]
      b<-b[match(keys(s,c("set","mandate")),keys(b,c("set","mandate"))),]
      assert(nrow(s)==10&&identical(s$status,b$status)&&near(s$min_violation,b$min_violation,1e-7)&&near(s$lower,b$lower,1e-7),"M06_CORRESPONDENCE")
      nprev<-nprev+nrow(s)
    }
  }
}
cat("VERIFIED:",nrow(events),"event rows;",nrow(graphs),"graphs;",tree_total,"unmerged history-tree nodes;",nrow(columns),"policy columns;",nrow(rules),"rules;",
  nrow(solutions),"solutions;",nrow(certificates),"certificates;",nrow(runway),"runway summaries;",nprev,"M06 correspondence rows\n")
