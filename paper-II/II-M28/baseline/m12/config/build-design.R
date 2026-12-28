# The deterministic design is declared before outcome calculation. No observed
# M12 results are used to choose factor levels or anchor scenarios.
sc<-read.csv("baseline/m10-scenarios.csv",stringsAsFactors=FALSE)$scenario
anchors<-c("low_heavy_J1_B20","high_heavy_J2_B26","low_heavy_J3_B26")
focus<-anchors[1:2];reward_focus<-anchors[c(2,3)]
base<-data.frame(H=4L,outside_reward=.18,train_success=.65,train_tokens=2L,pass_scale=1,signal_accuracy=.8,probe_fee=.03)
row<-function(panel,sc,cash,over=list()) {
  x<-base
  for(k in names(over))x[[k]]<-over[[k]]
  cbind(data.frame(panel=panel,scenario=sc,cash=cash),x)
}
Z<-list()
put<-function(...)Z[[length(Z)+1L]]<<-row(...)
for(s in sc)for(cash in if(s==anchors[2])0:6 else c(0,2,4,6))put("benchmark",s,cash)
# Five crossed factors; cash is the fifth. All 32 combinations per anchor.
for(s in anchors)for(cash in c(4,6))for(o in c(0,.36))for(p in c(.35,.9))for(t in c(1L,3L))for(k in c(.75,1))put("factorial",s,cash,list(outside_reward=o,train_success=p,train_tokens=t,pass_scale=k))
for(s in focus)for(H in 3:5)for(cash in 0:6)put("horizon",s,cash,list(H=H))
for(s in focus)for(cash in c(4,6))for(a in c(.5,.65,.8,1))for(f in c(0,.1))put("information",s,cash,list(signal_accuracy=a,probe_fee=f))
# A finer declared grid isolates the fallback payoff at the two less
# constrained anchors, with all other structural/dynamic parameters held.
for(s in reward_focus)for(cash in c(4,6))for(o in seq(0,.36,.06))put("fallback",s,cash,list(outside_reward=o))
D<-do.call(rbind,Z);rownames(D)<-NULL
D<-cbind(case_id=sprintf("c%04d",seq_len(nrow(D))),D)
args<-commandArgs(TRUE);write.csv(D,if(length(args))args[1]else"config/design.csv",row.names=FALSE)
cat("Design rows:",nrow(D),"\n");print(table(D$panel))
