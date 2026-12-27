options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"results"
source("R/design.R")
x<-read13();D<-x$D;P<-x$P;d<-x$d;B<-bank12(d);A<-augment13(d,B,P);groups<-groups13(P)
cases<-if(length(args)>1)D[D$context_id%in%args[-1],]else D
gate9(nrow(cases)>0,"M13_NO_CASE")
Z<-list();put<-function(n,x){Z[[n]][[length(Z[[n]])+1L]]<<-x}
for(i in seq_len(nrow(cases))){
  ca<-cases[i,];pfx<-ca[c("context_id","scenario","cash")];sc<-ca$scenario
  # The fully known-world oracle has both strategic and parameter identities.
  # Compute on per-pair trees and use the exact same reference within every
  # disclosure regime and market-signal mode of this public context.
  gb<-setNames(lapply(P$parameter_id,function(k)graph13(d,A,ca,k,"none")),paste0("both_",P$parameter_id))
  worlds<-A$worlds$environment[A$worlds$scenario==sc]
  o<-list()
  for(menu in c("full","full_no_exit")){
    z<-unlist(lapply(gb,function(g)setNames(vapply(seq_len(g$W),function(j){w<-numeric(g$W*length(MET11));w[j]<-1;price11(g,w,menu)$value},0.0),g$env)),use.names=FALSE)
    en<-unlist(lapply(gb,function(g)g$env),use.names=FALSE);names(z)<-en;z<-z[worlds]
    gate9(all(is.finite(z)&z>LOW11&z< -LOW11),"M13_ORACLE_DOMAIN")
    o[[menu]]<-z
    put("oracle",tag11(pfx,data.frame(benchmark=menu,environment=worlds,known_world_optimum=unname(z))))
  }
  hidden<-graph13(d,A,ca,P$parameter_id,"none")
  for(group in names(groups))for(mode in modes13(group)){
    g<-if(group=="hidden"&&mode=="none")hidden else if(group%in%names(gb))gb[[group]]else graph13(d,A,ca,groups[[group]],mode)
    pr<-prefix13(ca,group,mode)
    put("graphs",tag11(pr,data.frame(worlds=g$W,nodes=sum(vapply(g$N,nrow,1L)),actions=sum(vapply(g$G,function(z)nrow(z$a),1L)),edges=sum(vapply(g$G,function(z)nrow(z$e),1L)),terminal=nrow(g$F),roots=nrow(g$N[[1]]))))
    for(menu in menus13(group,mode)){
      benchmark<-if(menu=="full_no_exit")"full_no_exit"else"full"
      oracle<-unname(o[[benchmark]][g$env]);p<-seed11(g,menu);prefix<-cbind(pr,menu=menu)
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
        # Test literal parameter-specific optimal policy witnesses under
        # misspecification, preserving only their public history rules.
        if(disclosure13(group)=="both"){
          if(is.null(s$b)){
            put("transfers",tag11(k,data.frame(transfer_status="NO_CONDITIONAL_VALUE",worst_utility=NA_real_,worst_employment=NA_real_,worst_distress=NA_real_,max_regret=NA_real_,mandate_violation=NA_real_)))
          }else{
            v<-numeric(hidden$W*length(MET11));F<-matrix(0,hidden$W,length(ACTION11),dimnames=list(NULL,paste0("first_",ACTION11)))
            for(j in seq_along(s$b$ids)){
              t<-transfer13(hidden,p$rules[[s$b$ids[j]]],menu)
              v<-v+s$b$lambda[j]*t$v;F<-F+s$b$lambda[j]*t$first
            }
            m<-matrix11(v,hidden);or<-unname(o[[benchmark]][hidden$env])
            gate9(all(m[,"U"]<=or+TOL11)&&all(abs(rowSums(F)-1)<TOL11),"M13_TRANSFER_VALUE")
            # Verify own informed subgroup metrics remain exactly those of
            # the original mixture after transplanting into the joint graph.
            own<-match(g$env,hidden$env)
            gate9(near9(as.vector(m[own,,drop=FALSE]),s$b$v,1e-8)&&near9(as.vector(F[own,,drop=FALSE]),as.vector(s$b$first),1e-8),"M13_TRANSFER_OWN")
            viol<-max(0,d$mandate$min_employment-min(m[,"E"]),max(m[,"D"])-d$mandate$max_distress)
            put("transfers",tag11(k,data.frame(transfer_status="REPLAYED",worst_utility=min(m[,"U"]),worst_employment=min(m[,"E"]),worst_distress=max(m[,"D"]),max_regret=max(or-m[,"U"]),mandate_violation=viol)))
            put("transfer_metrics",tag11(k,data.frame(environment=hidden$env,m,F,check.names=FALSE)))
          }
        }
      }
      for(id in p$used){
        j<-match(id,rownames(p$V));put("columns",tag11(cbind(prefix,column=id),data.frame(environment=g$env,matrix11(p$V[j,],g),p$F[[id]],check.names=FALSE)))
        put("rules",tag11(cbind(prefix,column=id),p$rules[[id]]))
      }
    }
  }
  cat("solved",ca$context_id,ca$panel,sc,"cash",ca$cash,"joint worlds",hidden$W,"master calls",LP13stats$calls,"rounds",LP13stats$rounds,"max active rows",LP13stats$max_active,"\n");flush.console()
}
T<-c(list(contexts=cases,parameters=P,slices=B$base$slices,origins=B$base$origins,worlds=A$worlds,kernels=A$kernels,thresholds=A$thresholds,membership=membership13(A,P)),lapply(Z,bind9))
dir.create(dest,recursive=TRUE,showWarnings=FALSE)
for(n in names(T)){gate9(!anyDuplicated(names(T[[n]])),"M13_DUP_HEADER");write.csv(T[[n]],file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")}
cat("II-M13",paste(names(T),vapply(T,nrow,1L),collapse="; "),"\n")
