options(warn=2)
source("tests/reference31.R")
a<-commandArgs(TRUE);dest<-if(length(a))a[1]else"expected";filter<-if(length(a)>1)a[2]else NULL
read<-function(n)readt(dest,n)
D<-read("design");C<-read("cost_design");L<-read("leaf_bounds");V<-read("tree_values");M<-read("menu_values");G<-read("gains");H<-read("thresholds");F<-read("frontier");S<-read("summary")
R<-ref_trees31();T<-R$trees
P0<-readt("baseline/m30/expected","posteriors");P<-read("pair_posteriors");B<-readt("baseline/m28/expected","queries")
menus<-c("ONE_OR_STOP","STATIC_UP_TO_TWO","ADAPTIVE_UP_TO_TWO")
comps<-c("ASK_VS_STOP","SECOND_VS_UP_TO_ONE")
tol<-1e-9;close<-function(x,y)near_ref(as.numeric(x),as.numeric(y),tol)
scope<-function(z,fields,w,n){check(nrow(z)==n&&!anyDuplicated(keys(z,fields))&&setequal(keys(z,fields),keys(w,fields)),"REF31_REPORT_SCOPE")}
cc<-expand.grid(context_id=D$context_id,preference_id=c("p01","p02"),stringsAsFactors=FALSE)
lc<-merge(cc,R$leaves,by="preference_id");tc<-merge(merge(cc,T,by="preference_id"),C,by=NULL);mc<-merge(merge(cc,C,by=NULL),data.frame(menu=menus),by=NULL)
scope(L,c("context_id","tree_id","path"),lc,nrow(lc))
scope(V,c("context_id","tree_id","cost_id"),tc,nrow(tc))
scope(M,c("context_id","preference_id","cost_id","menu"),mc,nrow(mc))
scope(G,c("context_id","preference_id","cost_id"),merge(cc,C,by=NULL),nrow(cc)*nrow(C))
scope(H,c("context_id","preference_id","comparison"),merge(cc,data.frame(comparison=comps),by=NULL),nrow(cc)*2L)
check(setequal(keys(F,c("context_id","preference_id","menu")),keys(mc,c("context_id","preference_id","menu")))&&!anyDuplicated(keys(F,c("context_id","preference_id","menu","cost_from"))),"REF31_FRONTIER_SCOPE")
# Aggregate audit independent of any context filter.
scope(S,c("preference_id","cost_id"),merge(data.frame(preference_id=c("p01","p02")),C,by=NULL),2*nrow(C))
for(i in seq_len(nrow(S))){
 s<-S[i,];g<-G[G$preference_id==s$preference_id&G$cost_id==s$cost_id,];m<-M[M$preference_id==s$preference_id&M$cost_id==s$cost_id&M$menu==menus[3],]
 check(close(c(s$cost,s$contexts),c(C$cost[match(s$cost_id,C$cost_id)],nrow(g))),"REF31_SUMMARY_KEY")
 for(k in c("net","second","adaptive")){
  lo<-g[[paste0(k,"_gain_lower")]];hi<-g[[paste0(k,"_gain_upper")]]
  check(close(c(s[[paste0(k,"_positive")]],s[[paste0(k,"_no_material")]],s[[paste0("max_",k,"_lower")]]),c(sum(lo>REFM31),sum(hi<=REFM31),max(lo))),"REF31_SUMMARY_GAIN")
 }
 check(close(unlist(s[paste0("selected_",c("stop","one","fixed_two","adaptive"))]),vapply(c("STOP","ONE","FIXED_TWO","ADAPTIVE"),function(x)sum(m$selected_class==x),0L)),"REF31_SUMMARY_CLASS")
}
for(i in seq_len(nrow(cc))){
 d<-cc[i,];id<-d$context_id;p<-d$preference_id
 if(!is.null(filter)&&!filter%in%c(id,D$panel[match(id,D$context_id)]))next
 take<-function(z)z[z$context_id==id&z$preference_id==p,]
 t<-T[T$preference_id==p,];l<-R$leaves[R$leaves$preference_id==p,];lp<-take(L);b<-take(B)
 v<-rbind(data.frame(cell_id=p,lower=b$lower,upper=b$upper),take(P0)[c("cell_id","lower","upper")],take(P)[c("cell_id","lower","upper")])
 l$lower<-v$lower[match(l$cell_id,v$cell_id)];l$upper<-v$upper[match(l$cell_id,v$cell_id)]
 j<-match(keys(l,c("tree_id","path")),keys(lp,c("tree_id","path")));check(!anyNA(j)&&identical(l$cell_id,lp$cell_id[j])&&identical(l$depth,lp$depth[j])&&close(l$lower,lp$lower[j])&&close(l$upper,lp$upper[j]),"REF31_REPORT_LEAF")
 # Independent evaluation: group leaf lines by tree and depth, then max per tree.
 ids<-t$tree_id;z<-split(l,factor(l$tree_id,levels=ids))
 arr<-function(k){out<-matrix(-Inf,nrow(t),3);for(j in seq_along(z))for(dep in unique(z[[j]]$depth))out[j,dep+1]<-max(z[[j]][z[[j]]$depth==dep,k]);out}
 al<-arr("lower");au<-arr("upper")
 eval<-function(x,cost)pmax(x[,1],x[,2]+cost,x[,3]+2*cost)
 for(k in seq_len(nrow(C))){
  c0<-C$cost[k];v<-take(V);v<-v[v$cost_id==C$cost_id[k],];v<-v[match(ids,v$tree_id),]
  lower<-eval(al,c0);upper<-eval(au,c0)
  check(close(v$lower,lower)&&close(v$upper,upper)&&close(v$cost,rep(c0,nrow(v)))&&identical(v$class,t$class),"REF31_TREE_VALUE")
  for(j in seq_along(z)){u<-z[[j]];w<-match(v$worst_upper_path[j],u$path);check(!is.na(w)&&close(v$max_questions[j],max(u$depth))&&close(v$worst_upper_questions[j],u$depth[w])&&close(v$upper[j],u$upper[w]+c0*u$depth[w]),"REF31_TREE_PATH")}
  ans<-matrix(0,3,2)
  for(j in seq_along(menus)){
   m<-take(M);m<-m[m$cost_id==C$cost_id[k]&m$menu==menus[j],];ok<-which(ref_menu31(t,menus[j]));s<-match(m$selected_tree,ids)
   ans[j,]<-c(min(lower[ok]),min(upper[ok]))
   check(s%in%ok&&close(c(m$lower,m$upper,m$cost),c(ans[j,],c0))&&close(upper[s],m$upper)&&identical(m$selected_class,t$class[s]),"REF31_MENU")
   check(m$selected_max_questions==v$max_questions[s]&&m$selected_worst_path==v$worst_upper_path[s]&&m$selected_worst_questions==v$worst_upper_questions[s]&&m$eligible_trees==sum(lower[ok]<=m$upper+REFM31)&&m$certified_unique==(m$upper+REFM31<min(c(Inf,lower[setdiff(ok,s)]))),"REF31_MENU_WITNESS")
  }
  g<-take(G);g<-g[g$cost_id==C$cost_id[k],];check(close(unlist(g[c("root_lower","root_upper","one_lower","one_upper","static_lower","static_upper","adaptive_lower","adaptive_upper")]),c(b$lower,b$upper,as.vector(t(ans))))&&close(g$cost,c0),"REF31_GAIN_BASE")
  pairs<-rbind(c(b$lower,b$upper),ans[1:2,]);for(j in 1:3){name<-c("net","second","adaptive")[j];check(close(unlist(g[paste0(name,"_gain_",c("lower","upper"))]),pmax(0,pairs[j,]-rev(ans[3,]))),"REF31_GAIN")}
 }
 # Threshold via feasibility of each affine path inequality (strict margin).
 for(j in 1:2){
  h<-take(H);h<-h[h$comparison==comps[j],];cand<-which(if(j==1)t$class!="STOP"else t$class%in%c("FIXED_TWO","ADAPTIVE"))
  bound<-function(x,r,is_lower){
   # x stores leaf bounds; opposing comparator uses the other bound.
   one0<-min(eval(if(is_lower)al else au,0)[t$class=="ONE"])
   res<-vapply(cand,function(k){
    q<-z[[k]];y<-q[[x]];lim<-(r-REFM31-y)/q$depth
    if(j==2){if(any(q$depth==1&y>=one0-REFM31))return(0);lim<-c(lim,one0-REFM31-y[q$depth==2])}
    max(0,min(lim))
   },0.0);setNames(res,ids[cand])
  }
  lo<-bound("upper",b$lower,TRUE);hi<-bound("lower",b$upper,FALSE)
  check(close(c(h$threshold_lower,h$threshold_upper),c(max(lo),max(hi)))&&h$lower_tree%in%names(lo)&&h$upper_tree%in%names(hi)&&close(c(lo[h$lower_tree],hi[h$upper_tree]),c(max(lo),max(hi)))&&h$positive_threshold==(max(lo)>0),"REF31_THRESHOLD")
 }
 # Validate at every leaf-line intersection, all claimed segment endpoints and midpoints.
 for(menu in menus){
  f<-take(F);f<-f[f$menu==menu,];f<-f[order(f$cost_from),];ok<-which(ref_menu31(t,menu))
  check(nrow(f)>0&&abs(f$cost_from[1])<tol&&abs(tail(f$cost_to,1)-.05)<tol&&all(f$cost_to>f$cost_from)&&close(head(f$cost_to,-1),tail(f$cost_from,-1))&&all(f$lower_slope%in%0:2)&&all(f$upper_slope%in%0:2),"REF31_FRONTIER_COVERAGE")
  for(k in c("lower","upper")){
   x<-if(k=="lower")al else au;inter<-f[[paste0(k,"_intercept")]];slope<-f[[paste0(k,"_slope")]];sel<-match(f[[paste0(k,"_tree")]],ids)
   check(all(sel%in%ok)&&close(inter,x[cbind(sel,slope+1)]),"REF31_FRONTIER_WITNESS")
   for(j in seq_len(nrow(f))){q<-c(f$cost_from[j],(f$cost_from[j]+f$cost_to[j])/2,f$cost_to[j]);check(all(abs(inter[j]+slope[j]*q-vapply(q,function(c0)eval(x,c0)[sel[j]],0.0))<tol),"REF31_FRONTIER_ACTIVE")}
   cuts<-c(0,.05,f$cost_from,f$cost_to,(f$cost_from+f$cost_to)/2)
   for(dep in 0:1)for(dep2 in (dep+1):2){v0<-unique(x[ok,dep+1]);v1<-unique(x[ok,dep2+1]);cuts<-c(cuts,as.numeric(outer(v0[is.finite(v0)],v1[is.finite(v1)],"-"))/(dep2-dep))}
   cuts<-sort(unique(cuts[is.finite(cuts)&cuts>=0&cuts<=.05]));ix<-findInterval(cuts,f$cost_from,all.inside=FALSE);ix<-pmin(nrow(f),pmax(1,ix))
   check(close(inter[ix]+slope[ix]*cuts,vapply(cuts,function(c0)min(eval(x,c0)[ok]),0.0)),"REF31_FRONTIER_ENVELOPE")
  }
 }
 cat("II-M31 independent tree/menu/threshold/frontier",id,p,"PASS\n")
}
cat("II-M31 complete independent decision report PASS\n")
