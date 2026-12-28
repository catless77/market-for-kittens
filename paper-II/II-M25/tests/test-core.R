options(warn=2)
source("R/design25.R");source("R/adaptive25.R")
x<-read20();y<-subset22(x,SC23,"full");d<-x$X$d;b<-bank23(y);r<-regimes23();D<-design25()
gate9(nrow(D)==70&&!anyDuplicated(D$context_id),"M25_CORE_DESIGN")
for(k in CL24){
 menu<-paste0("root_",k)
 gate9(identical(allowed15(ACTION11,menu,1),ACTION11==k)&&all(allowed15(ACTION11,menu,2)),"M25_CORE_ROOT_MASK")
}
gate9(all(allowed15(ACTION11,"flex",1)),"M25_CORE_FLEX")
for(cash in 2:6){
 ca<-D[D$cash==cash,][1,];e<-seed25("nominal")[1:2];z<-lapply(e,function(e){p<-strsplit(e,"|",fixed=TRUE)[[1]];world23(y,b,r[r$regime==p[1],],p[2])})
 m<-list(worlds=rbind(z[[1]]$worlds,z[[2]]$worlds),kernels=rbind(z[[1]]$kernels,z[[2]]$kernels),demand=y$A$demand)
 g<-graph23(d,m,ca,y$ids,"hidden")
 gate9(setequal(g$G[[1]]$a$action,CL24),"M25_CORE_ROOT_SET")
 for(k in CL24){
  q<-risk24(g,paste0("root_",k))
  wanted<-as.numeric(cash==2&&k=="train")
  gate9(q$lower==wanted&&q$upper==wanted&&all(q$rules$action[q$rules$t==1]==k),"M25_CORE_RISK")
 }
 q<-risk25(g,"flex");gate9(q$lower==0&&q$upper==0,"M25_FLEX_RISK")
 if(cash==2){
  p<-g$N[[3]]$path[startsWith(g$N[[3]]$path,"root/train:")]
  gate9(length(p)==2&&all(endsWith(p,"/default:distress")),"M25_CORE_TRAIN_TRAP")
 }
}
# Synthetic crossing: a witness above the comparator chord only on the
# right-hand part of [0,.5], open crossing at .25 (margin zero).
a<-data.frame(w=c(0,.5,1),U=c(0,0,0),E=c(1,1,1),upper=c(0,.5,1))
b0<-data.frame(w=c(0,.5,1),U=rep(.25,3),E=rep(.25,3),upper=rep(.25,3))
p<-superior24(a,b0,1,margin=0);gate9(nrow(p)==1&&near9(c(p$left,p$right),c(.25,.5),1e-12),"M25_CORE_AFFINE_CROSSING")
g<-gap24(a,1);gate9(g["max_gap"]==0,"M25_CORE_EXACT_ENVELOPE")
# Two witness lines form a V; upper chord is .5 while lower dips to .25.
v<-data.frame(w=c(0,1),U=c(.5,0),E=c(0,.5),upper=c(.5,.5))
g<-gap24(v,1);gate9(near9(g,c(.25,.5),1e-12),"M25_CORE_INTERIOR_GAP")
# Two classes with identical vertical support bounds but different
# attainable witness lines: collective pure envelope can be exact.
u<-rbind(transform(v,class="basic"),transform(v,class="flex"))
q<-select25(u);gate9(near9(c(q$w,q$gap),c(.5,.25),1e-12),"M25_ADAPTIVE_INTERIOR")
gate9(near9(threshold25(data.frame(w=c(0,.5,1),lambda=c(0,1,Inf),E=c(0,.5,.5),U=c(.5,0,0),upper=c(.5,.25,.5)),.5),c(1.002,1.002),1e-12),"M25_THRESHOLD_SYNTHETIC")
cat("II-M25 core: root mask, truthful root set, universal path risk floor, training trap, crossing and interior envelope gap PASS\n")
