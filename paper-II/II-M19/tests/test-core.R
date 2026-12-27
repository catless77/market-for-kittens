options(warn=2)
source("R/design19.R");source("R/oracle19.R")
x<-read19();X<-x$X
# A regret adversary must use the SAME world in both oracle and candidate
# utility. Combining extrema from different worlds produces a looser bound.
O<-c(.8,.4);U<-c(.6,.1)
gate9(near9(max(O-U),.3)&&near9(max(O)-min(U),.7),"CORE19_COUPLED_REGRET")
# A toy two-state, coupled path: an optimistic rectangular oracle can
# choose inadmissible combinations, but it can never underbound fixed worlds.
p<-rbind(c(.2,.9),c(.9,.2));exact<-max(p[,1]*p[,2]);outer<-max(p[,1])*max(p[,2])
gate9(near9(exact,.18)&&near9(outer,.81)&&outer>=exact,"CORE19_RELAXATION_DIRECTION")
# Actual J2 stop certificate: compare the full optimistic group and verify
# the predecessor/endpoint count gate rejects dropping a genuine edge.
y<-scenario19(x$A,"high_heavy_J2_B26");L<-layers19(y$A,y$B)
gate9(sum(L$counts$trajectories)==17881830,"CORE19_J2_COUNTS")
b<-L$groups[[which.max(L$counts$trajectories)]];ca<-X$D[X$D$context_id=="k008",];T<-template19(X$d,y$A,ca,X$paths$path_id)
i<-which.max(L$counts$trajectories);v<-oracle19(T,b$H,y$B$worlds$train_success[i],X$d,TRUE)
gate9(near9(v,stop19(X$d,ca),1e-10),"CORE19_STOP_SANDWICH")
m<-y$A;m$reach_states<-m$reach_states[-1,]
err<-tryCatch({layers19(m,y$B);""},error=function(e)conditionMessage(e));gate9(grepl("M19_ENDPOINTS",err,fixed=TRUE),"CORE19_ENDPOINT_MUTANT")
cat("II-M19 core: coupled regret, optimistic relaxation direction, actual J2 count/stop witness, missing endpoint rejected\n")
