comparisons32<-function()c("ASK_VS_STOP","SECOND_VS_UP_TO_ONE","ADAPTIVE_VS_STATIC")
candidates32<-function(cl,k)switch(k,ASK_VS_STOP=cl!="STOP",SECOND_VS_UP_TO_ONE=cl%in%c("FIXED_TWO","ADAPTIVE"),ADAPTIVE_VS_STATIC=cl=="ADAPTIVE")
competitors32<-function(cl,k)switch(k,ASK_VS_STOP=cl=="STOP",SECOND_VS_UP_TO_ONE=cl%in%c("STOP","ONE"),ADAPTIVE_VS_STATIC=cl!="ADAPTIVE")
# Exact material-improvement interval along nonnegative cost ray s*k.
# Each comparator in these three menus has constant path cost. Candidate
# max of affine leaf values beats every comparator iff all pairwise
# affine strict inequalities hold. No assumed monotonicity for extra
# queries or adaptation under heterogeneous costs.
region32<-function(L,T,slopes,cmax=.05){
 out<-list()
 for(k in comparisons32()){
  ca<-T$tree_id[candidates32(T$class,k)];co<-T$tree_id[competitors32(T$class,k)]
  for(side in c("CERTIFIED","POSSIBLE")){
   a<-if(side=="CERTIFIED")"upper"else"lower";b<-if(side=="CERTIFIED")"lower"else"upper"
   cb<-vapply(co,function(id)max(L[[b]][L$tree_id==id]),0.0)
   cs<-vapply(co,function(id){j<-slopes[L$tree_id==id];gate9(max(j)-min(j)<1e-12,"M32_COMPARATOR_COST");j[1]},0.0)
   for(id in ca){
    i<-L$tree_id==id
    diff<-as.numeric(outer(slopes[i],cs,"-"))
    rhs<-as.numeric(outer(L[[a]][i],cb,function(x,y)y-x-MARGIN32))
    zero<-abs(diff)<1e-14;if(any(rhs[zero]<=0))next
    lo<-max(c(-Inf,rhs[diff< -1e-14]/diff[diff< -1e-14]))
    hi<-min(c(Inf,rhs[diff>1e-14]/diff[diff>1e-14]))
    f<-max(0,lo);t<-min(cmax,hi);fi<-0>lo;ti<-cmax<hi
    if(f<t||(f==t&&fi&&ti))out[[length(out)+1L]]<-data.frame(comparison=k,bound=side,tree_id=id,cost_from=f,cost_to=t,include_from=f==0&&fi,include_to=t==cmax&&ti)
   }
  }
 }
 if(!length(out))return(data.frame(comparison=character(),bound=character(),tree_id=character(),cost_from=numeric(),cost_to=numeric(),include_from=logical(),include_to=logical()))
 bind9(out)
}
leaves_bound32<-function(L,id,pid,e,P,P0,PP,R){
 p<-P[P$context_id==id&P$preference_id==pid,];p0<-P0[P0$context_id==id&P0$preference_id==pid,];pp<-PP[PP$context_id==id&PP$preference_id==pid,];r<-R[R$context_id==id&R$preference_id==pid,]
 L$lower<-r$lower;L$upper<-r$upper;L$posterior_source<-"ROOT"
 if(e==0L){
  v<-rbind(p0[c("cell_id","lower","upper")],p[c("cell_id","lower","upper")]);j<-match(L$cell_id,v$cell_id);ix<-which(!is.na(j))
  L$lower[ix]<-v$lower[j[ix]];L$upper[ix]<-v$upper[j[ix]];L$posterior_source[ix]<-ifelse(L$depth[ix]==1,"PERFECT_ONE","PERFECT_TWO")
 }else if(e==1L){
  ix<-which(L$depth==2L);j<-match(L$cell_id[ix],pp$report_id);gate9(!anyNA(j),"M32_UNION_LEAF")
  L$lower[ix]<-pp$lower[j];L$upper[ix]<-pp$upper[j];L$posterior_source[ix]<-pp$source[j]
 }
 L
}
report32<-function(dest){
 D<-rd11(dest,"design");U<-rd11(dest,"union_posteriors");P<-old32("pair_posteriors");P0<-old31("posteriors");R<-rd11("baseline/m28/expected","queries");T<-trees31();Ld<-leaf_design32();C<-costdesign32();K<-profiles32();E<-errors32()
 Z<-list();put<-function(n,z){if(nrow(z))Z[[n]][[length(Z[[n]])+1L]]<<-z}
 for(id in unique(U$context_id))for(pid in PREF28){
  T0<-T[T$preference_id==pid,];L0<-Ld[Ld$preference_id==pid,];rr<-R[R$context_id==id&R$preference_id==pid,];ids<-T0$tree_id;nt<-nrow(T0)
  for(e in seq_len(nrow(E))){
   e0<-E[e,];L<-leaves_bound32(L0,id,pid,e0$max_errors,P,P0,U,R)
   key<-data.frame(context_id=id,preference_id=pid,error_id=e0$error_id)
   put("leaf_bounds",tag11(data.frame(context_id=id,error_id=e0$error_id),L))
   # padded arrays align leaf rows to tree index, preserving each
   # tree's deterministic leaf order for ties.
   slots<-split(seq_len(nrow(L)),factor(L$tree_id,levels=ids));idx<-matrix(NA_integer_,nt,4L)
   for(j in seq_len(nt))idx[j,seq_along(slots[[j]])]<-slots[[j]]
   to_mat<-function(v,pad){m<-matrix(pad,nt,4);m[!is.na(idx)]<-v[idx[!is.na(idx)]];m}
   al<-to_mat(L$lower,-Inf);au<-to_mat(L$upper,-Inf)
   for(k in seq_len(nrow(K))){
    k0<-K[k,];c0<-C[C$profile_id==k0$profile_id,]
    one<-data.frame(c_q01=k0$m_q01,c_q02=k0$m_q02,c_q03=k0$m_q03)
    sl<-leaf_cost32(L,one);os<-to_mat(sl,0)
    reg<-region32(L,T0,sl)
    if(nrow(reg))put("continuous_regions",tag11(cbind(key,data.frame(profile_id=k0$profile_id)),reg))
    n<-nrow(c0);NT<-nt*n
    vl<-vu<-wc<-numeric(NT);wp<-character(NT);wd<-integer(NT)
    menu<-list();gain<-list();allcost<-cbind(key[rep(1,n),],c0)
    for(j in seq_len(n)){
     x<-c0$scale[j];lo<-al+x*os;hi<-au+x*os;dl<-max.col(lo,ties.method="first");du<-max.col(hi,ties.method="first");i<-seq_len(nt);jj<-((j-1L)*nt)+i;li<-idx[cbind(i,du)]
     vl[jj]<-lo[cbind(i,dl)];vu[jj]<-hi[cbind(i,du)];wp[jj]<-L$path[li];wc[jj]<-sl[li]*x;wd[jj]<-L$depth[li]
     vv<-data.frame(tree_id=ids,class=T0$class,lower=vl[jj],upper=vu[jj],max_questions=vapply(slots,function(a)max(L$depth[a]),0L),worst_upper_path=wp[jj],worst_upper_questions=wd[jj],worst_upper_cost=wc[jj])
     m<-bind9(lapply(menus31(),function(k1){
      s<-select31(vv,k1);s$selected_worst_cost<-vv$worst_upper_cost[match(s$selected_tree,vv$tree_id)];s
     }))
     mk<-allcost[j,];menu[[j]]<-tag11(mk,m);o<-m[1,];st<-m[2,];ad<-m[3,]
     gain[[j]]<-cbind(mk,data.frame(root_lower=rr$lower,root_upper=rr$upper,one_lower=o$lower,one_upper=o$upper,static_lower=st$lower,static_upper=st$upper,adaptive_lower=ad$lower,adaptive_upper=ad$upper,net_gain_lower=max(0,rr$lower-ad$upper),net_gain_upper=max(0,rr$upper-ad$lower),second_gain_lower=max(0,o$lower-ad$upper),second_gain_upper=max(0,o$upper-ad$lower),adaptive_gain_lower=max(0,st$lower-ad$upper),adaptive_gain_upper=max(0,st$upper-ad$lower)))
    }
    put("tree_values",cbind(allcost[rep(seq_len(n),each=nt),],data.frame(tree_id=rep(ids,n),class=rep(T0$class,n),lower=vl,upper=vu,worst_upper_path=wp,worst_upper_questions=wd,worst_upper_cost=wc)))
    put("menu_values",bind9(menu));put("gains",bind9(gain))
   }
  }
  cat("II-M32 report",id,pid,"all 3 error budgets / 7 cost profiles\n");flush.console()
 }
 for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 G<-bind9(Z$gains);M<-bind9(Z$menu_values);Q<-bind9(Z$continuous_regions)
 group<-split(G,interaction(G$preference_id,G$error_id,G$profile_id,G$cost_id,drop=TRUE))
 # Use a keyed split of menus, avoiding a repeated full-table scan.
 mkey<-interaction(M$preference_id,M$error_id,M$profile_id,M$cost_id,drop=TRUE)
 mgroup<-split(M[M$menu=="ADAPTIVE_UP_TO_TWO",],mkey[M$menu=="ADAPTIVE_UP_TO_TWO"])
 S<-bind9(lapply(names(group),function(k){
  z<-group[[k]];m<-mgroup[[k]];v<-z[1,c("preference_id","error_id","profile_id","cost_id","scale","c_q01","c_q02","c_q03")]
  ans<-cbind(v,data.frame(contexts=nrow(z)))
  for(n in c("net","second","adaptive")){
   lo<-z[[paste0(n,"_gain_lower")]];hi<-z[[paste0(n,"_gain_upper")]]
   ans[[paste0(n,"_positive")]]<-sum(lo>MARGIN32);ans[[paste0(n,"_no_material")]]<-sum(hi<=MARGIN32);ans[[paste0(n,"_unresolved")]]<-sum(lo<=MARGIN32&hi>MARGIN32);ans[[paste0(n,"_max_lower")]]<-max(lo)
  }
  for(n in c("STOP","ONE","FIXED_TWO","ADAPTIVE"))ans[[paste0("selected_",tolower(n))]]<-sum(m$selected_class==n)
  ans
 }))
 write.csv(S,file.path(dest,"summary.csv"),row.names=FALSE)
 # Added-ambiguity penalty for the same cost profile and optimized menu.
 z0<-G[G$error_id=="E0",];z1<-G[G$error_id=="E1",];z2<-G[G$error_id=="E2",];key<-function(x)paste(x$context_id,x$preference_id,x$profile_id,x$cost_id,sep="|");z1<-z1[match(key(z0),key(z1)),];z2<-z2[match(key(z0),key(z2)),]
 W<-z0[c("context_id","preference_id","profile_id","cost_id","scale","c_q01","c_q02","c_q03")]
 for(m in c("one","static","adaptive"))for(k in c("E1_E0","E2_E1")){
  a<-if(k=="E1_E0")z1 else z2;b<-if(k=="E1_E0")z0 else z1
  W[[paste0(m,"_",k,"_lower")]]<-pmax(0,a[[paste0(m,"_lower")]]-b[[paste0(m,"_upper")]])
  W[[paste0(m,"_",k,"_upper")]]<-pmax(0,a[[paste0(m,"_upper")]]-b[[paste0(m,"_lower")]])
 }
 write.csv(W,file.path(dest,"ambiguity_penalty.csv"),row.names=FALSE)
}
