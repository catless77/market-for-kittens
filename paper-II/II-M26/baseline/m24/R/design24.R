source("baseline/m23/R/design23.R")
source("baseline/m23/R/eval23.R")
# First-action constraint only; subsequent recourse exactly as in M23.
CL24<-c("basic","train","build","bridge","wait","stop")
LAM24<-c(0,3,6,Inf);TOL24<-2e-7;MARGIN24<-1e-6
allowed15_base24<-allowed15
allowed15<-function(ac,menu,t){
 if(startsWith(menu,"root_")){
  k<-sub("^root_","",menu);gate9(k%in%CL24,"M24_BAD_MENU")
  if(t==1)return(ac==k)
  return(rep(TRUE,length(ac)))
 }
 allowed15_base24(ac,menu,t)
}
design24<-function(){
 z<-expand.grid(class=CL24,cash=c(2,6),support=c("nominal","joint"),stringsAsFactors=FALSE)
 z$context_id<-sprintf("a%02d",seq_len(nrow(z)));z$scenario<-SC23;z$H<-4;z$outside_reward<-.18;z$train_tokens<-2;z$bridge_net<-1;z$bridge_reward<-.12;z$cap<-.1
 z
}
# Warm master: all rows in the previous M23 active sets for the exact
# matching cash/support. The rows are materialized and replayed afresh.
seed24<-function(ca){
 old<-rd11("baseline/m23/expected","design");m<-rd11("baseline/m23/expected","master")
 id<-old$context_id[old$cash==ca$cash&old$support==ca$support]
 gate9(length(id)==1,"M24_WARM_CONTEXT")
 e<-unique(m$environment[m$context_id==id]);gate9(length(e)>1&&!anyDuplicated(e),"M24_WARM")
 e
}
# The event-support tree is universal in the positive-kernel J3 scope.
# Inspect the entire class subtree, then construct a concrete risk-minimal
# witness using backward pricing with -D at the first anchor world.
risk24<-function(g,menu){
 ac<-sub("^root_","",menu)
 pref<-paste0("root/",ac,":")
 terminal<-g$N[[g$H+1]]$path
 pos<-startsWith(terminal,pref);gate9(any(pos),"M24_ROOT_EXISTS")
 lower<-min(g$F[pos,3])
 w<-numeric(g$W*length(MET11));w[2*g$W+1L]<- -1
 p<-price11(g,w,menu);v<-eval11(g,p$choice,menu)
 # Reached terminal paths (actual selected edges), not just an average
 # distress value at the price world.
 active<-seq_len(nrow(g$N[[1]]))
 for(t in 1:g$H){z<-g$G[[t]];a<-p$choice[[t]][active];active<-z$e$target[z$e$a%in%a]}
 upper<-max(g$F[active,3])
 gate9(lower==upper&&near9(-p$value,lower,1e-12),"M24_RISK_PATH_PROOF")
 list(lower=lower,upper=upper,rules=v$rules,terminal_count=sum(pos),witness_leaves=length(active))
}
