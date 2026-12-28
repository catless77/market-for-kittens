# H3 d02 zero-distress *state-action rectangular* scalar comparator.
# Nature can change one-step kernels after observing each action. No mixing
# advantage in this scalar recursive, pathwise-safe problem; not the historical cap+.1 multiobjective problem.
args<-commandArgs(TRUE);stopifnot(length(args)==2);orig<-normalizePath(args[1]);out<-normalizePath(args[2],mustWork=FALSE)
setwd(orig);source("R/design27.R")
x<-read20();y<-subset22(x,SC23,"full");original<-bank23(y);d<-x$X$d;D<-design27();ca<-D[D$context_id=="d02",];stopifnot(ca$H==3,ca$cash==3,ca$support=="joint")
B<-bank26(original,ca);reg<-regimes23();a<-weights27(objectives27()[objectives27()$objective=="balanced",])
seed<-seed27("joint")[1:2];m<-NULL
for(e in seed){r<-sub("[|].*$","",e);world<-sub("^[^|]+[|]","",e);z<-extend26(world23(y,original,reg[match(r,reg$regime),],world),ca);if(is.null(m))m<-z else{m$worlds<-rbind(m$worlds,z$worlds);m$kernels<-rbind(m$kernels,z$kernels)}}
g<-graph27(d,m,ca,y$ids,"hidden")
# one-step marginals of FULL world support. Dedup identical pairs, no approximate hull
pairs<-list();counts<-list()
for(t in seq_len(ca$H))for(skill in c("L","H"))for(ac in c("basic","evidence")){
 key<-paste(t,skill,ac,sep=":");j<-match(paste(skill,ac,"hire"),CATS18);stopifnot(j%in%1:4)
 p<-unique(data.frame(h=B$H[[t]][,j],f=B$H[[t]][,j+4]))
 p<-unique(rbind(p,transform(p,h=.65*h)));stopifnot(all(p$h>0&p$f>0&p$h+p$f<1));pairs[[key]]<-as.matrix(p)
 counts[[key]]<-data.frame(t=t,skill=skill,action=ac,distinct_pairs=nrow(p))
}
write.csv(do.call(rbind,counts),file.path(out,"rectangular-kernel-counts.csv"),row.names=FALSE)
k<-match(names(a),MET11);V<-as.numeric(g$F[,k,drop=FALSE]%*%a);V[g$F[,match("D",MET11)]>0]<- -Inf
rwd<-a["U"];history<-list()
for(t in rev(seq_len(ca$H))){
 z<-g$G[[t]];n<-g$N[[t]];val<-rep(-Inf,nrow(z$a))
 for(i in seq_len(nrow(z$a))){
   e<-z$e[z$e$a==i,];if(any(!is.finite(V[e$target])))next
   b<-V[e$target]+rwd*e$reward;names(b)<-sub("^[^:]+:","",e$label)
   ac<-z$a$action[i];node<-z$a$node[i];skill<-n$skill[node]
   if(ac%in%c("basic","evidence")){
     pp<-pairs[[paste(t,skill,ac,sep=":")]]
     # Re-evaluate the exact unique marginal rows, not independent outcome component minima.
     val[i]<-min(pp[,1]*b["hire"]+pp[,2]*b["flag"]+(1-pp[,1]-pp[,2])*b["reject"])
   }else if(ac=="train"){
     pr<-unique(as.numeric(outer(c(.35,.65,.9),c(1,.6))))
     val[i]<-min(pr*b["success"]+(1-pr)*b["fail"])
   }else if(ac=="work"){
     pr<-d$retain[match(skill,c("L","H"))]*c(1,.8);val[i]<-min(pr*b["stay"]+(1-pr)*b["separate"])
   }else if(ac=="recover"){pr<-d$dyn$recovery_success;val[i]<-pr*b["grant"]+(1-pr)*b["fail"]}
   else{stopifnot(length(b)==1);val[i]<-b}
 }
 newV<-rep(-Inf,nrow(n));choice<-rep(NA_character_,nrow(n))
 for(j in seq_len(nrow(n))){ix<-which(z$a$node==j);k<-ix[which.max(val[ix])];if(length(k)&&is.finite(val[k])){newV[j]<-val[k];choice[j]<-z$a$action[k]}}
 history[[t]]<-data.frame(t=t,path=n$path,value=newV,chosen=choice)
 if(t==1)root<-data.frame(action=z$a$action,value=val)
 V<-newV
}
stopifnot(length(V)==1,is.finite(V),abs(V-max(root$value))<1e-12)
pers<-read.csv(file.path(out,"objective-comparison.csv"));stopifnot(pers$D[2]==0,V<=pers$own_upper[2]+2e-7)
write.csv(root,file.path(out,"rectangular-root.csv"),row.names=FALSE)
write.csv(do.call(rbind,history),file.path(out,"rectangular-tree.csv"),row.names=FALSE)
write.csv(data.frame(context="d02",cap=0,worlds=2457504,rectangular=V,persistent_lower=pers$own_lower[2],persistent_upper=pers$own_upper[2],gap_lower=pers$own_lower[2]-V),file.path(out,"rectangular-comparison.csv"),row.names=FALSE)
print(root);print(V);cat("PASS rectangular comparison; exact discrete marginal sets, floating-point DP, pathwise zero-distress rule.\n")
