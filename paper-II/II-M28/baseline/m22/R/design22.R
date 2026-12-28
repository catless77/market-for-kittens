source("baseline/m21/R/design21.R")
SC22<-c("low_heavy_J1_B20","high_heavy_J2_B26","low_heavy_J3_B26")
LAM22<-c(0,1,3,6,12,Inf)
EPS22<-1e-8;GAP22<-2e-7;DELTA22<-.001
PATH22<-list(full=c("flat","early","late_deep","middle","pulse"),mild=c("flat","middle","pulse"),flat="flat")
design22<-function(){
 rows<-list()
 add<-function(j,cash,axis="base",r=.18,train=2,net=1,bridge=.12,paths="full"){
  rows[[length(rows)+1L]]<<-data.frame(scenario=SC22[j],J=paste0("J",j),axis=axis,cash=cash,outside_reward=r,train_tokens=train,bridge_net=net,bridge_reward=bridge,H=4,path_set=paths,cap=.1)
 }
 for(j in 1:3)for(cash in c(2,4,6))add(j,cash)
 for(j in 1:3)for(cash in c(2,6))for(ps in c("mild","flat"))add(j,cash,"path_support",paths=ps)
 for(cash in c(2,6)){
  for(r in c(0,.36))add(3,cash,"outside",r=r)
  for(t in c(1,3))add(3,cash,"training",train=t)
  add(3,cash,"bridge",net=0,bridge=.03)
 }
 for(r in c(0,.36))for(t in c(1,3))add(3,2,"outside_training",r=r,train=t)
 D<-bind9(rows);D$context_id<-sprintf("s%03d",seq_len(nrow(D)));D<-D[c("context_id",setdiff(names(D),"context_id"))]
 gate9(nrow(D)==35&&!anyDuplicated(D$context_id),"M22_DESIGN")
 D
}
subset22<-function(x,sc,ps){
 y<-scenario19(x$A,sc);A<-y$A;ids<-PATH22[[ps]]
 for(n in c("worlds","demand","reach","layers","marginal","panel_selection"))A[[n]]<-A[[n]][A[[n]]$path_id%in%ids,]
 A$kernels<-A$kernels[A$kernels$environment%in%A$worlds$environment,]
 B<-envelope_bank17(A$worlds,A$marginal);B$demand<-A$demand;L<-layers19(A,B)
 gate9(setequal(B$worlds$path_id,ids)&&nrow(A$worlds)==sum(A$worlds$feedback_id=="closure")+sum(A$worlds$feedback_id!="closure"),"M22_PATH_SCOPE")
 list(A=A,B=B,L=L,ids=ids)
}
