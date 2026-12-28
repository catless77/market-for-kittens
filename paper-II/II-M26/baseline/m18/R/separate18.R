# Replay into a polynomial in the four fixed trajectory kernels. A pattern
# labels each period with one application event (or zero for a non-application).
# Products are taken inside each fixed trajectory and only then extremized.
terms18<-function(g,r){
 active<-seq_len(nrow(g$N[[1]]));pat<-matrix(0L,length(active),4);mass<-g$M[[1]];rw<-rep(0,length(active));completed<-0L
 for(t in 1:4){
  z<-g$G[[t]];n<-g$N[[t]];q<-r[r$t==t,];idx<-match(n$path[active],q$path);ac<-q$action[idx]
  for(i in which(is.na(idx))){
   av<-ACTION11[z$lookup[active[i],]>0];ac[i]<-FALL18[match(TRUE,FALL18%in%av)];completed<-completed+1L
  }
  chosen<-z$lookup[cbind(active,match(ac,ACTION11))];gate9(!anyNA(chosen)&&all(chosen>0),"M18_COMPLETION")
  e<-z$e[z$e$a%in%chosen,];parent<-z$a$node[e$a];pi<-match(parent,active);nextactive<-e$target
  p<-g$M[[t+1]][nextactive,,drop=FALSE]/g$M[[t]][parent,,drop=FALSE];p[!is.finite(p)]<-0
  pat<-pat[pi,,drop=FALSE];app<-which(z$a$action[e$a]%in%c("basic","evidence"))
  if(length(app)){
   pat[app,t]<-match(paste(n$skill[parent[app]],z$a$action[e$a[app]],sub("^[^:]+:","",e$label[app])),CATS18)
   gate9(!anyNA(pat),"M18_APPLICATION_LABEL");p[app,]<-1
  }
  mass<-mass[pi,,drop=FALSE]*p;rw<-rw[pi]+e$reward;active<-nextactive
 }
 F<-g$F[active,,drop=FALSE];list(pat=pat,mass=mass,E=F[,2],D=F[,3],U=rw+F[,1],completed=completed)
}
poly18<-function(g,rules,sup){
 x<-lapply(seq_len(nrow(sup)),function(j){
  q<-terms18(g,rules[rules$column==sup$column[j],]);q$mass<-q$mass*sup$lambda[j];q
 })
 pat<-do.call(rbind,lapply(x,`[[`,"pat"));key<-apply(pat,1,paste,collapse=":")
 m<-do.call(rbind,lapply(x,`[[`,"mass"));a<-function(metric)rowsum(m*unlist(lapply(x,`[[`,metric)),key,reorder=FALSE)
 list(pat=pat[match(unique(key),key),,drop=FALSE],mass=rowsum(m,key,reorder=FALSE),E=a("E"),D=a("D"),U=a("U"),completed=sum(vapply(x,`[[`,1L,"completed")))
}
separate18<-function(g,bank,rules,sup){
 poly<-poly18(g,rules,sup);group<-bank$groups;gate9(identical(names(group),KEY18(g$worlds$base_environment,g$worlds$path_id)),"M18_GROUP_ORDER")
 vals<-vector("list",length(group));out<-vector("list",length(group));ex<-c(E=Inf,D=-Inf,U=Inf);where<-matrix(NA_integer_,3,2,dimnames=list(names(ex),c("group","row")))
 for(i in seq_along(group)){
  b<-group[[i]];N<-nrow(b$seq);v<-matrix(0,N,4,dimnames=list(NULL,c("mass","E","D","U")))
  for(j in seq_len(nrow(poly$pat))){
   pp<-rep(1,N)
   for(t in which(poly$pat[j,]>0))pp<-pp*b$H[[t]][b$idx[,t],poly$pat[j,t]]
   v<-v+tcrossprod(pp,c(poly$mass[j,i],poly$E[j,i],poly$D[j,i],poly$U[j,i]))
  }
  err<-max(abs(v[,"mass"]-1));gate9(err<1e-10&&all(v[,c("E","D")]>=-1e-10&v[,c("E","D")]<=1+1e-10),"M18_SEPARATION_MASS")
  z<-c(E=min(v[,"E"]),D=max(v[,"D"]),U=min(v[,"U"]));ix<-c(which.min(v[,"E"]),which.max(v[,"D"]),which.min(v[,"U"]))
  for(j in 1:3)if(if(j==2)z[j]>ex[j] else z[j]<ex[j]){ex[j]<-z[j];where[j,]<-c(i,ix[j])}
  out[[i]]<-data.frame(base_environment=g$worlds$base_environment[i],path_id=g$worlds$path_id[i],trajectories=N,E=z["E"],D=z["D"],U=z["U"],mass_error=err,row.names=NULL)
  vals[[i]]<-v[,c("E","D","U"),drop=FALSE]
 }
 list(ex=ex,where=where,values=vals,groups=bind9(out),terms=nrow(poly$pat),completed=poly$completed)
}
# Exact correspondence between each materialized closure row and its sequence.
matchworld18<-function(w,bank){
 i<-match(KEY18(w$base_environment,w$path_id),names(bank$groups))
 seq<-as.integer(strsplit(sub("^.*:","",w$environment),"\\.")[[1]])
 gate9(!is.na(i)&&length(seq)==4&&!anyNA(seq),"M18_WORLD_KEY")
 ss<-bank$groups[[i]]$seq;j<-which(rowSums(ss==matrix(seq,nrow(ss),4,byrow=TRUE))==4)
 gate9(length(j)==1,"M18_WORLD_MEMBERSHIP");c(i,j)
}
