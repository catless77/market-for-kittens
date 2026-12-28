args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"config";dir.create(dest,recursive=TRUE,showWarnings=FALSE)
sc<-c("low_heavy_J1_B20","high_heavy_J2_B26","low_heavy_J3_B26")
p<-expand.grid(scenario=sc,cash=c(2,4,6),stringsAsFactors=FALSE);p<-cbind(panel="base",p,bridge_net=1,bridge_reward=.12)
q<-data.frame(panel="weak_bridge",scenario=sc,cash=2,bridge_net=0,bridge_reward=.03)
p<-rbind(p,q);p<-cbind(context_id=sprintf("k%03d",seq_len(nrow(p))),p,H=4,outside_reward=.18,train_tokens=2)
write.csv(p,file.path(dest,"timing.csv"),row.names=FALSE)
# Vacancies J_t = max(0, J_initial + offset_t); screening budget fixed.
x<-data.frame(path_id=c("flat","early","late_deep","middle","pulse"),t1=0,t2=c(0,-1,0,0,-1),t3=c(0,-1,0,-1,0),t4=c(0,-1,-2,-1,-1))
write.csv(x,file.path(dest,"paths.csv"),row.names=FALSE)
