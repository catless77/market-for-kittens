source("R/prob33.R")
# Replace perfect leaves by compatible imprecision cells; at delta=1
# every answer, even two answers, is compatible with every preference.
imprec_leaves33<-function(l,p,perfect,root,delta){
 l$lower<-root$lower;l$upper<-root$upper
 if(delta<1){v<-if(delta==0)perfect else p;j<-match(l$cell_id,v$cell_id);ix<-which(!is.na(j));l$lower[ix]<-v$lower[j[ix]];l$upper[ix]<-v$upper[j[ix]]}
 l
}
report33<-function(dest){
 D<-rd11(dest,"design");U<-rd11(dest,"imprecision_posteriors");P<-old32("pair_posteriors");P0<-old31("posteriors");E1<-old33("union_posteriors");R<-rd11("baseline/m28/expected","queries");A0<-old33("anchors")
 CW<-old31("candidate_catalog");WS1<-old32("witness_support");WS2<-old33("witness_support")
 T<-trees31();Ld<-leaf_design32();C<-costs33();CP<-prob_costs33();N<-imprecision33();E<-probabilities33()
 Z<-list();put<-function(n,z){if(nrow(z))Z[[n]][[length(Z[[n]])+1L]]<<-z}
 for(id in unique(U$context_id))for(pid in PREF28){
  T0<-T[T$preference_id==pid,];L0<-Ld[Ld$preference_id==pid,];rr<-R[R$context_id==id&R$preference_id==pid,];ids<-T0$tree_id;nt<-nrow(T0)
  p0<-P0[P0$context_id==id&P0$preference_id==pid,];p1<-P[P$context_id==id&P$preference_id==pid,];pp<-U[U$context_id==id&U$preference_id==pid,];perfect<-rbind(p0[c("cell_id","lower","upper")],p1[c("cell_id","lower","upper")])
  # For each tree, bind the exact conditional witness and the E1
  # conditional witness to conservative coordinate score vectors.
  G<-CW[CW$context_id==id&CW$feasible,];GM<-as.matrix(G[min27]);rownames(GM)<-G$candidate_id
  rk<-root_candidate32(id,pid);rg<-GM[rk,]
  m1<-WS1[WS1$context_id==id,];m2<-WS2[WS2$context_id==id,]
  A<-A0[A0$context_id==id,];rownames(A)<-NULL
  lf<-imprec_leaves33(L0,NULL,perfect,rr,0)
  slots<-split(seq_len(nrow(lf)),factor(lf$tree_id,levels=ids))
  score<-function(x){gate9(nrow(x)>0&&all(x$candidate_id%in%rownames(GM))&&all(x$lambda>0)&&abs(sum(x$lambda)-1)<1e-10,"M33_PROB_SUPPORT");as.numeric(crossprod(x$lambda,GM[x$candidate_id,,drop=FALSE]))}
  fmat<-matrix(rg,nrow(lf),5,byrow=TRUE);emat<-fmat
  for(i in seq_len(nrow(lf))){
   l<-lf[i,]
   if(l$depth==1){k<-p0$witness_candidate[match(l$cell_id,p0$cell_id)];gate9(k%in%rownames(GM),"M33_PROB_ONE");fmat[i,]<-GM[k,]}
   if(l$depth==2){fmat[i,]<-score(m1[m1$cell_id==l$cell_id,]);emat[i,]<-score(m2[m2$report_id==l$cell_id,])}
  }
  rows<-lapply(slots,function(i)prob_rows33(lf[i,],A,list(fmat[i,,drop=FALSE],emat[i,,drop=FALSE],matrix(rg,length(i),5,byrow=TRUE))))
  # Common menus and gain arithmetic.
  add_menu<-function(v,key){
   m<-bind9(lapply(menus31(),function(menu){
    q<-v[menu_ok31(v$class,menu),];j<-which.min(q$upper);w<-q[j,]
    data.frame(menu=menu,lower=min(q$lower),upper=w$upper,selected_tree=w$tree_id,selected_class=w$class,eligible_trees=sum(q$lower<=w$upper+MARGIN33),certified_unique=w$upper+MARGIN33<min(c(Inf,q$lower[-j])))
   }));put("menu_values",tag11(key,m));one<-m[1,];st<-m[2,];ad<-m[3,]
   put("gains",cbind(key,data.frame(root_lower=rr$lower,root_upper=rr$upper,one_lower=one$lower,one_upper=one$upper,static_lower=st$lower,static_upper=st$upper,adaptive_lower=ad$lower,adaptive_upper=ad$upper,net_gain_lower=max(0,rr$lower-ad$upper),net_gain_upper=max(0,rr$upper-ad$lower),second_gain_lower=max(0,one$lower-ad$upper),second_gain_upper=max(0,one$upper-ad$lower),adaptive_gain_lower=max(0,st$lower-ad$upper),adaptive_gain_upper=max(0,st$upper-ad$lower))))
  }
  for(k in seq_len(nrow(N))){
   n<-N[k,];l<-imprec_leaves33(L0,pp[pp$noise_id==n$noise_id,],perfect,rr,n$delta)
   put("imprecision_leaf_bounds",tag11(data.frame(context_id=id,noise_id=n$noise_id),l))
   for(j in seq_len(nrow(C))){
    c0<-C[j,];cost<-leaf_cost32(l,c0)
    key<-cbind(data.frame(context_id=id,preference_id=pid,family="IMPRECISION",noise_id=n$noise_id,param=n$delta),c0)
    z<-lapply(slots,function(ix){a<-l[ix,];lo<-a$lower+cost[ix];hi<-a$upper+cost[ix];h<-which.max(hi);data.frame(tree_id=a$tree_id[1],class=T0$class[match(a$tree_id[1],ids)],lower=max(lo),upper=hi[h],worst_path=a$path[h],worst_cost=cost[ix[h]])})
    v<-bind9(z);put("imprecision_tree_values",tag11(key,v));add_menu(v,key)
   }
  }
  for(k in seq_len(nrow(E))){
   e<-E[k,]
   for(j in seq_len(nrow(CP))){
    c0<-CP[j,];cost<-leaf_cost32(lf,c0);key<-cbind(data.frame(context_id=id,preference_id=pid,family="CORRUPTION",noise_id=e$noise_id,param=e$epsilon),c0)
    z<-lapply(seq_len(nt),function(i){ix<-slots[[i]];v<-prob_tree33(lf[ix,],rows[[i]],rr$lower,rr$upper,cost[ix],e$epsilon)
     # Consistent character vertex IDs, not row ordinals.
     if(v$source=="GUARDED")v$worst_vertex<-A$objective_id[as.integer(v$worst_vertex)]
     cbind(T0[i,c("tree_id","class")],as.data.frame(v,stringsAsFactors=FALSE))
    })
    v<-bind9(z);put("probability_tree_values",tag11(key,v));add_menu(v,key)
   }
  }
  cat("II-M33 report",id,pid,"all imprecision and probability levels\n");flush.console()
 }
 for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 G<-bind9(Z$gains);M<-bind9(Z$menu_values);sf<-c("preference_id","family","noise_id","profile_id","cost_id")
 key<-function(x,k)do.call(paste,c(x[k],sep="|"))
 group<-split(seq_len(nrow(G)),key(G,sf));mg<-split(seq_len(nrow(M)),key(M,sf))
 S<-bind9(lapply(names(group),function(k){
  z<-G[group[[k]],];m<-M[mg[[k]],];m<-m[m$menu=="ADAPTIVE_UP_TO_TWO",]
  ans<-cbind(z[1,c(sf,"param","scale","c_q01","c_q02","c_q03")],data.frame(contexts=nrow(z)))
  for(n in c("net","second","adaptive")){
   lo<-z[[paste0(n,"_gain_lower")]];hi<-z[[paste0(n,"_gain_upper")]]
   ans[[paste0(n,"_positive")]]<-sum(lo>MARGIN33);ans[[paste0(n,"_no_material")]]<-sum(hi<=MARGIN33);ans[[paste0(n,"_unresolved")]]<-sum(lo<=MARGIN33&hi>MARGIN33);ans[[paste0(n,"_max_lower")]]<-max(lo)
  }
  for(n in c("STOP","ONE","FIXED_TWO","ADAPTIVE"))ans[[paste0("selected_",tolower(n))]]<-sum(m$selected_class==n)
  ans
 }))
 write.csv(S,file.path(dest,"summary.csv"),row.names=FALSE)
 # Monotone net gain vs uncertainty (nested compatible sets /
 # contamination sets). Report *grid-derived brackets*, not continuous
 # exact thresholds: certified benefit through max certified parameter,
 # ruled out from min no-material parameter. NA means none certified.
 fields<-c("context_id","preference_id","family","profile_id","cost_id")
 H<-bind9(lapply(split(seq_len(nrow(G)),key(G,fields)),function(i){
  z<-G[i,];yes<-z$param[z$net_gain_lower>MARGIN33];no<-z$param[z$net_gain_upper<=MARGIN33]
  cbind(z[1,c(fields,"scale","c_q01","c_q02","c_q03")],data.frame(certified_through=if(length(yes))max(yes)else NA_real_,ruled_out_from=if(length(no))min(no)else NA_real_,levels=nrow(z)))
 }))
 write.csv(H,file.path(dest,"net_uncertainty_brackets.csv"),row.names=FALSE,na="NA")
}
