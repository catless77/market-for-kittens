options(warn=2)
source("R/design.R");source("R/report.R")
x<-read12();D<-x$D;d<-x$d;B<-bank12(d)
n<-0L;test<-function(x,label){if(!isTRUE(x))stop(label,call.=FALSE);n<<-n+1L}
test(nrow(D)==249&&!anyDuplicated(D$case_id),"design")
test(all(table(D$panel)==c(51,96,28,42,32)),"panel counts")
test(nrow(B$base$worlds)==88&&nrow(B$base$origins)==244&&nrow(B$kernels)==704,"world ancestry")
test(identical(B$by_scale[["1"]],B$base$kernels),"unchanged scale=1")
for(i in seq_len(nrow(B$kernels))){
  k<-B$kernels[i,];w<-B$base$worlds[B$base$worlds$scenario==k$scenario&B$base$worlds$environment==k$environment,]
  trm<-terms11(d,d$worlds[d$worlds$world==w$source_world,],d$g[d$g$regime==w$source_regime,])
  j<-which(TYPE11==k$skill&ACT11==k$action)
  test(length(j)==1&&abs(k$hire-k$screen*trm$pass[j]*k$pass_scale)<1e-10,"stressed conditional pass")
  test(abs(k$flag-k$screen*(trm$flag[j]+.25*(1-k$pass_scale)*trm$pass[j]))<1e-10,"stressed conditional flag")
  test(all(c(k$hire,k$flag,k$reject)>=-1e-10)&&abs(k$hire+k$flag+k$reject-1)<1e-10&&k$screen<=1+1e-10,"tag probability")
}
b<-B$by_scale[["1"]];s<-B$by_scale[["0.75"]]
test(any(abs(s$hire-.75*b$hire)>1e-8),"queue recomputed not hire scaled")
# Generalized horizons with direct-stop contingency and exact discount factor.
for(H in 3:5)for(accuracy in c(.5,1))for(cost in c(1L,3L)){
  ca<-D[1,];ca$scenario<-"high_heavy_J2_B26";ca$cash<-6;ca$H<-H;ca$outside_reward<-.12
  ca$signal_accuracy<-accuracy;ca$train_tokens<-cost;ca$train_success<-.9;ca$pass_scale<-.75
  a<-params12(d,ca);bank<-context12(B,ca);g<-make_graph11(a,bank,ca$scenario,ca$cash,"none")
  test(g$H==H&&length(g$N)==H+1,"horizon length")
  j<-which(g$N[[2]]$path=="root/train:success")
  test(length(j)==1&&g$N[[2]]$cash[j]==6-cost&&g$N[[2]]$skill[j]=="H","cost and skill")
  test(all(abs(g$M[[2]][j,]-.9)<1e-10),"success probability")
  w<-numeric(g$W*length(MET11));w[seq_len(g$W)]<-1/g$W
  p<-price11(g,w,"full");p$choice[[1]][1]<-g$G[[1]]$lookup[1,match("stop",ACTION11)]
  y<-matrix11(eval11(g,p$choice,"full")$v,g)
  u<-a$dyn$stop_reward+sum(a$dyn$discount^(1:(H-1)))*a$dyn$outside_reward+a$dyn$discount^H*a$dyn$terminal_outside
  test(all(abs(y[,"U"]-u)<1e-10)&all(y[,"O"]==1),"direct-stop analytic annuity")
  h<-make_graph11(a,bank,ca$scenario,ca$cash,"free_relative")
  test(all(abs(colSums(h$M[[1]])-1)<1e-10),"root mass")
  if(accuracy==.5)test(all(h$M[[1]]==.5),"uninformative control")else test(all(h$M[[1]]%in%c(0,1))&&nrow(h$M[[1]])==2,"perfect class signal")
  for(menu in c("full","full_no_exit")){
    z<-price11(h,w,menu);v<-eval11(h,z$choice,menu)
    test(abs(z$value-sum(w*v$v))<1e-8,"price replay")
    if(menu=="full_no_exit")test(all(matrix11(v$v,h)[,"O"]==0),"no exit")
  }
}
test(classification12("OPTIMAL_CERTIFIED","OPTIMAL_CERTIFIED",1.01e-6,1.02e-6)=="GAIN_CERTIFIED","certified gain")
test(classification12("OPTIMAL_CERTIFIED","OPTIMAL_CERTIFIED",-1e-9,1e-7)=="EPS_EQUIVALENT","near equivalence")
test(classification12("OPTIMAL_CERTIFIED","OPTIMAL_CERTIFIED",.9e-6,1.1e-6)=="UNRESOLVED_NEAR_EPS","unresolved")
test(classification12("INFEASIBLE_CERTIFIED","OPTIMAL_CERTIFIED",NA,NA)=="FEASIBILITY_RESCUE","rescue")
cat("II-M12 core:",n,"assertions PASS\n")
