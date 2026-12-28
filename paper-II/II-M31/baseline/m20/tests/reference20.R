# Independent path: inherited M19 numeric-state DP, normalized history
# replay, and relational endpoint expansion. No production code imported.
source("baseline/m19/tests/reference19.R")
# M18 reference expansion generalized to J1 (132) as well as J3 (306108).
ref_bank20<-function(A,B){
 r<-A$reach;z<-merge(r[r$activated,],A$reach_states,by=c("graph_id","start"))
 f<-r[!r$activated,];f$end<-f$start;z<-rbind(z[,names(f)],f)
 group<-function(x)match(keys(x,c("base_environment","path_id")),keys(B$worlds,c("base_environment","path_id")))
 z$group<-group(z);check(!anyNA(z$group),"REF20_ENDPOINT_GROUP")
 seq<-z[z$t==1,c("group","end")];names(seq)[2]<-"s1"
 for(t in 1:4){
  if(t>1){x<-z[z$t==t,c("group","start","end")];names(x)<-c("group",paste0("s",t-1),paste0("s",t));seq<-merge(seq,x,by=c("group",paste0("s",t-1)),sort=FALSE)}
  check(!anyDuplicated(seq),"REF20_DUP_SEQUENCE")
  m<-A$marginal[A$marginal$t==t&A$marginal$skill=="L"&A$marginal$action=="basic",];m$group<-group(m)
  cnt<-aggregate(rep(1,nrow(seq)),seq[c("group",paste0("s",t))],sum);names(cnt)<-c("group","state","prefix_count")
  compare(cnt,m[c("group","state","prefix_count")],c("group","state"),"REF20 prefix count")
 }
 check(nrow(seq)==sum(A$trajectory_summary$exact_trajectories[A$trajectory_summary$scenario==B$worlds$scenario[1]])&&length(unique(seq$group))==nrow(B$worlds),"REF20_COMPLETE")
 seq<-seq[do.call(order,seq[c("group","s1","s2","s3","s4")]),c("group","s1","s2","s3","s4")];rownames(seq)<-NULL
 probs<-lapply(1:4,function(t){
  m<-A$marginal[A$marginal$t==t,];m$group<-group(m);k<-paste(seq$group,seq[[paste0("s",t)]])
  P<-list()
  for(skill in c("L","H"))for(ac in c("basic","evidence")){
   q<-m[m$skill==skill&m$action==ac,];idx<-match(k,paste(q$group,q$state));check(!anyNA(idx),"REF20_PROB_MATCH")
   for(event in c("hire","flag","reject"))P[[paste(skill,ac,event)]]<-q[[event]][idx]
  };P
 })
 list(seq=seq,P=probs,groups=split(seq_len(nrow(seq)),seq$group))
}
# Independently scatter dual row multipliers into metric weights,
# replay all active policies and price over the complete history tree.
ref_master20<-function(g,s,sup,rule,du,first,oracle){
 check(nrow(sup)>0&&!anyDuplicated(sup$column)&&all(sup$lambda>0)&&abs(sum(sup$lambda)-1)<1e-10,"REF20_SUPPORT")
 z<-lapply(sup$column,function(c)ref_replay15(g,rule[rule$column==c,],"flex"))
 v<-Reduce("+",Map(function(a,l)a$v*l,z,sup$lambda));m<-mat_ref(v,g$W)
 f<-Reduce("+",Map(function(a,l)a$first*l,z,sup$lambda))
 check(setequal(first$action,ACTIONS)&&near_ref(first$probability,as.numeric(f[1,match(paste0("first_",first$action),colnames(f))]),1e-9),"REF20_FIRST")
 G<-c(E=min(m[,"E"]),D=max(m[,"D"]),U=min(m[,"U"]),R=max(oracle-m[,"U"]))
 check(near_ref(as.numeric(s[c("restricted_E","restricted_D","restricted_U","restricted_R")]),G,1e-8)&&G["D"]<=s$cap+1e-8&&G["R"]<=s$regret_cap+1e-8,"REF20_RESTRICTED_PRIMAL")
 lo<-s$w*G["E"]+(1-s$w)*G["U"];check(near_ref(lo,s$restricted_lower,1e-8),"REF20_SCORE")
 W<-g$W;rows<-c("sum",paste0("cap:",g$env));rhs<-c(1,rep(s$cap,W))
 if(is.finite(s$regret_cap)){rows<-c(rows,paste0("regret_cap:",g$env));rhs<-c(rhs,s$regret_cap-oracle)}
 use<-c(E=s$w,U=1-s$w);use<-use[use>0];sh<-c(E=0,U=-20);shift<-sum(use*sh[names(use)])
 for(k in names(use)){rows<-c(rows,paste0(k,":",g$env));rhs<-c(rhs,rep(-sh[k],W))}
 check(nrow(du)==length(rows)&&!anyDuplicated(du$row)&&setequal(rows,du$row),"REF20_DUAL_ROWS")
 du<-du[match(rows,du$row),];y<-du$multiplier
 check(near_ref(du$rhs,rhs,1e-12)&&all(is.finite(y))&&all(y[-1]>=-1e-10),"REF20_DUAL_DOMAIN")
 w<-numeric(length(v));off<-1L
 w[2*W+seq_len(W)]<- -y[off+seq_len(W)];off<-off+W
 if(is.finite(s$regret_cap)){w[seq_len(W)]<-w[seq_len(W)]+y[off+seq_len(W)];off<-off+W}
 for(k in names(use)){
  j<-(match(k,MET)-1L)*W+seq_len(W);yy<-y[off+seq_len(W)];off<-off+W
  check(sum(yy)>=use[k]-1e-10,"REF20_DUAL_AUX")
  w[j]<-w[j]+yy
 }
 price<-ref_price15(g,w,"flex");ub<-sum(y*rhs)+shift
 check(near_ref(price,s$price,2e-8)&&y[1]+1e-8>=price&&near_ref(ub,s$restricted_upper,1e-8)&&ub-lo>=-1e-7&&ub-lo<=1.1e-7,"REF20_GLOBAL_PRICE")
 m
}
# Independently derive preference interpolation maximum analytically in
# slope-intercept form; test endpoint and interior break point.
ref_interval20<-function(l,r){
 a<-(r$upper-l$upper)/(r$w-l$w);b<-l$upper-a*l$w
 m1<-l$E-l$U;m2<-r$E-r$U
 x0<-if(abs(m1-m2)>1e-15)(r$U-l$U)/(m1-m2)else NA_real_
 x<-c(l$w,r$w);if(is.finite(x0)&&x0>l$w&&x0<r$w)x<-c(x,x0)
 # Gap is the minimum of two affine differences.
 y<-pmin((a-m1)*x+b-l$U,(a-m2)*x+b-r$U)
 i<-which.max(y);c(gap=max(0,y[i]),at=x[i],cross=x0)
}
