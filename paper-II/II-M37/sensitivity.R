# Prespecified one-context full-support controlled sensitivity, same 36-context model's d02 only.
args<-commandArgs(TRUE);stopifnot(length(args)==2);orig<-normalizePath(args[1]);out<-normalizePath(args[2],mustWork=FALSE);dir.create(out,recursive=TRUE,showWarnings=FALSE)
setwd(orig);source("R/design27.R")
x<-read20();y<-subset22(x,SC23,"full");original<-bank23(y);base_d<-x$X$d;D<-design27();base_ca<-D[D$context_id=="d02",];stopifnot(base_ca$H==3,base_ca$cash==3,base_ca$support=="joint")
B<-bank26(original,base_ca);reg<-regimes23();rs<-regset23(base_ca$support,reg)
# Each row changes one input except the pure unit-rescaling validation,
# and the half-price training sensitivity which requires finer cash units.
design<-data.frame(case=c("base","lambda0","lambda1","lambda3","beta70","beta95","terminal80","terminal150","cap0","cap20","scale2","train1p5"),lambda=c(6,0,1,3,rep(6,8)),beta=c(rep(.85,4),.70,.95,rep(.85,6)),terminal=c(rep(1.15,6),.80,1.50,rep(1.15,4)),cap=c(rep(.1,8),0,.2,.1,.1),scale=c(rep(1,10),2,2),training=c(rep(2,11),1.5))
write.csv(design,file.path(out,"sensitivity-design.csv"),row.names=FALSE)
# Exact integer unit rescaling: every literal one-token wait/eligibility gate
# is changed together with all configured cash deltas; no time/reward change.
src<-readLines("R/graph27.R")
a1<-grep('add\\(U\\[n\\$cash\\[U\\]>=1\\],"wait"',src)
a2<-grep('add\\(U\\[n\\$cash\\[U\\]>=1\\],"bridge"',src)
stopifnot(length(a1)==1,length(a2)==1)
src[a1]<-sub(">=1",">=ca$scale",src[a1],fixed=TRUE)
src[a1]<-sub("delta=-1","delta=-ca$scale",src[a1],fixed=TRUE)
src[a2]<-sub(">=1",">=ca$scale",src[a2],fixed=TRUE)
a3<-grep('add\\(U\\[n\\$cash\\[U\\]==0\\],"default"',src);stopifnot(length(a3)==1)
# At fractional residual cash below one original token, no voluntary action can be funded; default applies.
src[a3]<-sub("==0","<ca$scale",src[a3],fixed=TRUE)
env<-new.env(parent=.GlobalEnv);eval(parse(text=src),env);graph_scaled<-env$graph27
res<-list();rounds<-list()
for(i in seq_len(nrow(design))){
 z<-design[i,];ca<-base_ca;d<-base_d;ca$cap<-z$cap;ca$scale<-z$scale
 d$dyn$discount<-z$beta;d$dyn$terminal_job<-z$terminal
 ca$cash<-base_ca$cash*z$scale;ca$train_tokens<-z$training*z$scale;ca$bridge_net<-base_ca$bridge_net*z$scale
 for(k in c("build_tokens","basic_tokens","evidence_tokens","work_net","stop_tokens","outside_net","recovery_grant"))d$dyn[[k]]<-d$dyn[[k]]*z$scale
 a<-setNames(c(rep(z$lambda/(1+z$lambda)/4,4),1/(1+z$lambda)),c("E","J","C","T","U"))
 master<-NULL;append<-function(env){
  r<-sub("[|].*$","",env);world<-sub("^[^|]+[|]","",env)
  m<-extend26(world23(y,original,reg[match(r,reg$regime),],world),ca)
  if(is.null(master))master<<-m else{master$worlds<<-rbind(master$worlds,m$worlds);master$kernels<<-rbind(master$kernels,m$kernels)}
 }
 seed<-seed27("joint");for(e in seed)append(e)
 m0<-list(worlds=master$worlds[1:2,],kernels=master$kernels[master$kernels$environment%in%master$worlds$environment[1:2],],demand=master$demand)
 tpl<-graph_scaled(d,m0,ca,y$ids,"hidden")
 lo<--Inf;hi<-Inf;best<-NULL
 for(round in seq_len(10)){
  g<-graph_scaled(d,master,ca,y$ids,"hidden");stopifnot(identical(lapply(g$N,function(n)sort(n$path)),lapply(tpl$N,function(n)sort(n$path))))
  p<-seed11(g,"flex");s<-phase27(p,spec27(g,a,ca$cap));sup<-data.frame(column=s$ids,lambda=s$lambda);rules<-bind9(lapply(s$ids,function(c)cbind(column=c,p$rules[[c]])))
  rows<-list();exall<-list();v0<-matrix11(s$v,g)
  for(r in rs){
   m<-eval27(tpl,B,reg[reg$regime==r,],rules,sup,y$B$worlds$train_success,d$retain,d$dyn$recovery_success,ca$rho)
   ix<-vapply(metrics27,function(k)if(k%in%min27)which.min(m$v[,k])else which.max(m$v[,k]),1L)
   exall[[r]]<-setNames(m$v[cbind(ix,seq_along(metrics27))],metrics27)
   rows[[r]]<-data.frame(regime=r,metric=metrics27,world=B$ids[ix],value=unname(exall[[r]]),mass_error=m$error)
   kk<-which(startsWith(g$env,paste0(r,"|")));jj<-match(sub("^[^|]+[|]","",g$env[kk]),B$ids)
   stopifnot(!anyNA(jj),max(abs(v0[kk,metrics27,drop=FALSE]-m$v[jj,,drop=FALSE]))<1e-8)
  }
  ex<-bounds27(do.call(rbind,exall));sep<-do.call(rbind,rows);score<-score27(ex,a)
  if(ex["D"]<=ca$cap+1e-8&&score>lo){
    lo<-score;best<-ex;write.csv(rules,file.path(out,paste0(z$case,"-rules.csv")),row.names=FALSE)
    write.csv(sup,file.path(out,paste0(z$case,"-support.csv")),row.names=FALSE)
    write.csv(sep,file.path(out,paste0(z$case,"-extrema.csv")),row.names=FALSE)
  }
  hi<-min(hi,s$upper);stopifnot(lo<=hi+2e-7)
  rounds[[length(rounds)+1]]<-data.frame(case=z$case,round=round,master_worlds=g$W,candidate=score,D=ex["D"],lower=lo,upper=hi,gap=hi-lo)
  cat(z$case,round,"score",lo,hi,"D",ex["D"],"\n");flush.console()
  if(hi-lo<=2e-7)break
  ne<-character()
  for(k in c(names(a[a>0]),"D")){
    v<-sep[sep$metric==k,];j<-if(k=="D")which.max(v$value)else which.min(v$value)
    if((k=="D"&&v$value[j]>ca$cap+1e-8)||(k!="D"&&v$value[j]<s$G[k]-1e-8))ne<-c(ne,paste(v$regime[j],v$world[j],sep="|"))
  }
  ne<-setdiff(unique(ne),g$env);if(!length(ne))break
  for(e in ne)append(e)
 }
 stopifnot(!is.null(best))
 st<-stop26(d,ca);adv<-c((1+z$lambda)*lo-st,(1+z$lambda)*hi-st)
 res[[i]]<-cbind(z,as.data.frame(as.list(best)),lower=lo,upper=hi,gap=hi-lo,stop=st,adv_lower=adv[1],adv_upper=adv[2],classification=if(adv[1]>.001)"MATERIAL"else if(adv[2]<=.001)"WITHIN_MARGIN"else"OPEN",worlds=length(B$ids)*length(rs),status=if(hi-lo<=2e-7)"CLOSED_NUMERIC"else"BOUNDED")
 write.csv(do.call(rbind,res),file.path(out,"sensitivity.csv"),row.names=FALSE);write.csv(do.call(rbind,rounds),file.path(out,"sensitivity-rounds.csv"),row.names=FALSE)
}
r<-do.call(rbind,res)
b<-r[r$case=="base",];s<-r[r$case=="scale2",];stopifnot(abs(b$lower-s$lower)<2e-7,abs(b$upper-s$upper)<2e-7,abs(b$lower-.069666299861146)<2e-7)
print(r[,c("case","lower","upper","D","adv_lower","adv_upper","classification")]);cat("PASS sensitivity: matched baseline and unit-rescaling checks.\n")
