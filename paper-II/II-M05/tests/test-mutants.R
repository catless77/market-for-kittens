# Invoked after full reference verification to reuse the expensive independent graph.
test_mutants<-function(raw,ref){
  count<-0L
  reject<-function(n,tag,fn,code){
    x<-fn(raw[[n]]);e<-tryCatch({verify_table(n,x,ref[[n]]);NULL},error=identity)
    stopifnot(inherits(e,"error"),conditionMessage(e)==paste(n,code,sep=":"))
    count<<-count+1L;cat("REJECT",tag,conditionMessage(e),"\n")
  }
  edit<-function(column,i,value)function(d){d[i,column]<-value;d}
  delta<-function(column,i)function(d){d[i,column]<-d[i,column]+.01;d}
  reject("bridge","M04 bridge lost",function(d)d[-1,],"KEY")
  reject("bridge","transition aggregation wrong",delta("transition_error",1),"VALUE_transition_error")
  reject("events","persistent market likelihood changed",delta("p_right",1),"VALUE_p_right")
  reject("events","event reward corrupted",delta("reward",1),"VALUE_reward")
  reject("events","upfront expense omitted",delta("upfront",1),"VALUE_upfront")
  reject("events","cash charge lost",delta("cash_delta",1),"VALUE_cash_delta")
  reject("events","observed state corrupted",edit("to",1,"X"),"VALUE_to")
  reject("posterior","no-information event changes prior",delta("posterior_left",1),"VALUE_posterior_left")
  reject("posterior","likelihood normalization wrong",delta("mixture",1),"VALUE_mixture")
  reject("evaluation","wrong objective weight",delta("wX",1),"VALUE_wX")
  reject("evaluation","infeasible initial action",edit("action",1,"inaccurate_search"),"VALUE_action")
  reject("evaluation","score incorrectly equated to planning value",delta("score",1),"VALUE_score")
  reject("evaluation","planning score altered",delta("planning_score",1),"VALUE_planning_score")
  reject("evaluation","terminal employment omitted",delta("employment",1),"VALUE_employment")
  reject("evaluation","default risk hidden",delta("distress",1),"VALUE_distress")
  reject("evaluation","cash shortfall not tracked",delta("cash_end",1),"VALUE_cash_end")
  reject("evaluation","inaccurate action count changed",delta("inaccurate",1),"VALUE_inaccurate")
  reject("evaluation","unsupported world reported as observed",edit("left_utility",1,0),"NA_left_utility")
  reject("evaluation","duplicate policy key",function(d){d[2,]<-d[1,];d},"KEY")
  reject("information","clairvoyant bound wrong",delta("perfect",1),"VALUE_perfect")
  reject("information","Bayesian learning gain invented",delta("learning_gain",1),"VALUE_learning_gain")
  reject("action_sets","unrestricted advantage fabricated",delta("gap",1),"VALUE_gap")
  reject("frontier","dominance witness altered",delta("utility",1),"VALUE_utility")
  reject("frontier","equivalent alias count lost",delta("equivalent",1),"VALUE_equivalent")
  reject("mandates","infeasible mandate treated as feasible",edit("status",which(raw$mandates$status=="NO_MENU_POLICY")[1],"FEASIBLE_MENU"),"VALUE_status")
  reject("mandates","constraint loosened",delta("min_employment",1),"VALUE_min_employment")
  reject("mandates","no feasible utility replaced by zero",edit("utility",which(raw$mandates$status=="NO_MENU_POLICY")[1],0),"NA_utility")
  reject("mandates","tie list dropped",function(d)d[,names(d)!="ties"],"SCHEMA")
  reject("graph","reachable node count altered",delta("nodes",1),"VALUE_nodes")
  reject("graph","event edge count altered",delta("edges",1),"VALUE_edges")
  cat("PASS",count,"diagnostic-specific output mutations\n")
}
