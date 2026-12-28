solve28<-function(x,dest,panel=NULL){
 y<-subset22(x,SC23,"full");original<-bank23(y);d<-x$X$d;D<-design27();O<-pref28();anchors<-anchors28();priorQ<-rd11("baseline/m27/expected","queries");priorR<-rd11("baseline/m27/expected","rules");priorM<-rd11("baseline/m27/expected","master");reg<-regimes23()
 if(!is.null(panel))gate9(length(panel)==1&&panel%in%D$panel,"M28_PANEL")
 Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
 put("design",D);put("preference_design",O);put("anchors",anchors);put("regimes",reg);put("coverage",data.frame(finite=sum(!startsWith(original$ids,"closure:")),closure=sum(startsWith(original$ids,"closure:")),total=length(original$ids),groups=nrow(y$B$worlds)))
 for(di in which(is.null(panel)|D$panel%in%panel)){
  ca<-D[di,];id<-ca$context_id;sp<-ca$support;rs<-regset23(sp,reg);B<-bank26(original,ca)
  master<-NULL;g<-p<-NULL
  append<-function(r,world){
   z<-extend26(world23(y,original,reg[match(r,reg$regime),],world),ca)
   if(is.null(master))master<<-z else{master$worlds<<-rbind(master$worlds,z$worlds);master$kernels<<-rbind(master$kernels,z$kernels)}
  }
  seed<-unique(priorM$environment[priorM$context_id==id]);for(e in seed)append(sub("[|].*$","",e),sub("^[^|]+[|]","",e))
  put("warm_seed",data.frame(context_id=id,environment=seed))
  m0<-list(worlds=master$worlds[1:2,],kernels=master$kernels[master$kernels$environment%in%master$worlds$environment[1:2],],demand=master$demand)
  tpl<-graph27(d,m0,ca,y$ids,"hidden")
  put("tree",data.frame(context_id=id,t=0:ca$H,histories=vapply(tpl$N,nrow,1L)))
  old<-priorR[priorR$run_id%in%priorQ$witness_run[priorQ$context_id==id],];warm<-split(old,paste(old$run_id,old$column));
  rebuild<-function(){
   if(!is.null(p))warm<<-p$rules
   g<<-graph27(d,master,ca,y$ids,"hidden")
   gate9(identical(g$env,master$worlds$environment)&&identical(lapply(g$N,function(n)sort(n$path)),lapply(tpl$N,function(n)sort(n$path))),"M28_UNIVERSAL_TREE")
   p<<-seed11(g,"flex");for(r in warm)warm28(p,r)
  }
  rebuild();z<-risk25(g,"flex");gate9(z$upper<=ca$cap+EPS22,"M28_RISK")
  put("feasibility",data.frame(context_id=id,class="flex",lower=z$lower,upper=z$upper,terminal_paths=z$terminal_count,witness_leaves=z$witness_leaves,status="FEASIBLE"))
  put("risk_rules",cbind(context_id=id,class="flex",z$rules))
  for(i in seq_len(nrow(O))){
   o<-O[i,];b<-target28(id,o$preference_id,anchors);qid<-paste(id,o$preference_id,sep=":");lo<-0;hi<-Inf;best<-NULL;lid<-NA_character_
   for(round in seq_len(LIMIT23)){
    key<-data.frame(context_id=id,query_id=qid,round=round,run_id=sprintf("%s:%02d",qid,round))
    s<-phase28(p,spec28(g,b,ca$cap));sup<-data.frame(column=s$ids,lambda=s$lambda);rules<-bind9(lapply(s$ids,function(c)cbind(column=c,p$rules[[c]])))
    put("master",tag11(key,data.frame(environment=g$env)));put("support",tag11(key,sup));put("rules",tag11(key,rules));put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)));put("first_actions",tag11(key,data.frame(action=ACTION11,probability=as.numeric(s$first[1,]))))
    exall<-list();seps<-list();m<-matrix11(s$v,g)
    for(j in seq_along(rs)){
     r<-rs[j];v<-eval27(tpl,B,reg[match(r,reg$regime),],rules,sup,y$B$worlds$train_success,d$retain,d$dyn$recovery_success,ca$rho)
     ix<-vapply(metrics27,function(k)if(k%in%min27)which.min(v$v[,k])else which.max(v$v[,k]),1L)
     exall[[j]]<-setNames(v$v[cbind(ix,seq_along(metrics27))],metrics27)
     i0<-which(startsWith(g$env,paste0(r,"|")));ix0<-match(sub("^[^|]+[|]","",g$env[i0]),B$ids)
     gate9(!anyNA(ix0)&&max(abs(m[i0,metrics27,drop=FALSE]-v$v[ix0,,drop=FALSE]))<1e-9,"M28_MASTER_REPLAY")
     seps[[j]]<-tag11(key,data.frame(regime=r,metric=metrics27,value=unname(exall[[j]]),world=B$ids[ix],mass_error=v$error,worlds=length(B$ids)))
    }
    ex<-bounds27(do.call(rbind,exall));ok<-ex["D"]<=ca$cap+EPS22;loss<-regret28(ex,b);lb<-max(0,K28-s$upper)
    if(ok&&loss["upper"]<hi){hi<-unname(loss["upper"]);best<-cbind(key,as.data.frame(as.list(ex)))};if(is.na(lid)||lb>lo){lo<-lb;lid<-key$run_id}
    gate9(lo<=hi+TOL24,"M28_NESTING")
    status<-if(is.finite(hi)&&hi-lo<=TOL24)"CLOSED_NUMERIC"else if(round==LIMIT23)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
    sep<-bind9(seps);sep$violation<-NA_real_;sep$violation[sep$metric=="D"]<-sep$value[sep$metric=="D"]-ca$cap
    for(k in min27)sep$violation[sep$metric==k]<-s$G[k]-sep$value[sep$metric==k]
    add<-character();sep$added<-FALSE
    for(metric in c(OUT27,"D","U")){
     jj<-which(sep$metric==metric&!is.na(sep$violation));if(!length(jj))next
     j<-jj[which.max(sep$violation[jj])];env<-paste(sep$regime[j],sep$world[j],sep="|")
     if(status=="CONTINUE"&&sep$violation[j]>EPS22&&!env%in%c(g$env,add)){sep$added[j]<-TRUE;append(sep$regime[j],sep$world[j]);add<-c(add,env)}
    }
    put("separation",sep);put("rounds",cbind(key,preference_id=o$preference_id,cap=ca$cap,master_worlds=g$W,payoff_lower=s$lower,payoff_upper=s$upper,round_regret_lower=lb,as.data.frame(setNames(as.list(s$G),paste0("restricted_",names(s$G)))),as.data.frame(setNames(as.list(ex),paste0("full_",names(ex)))),candidate_regret_lower=unname(loss["lower"]),candidate_regret_upper=unname(loss["upper"]),feasible=ok,incumbent_lower=lo,incumbent_upper=if(is.finite(hi))hi else NA_real_,gap=if(is.finite(hi))hi-lo else NA_real_,price=s$price,iterations=s$iterations,columns=s$columns,status=status))
    cat(key$run_id,ca$panel,ca$cash,sp,o$preference_id,"E J C T D U",sprintf("%.7f",ex[1:6]),"gap",sprintf("%.4g",hi-lo),"add",length(add),status,"\n");flush.console()
    if(status!="CONTINUE")break
    gate9(length(add)>0,"M28_NO_PROGRESS");rebuild()
   }
   gate9(!is.null(best),"M28_NO_WITNESS")
   q<-cbind(data.frame(context_id=id,query_id=qid),o,best[metrics27],data.frame(lower=lo,upper=hi,gap=hi-lo,witness_run=best$run_id,lower_run=lid,rounds=round,status=status));put("queries",q)
  }
  rm(g,p,tpl,master);invisible(gc())
 }
 dir.create(dest,recursive=TRUE,showWarnings=FALSE);for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 invisible(Z)
}
