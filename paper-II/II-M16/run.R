options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"results"
source("R/design16.R")
X<-read16();d<-X$d;D<-X$D;P<-X$P;paths<-X$paths;B<-bank12(d);A<-build16(d,B,P,paths,unique(D$scenario));Q<-problems15()
if(length(args)>1)D<-D[D$context_id%in%args[-1],]
gate9(nrow(D)>0,"M15_NO_CASE")
Z<-list();put<-function(n,x){Z[[n]][[length(Z[[n]])+1L]]<<-x}
for(i in seq_len(nrow(D))){
  ca<-D[i,];pfx<-ca["context_id"]
  # Exact realization-specific utility oracle, on the smaller path/rule trees.
  or<-numeric()
  for(f in FB16)for(path in paths$path_id){
    g<-graph16(d,subset16(A,f,path),ca,path,"hidden")
    v<-vapply(seq_len(g$W),function(j){w<-numeric(g$W*length(MET11));w[j]<-1;price11(g,w,"flex")$value},0.0)
    or<-c(or,setNames(v,g$env))
  }
  rm(g);invisible(gc())
  h<-graph16(d,subset16(A,FB16),ca,paths$path_id,"hidden")
  or<-or[h$env];gate9(all(is.finite(or)&or>LOW11&or< -LOW11),"M16_ORACLE")
  put("oracle",tag11(pfx,data.frame(environment=h$env,path_id=h$worlds$path_id,feedback_id=h$worlds$feedback_id,known_world_optimum=unname(or))))
  pools<-data.frame(information="hidden",group=c(FB16,"joint"),menu="flex")
  for(j in seq_len(nrow(pools))){
    q<-pools[j,];g<-if(q$group=="joint")h else graph16(d,subset16(A,q$group),ca,paths$path_id,"hidden")
    oracle<-unname(or[g$env]);pp<-cbind(pfx,q);p<-seed11(g,q$menu)
    gate9(min(apply(p$V[,2*g$W+seq_len(g$W),drop=FALSE],1,max))<=1e-9,"M15_ZERO_DISTRESS_SEED")
    put("pools",tag11(pp,data.frame(worlds=g$W,nodes=sum(vapply(g$N,nrow,1L)),actions=sum(vapply(g$G,function(z)nrow(z$a),1L)),edges=sum(vapply(g$G,function(z)nrow(z$e),1L)))))
    status<-"FEASIBLE_WITNESS"
    for(k in seq_len(nrow(Q))){
      b<-Q[k,];key<-cbind(pp,b[c("objective","cap","floor")])
      if(b$objective=="mandate"&&status!="FEASIBLE_WITNESS"){
        put("solutions",tag11(key,data.frame(status=status,lower=NA_real_,upper=NA_real_,gap=NA_real_,employment=NA_real_,distress=NA_real_,utility=NA_real_,regret=NA_real_)))
        if(q$group=="frozen")put("transfers",tag11(pfx,data.frame(objective=b$objective,status="NO_SOURCE_VALUE",employment=NA_real_,distress=NA_real_,utility=NA_real_,regret=NA_real_,mandate_violation=NA_real_)))
        next
      }
      s<-phase15(p,spec15(g,b$cap,b$floor,b$target,oracle),oracle);G<-s$G
      if(b$objective=="employment_ten")status<-decision14(s$lower,s$upper,.15)
      put("solutions",tag11(key,data.frame(status="OPTIMAL_CERTIFIED",lower=s$lower,upper=s$upper,gap=s$gap,employment=unname(G["E"]),distress=unname(-G["safe"]),utility=unname(G["U"]),regret=unname(-G["R"]))))
      put("certificates",tag11(key,data.frame(price=s$price,iterations=s$iterations,columns=s$columns)))
      put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)))
      put("support",tag11(key,data.frame(column=s$ids,lambda=s$lambda)))
      put("path_metrics",tag11(key,metrics15(g,s$v,oracle)))
      m<-matrix11(s$v,g)
      for(f in unique(g$worlds$feedback_id)){
        ix<-which(g$worlds$feedback_id==f)
        put("rule_metrics",tag11(key,data.frame(feedback_id=f,employment=min(m[ix,"E"]),distress=max(m[ix,"D"]),utility=min(m[ix,"U"]),regret=max(oracle[ix]-m[ix,"U"]))))
      }
      gate9(all(apply(s$first,2,function(z)max(z)-min(z))<1e-9),"M15_INITIAL_INFO")
      put("first_actions",tag11(key,data.frame(action=ACTION11,probability=as.numeric(s$first[1,]))))
      if(q$group=="frozen"){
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
  cat("solved",ca$context_id,"worlds",h$W,"pools",nrow(pools),"masters",LP13stats$calls,"rounds",LP13stats$rounds,"\n");flush.console();rm(h,g);invisible(gc())
}
T<-c(A,lapply(Z,bind9));dir.create(dest,recursive=TRUE,showWarnings=FALSE)
for(n in names(T))write.csv(T[[n]],file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M16",paste(names(T),vapply(T,nrow,1L),collapse="; "),"\n")
