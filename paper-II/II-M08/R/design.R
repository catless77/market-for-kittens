# General simplex/LP and helpers only, copied verbatim from M07's frozen M06 source.
source("baseline/m06-core.R")
W8<-c("base_L","base_R","adverse_L","adverse_R")
MET8<-as.vector(sapply(c("U","E","D","X","O","P"),function(k)paste(k,W8,sep="_")))
EN8<-c("worst_utility","worst_employment","worst_ever_distress","worst_terminal_distress","min_exit","max_exit","min_probe","max_probe")
MODES8<-c("none","probe_fee","probe","free","perfect")
SETS8<-c("all","truthful");STOP8<-c("off","on")
TOL8<-1e-7;LOW8<- -10
SEARCH8<-c("search","search_more","evidence_search","inaccurate_search")
rd8<-function(dir,n)read.csv(file.path(dir,paste0(n,".csv")),stringsAsFactors=FALSE,check.names=FALSE)
# Signal labels are the four world names, but imperfect reports are not revelations.
signal8<-function(info){
  Q<-matrix(0,4,4,dimnames=list(W8,W8))
  for(i in 1:4)for(j in 1:4){
    Q[i,j]<-(if((i-1)%%2==(j-1)%%2)info$market_accuracy else 1-info$market_accuracy)*
      (if((i-1)%/%2==(j-1)%/%2)info$bundle_accuracy else 1-info$bundle_accuracy)
  }
  gate(all(Q>=0&Q<=1)&&all(abs(colSums(Q)-1)<1e-12),"M08_SIGNAL_MASS")
  Q
}
read8<-function(conf="config"){
  ca<-rd8(conf,"cases");info<-rd8(conf,"information");o<-rd8(conf,"outside")
  ctx<-rd8("baseline","m07-contexts");bu<-rd8("baseline","m07-bundles");rec<-rd8("baseline","m07-recovery")
  pri<-rd8("baseline","m07-priors");m<-rd8("baseline","m07-mandates")
  ev<-rd8("baseline","m07-events");l<-rd8("baseline","m05-liquidity");g<-rd8("baseline","m04-general");tv<-rd8("baseline","m04-terminal")
  gate(identical(names(ca),c("context","cash"))&&nrow(ca)>0&&!anyDuplicated(key(ca,c("context","cash")))&&all(ca$context%in%ctx$context)&&
    integers(ca$cash)&&all(ca$cash<=ctx$cash_max[match(ca$context,ctx$context)])&&all(ctx$H==4),"M08_CASES")
  gate(nrow(info)==1&&pv(c(info$market_accuracy,info$bundle_accuracy))&&all(c(info$market_accuracy,info$bundle_accuracy)>=.5)&&nn(info$probe_utility_fee),"M08_INFO")
  gate(nrow(o)==1&&integers(o$activation_tokens)&&o$activation_tokens>=1&&integers(o$net_tokens)&&all(is.finite(c(o$activation_reward,o$flow_reward,o$terminal_value))),"M08_OUTSIDE")
  P<-as.matrix(pri[W8]);gate(pv(as.numeric(P))&&all(abs(rowSums(P)-1)<1e-12),"M08_PRIORS")
  # Exact binary probabilities from qualified M07 canonical event output.
  for(w in W8){
    q<-as.numeric(ev[[paste0("hex_",w)]])
    gate(pv(q)&&close(q,ev[[w]]),"M08_BASE_ENCODING");ev[[w]]<-q
  }
  grp<-split(seq_len(nrow(ev)),key(ev,c("context","t","state","action")))
  gate(all(vapply(grp,function(ix)max(abs(colSums(ev[ix,W8])-1))<1e-10,logical(1)))&&
    min(c(ev$reward-l$distress_entry_loss,-l$distress_entry_loss,-l$distress_flow,-rec$attempt_loss,
      .12-info$probe_utility_fee,o$activation_reward,o$flow_reward,0))*4+min(c(0,tv$value,o$terminal_value))>LOW8,"M08_BASE")
  # Probe has exactly the physical effect and base utility flow of wait:
  # establish this from every inherited wait row, not from assumptions alone.
  w<-ev[ev$action=="wait",]
  gate(all(w$reward==.12&w$upfront==1&w$cash_delta== -1&w$to==w$state)&&all(as.matrix(w[W8])==1),"M08_WAIT_BRIDGE")
  list(cases=ca,info=info,o=o,ctx=ctx,bu=bu,rec=rec,pri=pri,mand=m,ev=ev,l=l,g=g,tv=tv,Q=signal8(info))
}
