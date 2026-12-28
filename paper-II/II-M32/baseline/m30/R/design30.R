source("baseline/m29/R/design29.R")
MARGIN30<-1e-6
budget30<-function()data.frame(price_budget=PRICE29,new_replays_per_anchor=1L,new_replays_per_cell=1L,close_tolerance=TOL24,material_margin=MARGIN30)
vertices30<-function(){
 old<-objectives27()[1:8,];wc<-paste0("weight_",min27)
 z<-cbind(old[c("objective_id","w",wc)],data.frame(kind="INHERITED",parent1="",parent2=""))
 pairs<-rbind(c("o01","o02"),c("o03","o04"),c("o05","o06"),c("o07","o08"),c("o01","o05"),c("o02","o06"),c("o03","o07"),c("o04","o08"))
 for(i in seq_len(nrow(pairs))){
  a<-z[match(pairs[i,1],z$objective_id),];b<-z[match(pairs[i,2],z$objective_id),]
  v<-a;v$objective_id<-sprintf("m%02d",i);v$w<-(a$w+b$w)/2
  v[wc]<-(a[wc]+b[wc])/2;v$kind<-"MIDPOINT";v$parent1<-pairs[i,1];v$parent2<-pairs[i,2];z<-rbind(z,v)
 }
 rownames(z)<-NULL;z
}
questions30<-function()data.frame(question_id=c("q01","q02","q03"),description=c("terminal_vs_ever_hired","career_occupancy_vs_early_entry","career_total_at_least_thirteen_fourteenths"),test=c("weight_E>=weight_J","weight_C>=weight_T","career_weight>=13/14"),p01=c(TRUE,TRUE,FALSE),p02=TRUE)
cells30<-function(){
 z<-list()
 for(pid in PREF28)for(q in questions30()$question_id[questions30()[[pid]]])for(ans in c("Y","N")){
  a<-switch(q,q01=if(ans=="Y")c("o01","o03","o04","m01")else c("o02","o03","o04","m01"),
                q02=if(ans=="Y")c("o01","o02","o03","m02")else c("o01","o02","o04","m02"),q03=character())
  if(pid=="p02")a<-switch(q,q01=c(a,if(ans=="Y")c("o05","o07","o08","m03")else c("o06","o07","o08","m03")),
    q02=c(a,if(ans=="Y")c("o05","o06","o07","m04")else c("o05","o06","o08","m04")),
    q03=c(if(ans=="Y")sprintf("o%02d",5:8)else sprintf("o%02d",1:4),sprintf("m%02d",5:8)))
  z[[length(z)+1L]]<-data.frame(preference_id=pid,question_id=q,answer=ans,cell_id=paste(pid,q,ans,sep=":"),objective_id=a)
 }
 bind9(z)
}
weights30<-function(v)setNames(as.numeric(v[paste0("weight_",min27)]),min27)
celltarget30<-function(cell,A){ids<-cells30()$objective_id[cells30()$cell_id==cell];b<-A[match(ids,A$objective_id),];gate9(identical(b$objective_id,ids),"M30_CELL_TARGET");b}
root_target30<-function(pid,A)A[match(sprintf("o%02d",seq_len(if(pid=="p01")4L else 8L)),A$objective_id),]
# Stable exact reachable-rule identities, not approximate equality of
# restricted-payoff vectors. Merge repeated deterministic policy identities.
mix30<-function(ids,lambda){
 gate9(length(ids)==length(lambda)&&length(ids)>0&&all(lambda>0)&&abs(sum(lambda)-1)<1e-8,"M30_MIX_DOMAIN")
 keys<-sort(unique(ids));v<-vapply(keys,function(k)sum(lambda[ids==k]),0.0)
 data.frame(policy_id=keys,lambda=unname(v))
}
mixkey30<-function(m)paste(m$policy_id,sprintf("%.17g",m$lambda),collapse="|")
candidatebank30<-function(p){f<-new.env(parent=emptyenv());f$p<-p;f$G<-list();f$mix<-list();f$stage<-character();f$source<-character();f$key<-character();f}
registermix30<-function(f,m,G,stage,source){
 key<-mixkey30(m);j<-match(key,f$key)
 if(!is.na(j)){
  k<-names(f$G)[j];gate9(near9(f$G[[k]],G,1e-8),"M30_MIX_DUP_VALUE");return(k)
 }
 k<-sprintf("c%04d",length(f$G)+1L);v<-as.numeric(crossprod(m$lambda,f$p$V[m$policy_id,,drop=FALSE]));r<-bounds27(matrix11(v,f$p$g))
 gate9(all(G[min27]<=r[min27]+1e-8)&&all(G[max27]>=r[max27]-1e-8),"M30_KNOWN_MASTER")
 f$G[[k]]<-G;f$mix[[k]]<-m;f$stage<-c(f$stage,stage);f$source<-c(f$source,source);f$key<-c(f$key,key);k
}
eligible30<-function(f,cap,stages=NULL){k<-names(f$G)[vapply(f$G,function(g)g["D"]<=cap+EPS22,TRUE)];if(!is.null(stages))k<-intersect(k,names(f$G)[f$stage%in%stages]);k}
best_anchor30<-function(f,a,cap,stages=NULL){
 k<-eligible30(f,cap,stages);gate9(length(k)>0,"M30_ANCHOR_WITNESS");v<-vapply(f$G[k],score27,0.0,a=a);i<-which.max(v)
 list(id=k[i],score=unname(v[i]))
}
best_cell30<-function(f,b,cap,ids=NULL){
 k<-eligible30(f,cap);if(!is.null(ids))k<-intersect(k,ids);gate9(length(k)>0,"M30_CELL_WITNESS")
 r<-t(vapply(f$G[k],regret28,numeric(2),b=b));i<-which.min(r[,"upper"]);j<-which.min(r[,"lower"])
 list(id=k[i],upper=unname(r[i,"upper"]),lower=unname(r[j,"lower"]))
}
# Use the M29 bounded globally priced LP (empty mask) for both one-vertex
# benchmark maximization and posterior minimax. Zero reference at a single
# vertex makes t=K+a.g; no newly invented objective offset.
solve_lp30<-function(p,b,cap,source){
 s<-phase29(p,b,list(),cap,source)
 gate9(s$spec$cap==cap,"M30_ORIGINAL_CAP")
 s
}
