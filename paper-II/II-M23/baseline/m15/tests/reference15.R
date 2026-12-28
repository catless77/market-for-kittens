# Inherit independent M13 normalized-reference tree and forward-prefix queue.
source("baseline/m13/tests/reference.R")
MET<-c(MET,"apply1","apply2","apply3","apply4","never_apply","bridge_ever","train_before","build_before")
ACTIONS<-c(ACTIONS,"bridge")
MENUS15_REF<-c("legacy","flex","enter_now","prepare_first","bridge_first","wait_first","exit_first","no_exit")
PATHS15_REF<-c("flat","early","late_deep","middle","pulse")
OBJ15_REF<-data.frame(objective=c("employment_zero","employment_ten","utility","regret","mandate"),target=c("employment","employment","utility","regret","utility"),cap=c(0,.1,1,1,.1),floor=c(0,0,0,0,.15))
PK15<-c("context_id","information","group","menu");SK15<-c(PK15,"objective","cap","floor")
ref_design15<-function(){
  A<-ref_design13();D<-readt("config","timing");paths<-readt("config","paths")
  sc<-c("low_heavy_J1_B20","high_heavy_J2_B26","low_heavy_J3_B26")
  p<-bnd(c(lapply(c(2,4,6),function(k)data.frame(panel="base",scenario=sc,cash=k,bridge_net=1,bridge_reward=.12)),list(data.frame(panel="weak_bridge",scenario=sc,cash=2,bridge_net=0,bridge_reward=.03))))
  p<-cbind(context_id=sprintf("k%03d",seq_len(nrow(p))),p,H=4,outside_reward=.18,train_tokens=2)
  compare(D,p,"context_id","M15 public design")
  q<-data.frame(path_id=PATHS15_REF,rbind(c(0,0,0,0),c(0,-1,-1,-1),c(0,0,0,-2),c(0,0,-1,-1),c(0,-1,0,-1)));names(q)[-1]<-paste0("t",1:4)
  compare(paths,q,"path_id","M15 path design")
  list(D=D,P=A$P,paths=paths,old=A$D)
}
ref_bank15<-function(d,B,P,paths,scenarios){
  demand<-W<-K<-list();pool<-ref_bpool(max(d$sc$vacancies))
  for(sc in scenarios){
    s<-d$sc[d$sc$scenario==sc,];a<-B$base$worlds[B$base$worlds$scenario==sc,]
    J<-lapply(seq_len(nrow(paths)),function(i)pmax(0,s$vacancies+as.numeric(paths[i,-1])))
    names(J)<-paths$path_id
    demand[[length(demand)+1]]<-bnd(lapply(names(J),function(k)data.frame(scenario=sc,path_id=k,t=1:4,vacancies=J[[k]],budget=s$budget)))
    for(k in seq_len(nrow(P))){
      p<-P[k,]
      for(i in seq_len(nrow(a))){
        w<-a[i,];t<-ref_t11(d,d$worlds[d$worlds$world==w$source_world,],d$regimes[d$regimes$regime==w$source_regime,])
        original<-t$pass;t$pass<-p$pass_scale*original;t$flag<-t$flag+(original-t$pass)/4
        check(all(t$pass>=0&t$flag>=0&t$pass+t$flag<=1+tol),"M15_REF_SCREEN")
        r<-as.numeric(w[paste0("r_",C)]);q<-pool(t);base<-paste(p$parameter_id,w$environment,sep=":")
        W[[length(W)+1]]<-data.frame(scenario=sc,environment=paste(paths$path_id,base,sep=":"),base_environment=base,path_id=paths$path_id,parameter_id=p$parameter_id,train_success=p$train_success,pass_scale=p$pass_scale,source_environment=w$environment)
        for(v in sort(unique(unlist(J))))for(j in which(C%in%c("L_basic","L_evidence","H_basic","H_evidence"))){
          n<-r;n[j]<-n[j]+1;z<-s;z$vacancies<-v;y<-ref_queue11(n,z,t,d$payoff,q);u<-match(C[j],A)
          h<-y$H[u]/n[j];f<-y$F[u]/n[j]
          K[[length(K)+1]]<-data.frame(scenario=sc,base_environment=base,vacancies=v,skill=substr(C[j],1,1),action=act[u],hire=h,flag=f,reject=1-h-f,retain=t$retain[u],screen=y$S[u]/n[j],slots=y$slots,applications=y$applications,intake=y$intake)
        }
      }
    }
  };list(demand=bnd(demand),worlds=bnd(W),kernels=bnd(K))
}
ref_context15<-function(d,A,ca,path_ids){
  sc<-ca$scenario;w<-A$worlds[A$worlds$scenario==sc&A$worlds$path_id%in%path_ids,];K<-A$kernels[A$kernels$scenario==sc,];a<-readt("baseline/m11/config","dynamics")
  d$dyn<-as.list(a);for(k in c("H","outside_reward","train_tokens","bridge_net","bridge_reward"))d$dyn[[k]]<-ca[[k]];d$dyn$train_success<-w$train_success
  z<-A$demand[A$demand$scenario==sc,];J<-matrix(z$vacancies[match(paste(rep(w$path_id,4),rep(1:4,each=nrow(w))),paste(z$path_id,z$t))],nrow(w),4)
  # Cache independently reconstructed vectors once per period/category.
  lookup<-list()
  for(t in 1:4)for(skill in 1:2)for(ac in c("basic","evidence")){
    x<-K[K$skill==skill_ref[skill]&K$action==ac,];m<-match(paste(w$base_environment,J[,t]),paste(x$base_environment,x$vacancies))
    for(col in c("hire","flag","reject","retain"))lookup[[paste(t,skill,ac,col)]]<-x[[col]][m]
  }
  q<-function(skill,ac,col,t)lookup[[paste(t,skill,ac,col)]]
  list(d=d,w=w,J=J,q=q,W=nrow(w),env=w$environment)
}
# Separate terminal timing reduction: test each period's literal action
# and first-entry indicator from complete paths, rather than production's
# vector of actions and first-index expression.
ref_extra15<-function(path){
  z<-strsplit(path,"/",fixed=TRUE)[[1]][-1];ap<-logical(4);first<-0L;pretrain<-prebuild<-bridge<-FALSE
  for(t in 1:4){
    action<-strsplit(z[t],":",fixed=TRUE)[[1]][1]
    if(action=="bridge")bridge<-TRUE
    if(first==0L&&action%in%c("basic","evidence")){first<-t;ap[t]<-TRUE}
    if(first==0L){if(action=="train")pretrain<-TRUE;if(action=="build")prebuild<-TRUE}
  }
  as.numeric(c(ap,first==0,bridge,first>0&&pretrain,first>0&&prebuild))
}
ref_graph15<-function(d,A,ca,path_ids,mode){
  C<-ref_context15(d,A,ca,path_ids);d<-C$d;W<-C$W;H<-d$dyn$H
  root<-matrix(1,1,W);S<-list(matrix(c(1,1,0,ca$cash,0,0,0),1,7));B<-list(root/W);Paths<-list("root");G<-list()
  for(t in seq_len(H)){
    s<-S[[t]];bel<-B[[t]];paths<-Paths[[t]];cs<-bp<-rp<-paths1<-ix<-ai<-pr<-re<-orig<-ac<-list();count<-0L
    Q<-list(W=W,q=function(skill,ac,col)C$q(skill,ac,col,t))
    for(i in seq_len(nrow(s))){
      e<-ref_events(s[i,],d,Q,"none")
      if(s[i,1]==1&&s[i,4]>=1){
        n<-s[i,];n[4]<-n[4]+ca$bridge_net;e$bridge<-list(list(label="bridge",p=rep(1,W),r=ca$bridge_reward,s=n))
      }
      for(a in names(e)){
        count<-count+1L;orig[[count]]<-i;ac[[count]]<-a
        for(j in e[[a]]){
          # Construct observable next history by independently splitting
          # outcome probability on the contemporaneous vacancy label.
          obs<-if(mode=="current"&&t<H)sort(unique(C$J[,t+1]))else NA_integer_
          for(o in obs){
            p<-j$p;if(!is.na(o))p[C$J[,t+1]!=o]<-0
            q<-sum(bel[i,]*p);if(q==0)next
            k<-length(cs)+1L;cs[[k]]<-j$s;bp[[k]]<-bel[i,]*p/q;rp[[k]]<-p
            paths1[[k]]<-paste(paths[i],paste0(a,":",j$label,if(!is.na(o))paste0("@J",o)else""),sep="/");ix[[k]]<-i;ai[[k]]<-count;pr[[k]]<-q;re[[k]]<-d$dyn$discount^(t-1)*j$r
          }
        }
      }
    }
    S[[t+1]]<-do.call(rbind,cs);B[[t+1]]<-do.call(rbind,bp);Paths[[t+1]]<-unlist(paths1,use.names=FALSE)
    p<-unlist(pr);aidx<-unlist(ai);rew<-unlist(re);node<-unlist(orig);act<-unlist(ac)
    check(!anyDuplicated(Paths[[t+1]])&&all(abs(as.vector(rowsum(p,aidx))-1)<1e-10),"M15_REF_TREE_MASS")
    im<-rowsum(B[[t+1]]*(W*p*rew),aidx);lookup<-matrix(0L,nrow(s),length(ACTIONS));lookup[cbind(node,match(act,ACTIONS))]<-seq_along(act)
    G[[t]]<-list(node=node,action=act,aidx=aidx,origin=unlist(ix),pred=p,rew=rew,P=do.call(rbind,rp),im=im,lookup=lookup)
  }
  F<-t(vapply(seq_len(nrow(S[[H+1]])),function(i)c(ref_reward(S[[H+1]][i,],d),ref_extra15(Paths[[H+1]][i])),numeric(length(MET))))
  # Keep the reference posterior matrix and terminal features separately.
  # Pricing multiplies only nonzero metric weights, independent of production's
  # pre-expanded raw-likelihood terminal matrix.
  list(S=S,B=B,paths=Paths,G=G,F=F,root=root,H=H,W=W,env=C$env,mode=mode,worlds=C$w)
}
allowed_ref15<-function(ac,menu,t){
  if(menu=="legacy")return(ac!="bridge")
  if(menu=="no_exit")return(ac!="stop")
  if(t==1&&menu!="flex")return(ac%in%switch(menu,enter_now="basic",prepare_first=c("train","build"),bridge_first="bridge",wait_first="wait",exit_first="stop"))
  rep(TRUE,length(ac))
}
ref_price15<-function(g,w,menu){
  W<-g$W;v<-numeric(nrow(g$F));B<-g$B[[g$H+1]]
  dot<-function(M,w){i<-which(w!=0);if(!length(i))return(rep(0,nrow(M)));as.vector(M[,i,drop=FALSE]%*%w[i])}
  for(j in seq_len(ncol(g$F)))v<-v+W*g$F[,j]*dot(B,w[(j-1)*W+seq_len(W)])
  for(t in g$H:1){
    z<-g$G[[t]];c<-dot(z$im,w[seq_len(W)])+as.vector(rowsum(v*z$pred,z$aidx))
    c[!allowed_ref15(z$action,menu,t)]<- -Inf;X<-matrix(c(-Inf,c)[z$lookup+1],nrow(z$lookup),ncol(z$lookup))
    v<-Reduce(pmax,lapply(seq_len(ncol(X)),function(i)X[,i]))
    check(all(is.finite(v)),"M15_REF_PRICE")
  };sum(v*rowMeans(g$root))
}
ref_replay15<-function(g,r,menu,transfer=FALSE){
  W<-g$W;mass<-g$root;U<-numeric(W);first<-matrix(0,W,length(ACTIONS),dimnames=list(NULL,paste0("first_",ACTIONS)))
  check(!anyDuplicated(keys(r,c("t","path"))),"M15_REF_RULE_DUP")
  for(t in seq_len(g$H)){
    z<-g$G[[t]];n<-g$S[[t]];path<-g$paths[[t]];ix<-which(rowSums(mass)>0);q<-r[r$t==t,]
    if(transfer&&!setequal(path[ix],q$path))return(NULL)
    check(setequal(path[ix],q$path),"M15_REF_RULE_COVERAGE")
    q<-q[match(path[ix],q$path),];s<-n[ix,,drop=FALSE]
    check(identical(q$status,status_ref[s[,1]])&&identical(q$skill,skill_ref[s[,2]])&&all(as.matrix(q[c("ready","node_cash","ever","used","probed")])==s[,3:7,drop=FALSE]),"M15_REF_RULE_STATE")
    check(all(q$action%in%ACTIONS)&&all(allowed_ref15(q$action,menu,t)),"M15_REF_RULE_ACTION")
    a<-z$lookup[cbind(ix,match(q$action,ACTIONS))];check(all(a>0),"M15_REF_RULE_AVAILABLE")
    if(t==1)for(i in seq_along(ix))first[,paste0("first_",q$action[i])]<-first[,paste0("first_",q$action[i])]+mass[ix[i],]
    j<-which(z$aidx%in%a);L<-mass[z$origin[j],,drop=FALSE]*z$P[j,,drop=FALSE];U<-U+colSums(L*z$rew[j])
    mass<-matrix(0,nrow(g$S[[t+1]]),W);mass[j,]<-L
  }
  check(all(abs(colSums(mass)-1)<1e-10)&&all(abs(rowSums(first)-1)<1e-10),"M15_REF_POLICY_MASS")
  v<-c(U+colSums(mass*g$F[,1]),unlist(lapply(2:ncol(g$F),function(j)colSums(mass*g$F[,j])),use.names=FALSE))
  m<-mat_ref(v,W);check(all(m[,-1]>=-1e-10&m[,-1]<=1+1e-10)&&all(abs(rowSums(m[,c("apply1","apply2","apply3","apply4","never_apply")])-1)<1e-9),"M15_REF_TIMING_MASS")
  list(v=v,first=first)
}
ref_metrics15<-function(g,v,oracle){
  m<-mat_ref(v,g$W);out<-list()
  for(k in unique(g$worlds$path_id)){
    i<-which(g$worlds$path_id==k);x<-m[i,,drop=FALSE]
    a<-data.frame(path_id=k,employment=min(x[,"E"]),distress=max(x[,"D"]),utility=min(x[,"U"]),regret=max(oracle[i]-x[,"U"]))
    for(j in c("apply1","apply2","apply3","apply4","never_apply","bridge_ever","train_before","build_before","O","H","V")){a[[paste0("min_",j)]]<-min(x[,j]);a[[paste0("max_",j)]]<-max(x[,j])}
    out[[length(out)+1]]<-a
  };bnd(out)
}
ref_guarantees15<-function(m,oracle)c(employment=min(m[,"E"]),distress=max(m[,"D"]),utility=min(m[,"U"]),regret=max(oracle-m[,"U"]))
# Reconstruct each inequality row individually and evaluate global dual by
# direct scatter, independent of production's vectorized row descriptors.
ref_phase15<-function(g,menu,oracle,s,c,du,sup,V,F){
  o<-OBJ15_REF[OBJ15_REF$objective==s$objective,];check(nrow(s)==1&&nrow(c)==1&&nrow(o)==1&&s$cap==o$cap&&s$floor==o$floor&&s$status=="OPTIMAL_CERTIFIED"&&all(is.finite(unlist(s[c("lower","upper","gap","employment","distress","utility","regret")])))&&c$iterations>=1&&c$iterations<=200&&c$columns>=1,"M15_REF_CERT")
  check(nrow(sup)>0&&!anyDuplicated(sup$column)&&all(sup$column%in%rownames(V))&&all(is.finite(sup$lambda)&sup$lambda>0)&&abs(sum(sup$lambda)-1)<1e-9,"M15_REF_SUPPORT")
  v<-colSums(V[sup$column,,drop=FALSE]*sup$lambda);m<-mat_ref(v,g$W);f<-Reduce("+",Map(function(x,l)x*l,F[sup$column],sup$lambda))
  G<-ref_guarantees15(m,oracle);check(all(abs(rowSums(f)-1)<1e-8)&&all(m[,"U"]<=oracle+TOL)&&near_ref(as.numeric(s[names(G)]),G,1e-8)&&G["employment"]>=o$floor-1e-8&&G["distress"]<=o$cap+1e-8,"M15_REF_METRICS")
  lo<-unname(switch(o$target,employment=G["employment"],utility=G["utility"],regret=-G["regret"]));shift<-switch(o$target,employment=0,utility=-20,regret=-40)
  check(near_ref(s$lower,lo,1e-8),"M15_REF_PRIMAL")
  rows<-c("sum",unlist(lapply(c("cap","floor","target"),function(k)paste(k,g$env,sep=":"))))
  check(nrow(du)==length(rows)&&!anyDuplicated(du$row)&&setequal(du$row,rows),"M15_REF_DUAL_ROWS")
  du<-du[match(rows,du$row),];y<-du$multiplier;w<-numeric(length(v));rhs<-1;z<-lo-shift;check(z>=-1e-9&&all(is.finite(y))&&all(y[-1]>=-1e-10),"M15_REF_DUAL_DOMAIN")
  for(k in c("cap","floor","target"))for(i in seq_len(g$W)){
    j<-switch(k,cap="D",floor="E",target=if(o$target=="employment")"E"else"U")
    idx<-(match(j,MET)-1)*g$W+i;sgn<-if(k=="cap")1 else -1
    r<-switch(k,cap=o$cap,floor=-o$floor,target=-shift-if(o$target=="regret")oracle[i]else 0)
    rhs<-c(rhs,r);w[idx]<-w[idx]-y[length(rhs)]*sgn
    check((sgn*v[idx]+(if(k=="target")z else 0))<=r+1e-8,"M15_REF_ROW_PRIMAL")
  }
  check(near_ref(du$rhs,rhs,1e-10)&&sum(y[startsWith(rows,"target:")])>=1-1e-10,"M15_REF_DUAL_AUX")
  price<-ref_price15(g,w,menu);check(near_ref(c$price,price,2e-8)&&y[1]+1e-8>=price,"M15_REF_GLOBAL_PRICE")
  ub<-sum(y*rhs)+shift;check(near_ref(s$upper,ub,1e-8)&&near_ref(s$gap,ub-lo,1e-8)&&ub>=lo-TOL&&ub-lo<=TOL+1e-8,"M15_REF_GAP")
  list(v=v,first=f)
}
ref_pools15<-function(D){
  bnd(lapply(D$context_id,function(id)rbind(data.frame(context_id=id,information="hidden",group="all",menu=MENUS15_REF),data.frame(context_id=id,information="current",group="all",menu="flex"),data.frame(context_id=id,information="revealed",group=PATHS15_REF,menu="flex"),data.frame(context_id=id,information="revealed",group="flat",menu="legacy"))))
}
status_ref15<-function(l,u)if(l>=.15-1e-10)"FEASIBLE_WITNESS"else if(u<.15-1e-6)"INFEASIBLE_CERTIFIED"else"BOUNDARY_UNRESOLVED"
ref_audit_pool15<-function(g,menu,oracle,sub){
  sol<-sub$solutions;cert<-sub$certificates;du<-sub$dual;sup<-sub$support;col<-sub$columns;r<-sub$rules
  ids<-unique(sup$column);check(length(ids)>0&&setequal(ids,col$column)&&setequal(ids,r$column)&&!anyDuplicated(keys(col,c("column","environment"))),"M15_REF_COLUMN_COVERAGE")
  V<-matrix(0,length(ids),g$W*length(MET),dimnames=list(ids,NULL));F<-list()
  for(id in ids){
    rr<-ref_replay15(g,r[r$column==id,],menu);cc<-col[col$column==id,]
    compare(cc[c("environment",MET,paste0("first_",ACTIONS))],data.frame(environment=g$env,mat_ref(rr$v,g$W),rr$first,check.names=FALSE),"environment","M15 policy replay")
    V[id,]<-rr$v;F[[id]]<-rr$first
  }
  k<-c("objective","cap","floor");check(nrow(sol)==nrow(OBJ15_REF)&&!anyDuplicated(keys(sol,k))&&setequal(keys(sol,k),keys(OBJ15_REF,k)),"M15_REF_OBJECTIVES")
  e<-sol[sol$objective=="employment_ten",];status<-status_ref15(e$lower,e$upper)
  expected<-OBJ15_REF[OBJ15_REF$objective!="mandate"|status=="FEASIBLE_WITNESS",];es<-keys(expected,k)
  for(a in list(cert,du,sup,sub$path_metrics,sub$first_actions))check(setequal(keys(a,k),es),"M15_REF_PHASE_COVERAGE")
  check(!anyDuplicated(keys(cert,k)),"M15_REF_CERT_KEYS")
  out<-list()
  for(i in seq_len(nrow(sol))){
    s<-sol[i,];key<-keys(s,k)
    if(s$objective=="mandate"&&status!="FEASIBLE_WITNESS"){
      check(s$status==status&&all(is.na(s[c("lower","upper","gap","employment","distress","utility","regret")])),"M15_REF_UNAVAILABLE");next
    }
    q<-ref_phase15(g,menu,oracle,s,cert[keys(cert,k)==key,],du[keys(du,k)==key,],sup[keys(sup,k)==key,],V,F)
    a<-sub$path_metrics[keys(sub$path_metrics,k)==key,];m<-ref_metrics15(g,q$v,oracle)
    compare(a[names(m)],m,"path_id","M15 path metrics")
    a<-sub$first_actions[keys(sub$first_actions,k)==key,]
    check(all(apply(q$first,2,function(z)max(z)-min(z))<1e-9),"M15_REF_INITIAL_OBS")
    compare(a[c("action","probability")],data.frame(action=ACTIONS,probability=as.numeric(q$first[1,])),"action","M15 first actions")
    out[[s$objective]]<-q
  };list(n=length(ids),mix=out)
}
ref_transfer_audit15<-function(h,g,oracle,sub,flat){
  sol<-flat$solutions;out<-pm<-list()
  for(i in seq_len(nrow(sol))){
    s<-sol[i,];obj<-s$objective
    status<-"NO_SOURCE_VALUE";G<-rep(NA_real_,4);names(G)<-c("employment","distress","utility","regret");viol<-NA_real_
    if(s$status=="OPTIMAL_CERTIFIED"){
      sup<-flat$support[flat$support$objective==obj,];rr<-lapply(sup$column,function(id)ref_replay15(h,flat$rules[flat$rules$column==id,],"flex",TRUE))
      if(any(vapply(rr,is.null,logical(1))))status<-"OFF_SUPPORT_UNRESOLVED"else{
        status<-"REPLAYED";v<-Reduce("+",Map(function(a,l)a$v*l,rr,sup$lambda));G<-ref_guarantees15(mat_ref(v,h$W),oracle)
        own<-match(g$env,h$env);flatv<-Reduce("+",Map(function(id,l)ref_replay15(g,flat$rules[flat$rules$column==id,],"flex")$v*l,sup$column,sup$lambda))
        check(near_ref(as.vector(mat_ref(v,h$W)[own,,drop=FALSE]),flatv,1e-8),"M15_REF_TRANSFER_OWN")
        viol<-max(0,.15-G["employment"],G["distress"]-.1);pm[[length(pm)+1]]<-cbind(objective=obj,ref_metrics15(h,v,oracle))
      }
    }
    out[[length(out)+1]]<-data.frame(objective=obj,status=status,as.list(G),mandate_violation=unname(viol))
  }
  compare(sub$transfers[setdiff(names(sub$transfers),"context_id")],bnd(out),"objective","M15 transfer")
  compare(sub$transfer_path_metrics[setdiff(names(sub$transfer_path_metrics),"context_id")],bnd(pm),c("objective","path_id"),"M15 transfer paths")
}
