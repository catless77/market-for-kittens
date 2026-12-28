# II-M35 controlled comparison: one predeclared full-support H3 cash3 joint context.
# Run from any directory with arguments: original II-M27 directory, output dir.
# Reuses the frozen graph, pricing and full replay; independently builds joint-score master.
args<-commandArgs(TRUE);stopifnot(length(args)==2)
orig<-normalizePath(args[1]);out<-normalizePath(args[2],mustWork=FALSE);dir.create(out,recursive=TRUE,showWarnings=FALSE)
setwd(orig);source("R/design27.R")
x<-read20();y<-subset22(x,SC23,"full");original<-bank23(y);d<-x$X$d;D<-design27();ca<-D[D$context_id=="d02",]
stopifnot(nrow(ca)==1,ca$H==3,ca$cash==3,ca$support=="joint")
B<-bank26(original,ca);reg<-regimes23();rs<-regset23(ca$support,reg)
O<-objectives27();a<-weights27(O[O$objective=="balanced",])
q0<-read.csv("expected/queries.csv",stringsAsFactors=FALSE);q0<-q0[q0$context_id==ca$context_id&q0$objective=="balanced",];stopifnot(nrow(q0)==1)
oldrules<-read.csv("expected/rules.csv",stringsAsFactors=FALSE);oldsup<-read.csv("expected/support.csv",stringsAsFactors=FALSE)
oldrules<-oldrules[oldrules$run_id==q0$witness_run,];oldsup<-oldsup[oldsup$run_id==q0$witness_run,]
stopifnot(nrow(oldsup)>0,all(oldsup$column%in%oldrules$column),abs(sum(oldsup$lambda)-1)<1e-10)
master<-NULL;append<-function(env){
 r<-sub("[|].*$","",env);world<-sub("^[^|]+[|]","",env)
 z<-extend26(world23(y,original,reg[match(r,reg$regime),],world),ca)
 if(is.null(master))master<<-z else{master$worlds<<-rbind(master$worlds,z$worlds);master$kernels<<-rbind(master$kernels,z$kernels)}
}
seed<-seed27("joint");stopifnot(length(seed)>0);for(e in seed)append(e)
m0<-list(worlds=master$worlds[1:2,],kernels=master$kernels[master$kernels$environment%in%master$worlds$environment[1:2],],demand=master$demand)
tpl<-graph27(d,m0,ca,y$ids,"hidden")
full<-function(rules,sup){
 M<-list(); extrema<-list()
 for(r in rs){
  rr<-reg[reg$regime==r,]
  v<-eval27(tpl,B,rr,rules,sup,y$B$worlds$train_success,d$retain,d$dyn$recovery_success,ca$rho)
  m<-v$v;score<-as.numeric(m[,names(a),drop=FALSE]%*%a);j<-which.min(score);jD<-which.max(m[,"D"]);k<-vapply(metrics27,function(k)if(k%in%min27)which.min(m[,k])else which.max(m[,k]),1L)
  extrema[[r]]<-data.frame(regime=r,metric=c("joint","D",metrics27),world=B$ids[c(j,jD,k)],value=c(score[j],m[jD,"D"],m[cbind(k,seq_along(metrics27))]),mass_error=v$error)
  keys<-which(startsWith(master$worlds$environment,paste0(r,"|")));ix<-match(sub("^[^|]+[|]","",master$worlds$environment[keys]),B$ids)
  if(length(keys))M[[r]]<-data.frame(key=keys,m[ix,,drop=FALSE],check.names=FALSE)
 }
 ex<-do.call(rbind,extrema)
 lo<-min(ex$value[ex$metric=="joint"]);risk<-max(ex$value[ex$metric=="D"])
 G<-vapply(metrics27,function(k)if(k%in%min27)min(ex$value[ex$metric==k])else max(ex$value[ex$metric==k]),0.)
 mm<-do.call(rbind,M);mm<-mm[order(mm$key),];stopifnot(identical(mm$key,seq_len(nrow(master$worlds))))
 list(joint=lo,D=risk,coordinate=score27(G,a),G=G,extrema=ex,master=as.matrix(mm[,metrics27]))
}
saved<-full(oldrules,oldsup)
stopifnot(abs(saved$coordinate-q0$lower)<1e-8,saved$D<=ca$cap+1e-8,saved$joint+1e-9>=saved$coordinate)
write.csv(saved$extrema,file.path(out,"coordinate-witness-extrema.csv"),row.names=FALSE)
cat("COORDINATE WITNESS",q0$lower,q0$upper,"joint score",saved$joint,"D",saved$D,"seed",length(seed),"\n");flush.console()
# Max z, where z <= a'v_w - shift, D_w<=cap, sum policy weights=1.
# Dual pricing uses a single world-weight for all five scalar metrics.
phase<-function(p){
 g<-p$g;W<-g$W;K<-W*length(MET11);sh<-a["U"]*LOW11
 id<-function(k)(match(k,MET11)-1L)*W+seq_len(W)
 C<-matrix(0,W,K);for(k in names(a))C[cbind(seq_len(W),id(k))]<-a[k]
 DD<-matrix(0,W,K);DD[cbind(seq_len(W),id("D"))]<-1
 AA<-rbind(rep(0,K),DD,-C);b<-c(1,rep(ca$cap,W),rep(-sh,W));aux<-c(0,rep(0,W),rep(1,W))
 for(it in seq_len(200)){
  n<-nrow(p$V);A<-AA%*%t(p$V);A[1,]<-1
  z<-lp27(cbind(A,aux),b,c(rep(0,n),1));stopifnot(z$status=="OPTIMAL")
  yy<-z$y;yy[-1]<-pmax(0,yy[-1]);ix<-1+W+seq_len(W);gap<-1-sum(yy[ix]);if(gap>0)yy[ix[1]]<-yy[ix[1]]+gap
  ww<- -as.numeric(crossprod(yy,AA));pr<-price11(g,ww,"flex");yy[1]<-pr$value+1e-9*(1+abs(pr$value))
  upper<-sum(yy*b)+sh;lam<-z$x[seq_len(n)];v<-as.numeric(crossprod(lam,p$V));mv<-matrix11(v,g)
  lower<-min(as.numeric(mv[,names(a),drop=FALSE]%*%a))
  stopifnot(abs(lower-(z$value+sh))<1e-7,abs(sum(lam)-1)<1e-8,min(lam)>=-1e-10,max(mv[,"D"])<=ca$cap+1e-8)
  if(upper-lower>TOL11){stopifnot(add11(p,ww,pr));next}
  stopifnot(upper>=lower-TOL11);keep<-which(lam>1e-12);ids<-rownames(p$V)[keep]
  return(list(lower=lower,upper=upper,ids=ids,lambda=lam[keep],v=mv,y=yy,price=pr$value,iterations=it,b=b))
 }
 stop("joint pricing limit")
}
hist<-list();best<-saved;low<-saved$joint;high<-Inf;best_rules<-oldrules;best_sup<-oldsup
for(round in seq_len(20)){
 g<-graph27(d,master,ca,y$ids,"hidden")
 stopifnot(identical(g$env,master$worlds$environment),identical(lapply(g$N,function(n)sort(n$path)),lapply(tpl$N,function(n)sort(n$path))))
 p<-seed11(g,"flex");s<-phase(p);sup<-data.frame(column=s$ids,lambda=s$lambda);rules<-bind9(lapply(s$ids,function(c)cbind(column=c,p$rules[[c]])))
 ex<-full(rules,sup)
 stopifnot(max(abs(s$v[,metrics27]-ex$master))<1e-8)
 if(ex$D<=ca$cap+1e-8 && ex$joint>low){low<-ex$joint;best<-ex;best_rules<-rules;best_sup<-sup}
 high<-min(high,s$upper);stopifnot(low<=high+2e-7)
 hist[[round]]<-data.frame(round=round,master_worlds=g$W,restricted_lower=s$lower,restricted_upper=s$upper,full_joint=ex$joint,full_coordinate=ex$coordinate,full_D=ex$D,lower=low,upper=high,gap=high-low,iterations=s$iterations,price=s$price)
 write.csv(do.call(rbind,hist),file.path(out,"joint-rounds.csv"),row.names=FALSE)
 write.csv(data.frame(environment=g$env),file.path(out,sprintf("master-%02d.csv",round)),row.names=FALSE)
 write.csv(data.frame(rhs=s$b,multiplier=s$y),file.path(out,sprintf("dual-%02d.csv",round)),row.names=FALSE)
 cat("ROUND",round,"worlds",g$W,"lower",low,"upper",high,"gap",high-low,"D",ex$D,"\n");flush.console()
 if(high-low<=2e-7)break
 se<-ex$extrema;new<-character()
 for(k in c("joint","D")){
  j<-which(se$metric==k);i<-j[if(k=="joint")which.min(se$value[j])else which.max(se$value[j])]
  new<-c(new,paste(se$regime[i],se$world[i],sep="|"))
 }
 new<-setdiff(unique(new),g$env);if(!length(new))break
 for(e in new)append(e)
}
write.csv(best_rules,file.path(out,"joint-witness-rules.csv"),row.names=FALSE)
write.csv(best_sup,file.path(out,"joint-witness-support.csv"),row.names=FALSE)
write.csv(best$extrema,file.path(out,"joint-witness-extrema.csv"),row.names=FALSE)
ans<-rbind(data.frame(policy="coordinate_optimal_saved",own_lower=q0$lower,own_upper=q0$upper,coordinate=saved$coordinate,joint=saved$joint,D=saved$D),data.frame(policy="joint_optimized",own_lower=low,own_upper=high,coordinate=best$coordinate,joint=best$joint,D=best$D))
ans$worlds<-length(B$ids)*length(rs);ans$context<-ca$context_id;ans$lambda<-6;ans$objective<-"balanced";ans$numeric_status<-c("PRIOR_NUMERIC",if(high-low<=2e-7)"CLOSED_NUMERIC"else"BOUNDED")
write.csv(ans,file.path(out,"objective-comparison.csv"),row.names=FALSE);print(ans)
