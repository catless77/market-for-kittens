options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"results"
source("R/design15.R");source("R/solve15.R")
X<-read15();d<-X$d;D<-X$D;P<-X$P;paths<-X$paths;B<-bank12(d);A<-build15(d,B,P,paths,unique(D$scenario));Q<-problems15()
if(length(args)>1)D<-D[D$context_id%in%args[-1],]
gate9(nrow(D)>0,"M15_NO_CASE")
Z<-list();put<-function(n,x){Z[[n]][[length(Z[[n]])+1L]]<<-x}
for(i in seq_len(nrow(D))){
  ca<-D[i,];pfx<-ca["context_id"]
  # Compute known-world oracle on each fixed path tree (informed group).
  gb<-setNames(lapply(paths$path_id,function(k)graph15(d,A,ca,k,"hidden")),paths$path_id)
  or<-unlist(lapply(gb,function(g)setNames(vapply(seq_len(g$W),function(j){w<-numeric(g$W*length(MET11));w[j]<-1;price11(g,w,"flex")$value},0.0),g$env)),use.names=FALSE)
  names(or)<-unlist(lapply(gb,function(g)g$env),use.names=FALSE)
  h<-graph15(d,A,ca,paths$path_id,"hidden");cur<-graph15(d,A,ca,paths$path_id,"current")
  or<-or[h$env];gate9(all(is.finite(or)&or>LOW11&or< -LOW11),"M15_ORACLE")
  oldg<-gb$flat;legacy<-vapply(seq_len(oldg$W),function(j){w<-numeric(oldg$W*length(MET11));w[j]<-1;price11(oldg,w,"legacy")$value},0.0)
  put("oracle",tag11(pfx,data.frame(environment=h$env,path_id=h$worlds$path_id,known_world_optimum=unname(or),legacy_flat_optimum=ifelse(h$worlds$path_id=="flat",legacy[match(h$env,oldg$env)],NA_real_))))
  pools<-rbind(data.frame(information="hidden",group="all",menu=MENUS15),data.frame(information="current",group="all",menu="flex"),data.frame(information="revealed",group=paths$path_id,menu="flex"),data.frame(information="revealed",group="flat",menu="legacy"))
  for(j in seq_len(nrow(pools))){
    q<-pools[j,];g<-if(q$information=="hidden")h else if(q$information=="current")cur else gb[[q$group]]
    oracle<-unname(or[g$env]);pp<-cbind(pfx,q);p<-seed11(g,q$menu)
    gate9(min(apply(p$V[,2*g$W+seq_len(g$W),drop=FALSE],1,max))<=1e-9,"M15_ZERO_DISTRESS_SEED")
    put("pools",tag11(pp,data.frame(worlds=g$W,nodes=sum(vapply(g$N,nrow,1L)),actions=sum(vapply(g$G,function(z)nrow(z$a),1L)),edges=sum(vapply(g$G,function(z)nrow(z$e),1L)))))
    status<-"FEASIBLE_WITNESS"
    for(k in seq_len(nrow(Q))){
      b<-Q[k,];key<-cbind(pp,b[c("objective","cap","floor")])
      if(b$objective=="mandate"&&status!="FEASIBLE_WITNESS"){
        put("solutions",tag11(key,data.frame(status=status,lower=NA_real_,upper=NA_real_,gap=NA_real_,employment=NA_real_,distress=NA_real_,utility=NA_real_,regret=NA_real_)))
        if(q$information=="revealed"&&q$group=="flat"&&q$menu=="flex")put("transfers",tag11(pfx,data.frame(objective=b$objective,status="NO_SOURCE_VALUE",employment=NA_real_,distress=NA_real_,utility=NA_real_,regret=NA_real_,mandate_violation=NA_real_)))
        next
      }
      s<-phase15(p,spec15(g,b$cap,b$floor,b$target,oracle),oracle);G<-s$G
      if(b$objective=="employment_ten")status<-decision14(s$lower,s$upper,.15)
      put("solutions",tag11(key,data.frame(status="OPTIMAL_CERTIFIED",lower=s$lower,upper=s$upper,gap=s$gap,employment=unname(G["E"]),distress=unname(-G["safe"]),utility=unname(G["U"]),regret=unname(-G["R"]))))
      put("certificates",tag11(key,data.frame(price=s$price,iterations=s$iterations,columns=s$columns)))
      put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)))
      put("support",tag11(key,data.frame(column=s$ids,lambda=s$lambda)))
      put("path_metrics",tag11(key,metrics15(g,s$v,oracle)))
      gate9(all(apply(s$first,2,function(z)max(z)-min(z))<1e-9),"M15_INITIAL_INFO")
      put("first_actions",tag11(key,data.frame(action=ACTION11,probability=as.numeric(s$first[1,]))))
      if(q$information=="revealed"&&q$group=="flat"&&q$menu=="flex"){
        ts<-lapply(s$ids,function(id)transfer15(h,p$rules[[id]],"flex"))
        if(any(vapply(ts,is.null,logical(1))))put("transfers",tag11(pfx,data.frame(objective=b$objective,status="OFF_SUPPORT_UNRESOLVED",employment=NA_real_,distress=NA_real_,utility=NA_real_,regret=NA_real_,mandate_violation=NA_real_)))
        else{
          v<-Reduce("+",Map(function(t,l)t$v*l,ts,s$lambda));m<-matrix11(v,h);own<-match(g$env,h$env);gate9(near9(as.vector(m[own,,drop=FALSE]),s$v,1e-8),"M15_TRANSFER_OWN")
          G<-guar14(v,h,unname(or));viol<-max(0,.15-G["E"],-G["safe"]-.1)
          put("transfers",tag11(pfx,data.frame(objective=b$objective,status="REPLAYED",employment=unname(G["E"]),distress=unname(-G["safe"]),utility=unname(G["U"]),regret=unname(-G["R"]),mandate_violation=unname(viol))))
          put("transfer_path_metrics",tag11(cbind(pfx,objective=b$objective),metrics15(h,v,unname(or))))
        }
      }
    }
    for(id in p$used){
      key<-cbind(pp,column=id);v<-p$V[match(id,rownames(p$V)),]
      put("columns",tag11(key,data.frame(environment=g$env,matrix11(v,g),p$F[[id]],check.names=FALSE)))
      put("rules",tag11(key,p$rules[[id]]))
    }
  }
  cat("solved",ca$context_id,"worlds",h$W,"pools",nrow(pools),"nodes",sum(vapply(cur$N,nrow,1L)),"masters",LP13stats$calls,"rounds",LP13stats$rounds,"\n");flush.console();rm(h,cur,gb);invisible(gc())
}
T<-c(A,lapply(Z,bind9));dir.create(dest,recursive=TRUE,showWarnings=FALSE)
for(n in names(T))write.csv(T[[n]],file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M15",paste(names(T),vapply(T,nrow,1L),collapse="; "),"\n")
