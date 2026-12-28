source("baseline/m28/R/design28.R")
NODE29<-15L
PRICE29<-60L
REPLAY29<-2L
MARGIN29<-1e-6
budget29<-function()data.frame(node_budget=NODE29,price_budget=PRICE29,new_search_replays_per_preference=REPLAY29,close_tolerance=TOL24,material_margin=MARGIN29)
# A mask is a named list of allowable actions at public histories. Unreached
# histories may be assigned arbitrarily and therefore belong to both children.
available29<-function(g,path){
 t<-length(strsplit(path,"/",fixed=TRUE)[[1]])
 gate9(t<=g$H,"M29_MASK_TIME");i<-match(path,g$N[[t]]$path)
 gate9(!is.na(i),"M29_MASK_PATH");ACTION11[g$G[[t]]$lookup[i,]>0]
}
splitmask29<-function(g,mask,path,act,side){
 avail<-if(path%in%names(mask))mask[[path]]else available29(g,path)
 gate9(act%in%avail&&length(avail)>1&&side%in%c("FIX","EXCLUDE"),"M29_BRANCH_PARTITION")
 mask[[path]]<-if(side=="FIX")act else setdiff(avail,act);mask
}
compatible29<-function(r,mask){
 for(path in names(mask)){j<-match(path,r$path);if(!is.na(j)&&!r$action[j]%in%mask[[path]])return(FALSE)}
 TRUE
}
price29<-function(g,w,mask){
 gate9(length(w)==g$W*length(MET11)&&all(is.finite(w)),"M29_PRICE_DOMAIN")
 v<-numeric(nrow(g$F));L<-g$M[[g$H+1]]
 for(k in seq_along(MET11)){ix<-which(w[(k-1)*g$W+seq_len(g$W)]!=0);if(length(ix))v<-v+g$F[,k]*as.vector(L[,ix,drop=FALSE]%*%w[(k-1)*g$W+ix])}
 choice<-vector("list",g$H)
 for(t in g$H:1){
  z<-g$G[[t]];ixu<-which(w[seq_len(g$W)]!=0)
  s<-(if(length(ixu))as.vector(z$im[,ixu,drop=FALSE]%*%w[ixu])else rep(0,nrow(z$a)))+as.vector(rowsum(v[z$e$target],z$e$a,reorder=TRUE))
  if(length(mask)){
   for(path in names(mask)){
    i<-match(path,g$N[[t]]$path)
    if(!is.na(i)){bad<-which(z$a$node==i&!z$a$action%in%mask[[path]]);s[bad]<- -Inf}
   }
  }
  x<-matrix(c(-Inf,s)[z$lookup+1L],nrow(z$lookup),ncol(z$lookup));i<-max.col(x,ties.method="first");j<-z$lookup[cbind(seq_len(nrow(x)),i)]
  gate9(all(j>0)&&all(is.finite(s[j])),"M29_PRICE_ACTION");v<-s[j];choice[[t]]<-j
 }
 list(value=sum(v),choice=choice)
}
policybank29<-function(g){
 p<-new.env(parent=emptyenv());p$g<-g;p$V<-matrix(numeric(),0,g$W*length(MET11));p$rules<-list();p$sig<-character();p$source<-character();p$G<-list();p
}
sig29<-function(r){i<-order(r$t,r$path);paste(paste(r$t[i],r$path[i],r$action[i],sep="="),collapse="|")}
register29<-function(p,z,source){
 key<-sig29(z$rules);i<-match(key,p$sig)
 if(!is.na(i)){gate9(near9(z$v,p$V[i,],1e-9),"M29_RULE_DUP_VALUE");return(rownames(p$V)[i])}
 id<-sprintf("k%04d",nrow(p$V)+1L)
 p$V<-rbind(p$V,z$v);rownames(p$V)<-sprintf("k%04d",seq_len(nrow(p$V)));p$rules[[id]]<-z$rules;p$sig<-c(p$sig,key);p$source<-c(p$source,source);p$G[[id]]<-bounds27(matrix11(z$v,p$g));id
}
rule29<-function(g,r){
 ch<-lapply(seq_len(g$H),function(t){
   n<-g$N[[t]];z<-g$G[[t]];q<-r[r$t==t,];idx<-match(q$path,n$path);j<-match(q$action,ACTION11)
   gate9(!anyNA(idx)&&!anyNA(j)&&all(z$lookup[cbind(idx,j)]>0),"M29_WARM_RULE")
   v<-rep(NA_integer_,nrow(n));v[idx]<-z$lookup[cbind(idx,j)];v
 })
 q<-eval11(g,ch,"flex");gate9(sig29(q$rules)==sig29(r),"M29_WARM_REPLAY");q
}
newprice29<-function(p,w,mask,source){
 q<-price29(p$g,w,mask);z<-eval11(p$g,q$choice,"flex")
 gate9(compatible29(z$rules,mask)&&near9(sum(w*z$v),q$value,1e-8),"M29_PRICE_REPLAY")
 list(id=register29(p,z,source),value=q$value)
}
uniquevals29<-function(p,ids){
 out<-character()
 for(i in ids)if(!length(out)||!any(rowSums(abs(sweep(p$V[out,,drop=FALSE],2,p$V[i,],"-"))>1e-12)==0))out<-c(out,i)
 out
}
# Bounded column generation, retaining a valid dual if pricing is not closed.
# If actual risk cap has no known feasible seed, safely relax cap to one.
phase29<-function(p,b,mask,cap,source){
 ids<-names(p$rules)[vapply(p$rules,compatible29,TRUE,mask=mask)]
 if(!length(ids)){newprice29(p,numeric(ncol(p$V)),mask,source);ids<-names(p$rules)[vapply(p$rules,compatible29,TRUE,mask=mask)]}
 ids<-uniquevals29(p,ids);gate9(length(ids)>0,"M29_SEED_EMPTY")
 actual<-if(any(vapply(p$G[ids],function(g)g["D"]<=cap-1e-10,TRUE)))cap else 1
 s<-spec28(p$g,b,actual)
 for(it in seq_len(PRICE29)){
  n<-length(ids);V<-p$V[ids,,drop=FALSE];A<-t(V[,s$index,drop=FALSE])*s$sgn;A[1,]<-1
  z<-lp28(cbind(A,s$aux),s$b,c(rep(0,n),s$obj),s);gate9(z$status=="OPTIMAL","M29_MASTER")
  y<-z$y;y[-1]<-pmax(0,y[-1]);ix<-which(startsWith(s$rows,"pref:"))
  gap<-1-sum(y[ix]);if(gap>0)y[ix[1]]<-y[ix[1]]+gap
  for(j in seq_along(min27)){ii<-which(s$aux[,j]>0);gap<-sum(-s$aux[ix,j]*y[ix])-sum(y[ii]);if(gap>0)y[ii[1]]<-y[ii[1]]+gap}
  ww<-dualw15(s,y,ncol(p$V));q<-newprice29(p,ww,mask,source);y[1]<-q$value+1e-9*(1+abs(q$value))
  upper<-sum(y*s$b);lam<-z$x[seq_len(n)];v<-as.numeric(crossprod(lam,V));G<-bounds27(matrix11(v,p$g));lower<-K28-max(loss28(G,b)$lower);gap<-upper-lower
  gate9(abs(lower-z$value)<=1e-7&&abs(sum(lam)-1)<1e-8&&min(lam)>=-1e-10&&G["D"]<=actual+EPS20&&gap>=-TOL11,"M29_PRIMAL")
  dup<-q$id%in%ids||any(rowSums(abs(sweep(V,2,p$V[q$id,],"-"))>1e-12)==0)
  if(gap<=TOL11||dup||it==PRICE29){
   ix<-which(lam>1e-12)
   return(list(primal=lower,dual=upper,gap=gap,price=q$value,y=y,lambda=lam[ix],ids=ids[ix],it=it,spec=s,G=G,phase=if(gap<=TOL11)"CLOSED"else if(dup)"DUPLICATE_BOUND"else"PRICE_LIMIT_BOUND"))
  }
  ids<-c(ids,q$id)
 }
 stop("M29_PRICE_LIMIT",call.=FALSE)
}
branch29<-function(p,s){
 rows<-bind9(lapply(seq_along(s$ids),function(i){r<-p$rules[[s$ids[i]]];data.frame(t=r$t,path=r$path,action=r$action,weight=s$lambda[i])}))
 j<-order(rows$t,rows$path);rows<-rows[j,];paths<-unique(rows$path)
 for(path in paths){z<-rows[rows$path==path,];a<-sort(unique(z$action));if(length(a)>1){mass<-vapply(a,function(k)sum(z$weight[z$action==k]),0.0);return(c(path=path,action=a[which.max(mass)]))}}
 NULL
}
newnode29<-function(i,pid,depth,path,act,side,mask,lb){
 list(node_id=sprintf("n%03d",i),parent_id=pid,depth=depth,restriction_path=path,restriction_action=act,side=side,inherited_lower=lb,processed_order=0L,status="OPEN_BUDGET",cap=NA_real_,payoff_primal=NA_real_,payoff_upper=NA_real_,price=NA_real_,pricing_gap=NA_real_,iterations=0L,phase_status="UNSOLVED",lower=lb,split_path="",split_action="",mask=mask)
}
search29<-function(p,b,cap,mixedlower,query){
 nodes<-list(newnode29(1L,"",0L,"","","ROOT",list(),mixedlower));sup<-dual<-list()
 for(it in seq_len(NODE29)){
  open<-which(vapply(nodes,function(n)n$status=="OPEN_BUDGET",TRUE));if(!length(open))break
  j<-open[which.min(vapply(nodes[open],function(n)n$inherited_lower,0.0))];n<-nodes[[j]]
  n$processed_order<-it
  s<-tryCatch(phase29(p,b,n$mask,cap,paste(query,n$node_id,sep=":")),error=function(e){
   msg<-conditionMessage(e)
   # Do not silently downgrade semantic failures. Only known numerical LP
   # failures retain an inherited bound, with explicit unclosed disposition.
   if(!grepl("singular|M06_SIMPLEX_(PRIMAL|UNBOUNDED|ITERATION)|M27_RETRY_|M28_LP_(RELAXATION|CERTIFICATE|ROW_LIMIT)",msg))stop(e)
   cat("M29_NUMERIC_OPEN",query,n$node_id,msg,"\n");flush.console();NULL
  })
  if(is.null(s)){n$status<-"NUMERIC_OPEN";n$phase_status<-"NUMERIC_OPEN";nodes[[j]]<-n;next}
  n$cap<-s$spec$cap;n$payoff_primal<-s$primal;n$payoff_upper<-s$dual;n$price<-s$price;n$pricing_gap<-s$gap;n$iterations<-s$it;n$phase_status<-s$phase;n$lower<-max(n$inherited_lower,0,K28-s$dual)
  sup[[length(sup)+1L]]<-data.frame(node_id=n$node_id,policy_id=s$ids,lambda=s$lambda)
  dual[[length(dual)+1L]]<-data.frame(node_id=n$node_id,row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)
  a<-branch29(p,s)
  if(is.null(a)){n$status<-"INTEGRAL_RELAXATION"}else{
   n$status<-"BRANCHED";n$split_path<-unname(a["path"]);n$split_action<-unname(a["action"])
   for(side in c("FIX","EXCLUDE"))nodes[[length(nodes)+1L]]<-newnode29(length(nodes)+1L,n$node_id,n$depth+1L,n$split_path,n$split_action,side,splitmask29(p$g,n$mask,n$split_path,n$split_action,side),n$lower)
  }
  nodes[[j]]<-n
 }
 n<-bind9(lapply(nodes,function(z)as.data.frame(z[setdiff(names(z),"mask")],stringsAsFactors=FALSE)))
 leaves<-n[n$status!="BRANCHED",];gate9(nrow(leaves)>0,"M29_LEAVES")
 list(nodes=n,support=bind9(sup),dual=bind9(dual),lower=min(leaves$lower))
}
