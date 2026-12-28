# Report-layer correspondence independent of the optimizer; run on saved or replayed CSVs.
args<-commandArgs(TRUE); dir<-if(length(args))args[1]else"new-results"
rd<-function(n)read.csv(file.path(dir,paste0(n,".csv")),stringsAsFactors=FALSE)
ck<-function(x,msg)if(!isTRUE(x))stop(msg,call.=FALSE)
near<-function(a,b,t=2e-8)length(a)==length(b)&&all(abs(a-b)<=t)
a<-rd("objective-comparison");ck(nrow(a)==2&&all(a$context=="d02")&&all(a$worlds==2457504)&&all(a$lambda==6)&&all(a$D==0),"JOINT_SCOPE")
ck(near(a$own_lower,c(a$coordinate[1],a$joint[2]))&&all(a$own_upper>=a$own_lower)&&all(a$own_upper-a$own_lower<=2e-7)&&all(a$joint>=a$coordinate-1e-10)&&a$joint[2]>a$joint[1]+.001&&a$coordinate[2]<a$coordinate[1]-1e-4,"JOINT_RANK")
w<-c(E=1.5,J=1.5,C=1.5,T=1.5,U=1)/7
for(i in 1:2){
 v<-rd(c("coordinate-witness-extrema","joint-witness-extrema")[i]);ck(all(v$mass_error<1e-8)&&length(unique(v$regime))==8,"JOINT_REPLAY")
 q<-sapply(names(w),function(k)min(v$value[v$metric==k]))
 ck(near(sum(w*q),a$coordinate[i])&&near(min(v$value[v$metric=="joint"]),a$joint[i])&&near(max(v$value[v$metric=="D"]),a$D[i]),"JOINT_REPLAY")
}
r<-rd("joint-rounds");ck(nrow(r)==1&&r$master_worlds==34&&near(r$lower,a$own_lower[2])&&near(r$upper,a$own_upper[2])&&near(r$gap,r$upper-r$lower),"JOINT_ROUND")
p<-rd("joint-witness-support");ck(all(p$lambda>=0)&&near(sum(p$lambda),1),"MIXTURE_MASS")
s<-rd("sensitivity");d<-rd("sensitivity-design")
ck(nrow(s)==12&&nrow(d)==12&&identical(s$case,d$case)&&!anyDuplicated(s$case)&&identical(s[names(d)],d),"SENS_DESIGN")
ck(all(s$worlds==2457504)&&all(s$D<=s$cap+1e-8)&&all(s$status=="CLOSED_NUMERIC")&&all(s$upper>=s$lower)&&all(s$gap<=2e-7)&&near(s$gap,s$upper-s$lower),"SENS_SCOPE")
ck(near((s$U+s$lambda*rowMeans(s[c("E","J","C","T")]))/(1+s$lambda),s$lower)&&near((1+s$lambda)*s$lower-s$stop,s$adv_lower)&&near((1+s$lambda)*s$upper-s$stop,s$adv_upper)&&all(s$classification==ifelse(s$adv_lower>.001,"MATERIAL",ifelse(s$adv_upper<=.001,"WITHIN_MARGIN","OPEN"))),"SENS_SCORE")
for(i in seq_len(nrow(s))){
 k<-s$case[i];v<-rd(paste0(k,"-extrema"));p<-rd(paste0(k,"-support"))
 ck(length(unique(v$regime))==8&&all(v$mass_error<=1e-8)&&all(p$lambda>=0)&&near(sum(p$lambda),1),"SENS_REPLAY")
 q<-sapply(names(w),function(k)min(v$value[v$metric==k]))
 ck(near(q,as.numeric(s[i,names(w)]))&&near(max(v$value[v$metric=="D"]),s$D[i]),"SENS_REPLAY")
}
r<-rd("rectangular-comparison");q<-rd("rectangular-root");ck(nrow(r)==1&&r$cap==0&&r$worlds==2457504&&r$rectangular<r$persistent_lower&&near(r$persistent_lower,a$own_lower[2])&&near(r$gap_lower,r$persistent_lower-r$rectangular)&&near(max(q$value),r$rectangular),"RECTANGULAR_BOUND")
cat("PASS new evidence: scope, mixture normalization, per-regime extrema, rankings, numerical intervals, scores, risk cap, rectangular root.\n")
