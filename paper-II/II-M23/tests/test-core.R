options(warn=2)
source("R/design23.R");source("R/eval23.R")
x<-read20();y<-subset22(x,SC23,"full");d<-x$X$d;D<-contexts23();r<-regimes23();b<-bank23(y)
gate9(nrow(r)==8&&nrow(D)==6&&all(r$screen%in%c(1,.65)&r$retention%in%c(1,.8)&r$training%in%c(1,.6)),"M23_TEST_DESIGN")
gate9(sum(startsWith(b$ids,"closure:"))==306108&&sum(!startsWith(b$ids,"closure:"))==1080,"M23_TEST_COUNTS")
W<-y$A$worlds;K<-y$A$kernels
gate9(max(abs(K$retain-d$retain[match(K$skill,c("L","H"))]))<1e-12,"M23_ORIGINAL_RETENTION")
for(i in seq_len(nrow(r))){
 a<-transform23(y$A,r[i,]);gate9(identical(W$environment,a$worlds$environment)&&identical(K$flag,a$kernels$flag)&&near9(a$kernels$hire,r$screen[i]*K$hire)&&near9(a$kernels$reject,1-a$kernels$hire-K$flag)&&near9(a$worlds$train_success,W$train_success*r$training[i])&&near9(a$kernels$retain,K$retain*r$retention[i]),"M23_TEST_SHOCK")
}
bad<-r[1,];bad$screen<-100
gate9(inherits(try(transform23(y$A,bad),silent=TRUE),"try-error"),"M23_TEST_BAD_SHOCK")
# Check nominal graph equality, and exact mixed-regime correspondence for
# two rows with identical underlying environment but different retention.
ca<-D[D$cash==6,][1,];a<-W$environment[W$path_id=="flat"&W$feedback_id=="frozen"][1:2]
z0<-world23(y,b,r[r$regime=="r000",],a[1]);z1<-world23(y,b,r[r$regime=="r111",],a[1])
m<-list(worlds=rbind(z0$worlds,z1$worlds),kernels=rbind(z0$kernels,z1$kernels),demand=y$A$demand)
g<-graph23(d,m,ca,y$ids,"hidden")
gate9(g$W==2&&identical(g$env,c(paste0("r000|",a[1]),paste0("r111|",a[1]))),"M23_TEST_MIXED_ID")
h<-g$N[[3]]$path;stay<-match("root/basic:hire/work:stay",h);parent<-match("root/basic:hire",g$N[[2]]$path)
gate9(!is.na(stay)&&!is.na(parent)&&near9(g$M[[3]][stay,]/g$M[[2]][parent,],c(d$retain[1],.8*d$retain[1]),1e-12),"M23_TEST_MIXED_RETAIN")
nom<-list(worlds=W[W$environment%in%a,],kernels=K[K$environment%in%a,],demand=y$A$demand)
g0<-graph16(d,nom,ca,y$ids,"hidden");g1<-graph23(d,transform23(nom,r[r$regime=="r000",]),ca,y$ids,"hidden")
gate9(identical(g0$N,g1$N)&&identical(g0$M,g1$M)&&identical(g0$F,g1$F),"M23_TEST_NOMINAL_EXACT")
# Immediate stop must remain feasible and invariant across every shock.
for(i in c(1,nrow(r))){
 g<-graph23(d,transform23(y$B,r[i,]),ca,y$ids,"hidden");rule<-data.frame(column="stop",t=1:4,path=c("root","root/stop:exit","root/stop:exit/outside:outside","root/stop:exit/outside:outside/outside:outside"),action=c("stop",rep("outside",3)))
 q<-eval23(g,b,r[i,],rule,data.frame(column="stop",lambda=1))
 gate9(max(abs(q$v[,c("E","D")]))<1e-12&&max(abs(q$v[,"U"]-stop19(d,ca)))<1e-12,"M23_TEST_STOP")
}
cat("II-M23 core: factorial mass, support membership, mixed-world retention, nominal exact equality, invariant exit PASS\n")
