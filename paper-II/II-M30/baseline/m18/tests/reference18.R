# Independent replay: normalized M15/M16 reference history tree, relational
# joins over full endpoint paths, and forward probability propagation over each
# complete trajectory (no production polynomial, LP, or row separator).
source("baseline/m17/tests/reference17.R")
REFSC18<-"low_heavy_J3_B26"
ref_input18<-function(){
 n<-c("worlds","kernels","demand","reach","reach_states","layers","marginal","full_bounds")
 A<-setNames(lapply(n,function(k)readt("baseline/m17/expected",k)),n)
 for(k in c("worlds","kernels","demand","reach","layers","marginal"))A[[k]]<-A[[k]][A[[k]]$scenario==REFSC18,]
 W<-A$worlds[A$worlds$feedback_id=="frozen",];W$environment<-paste("outer",W$path_id,W$base_environment,sep=":");W$feedback_id<-"outer"
 M<-A$marginal;key<-c("base_environment","path_id");C<-aggregate(M[c("hire","flag","reject","retain")],M[c("scenario",key,"t","skill","action")],mean)
 C$environment<-paste("outer",C$path_id,C$base_environment,sep=":")
 list(A=A,B=list(worlds=W,kernels=C,demand=A$demand))
}
ref_bank18<-function(A,B){
 # Expand a relation one layer at a time; join on prior state, NOT on
 # independent marginal state labels. Record exact prefix multiplicities.
 r<-A$reach;z<-merge(r[r$activated,],A$reach_states,by=c("graph_id","start"))
 f<-r[!r$activated,];f$end<-f$start;z<-rbind(z[,names(f)],f)
 group<-function(x)match(paste(x$base_environment,x$path_id),paste(B$worlds$base_environment,B$worlds$path_id))
 z$group<-group(z);check(!anyNA(z$group),"REF18_ENDPOINT_GROUP")
 seq<-z[z$t==1,c("group","end")];names(seq)[2]<-"s1"
 for(t in 1:4){
  if(t>1){
   x<-z[z$t==t,c("group","start","end")];names(x)<-c("group",paste0("s",t-1),paste0("s",t))
   seq<-merge(seq,x,by=c("group",paste0("s",t-1)),sort=FALSE)
  }
  check(!anyDuplicated(seq),"REF18_DUP_SEQUENCE")
  m<-A$marginal[A$marginal$t==t&A$marginal$skill=="L"&A$marginal$action=="basic",];m$group<-group(m)
  cnt<-aggregate(rep(1,nrow(seq)),seq[c("group",paste0("s",t))],sum);names(cnt)<-c("group","state","prefix_count")
  compare(cnt,m[c("group","state","prefix_count")],c("group","state"),"REF18 prefix count")
 }
 check(nrow(seq)==306108&&length(unique(seq$group))==360,"REF18_COMPLETE")
 seq<-seq[do.call(order,seq[c("group","s1","s2","s3","s4")]),c("group","s1","s2","s3","s4")]
 rownames(seq)<-NULL
 probs<-vector("list",4)
 for(t in 1:4){
  m<-A$marginal[A$marginal$t==t,];m$group<-group(m)
  k<-paste(seq$group,seq[[paste0("s",t)]])
  P<-list()
  for(skill in c("L","H"))for(ac in c("basic","evidence")){
   q<-m[m$skill==skill&m$action==ac,];idx<-match(k,paste(q$group,q$state))
   check(!anyNA(idx),"REF18_PROB_MATCH")
   for(event in c("hire","flag","reject"))P[[paste(skill,ac,event)]]<-q[[event]][idx]
  }
  probs[[t]]<-P
 }
 list(seq=seq,P=probs,groups=split(seq_len(nrow(seq)),seq$group))
}
ref_full18<-function(g,b,rules,sup){
 n<-nrow(b$seq);v<-matrix(0,n,4,dimnames=list(NULL,c("mass","E","D","U")))
 # Forward recursion: a distinct vector of trajectory masses is advanced
 # along each reached public history. Works also when kernels contain zeros.
 for(j in seq_len(nrow(sup))){
  r<-rules[rules$column==sup$column[j],];F<-g$F
  visit<-function(t,node,mass,reward){
   if(t==5){
    v<<-v+tcrossprod(mass,c(1,F[node,2],F[node,3],reward+F[node,1]));return(invisible(NULL))
   }
   z<-g$G[[t]];path<-g$paths[[t]][node];a<-r$action[match(path,r$path)]
   if(is.na(a)){
    available<-z$action[z$node==node];a<-intersect(c("stop","work","outside","distress","default","wait"),available)[1]
   }
   ai<-which(z$node==node&z$action==a);check(length(ai)==1,"REF18_COMPLETION")
   for(e in which(z$aidx==ai)){
    p<-if(a%in%c("basic","evidence")){
     label<-sub("^.*:","",g$paths[[t+1]][e]);b$P[[t]][[paste(skill_ref[g$S[[t]][node,2]],a,label)]]
    }else z$P[e,b$seq$group]
    check(length(p)==n,"REF18_EVENT")
    m<-mass*p;if(any(m>0))visit(t+1,e,m,reward+z$rew[e])
   }
  }
  visit(1,1,rep(sup$lambda[j],n),0)
 }
 check(max(abs(v[,"mass"]-1))<1e-10,"REF18_FORWARD_MASS")
 v
}
ref_add18<-function(A,B,sep){
 w<-B$worlds[B$worlds$base_environment==sep$base_environment&B$worlds$path_id==sep$path_id,]
 check(nrow(w)==1,"REF18_ADDED_WORLD")
 w$environment<-sep$environment;w$feedback_id<-"closure"
 k<-A$marginal[A$marginal$base_environment==w$base_environment&A$marginal$path_id==w$path_id,]
 k<-k[k$state==as.integer(sep[paste0("s",1:4)])[k$t],]
 x<-A$demand[A$demand$path_id==w$path_id,];k$vacancies<-x$vacancies[match(k$t,x$t)];k$environment<-w$environment
 check(nrow(k)==16,"REF18_ADDED_KERNEL")
 list(worlds=w[,names(A$worlds)],kernels=k[,names(A$kernels)])
}
# Independent sparse-row dual and normalized tree pricing. No realization
# oracle required, since neither regret nor oracle comparisons are claimed.
ref_certificate18<-function(g,s,sup,rule,du,first){
 check(nrow(sup)>0&&!anyDuplicated(sup$column)&&all(sup$lambda>0)&&abs(sum(sup$lambda)-1)<1e-10,"REF18_SUPPORT")
 z<-lapply(sup$column,function(c)ref_replay15(g,rule[rule$column==c,],"flex"))
 v<-Reduce("+",Map(function(a,l)a$v*l,z,sup$lambda));m<-mat_ref(v,g$W)
 f<-Reduce("+",Map(function(a,l)a$first*l,z,sup$lambda))
 check(setequal(first$action,ACTIONS)&&near_ref(first$probability,as.numeric(f[1,match(paste0("first_",first$action),colnames(f))]),1e-9),"REF18_FIRST")
 G<-c(E=min(m[,"E"]),D=max(m[,"D"]),U=min(m[,"U"]));check(near_ref(as.numeric(s[c("restricted_E","restricted_D","restricted_U")]),G,1e-8)&&G["D"]<=s$cap+1e-8&&G["E"]>=s$floor-1e-8,"REF18_PRIMAL")
 utility<-s$objective=="mandate";lo<-if(utility)G["U"]else G["E"];shift<-if(utility)-20 else 0
 check(near_ref(lo,s$restricted_lower,1e-8),"REF18_VALUE")
 rows<-c("sum",unlist(lapply(c("cap","floor","target"),function(k)paste(k,g$env,sep=":"))))
 check(nrow(du)==length(rows)&&!anyDuplicated(du$row)&&setequal(rows,du$row),"REF18_DUAL_ROWS")
 du<-du[match(rows,du$row),];y<-du$multiplier;b<-c(1,rep(s$cap,g$W),rep(-s$floor,g$W),rep(-shift,g$W))
 check(near_ref(du$rhs,b,1e-12)&&all(is.finite(y))&&all(y[-1]>=-1e-10)&&sum(tail(y,g$W))>=1-1e-10,"REF18_DUAL_DOMAIN")
 w<-numeric(length(v))
 for(i in seq_len(g$W)){
  w[2*g$W+i]<- -y[1+i]
  w[g$W+i]<-y[1+g$W+i]
  k<-if(utility)i else g$W+i;w[k]<-w[k]+y[1+2*g$W+i]
 }
 price<-ref_price15(g,w,"flex");ub<-sum(y*b)+shift
 check(near_ref(price,s$price,2e-8)&&y[1]+1e-8>=price&&near_ref(ub,s$restricted_upper,1e-8)&&ub-lo>=-1e-7&&ub-lo<=1.1e-7,"REF18_GLOBAL_PRICE")
 m
}
