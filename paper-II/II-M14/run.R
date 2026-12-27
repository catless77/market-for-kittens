options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"results";source("R/frontier.R")
X<-read14();d<-X$d;D<-X$D;P<-X$P;C<-X$C;F<-X$F;W<-X$weights
B<-bank12(d);A<-augment13(d,B,P)
if(length(args)>1)D<-D[D$context_id%in%args[-1],]
gate9(nrow(D)>0,"M14_NO_CASE")
Z<-list();put<-function(n,x){Z[[n]][[length(Z[[n]])+1L]]<<-x}
for(i in seq_len(nrow(D))){
  ca<-D[i,];h<-graph13(d,A,ca,P$parameter_id,"none")
  # Common full-menu fully known-world oracle across every menu and partition.
  oracle<-setNames(vapply(seq_len(h$W),function(j){w<-numeric(h$W*length(MET11));w[j]<-1;price11(h,w,"full")$value},0.0),h$env)
  put("oracle",tag11(ca["context_id"],data.frame(environment=h$env,known_world_optimum=unname(oracle))))
  pools<-poolset14(ca,P)
  for(j in seq_len(nrow(pools))){
    q<-pools[j,];g<-if(q$group=="hidden")h else graph13(d,A,ca,sub("both_","",q$group),"none")
    pp<-cbind(ca["context_id"],q[c("group","menu")]);or<-unname(oracle[g$env])
    p<-seed11(g,q$menu)
    # A zero-distress policy exists at cash >= horizon: wait each period.
    # Price zero-distress and seed; the explicit verifier also checks base feasibility.
    gate9(min(apply(p$V[,2*g$W+seq_len(g$W),drop=FALSE],1,max))<=1e-10,"M14_ZERO_DISTRESS_SEED")
    put("pools",tag11(pp,data.frame(mandates=q$mandates,worlds=g$W,nodes=sum(vapply(g$N,nrow,1L)))))
    save<-function(s,cap,floor,obj){
      k<-cbind(pp,cap=cap,floor=floor,objective=obj)
      G<-s$G
      put("solutions",tag11(k,data.frame(lower=s$lower,upper=s$upper,gap=s$gap,employment=unname(G["E"]),distress=unname(-G["safe"]),utility=unname(G["U"]),regret=unname(-G["R"]))))
      put("certificates",tag11(k,data.frame(price=s$price,iterations=s$iterations,columns=s$columns)))
      put("dual",tag11(k,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)))
      put("support",tag11(k,data.frame(column=s$ids,lambda=s$lambda)))
      # Metrics reconstruct from support and are kept in column tables only.
    }
    for(a in seq_len(nrow(C))){
      cap<-C$cap[a];s<-phase14(p,spec14(g,cap,0,weight14(W,"employment"),or),or);save(s,cap,0,"employment")
      for(floor in F$floor){
        status<-decision14(s$lower,s$upper,floor)
        put("feasibility",tag11(cbind(pp,cap=cap,floor=floor),data.frame(status=status)))
        if(q$mandates&&C$mandates[a]&&status=="FEASIBLE_WITNESS"){
          objectives<-c("utility","regret")
          if(ca$panel=="central"&&q$group=="hidden"&&q$menu=="full"&&floor%in%c(0,.15))objectives<-c(objectives,"balanced")
          for(obj in objectives){
            r<-phase14(p,spec14(g,cap,floor,weight14(W,obj),or),or);save(r,cap,floor,obj)
          }
        }
      }
    }
    for(id in p$used){
      k<-cbind(pp,column=id);v<-p$V[match(id,rownames(p$V)),]
      put("columns",tag11(k,data.frame(environment=g$env,matrix11(v,g),p$F[[id]],check.names=FALSE)))
      put("rules",tag11(k,p$rules[[id]]))
    }
  }
  cat("solved",ca$context_id,"worlds",h$W,"pools",nrow(pools),"masters",LP13stats$calls,"rounds",LP13stats$rounds,"max active",LP13stats$max_active,"\n");flush.console()
}
T<-lapply(Z,bind9);dir.create(dest,recursive=TRUE,showWarnings=FALSE)
for(n in names(T))write.csv(T[[n]],file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M14",paste(names(T),vapply(T,nrow,1L),collapse="; "),"\n")
