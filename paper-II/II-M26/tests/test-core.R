options(warn=2)
source("R/design26.R")
D<-design26();P<-focus26(D);gate9(nrow(D)==46&&!anyDuplicated(D$context_id)&&nrow(P)==36,"M26_CORE_DESIGN")
x<-read20();y<-subset22(x,SC23,"full");bank<-bank23(y);r<-regimes23()[1,];d<-x$X$d
m<-lapply(bank$ids[1:2],function(k)world23(y,bank,r,k))
A<-list(worlds=rbind(m[[1]]$worlds,m[[2]]$worlds),kernels=rbind(m[[1]]$kernels,m[[2]]$kernels),demand=m[[1]]$demand)
ca<-D[D$cash==2&D$support=="nominal"&D$panel=="base4",]
# H4 exact graph correspondence: only the new apply5 metric is appended.
g<-graph26(d,A,ca,y$ids,"hidden");v<-MET11;MET11<-head(MET11,-1)
h<-graph23(d,A,ca,y$ids,"hidden");MET11<-v
gate9(identical(g$N,h$N)&&identical(g$M,h$M)&&identical(g$G,h$G)&&near9(as.vector(g$F[,-ncol(g$F)]),as.vector(h$F),1e-12)&&all(g$F[,ncol(g$F)]==0),"M26_CORE_H4_CORRESPONDENCE")
for(tail in c("hold5","rebound5")){
 ca<-D[D$cash==2&D$support=="nominal"&D$panel==tail,];B<-extend26(A,ca);b<-bank26(bank,ca);j<-if(tail=="hold5")4L else 1L
 z<-B$kernels[B$kernels$t==5,];z$t<-j;rownames(z)<-NULL;q<-A$kernels[A$kernels$t==j,];rownames(q)<-NULL
 gate9(identical(z,q)&&identical(B$worlds,A$worlds)&&identical(b$H[[5]],bank$H[[j]])&&identical(b$ids,bank$ids),"M26_CORE_TAIL_ID")
 g<-graph26(d,B,ca,y$ids,"hidden")
 path<-paste(c("root",rep("bridge:bridge",4),"basic:hire"),collapse="/");i<-match(path,g$N[[6]]$path)
 gate9(!is.na(i)&&g$F[i,match("apply5",MET11)]==1&&g$F[i,match("never_apply",MET11)]==0,"M26_CORE_LATE_APPLICATION")
 q<-risk25(g,"root_train");gate9(q$lower==1&&q$upper==1,"M26_CORE_TRAIN_TRAP")
 # Explicitly exercise a nonoptimal path with recovery, independent of
 # the optimizer's selected safe witnesses.
 w<-numeric(g$W*length(MET11));w[(match("R",MET11)-1L)*g$W+1L]<-1
 a<-price11(g,w,"flex");z<-eval11(g,a$choice,"flex");v<-matrix11(z$v,g)
 gate9(near9(v[,"R"],rep(1,g$W),1e-12)&&all(v[,"D"]==1)&&any(z$rules$action=="recover"),"M26_CORE_RECOVERY_WITNESS")
 if(tail=="hold5"){
  ca$recovery<-"disabled";h<-graph26(d,B,ca,y$ids,"hidden")
  gate9(all(vapply(h$G,function(z)!any(z$a$action=="recover"),TRUE))&&all(h$F[,match("R",MET11)]==0),"M26_CORE_DISABLED")
  gate9(near9(price11(h,w,"flex")$value,0,1e-12),"M26_CORE_DISABLED_PRICE")
 }
}
cat("II-M26 core: exact H4 correspondence, same-world tail copies, late first application, train liquidity trap and recovery action exercised PASS\n")
