options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"results"
source("R/design.R")
x<-read12();D<-x$D;d0<-x$d;B<-bank12(d0)
cases<-if(length(args)>1)D[D$case_id%in%args[-1],]else D
gate9(nrow(cases)>0,"M12_NO_CASE")
Z<-list();put<-function(n,x){Z[[n]][[length(Z[[n]])+1L]]<<-x}
for(i in seq_len(nrow(cases))){
  ca<-cases[i,];pfx<-prefix12(ca);d<-params12(d0,ca);bank<-context12(B,ca)
  g0<-make_graph11(d,bank,ca$scenario,ca$cash,"none");W<-g0$W
  for(menu in c("full","full_no_exit")){
    z<-vapply(seq_len(W),function(j){w<-numeric(W*length(MET11));w[j]<-1;price11(g0,w,menu)$value},0.0)
    gate9(all(z>LOW11&z< -LOW11),"M12_ORACLE_BOUND")
    put("oracle",tag11(pfx,data.frame(benchmark=menu,environment=g0$env,known_world_optimum=z)))
    if(menu=="full")o<-list(full=z)else o$full_no_exit<-z
  }
  for(mode in modes12(ca)){
    g<-if(mode=="none")g0 else make_graph11(d,bank,ca$scenario,ca$cash,mode)
    put("graphs",tag11(pfx,data.frame(information=mode,worlds=W,nodes=sum(vapply(g$N,nrow,1L)),actions=sum(vapply(g$G,function(z)nrow(z$a),1L)),edges=sum(vapply(g$G,function(z)nrow(z$e),1L)),terminal=nrow(g$F),roots=nrow(g$N[[1]]))))
    for(menu in menus12(ca,mode)){
      oracle<-o[[if(menu=="full_no_exit")"full_no_exit"else"full"]]
      p<-seed11(g,menu);prefix<-cbind(pfx,menu=menu,information=mode)
      for(obj in c("maximin","mandate",if(menu%in%c("full","full_no_exit"))"minimax_regret"else character())){
        s<-solve11(p,obj,d$mandate,oracle);k<-cbind(prefix,objective=obj)
        put("solutions",tag11(k,summary11(g,s,oracle)))
        if(!is.null(s$b))put("policy_metrics",tag11(k,data.frame(environment=g$env,matrix11(s$b$v,g),s$b$first,check.names=FALSE)))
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
  cat("solved",ca$case_id,ca$panel,ca$scenario,"cash",ca$cash,"H",ca$H,"worlds",W,"\n");flush.console()
}
T<-c(list(design=cases,slices=B$base$slices,origins=B$base$origins,worlds=B$base$worlds,kernels=B$kernels),lapply(Z,bind9))
dir.create(dest,recursive=TRUE,showWarnings=FALSE)
for(n in names(T)){
  gate9(!anyDuplicated(names(T[[n]])),"M12_DUP_HEADER")
  write.csv(T[[n]],file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
}
cat("II-M12",paste(names(T),vapply(T,nrow,1L),collapse="; "),"\n")
