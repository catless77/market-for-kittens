# The same cost c is paid per question on each realized answer path.
# No chance distribution on preferences or answers is introduced.
menus31<-function()c("ONE_OR_STOP","STATIC_UP_TO_TWO","ADAPTIVE_UP_TO_TWO")
menu_ok31<-function(cls,menu)switch(menu,ONE_OR_STOP=cls%in%c("STOP","ONE"),STATIC_UP_TO_TWO=cls!="ADAPTIVE",ADAPTIVE_UP_TO_TWO=rep(TRUE,length(cls)))
max_depth31<-function(t)if(t$first=="STOP")0L else if(t$after_Y=="STOP"&&t$after_N=="STOP")1L else 2L
valuetrees31<-function(L,c,T){
 ans<-lapply(seq_len(nrow(T)),function(i){
  t<-T[i,];z<-L[L$tree_id==t$tree_id,];lo<-z$lower+c*z$depth;hi<-z$upper+c*z$depth
  data.frame(tree_id=t$tree_id,class=t$class,lower=max(lo),upper=max(hi),max_questions=max(z$depth),worst_upper_path=z$path[which.max(hi)],worst_upper_questions=z$depth[which.max(hi)])
 })
 bind9(ans)
}
select31<-function(v,menu){
 s<-v[menu_ok31(v$class,menu),];j<-which.min(s$upper);w<-s[j,]
 data.frame(menu=menu,lower=min(s$lower),upper=w$upper,selected_tree=w$tree_id,selected_class=w$class,selected_max_questions=w$max_questions,selected_worst_path=w$worst_upper_path,selected_worst_questions=w$worst_upper_questions,eligible_trees=sum(s$lower<=w$upper+MARGIN31),certified_unique=w$upper+MARGIN31<min(c(Inf,s$lower[-j])))
}
# Critical uniform per-question cost for any strict improvement.
# The stop-only baseline has cost zero. A depth-two tree is compared
# with the best of stop and all one-question trees at this same cost.
threshold31<-function(L,T,rootL,rootU,oneL,oneU){
 rootL<-rootL-MARGIN31;rootU<-rootU-MARGIN31;oneL<-oneL-MARGIN31;oneU<-oneU-MARGIN31
 one<-function(z,r,one=NULL){
  if(!is.null(one)&&any(z$depth==1L&z$v>=one))return(0)
  t<-(r-z$v)/z$depth
  if(!is.null(one))t<-c(t,(one-z$v[z$depth==2L]))
  max(0,min(t))
 }
 out<-list()
 for(kind in c("ASK_VS_STOP","SECOND_VS_UP_TO_ONE")){
  ids<-T$tree_id[if(kind=="ASK_VS_STOP")T$class!="STOP"else T$class%in%c("FIXED_TWO","ADAPTIVE")]
  lo<-hi<-numeric(length(ids))
  for(i in seq_along(ids)){
   z<-L[L$tree_id==ids[i],];z$v<-z$upper;lo[i]<-one(z,rootL,if(kind=="ASK_VS_STOP")NULL else oneL)
   z$v<-z$lower;hi[i]<-one(z,rootU,if(kind=="ASK_VS_STOP")NULL else oneU)
  }
  out[[length(out)+1L]]<-data.frame(comparison=kind,threshold_lower=max(lo),threshold_upper=max(hi),lower_tree=ids[which.max(lo)],upper_tree=ids[which.max(hi)],positive_threshold=max(lo)>0)
 }
 bind9(out)
}
# Full continuous interval-valued value envelopes on [0,0.05].
# Each tree is max of affine leaf values by query depth. Breakpoints can
# only occur at pairwise intersections of these lines. For each segment,
# choose the controlling lower and upper envelope independently.
frontier31<-function(L,T,menu,cmax=.05){
 Q<-T[menu_ok31(T$class,menu),];z<-L[L$tree_id%in%Q$tree_id,]
 z<-bind9(lapply(split(z,interaction(z$tree_id,z$depth,drop=TRUE)),function(a)data.frame(tree_id=a$tree_id[1],depth=a$depth[1],lower=max(a$lower),upper=max(a$upper))))
 # all candidate intersections of distinct depth slopes, separately for L/U
 cuts<-c(0,cmax)
 for(n in c("lower","upper")){
  m<-unique(z[c("depth",n)]);for(i in 0:1)for(j in (i+1):2){
   a<-m[m$depth==i,n];b<-m[m$depth==j,n];if(length(a)&&length(b))cuts<-c(cuts,as.numeric(outer(a,b,"-"))/(j-i))
  }
 }
 cuts<-sort(unique(cuts[is.finite(cuts)&cuts>=0&cuts<=cmax]));cuts<-cuts[c(TRUE,diff(cuts)>1e-12)];if(tail(cuts,1)<cmax)cuts<-c(cuts,cmax)
 # Fast vectorized evaluations of depth-specific affine lines.
 trees<-Q$tree_id;line<-function(n){
  M<-matrix(-Inf,length(trees),3,dimnames=list(trees,as.character(0:2)));M[cbind(match(z$tree_id,trees),z$depth+1L)]<-z[[n]];M
 }
 ml<-line("lower");mu<-line("upper")
 out<-list()
 for(i in seq_len(length(cuts)-1L)){
  c0<-cuts[i];c1<-cuts[i+1L];if(c1-c0<1e-13)next;mid<-(c0+c1)/2
  select<-function(m){a<-sweep(m,2,mid*(0:2),"+");d<-max.col(a,ties.method="first");j<-which.min(a[cbind(seq_len(nrow(a)),d)]);c(j=j,depth=d[j]-1L,intercept=m[j,d[j]])}
  l<-select(ml);u<-select(mu);r<-data.frame(menu=menu,cost_from=c0,cost_to=c1,lower_intercept=l["intercept"],lower_slope=l["depth"],upper_intercept=u["intercept"],upper_slope=u["depth"],lower_tree=trees[l["j"]],upper_tree=trees[u["j"]],row.names=NULL)
  # Coalesce consecutive intervals with identical active affine lines.
  if(length(out)){
   old<-out[[length(out)]];if(identical(old[setdiff(names(old),c("cost_from","cost_to"))],r[setdiff(names(r),c("cost_from","cost_to"))])){
    out[[length(out)]]$cost_to<-c1;next
   }
  }
  out[[length(out)+1L]]<-r
 }
 bind9(out)
}
report31<-function(dest){
 D<-rd11(dest,"design");P<-rd11(dest,"pair_posteriors");T<-trees31();Ld<-leaves31();costs<-costs31();P0<-old31("posteriors");Q<-old31("questions");root<-rd11("baseline/m28/expected","queries");Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
 for(id in unique(P$context_id))for(pid in PREF28){
  T0<-T[T$preference_id==pid,];L<-Ld[Ld$preference_id==pid,];p<-P[P$context_id==id&P$preference_id==pid,];p0<-P0[P0$context_id==id&P0$preference_id==pid,];r<-root[root$context_id==id&root$preference_id==pid,];q<-Q[Q$context_id==id&Q$preference_id==pid,]
  v<-rbind(data.frame(cell_id=pid,lower=r$lower,upper=r$upper),p0[c("cell_id","lower","upper")],p[c("cell_id","lower","upper")]);gate9(!anyDuplicated(v$cell_id)&&all(L$cell_id%in%v$cell_id),"M31_LEAF_BIND")
  L$lower<-v$lower[match(L$cell_id,v$cell_id)];L$upper<-v$upper[match(L$cell_id,v$cell_id)]
  key<-data.frame(context_id=id,preference_id=pid)
  put("leaf_bounds",tag11(data.frame(context_id=id),L))
  th<-threshold31(L,T0,r$lower,r$upper,min(q$worst_lower),min(q$worst_upper));put("thresholds",tag11(key,th))
  for(menu in menus31())put("frontier",tag11(key,frontier31(L,T0,menu)))
  for(i in seq_len(nrow(costs))){
   c0<-costs[i,];v<-valuetrees31(L,c0$cost,T0);put("tree_values",tag11(cbind(key,c0),v))
   m<-bind9(lapply(menus31(),function(k)select31(v,k)));put("menu_values",tag11(cbind(key,c0),m))
   one<-m[1,];st<-m[2,];ad<-m[3,];put("gains",cbind(key,c0,data.frame(root_lower=r$lower,root_upper=r$upper,one_lower=one$lower,one_upper=one$upper,static_lower=st$lower,static_upper=st$upper,adaptive_lower=ad$lower,adaptive_upper=ad$upper,net_gain_lower=max(0,r$lower-ad$upper),net_gain_upper=max(0,r$upper-ad$lower),second_gain_lower=max(0,one$lower-ad$upper),second_gain_upper=max(0,one$upper-ad$lower),adaptive_gain_lower=max(0,st$lower-ad$upper),adaptive_gain_upper=max(0,st$upper-ad$lower))))
  }
 }
 for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 G<-bind9(Z$gains);M<-bind9(Z$menu_values);Q<-bind9(Z$thresholds)
 summary<-bind9(lapply(split(G,interaction(G$preference_id,G$cost_id,drop=TRUE)),function(z){
  m<-M[M$preference_id==z$preference_id[1]&M$cost_id==z$cost_id[1]&M$menu=="ADAPTIVE_UP_TO_TWO",]
  data.frame(preference_id=z$preference_id[1],cost_id=z$cost_id[1],cost=z$cost[1],contexts=nrow(z),net_positive=sum(z$net_gain_lower>MARGIN31),net_no_material=sum(z$net_gain_upper<=MARGIN31),second_positive=sum(z$second_gain_lower>MARGIN31),second_no_material=sum(z$second_gain_upper<=MARGIN31),adaptive_positive=sum(z$adaptive_gain_lower>MARGIN31),adaptive_no_material=sum(z$adaptive_gain_upper<=MARGIN31),selected_stop=sum(m$selected_class=="STOP"),selected_one=sum(m$selected_class=="ONE"),selected_fixed_two=sum(m$selected_class=="FIXED_TWO"),selected_adaptive=sum(m$selected_class=="ADAPTIVE"),max_net_lower=max(z$net_gain_lower),max_second_lower=max(z$second_gain_lower),max_adaptive_lower=max(z$adaptive_gain_lower))
 }))
 summary<-summary[order(summary$preference_id,summary$cost),];write.csv(summary,file.path(dest,"summary.csv"),row.names=FALSE)
}
