solve27<-function(x,dest,panel=NULL){
 y<-subset22(x,SC23,"full");original<-bank23(y);d<-x$X$d;D<-design27();O<-objectives27();reg<-regimes23()
 if(!is.null(panel))gate9(length(panel)==1&&panel%in%D$panel,"M27_PANEL")
 Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
 put("design",D);put("objective_design",O);put("regimes",reg);put("coverage",data.frame(finite=sum(!startsWith(original$ids,"closure:")),closure=sum(startsWith(original$ids,"closure:")),total=length(original$ids),groups=nrow(y$B$worlds)))
 for(di in which(is.null(panel)|D$panel%in%panel)){
  ca<-D[di,];id<-ca$context_id;sp<-ca$support;rs<-regset23(sp,reg);B<-bank26(original,ca)
  master<-NULL;g<-p<-NULL
  append<-function(r,world){
   z<-extend26(world23(y,original,reg[match(r,reg$regime),],world),ca)
   if(is.null(master))master<<-z else{master$worlds<<-rbind(master$worlds,z$worlds);master$kernels<<-rbind(master$kernels,z$kernels)}
  }
  seed<-seed27(sp);for(e in seed)append(sub("[|].*$","",e),sub("^[^|]+[|]","",e))
  put("warm_seed",data.frame(context_id=id,environment=seed))
  m0<-list(worlds=master$worlds[1:2,],kernels=master$kernels[master$kernels$environment%in%master$worlds$environment[1:2],],demand=master$demand)
  tpl<-graph27(d,m0,ca,y$ids,"hidden")
  put("tree",data.frame(context_id=id,t=0:ca$H,histories=vapply(tpl$N,nrow,1L)))
  rebuild<-function(){
   g<<-graph27(d,master,ca,y$ids,"hidden")
   gate9(identical(g$env,master$worlds$environment)&&identical(lapply(g$N,function(n)sort(n$path)),lapply(tpl$N,function(n)sort(n$path))),"M27_UNIVERSAL_TREE")
   p<<-seed11(g,"flex")
  }
  rebuild();z<-risk25(g,"flex");gate9(z$upper<=ca$cap+EPS22,"M27_RISK")
  put("feasibility",data.frame(context_id=id,class="flex",lower=z$lower,upper=z$upper,terminal_paths=z$terminal_count,witness_leaves=z$witness_leaves,status="FEASIBLE"))
  put("risk_rules",cbind(context_id=id,class="flex",z$rules))
  for(i in seq_len(nrow(O))){
   o<-O[i,];a<-weights27(o);qid<-paste(id,o$objective_id,sep=":");lo<--Inf;hi<-Inf;best<-NULL;uid<-NA_character_
   for(round in seq_len(LIMIT23)){
    key<-data.frame(context_id=id,query_id=qid,round=round,run_id=sprintf("%s:%02d",qid,round))
    s<-phase27(p,spec27(g,a,ca$cap));sup<-data.frame(column=s$ids,lambda=s$lambda);rules<-bind9(lapply(s$ids,function(c)cbind(column=c,p$rules[[c]])))
    put("master",tag11(key,data.frame(environment=g$env)));put("support",tag11(key,sup));put("rules",tag11(key,rules));put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)));put("first_actions",tag11(key,data.frame(action=ACTION11,probability=as.numeric(s$first[1,]))))
    exall<-list();seps<-list();m<-matrix11(s$v,g)
    for(j in seq_along(rs)){
     r<-rs[j];v<-eval27(tpl,B,reg[match(r,reg$regime),],rules,sup,y$B$worlds$train_success,d$retain,d$dyn$recovery_success,ca$rho)
     ix<-vapply(metrics27,function(k)if(k%in%min27)which.min(v$v[,k])else which.max(v$v[,k]),1L)
     exall[[j]]<-setNames(v$v[cbind(ix,seq_along(metrics27))],metrics27)
     i0<-which(startsWith(g$env,paste0(r,"|")));ix0<-match(sub("^[^|]+[|]","",g$env[i0]),B$ids)
     gate9(!anyNA(ix0)&&max(abs(m[i0,metrics27,drop=FALSE]-v$v[ix0,,drop=FALSE]))<1e-9,"M27_MASTER_REPLAY")
     seps[[j]]<-tag11(key,data.frame(regime=r,metric=metrics27,value=unname(exall[[j]]),world=B$ids[ix],mass_error=v$error,worlds=length(B$ids)))
    }
    ex<-bounds27(do.call(rbind,exall));ok<-ex["D"]<=ca$cap+EPS22;score<-score27(ex,a)
    if(ok&&score>lo){lo<-score;best<-cbind(key,as.data.frame(as.list(ex)))};if(s$upper<hi){hi<-s$upper;uid<-key$run_id}
    gate9(lo<=hi+TOL24,"M27_NESTING")
    status<-if(is.finite(lo)&&hi-lo<=TOL24)"CLOSED_NUMERIC"else if(round==LIMIT23)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
    sep<-bind9(seps);sep$violation<-NA_real_;sep$violation[sep$metric=="D"]<-sep$value[sep$metric=="D"]-ca$cap
    for(k in names(a)[a>0])sep$violation[sep$metric==k]<-s$G[k]-sep$value[sep$metric==k]
    add<-character();sep$added<-FALSE
    for(metric in c(OUT27,"D","U")){
     jj<-which(sep$metric==metric&!is.na(sep$violation));if(!length(jj))next
     j<-jj[which.max(sep$violation[jj])];env<-paste(sep$regime[j],sep$world[j],sep="|")
     if(status=="CONTINUE"&&sep$violation[j]>EPS22&&!env%in%c(g$env,add)){sep$added[j]<-TRUE;append(sep$regime[j],sep$world[j]);add<-c(add,env)}
    }
    put("separation",sep);put("rounds",cbind(key,objective_id=o$objective_id,lambda=o$lambda,w=o$w,cap=ca$cap,master_worlds=g$W,restricted_lower=s$lower,restricted_upper=s$upper,as.data.frame(setNames(as.list(s$G),paste0("restricted_",names(s$G)))),as.data.frame(setNames(as.list(ex),paste0("full_",names(ex)))),candidate_score=score,feasible=ok,incumbent_lower=if(is.finite(lo))lo else NA_real_,incumbent_upper=hi,gap=if(is.finite(lo))hi-lo else NA_real_,price=s$price,iterations=s$iterations,columns=s$columns,status=status))
    cat(key$run_id,ca$panel,ca$cash,sp,o$objective,"lambda",o$lambda,"E J C T D U",sprintf("%.7f",ex[1:6]),"gap",sprintf("%.4g",hi-lo),"add",length(add),status,"\n");flush.console()
    if(status!="CONTINUE")break
    gate9(length(add)>0,"M27_NO_PROGRESS");rebuild()
   }
   gate9(!is.null(best),"M27_NO_WITNESS")
   q<-cbind(data.frame(context_id=id,query_id=qid),o,best[metrics27],data.frame(lower=lo,upper=hi,gap=hi-lo,witness_run=best$run_id,upper_run=uid,rounds=round,status=status));put("queries",q)
  }
  rm(g,p,tpl,master);invisible(gc())
 }
 dir.create(dest,recursive=TRUE,showWarnings=FALSE);for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 invisible(Z)
}
