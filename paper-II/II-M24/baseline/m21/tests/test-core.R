options(warn=2)
source("R/design21.R")
# Tiny layered two-path group. The interval forces the actual exact-group
# fallback, which recovers a genuine omitted trajectory and its own extrema.
K<-matrix(0,2,12,dimnames=list(NULL,CATS18))
K[,1]<-c(.2,.6);K[,5]<-c(.1,.1);K[,9]<-1-K[,1]-K[,5]
K[,2:4]<-.2;K[,6:8]<-.1;K[,10:12]<-.7
b<-list(H=rep(list(K),4),S=rep(list(c(11L,22L)),4),
 T=list(list(1:2),list(1L,2L),list(1L,2L),list(1L,2L)),n=2)
pat<-matrix(0L,3,4);pat[,1]<-c(1,5,9)
poly<-list(pat=pat,mass=matrix(1,3,1),E=matrix(c(1,0,0),3,1),
 D=matrix(c(0,1,0),3,1),U=matrix(c(1,0,0),3,1),completed=0L)
S<-.8
z<-bounds21(poly,b,1,S);e<-exact21(poly,b,1)
stopifnot(z["E"]<=e$ex["E"]+1e-12,z["D"]>=e$ex["D"]-1e-12,z["U"]<=e$ex["U"]+1e-12,
 all(abs(e$ex-c(.2,.1,.2))<1e-12),all(e$seq[1,]==11),e$error<1e-12)
B<-list(worlds=data.frame(base_environment="b",path_id="p"))
L<-list(groups=list(b),counts=data.frame(base_environment="b",path_id="p",trajectories=2))
master<-list(worlds=data.frame(environment="closure:p:b:22.22.22.22"))
m<-matrix(c(.6,.1,.6),1,dimnames=list(NULL,c("E","D","U")))
q<-separate21(B,L,poly,m,master,S)
stopifnot(q$groups$method=="EXACT_GROUP",q$env[1]=="closure:p:b:11.11.11.11",all(abs(q$ex-c(.2,.1,.2))<1e-12))
# A constant payoff polynomial, with both true paths covered in one prune.
p<-list(pat=matrix(0L,1,4),mass=matrix(1,1,1),E=matrix(0,1,1),D=matrix(0,1,1),U=matrix(S,1,1),completed=0L)
q<-separate21(B,L,p,matrix(c(0,0,S),1,dimnames=list(NULL,c("E","D","U"))),master,S)
stopifnot(q$groups$method=="GROUP_INTERVAL",q$groups$trajectories==2,all(q$ex==c(0,0,S)))
cat("II-M21 group interval, exact fallback and actual omitted-path witness, constant-payoff pruning PASS\n")
