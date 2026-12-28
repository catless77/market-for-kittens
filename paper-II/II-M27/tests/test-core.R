options(warn=2)
source("R/design27.R")
D<-design27();O<-objectives27()
gate9(nrow(D)==36&&!anyDuplicated(D$context_id)&&sum(D$support=="joint")==30&&sum(D$support=="nominal")==6&&nrow(O)==9&&all(abs(rowSums(O[paste0("weight_",c(OUT27,"U"))])-1)<1e-12),"M27_CORE_DESIGN")
gate9(all(abs(weights27(O[9,])-c(rep(6/28,4),1/7))<1e-12),"M27_CORE_BALANCED")
x<-read20();y<-subset22(x,SC23,"full");bank<-bank23(y);r<-regimes23()[nrow(regimes23()),];d<-x$X$d
m<-lapply(bank$ids[1:2],function(k)world23(y,bank,r,k))
A<-list(worlds=rbind(m[[1]]$worlds,m[[2]]$worlds),kernels=rbind(m[[1]]$kernels,m[[2]]$kernels),demand=m[[1]]$demand)
# All overlapping rho=1 scenarios must preserve the entire M26 probability
# and terminal graph, not merely one optimal value.
for(panel in c("prefix3","base4","hold5","rebound5")){
 ca<-D[D$cash==3&D$support=="joint"&D$panel==panel,];B<-extend26(A,ca)
 g<-graph27(d,B,ca,y$ids,"hidden");v<-MET11;MET11<-head(MET11,-4)
 h<-graph26(d,B,ca,y$ids,"hidden");MET11<-v
 gate9(identical(lapply(g$N,function(n)n[setdiff(names(n),c("spell","first_hire","career_periods"))]),h$N)&&near9(unlist(g$M),unlist(h$M),1e-12)&&identical(lapply(g$G,function(z)z$e),lapply(h$G,function(z)z$e))&&near9(as.vector(g$F[,seq_len(ncol(h$F))]),as.vector(h$F),1e-12),"M27_CORE_M26_GRAPH")
}
ca<-D[D$cash==3&D$support=="joint"&D$panel=="hold5_duration",];B<-extend26(A,ca);g<-graph27(d,B,ca,y$ids,"hidden");ca$rho<-1;h<-graph27(d,B,ca,y$ids,"hidden")
# Each application event conditional on its actual observed preceding spell.
cond<-function(g,path,lab){
 t<-length(strsplit(path,"/",fixed=TRUE)[[1]]);i<-match(path,g$N[[t]]$path);j<-match(paste0(path,"/basic:",lab),g$N[[t+1]]$path)
 gate9(!is.na(i)&&!is.na(j),"M27_CORE_PATH")
 g$M[[t+1]][j,]/g$M[[t]][i,]
}
for(path in c("root","root/bridge:bridge","root/bridge:bridge/bridge:bridge","root/basic:hire/work:separate","root/basic:hire/work:separate/basic:hire/work:separate")){
 t<-length(strsplit(path,"/",fixed=TRUE)[[1]]);n<-g$N[[t]][match(path,g$N[[t]]$path),];scale<-.85^n$spell
 hire<-cond(h,path,"hire");flag<-cond(h,path,"flag");reject<-cond(h,path,"reject")
 gate9(near9(cond(g,path,"hire"),hire*scale,1e-12)&&near9(cond(g,path,"flag"),flag,1e-12)&&near9(cond(g,path,"reject"),reject+hire*(1-scale),1e-12),"M27_CORE_DURATION_KERNEL")
}
path<-"root/basic:hire/work:separate/basic:hire/work:stay/work:separate"
i<-match(path,g$N[[6]]$path);n<-g$N[[6]][i,];f<-g$F[i,]
gate9(!is.na(i)&&n$spell==1&&n$first_hire==1&&n$career_periods==3&&near9(f[match(c("E","J","C","T","L"),MET11)],c(0,1,.6,1,1),1e-12),"M27_CORE_REENTRY")
path<-paste(c("root",rep("bridge:bridge",4),"basic:hire"),collapse="/");i<-match(path,g$N[[6]]$path);n<-g$N[[6]][i,]
gate9(!is.na(i)&&n$spell==0&&n$first_hire==5&&n$career_periods==1&&near9(g$F[i,match(c("E","J","C","T","L"),MET11)],c(1,1,.2,.2,0),1e-12),"M27_CORE_LATE_HIRE")
path<-paste(c("root",rep("bridge:bridge",5)),collapse="/");i<-match(path,g$N[[6]]$path);gate9(!is.na(i)&&all(g$F[i,match(c("E","J","C","T","L"),MET11)]==0),"M27_CORE_NO_HIRE")
# Explicitly exercise recovery even when not selected by the optimum.
w<-numeric(g$W*length(MET11));w[(match("R",MET11)-1L)*g$W+1L]<-1
p<-price11(g,w,"flex");q<-eval11(g,p$choice,"flex");v<-matrix11(q$v,g)
gate9(near9(v[,"R"],rep(1,g$W),1e-12)&&all(v[,"D"]==1)&&any(q$rules$action=="recover"),"M27_CORE_RECOVERY")
cat("II-M27 core: 36 contexts, 9 objectives, four rho=1 graph correspondences, duration kernel, re-entry, late hire, no hire, recovery PASS\n")
