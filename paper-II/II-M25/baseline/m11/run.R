options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"results";conf<-if(length(args)>1)args[2]else"config"
source("R/design.R");source("R/tree.R");source("R/solve.R")
d<-read11(conf);B<-bank11(d)
cases<-d$cases
if(length(args)>2)cases<-cases[paste(cases$scenario,cases$cash,sep=":")==args[3],]
gate9(nrow(cases)>0,"M11_CASE")
Z<-list()
B$diagnostics<-bind9(lapply(d$sc$scenario,function(sc){
  k<-B$kernels[B$kernels$scenario==sc&B$kernels$skill=="L"&B$kernels$action=="basic",];h<-k$hire;r<-(min(h)+max(h))/2
  data.frame(scenario=sc,environment=k$environment,basic_hire=h,level_threshold=d$dyn$high_threshold,relative_threshold=r,p_high_level=ifelse(h>=d$dyn$high_threshold,d$dyn$signal_accuracy,1-d$dyn$signal_accuracy),p_high_relative=ifelse(h>=r,d$dyn$signal_accuracy,1-d$dyn$signal_accuracy))
}))
put<-function(name,x){Z[[name]][[length(Z[[name]])+1L]]<<-x}
for(i in seq_len(nrow(cases))){
  ca<-cases[i,];g0<-make_graph11(d,B,ca$scenario,ca$cash,"none");W<-g0$W
  # The single-world-optimal full menu price is obtained by objective weight
  # on that world alone, before choosing a policy. It permits world-specific
  # choices (known environment); no mandate imposed on this benchmark.
  oracles<-lapply(c("full","full_no_exit"),function(menu)vapply(seq_len(W),function(j){w<-numeric(W*length(MET11));w[j]<-1;price11(g0,w,menu)$value},0.0))
  names(oracles)<-c("full","full_no_exit")
  for(k in names(oracles)){
    oracle<-oracles[[k]];gate9(all(oracle< -LOW11)&&all(oracle>LOW11),"M11_ORACLE_BOUND")
    put("oracle",tag11(ca,data.frame(benchmark=k,environment=g0$env,known_world_optimum=oracle)))
  }
  for(mode in MODES11){
    g<-if(mode=="none")g0 else make_graph11(d,B,ca$scenario,ca$cash,mode)
    put("graphs",tag11(ca,data.frame(information=mode,worlds=W,nodes=sum(vapply(g$N,nrow,1L)),actions=sum(vapply(g$G,function(z)nrow(z$a),1L)),edges=sum(vapply(g$G,function(z)nrow(z$e),1L)),terminal=nrow(g$F),roots=nrow(g$N[[1]]))))
    for(menu in if(mode=="none")MENUS11 else c("full","full_no_exit")){
      oracle<-oracles[[if(menu=="full_no_exit")"full_no_exit"else"full"]];p<-seed11(g,menu);prefix<-cbind(ca,data.frame(menu=menu,information=mode))
      for(obj in c("maximin","mandate",if(menu%in%c("full","full_no_exit"))"minimax_regret"else character())){
        s<-solve11(p,obj,d$mandate,oracle);k<-cbind(prefix,data.frame(objective=obj));put("solutions",tag11(k,summary11(g,s,oracle)))
        if(!is.null(s$b)){
          y<-s$b;v<-matrix11(y$v,g);put("policy_metrics",tag11(k,data.frame(environment=g$env,v,y$first,check.names=FALSE)))
        }
        for(phase in c(if(!is.null(s$a))"feasibility",if(!is.null(s$b))"value")){
          a<-if(phase=="feasibility")s$a else s$b;k1<-cbind(k,phase=phase)
          put("certificates",tag11(k1,data.frame(lower=a$lower,upper=a$upper,gap=a$gap,aux=a$aux,price=a$price,iterations=a$iterations,columns=a$columns)))
          put("dual",tag11(k1,data.frame(row=a$spec$rows,rhs=a$spec$b,multiplier=a$y)))
          put("support",tag11(k1,data.frame(column=a$ids,lambda=a$lambda)))
        }
      }
      for(id in p$used){
        j<-match(id,rownames(p$V));put("columns",tag11(cbind(prefix,column=id),data.frame(environment=g$env,matrix11(p$V[j,],g),p$F[[id]],check.names=FALSE)))
        put("rules",tag11(cbind(prefix,column=id),p$rules[[id]]))
      }
    }
  }
  cat("solved",ca$scenario,ca$cash,"worlds",W,"\n");flush.console()
}
Z<-lapply(Z,bind9);Z$comparison<-comparisons11(Z$solutions);Z$runway<-runway11(Z$solutions);T<-c(B,list(cases=cases),Z)
dir.create(dest,recursive=TRUE,showWarnings=FALSE)
for(n in names(T)){gate9(!anyDuplicated(names(T[[n]])),"M11_DUP_COLUMN");write.csv(T[[n]],file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")}
cat("II-M11:",paste(names(T),vapply(T,nrow,integer(1)),collapse="; "),"\n")
