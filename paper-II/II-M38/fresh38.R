# Fixed-policy replay of the two opening witnesses; no new optimization.
args<-commandArgs(TRUE);stopifnot(length(args)==3);orig<-normalizePath(args[1]);evid<-normalizePath(args[2]);out<-normalizePath(args[3],mustWork=FALSE)
setwd(orig);source("R/design27.R")
x<-read20();y<-subset22(x,SC23,"full");original<-bank23(y);d<-x$X$d;D<-design27();ca<-D[D$context_id=="d02",];stopifnot(ca$H==3,ca$cash==3,ca$support=="joint")
B<-bank26(original,ca);reg<-regimes23();seed<-seed27("joint")[1:2];m<-NULL
for(e in seed){r<-sub("[|].*$","",e);world<-sub("^[^|]+[|]","",e);z<-extend26(world23(y,original,reg[match(r,reg$regime),],world),ca);if(is.null(m))m<-z else{m$worlds<-rbind(m$worlds,z$worlds);m$kernels<-rbind(m$kernels,z$kernels)}}
g<-graph27(d,m,ca,y$ids,"hidden");n<-g$N[[ca$H+1]]
# A career job in each of the last two end-of-period slots, hence a passed
# final retention test, unlike final-period hiring. No claim of 90-day retention.
keep<-grepl("/work:stay$",n$path);prev<-g$N[[ca$H]];edge<-g$G[[ca$H]]$e;acts<-g$G[[ca$H]]$a
pred<-prev$status[acts$node[edge$a]];stopifnot(identical(edge$target,seq_len(nrow(n))),identical(keep,pred=="E"&n$status=="E"))
fresh<-n$status=="E" & !keep
stopifnot(all((keep|fresh)==(n$status=="E")),!any(keep&fresh),
          identical(fresh,grepl("/(basic|evidence):hire$",n$path)))
g$F<-cbind(g$F,as.numeric(keep),as.numeric(fresh)); MET11<-c(MET11,"K","FRESH"); metrics27<-c(metrics27,"K","FRESH"); min27<-c(min27,"K","FRESH")
r<-read.csv(file.path(evid,"rules.csv"));s<-read.csv(file.path(evid,"support.csv"));o<-read.csv(file.path(evid,"outcomes.csv"));rows<-list();summ<-list()
for(q in c("d02:o01","d02:o02")){
 rr<-r[r$query_id==q,];ss<-s[s$query_id==q,];oo<-o[o$query_id==q,];stopifnot(nrow(oo)==1,nrow(ss)==1,ss$lambda==1)
 vv<-list()
 for(i in seq_len(nrow(reg))){z<-reg[i,];a<-eval27(g,B,z,rr,ss,y$B$worlds$train_success,d$retain,d$dyn$recovery_success,ca$rho);v<-a$v;stopifnot(max(abs(v[,"E"]-v[,"K"]-v[,"FRESH"]))<1e-12);b<-bounds27(v);vv[[i]]<-b;rows[[length(rows)+1]]<-data.frame(query_id=q,regime=z$regime,worlds=nrow(v),K=b["K"],FRESH=b["FRESH"],E=b["E"],J=b["J"],C=b["C"],T=b["T"],U=b["U"],D=b["D"],mass_error=a$error,K_world=B$ids[which.min(v[,"K"])],fresh_world=B$ids[which.min(v[,"FRESH"])],E_world=B$ids[which.min(v[,"E"])])}
 b<-bounds27(do.call(rbind,vv));stopifnot(max(abs(b[c("E","J","C","T","U","D")]-as.numeric(oo[c("E","J","C","T","U","D")])))<1e-9)
 summ[[length(summ)+1]]<-data.frame(query_id=q,worlds=length(B$ids)*nrow(reg),as.list(b[c("E","J","C","T","U","D","K","FRESH")]))
}
vv<-do.call(rbind,summ);stopifnot(vv$K[1]==0,vv$K[2]>0,all(vv$worlds==2457504),abs(vv$FRESH[1]-vv$E[1])<1e-12,abs(vv$FRESH[2]-.0186716)<1e-6,vv$FRESH[2]<vv$E[2]-vv$K[2]);write.csv(vv,file.path(out,"fresh-witnesses.csv"),row.names=FALSE);write.csv(do.call(rbind,rows),file.path(out,"fresh-regimes.csv"),row.names=FALSE);print(vv);cat("PASS separate full-support fresh-hire and retention floors; worldwise decomposition, original endpoint replay and path/state correspondence.\n")
