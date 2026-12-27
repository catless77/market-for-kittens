args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"config"
x<-read.csv("config/feedback-contexts.csv",stringsAsFactors=FALSE)
write.csv(x,file.path(dest,"equilibrium-contexts.csv"),row.names=FALSE)
write.csv(data.frame(protocol=c("frozen","worker_first","firm_first","closure"),trigger=c("never",rep("first_vacancy_change",3)),revision=c("none","one_ordered_sweep","one_ordered_sweep","reachable_sink_selector_panel")),file.path(dest,"equilibrium.csv"),row.names=FALSE)
write.csv(data.frame(selector=c("least","greatest","cycle_middle"),rule=c("least_state","greatest_state","lower_median_cyclic_if_available_else_all")),file.path(dest,"selectors.csv"),row.names=FALSE)
