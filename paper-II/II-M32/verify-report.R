options(warn=2)
source("tests/reference32.R")
a<-commandArgs(TRUE);dest<-if(length(a))a[1]else"expected";filter<-if(length(a)>1)a[2]else NULL;shard<-length(a)>2&&a[3]=="shard"
read<-function(n)readt(dest,n);old<-function(n)readt("baseline/m31/expected",n);older<-function(n)readt("baseline/m30/expected",n)
D<-read("design");C<-read("cost_design");L<-read("leaf_bounds");V<-read("tree_values");M<-read("menu_values");G<-read("gains");F<-read("continuous_regions");S<-read("summary");W<-read("ambiguity_penalty")
B<-readt("baseline/m28/expected","queries");P0<-older("posteriors");P<-old("pair_posteriors");U<-read("union_posteriors")
T<-ref_trees31()$trees;Ld<-ref_leaf32();K<-ref_cost32();men<-c("ONE_OR_STOP","STATIC_UP_TO_TWO","ADAPTIVE_UP_TO_TWO");comps<-c("ASK_VS_STOP","SECOND_VS_UP_TO_ONE","ADAPTIVE_VS_STATIC")
tol<-1e-9;close<-function(x,y)near_ref(as.numeric(x),as.numeric(y),tol)
scope<-function(z,fields,w,n){check(nrow(z)==n&&!anyDuplicated(keys(z,fields))&&setequal(keys(z,fields),keys(w,fields)),"REF32_REPORT_SCOPE")}
if(shard)D<-D[D$context_id==filter|D$panel==filter,]
cc<-expand.grid(context_id=D$context_id,preference_id=c("p01","p02"),error_id=c("E0","E1","E2"),stringsAsFactors=FALSE)
lc<-merge(cc,Ld,by="preference_id");tc<-merge(merge(cc,T,by="preference_id"),C,by=NULL);mc<-merge(merge(cc,C,by=NULL),data.frame(menu=men),by=NULL)
scope(L,c("context_id","error_id","tree_id","path"),lc,nrow(lc))
scope(V,c("context_id","error_id","tree_id","profile_id","cost_id"),tc,nrow(tc))
scope(M,c("context_id","preference_id","error_id","profile_id","cost_id","menu"),mc,nrow(mc))
scope(G,c("context_id","preference_id","error_id","profile_id","cost_id"),merge(cc,C,by=NULL),nrow(cc)*nrow(C))
scope(W,c("context_id","preference_id","profile_id","cost_id"),merge(cc[cc$error_id=="E0",],C,by=NULL),nrow(cc)*nrow(C)/3)
scope(S,c("preference_id","error_id","profile_id","cost_id"),merge(unique(cc[c("preference_id","error_id")]),C,by=NULL),6*nrow(C))
check(all(keys(F,c("context_id","preference_id","error_id","profile_id"))%in%keys(mc,c("context_id","preference_id","error_id","profile_id")))&&!anyDuplicated(keys(F,c("context_id","error_id","profile_id","comparison","bound","tree_id"))),"REF32_REGION_SCOPE")
# Uniform perfect answers must reproduce every M31 grid lower and upper
# bound, not only summary counts.
match_old<-function(z,name,fields,cols){
 q<-old(name);q<-q[q$context_id%in%D$context_id,];z<-z[z$error_id=="E0"&z$profile_id=="k01",];j<-match(keys(q,fields),keys(z,fields))
 check(nrow(q)==nrow(z)&&!anyNA(j)&&near_ref(as.matrix(z[j,cols]),as.matrix(q[cols]),tol),"REF32_M31_DIAGONAL")
}
match_old(V,"tree_values",c("context_id","tree_id","cost_id"),c("lower","upper"))
match_old(M,"menu_values",c("context_id","preference_id","cost_id","menu"),c("lower","upper"))
match_old(G,"gains",c("context_id","preference_id","cost_id"),c("net_gain_lower","net_gain_upper","second_gain_lower","second_gain_upper","adaptive_gain_lower","adaptive_gain_upper"))
# Independent aggregation over full design, even if a single context is
# requested for targeted mutants.
sf<-c("preference_id","error_id","profile_id","cost_id")
gs<-split(seq_len(nrow(G)),keys(G,sf));ms<-split(seq_len(nrow(M)),keys(M,sf))
for(i in seq_len(nrow(S))){
 s<-S[i,];k<-keys(s,sf);g<-G[gs[[k]],];m<-M[ms[[k]],];m<-m[m$menu==men[3],]
 check(s$contexts==nrow(g)&&close(unlist(s[c("scale","c_q01","c_q02","c_q03")]),unlist(g[1,c("scale","c_q01","c_q02","c_q03")])),"REF32_SUMMARY_KEY")
 for(j in c("net","second","adaptive")){
  lo<-g[[paste0(j,"_gain_lower")]];hi<-g[[paste0(j,"_gain_upper")]]
  check(close(unlist(s[paste0(j,c("_positive","_no_material","_unresolved","_max_lower"))]),c(sum(lo>REFM32),sum(hi<=REFM32),sum(lo<=REFM32&hi>REFM32),max(lo))),"REF32_SUMMARY_GAIN")
 }
 check(close(unlist(s[paste0("selected_",c("stop","one","fixed_two","adaptive"))]),vapply(c("STOP","ONE","FIXED_TWO","ADAPTIVE"),function(x)sum(m$selected_class==x),0L)),"REF32_SUMMARY_CLASS")
}
# Ambiguity penalty and decisive degeneracy controls.
fields<-c("context_id","preference_id","profile_id","cost_id");z<-lapply(c("E0","E1","E2"),function(e){q<-G[G$error_id==e,];q[match(keys(W,fields),keys(q,fields)),]})
check(!anyNA(z[[1]]$context_id)&&!anyNA(z[[2]]$context_id)&&!anyNA(z[[3]]$context_id),"REF32_PENALTY_KEY")
check(near_ref(as.matrix(W[c("scale","c_q01","c_q02","c_q03")]),as.matrix(z[[1]][c("scale","c_q01","c_q02","c_q03")]),tol),"REF32_PENALTY_COST")
for(m in c("one","static","adaptive"))for(j in 1:2){
 name<-paste0(m,"_",c("E1_E0","E2_E1")[j]);lo<-z[[j+1]][[paste0(m,"_lower")]];hi<-z[[j+1]][[paste0(m,"_upper")]];ol<-z[[j]][[paste0(m,"_lower")]];ou<-z[[j]][[paste0(m,"_upper")]]
 check(close(W[[paste0(name,"_lower")]],pmax(0,lo-ou))&&close(W[[paste0(name,"_upper")]],pmax(0,hi-ol))&&all(hi+tol>=ol),"REF32_AMBIGUITY_PENALTY")
}
check(all(z[[3]]$net_gain_upper<=REFM32)&&all(z[[2]]$one_upper-z[[2]]$root_lower<=REFM32)&&all(z[[2]]$root_upper-z[[2]]$one_lower<=REFM32)&&all(z[[2]]$net_gain_upper[z[[2]]$preference_id=="p01"]<=REFM32),"REF32_ERROR_CONTROLS")
# Index once by context/preference/error/profile for large tables.
f0<-c("context_id","preference_id","error_id");f1<-c(f0,"profile_id")
li<-split(seq_len(nrow(L)),keys(L,f0));vi<-split(seq_len(nrow(V)),keys(V,f1));mi<-split(seq_len(nrow(M)),keys(M,f1));gi<-split(seq_len(nrow(G)),keys(G,f1));fi<-split(seq_len(nrow(F)),keys(F,f1))
# Independently recover the feasible interval of each candidate by
# finding all crossings with each affine competitor, then evaluating
# strict inequalities at each open segment midpoint. This avoids
# using the production intersection-of-inequalities logic.
ref_region<-function(z,sl,t,k,side){
 cmp<-ref_compare32(t,k);x<-if(side=="CERTIFIED")"upper"else"lower";y<-if(side=="CERTIFIED")"lower"else"upper"
 # All competitors have a single slope and highest intercept.
 cb<-vapply(cmp$b,function(i)max(z[[i]][[y]]),0.0);cs<-vapply(cmp$b,function(i)sl[[i]][1],0.0)
 rows<-list()
 for(i in cmp$a){
  a<-z[[i]][[x]];s<-sl[[i]]
  cut<-c(0,.05)
  for(j in seq_along(a))for(h in seq_along(cb))if(abs(s[j]-cs[h])>1e-14){
   q<-(cb[h]-a[j]-REFM32)/(s[j]-cs[h]);if(q>0&&q<.05)cut<-c(cut,q)
  }
  cut<-sort(unique(cut));ok<-function(c0)max(a+s*c0)+REFM32<min(cb+cs*c0)
  mid<-(head(cut,-1)+tail(cut,-1))/2;good<-vapply(mid,ok,TRUE)
  if(any(good)){
   ix<-which(good);check(all(diff(ix)==1),"REF32_NONCONVEX_INTERVAL")
   left<-cut[min(ix)];right<-cut[max(ix)+1L]
   rows[[length(rows)+1L]]<-data.frame(comparison=k,bound=side,tree_id=t$tree_id[i],cost_from=left,cost_to=right,include_from=left==0&&ok(0),include_to=right==.05&&ok(.05))
  }
 }
 if(!length(rows))return(NULL);do.call(rbind,rows)
}
for(i in seq_len(nrow(cc))){
 key<-cc[i,];id<-key$context_id;p<-key$preference_id;e<-key$error_id
 if(!is.null(filter)&&!filter%in%c(id,D$panel[match(id,D$context_id)]))next
 take<-function(z)z[z$context_id==id&z$preference_id==p,]
 t<-T[T$preference_id==p,];l<-Ld[Ld$preference_id==p,];b<-take(B)
 l$lower<-b$lower;l$upper<-b$upper;l$posterior_source<-"ROOT"
 if(e=="E0"){
  q<-rbind(take(P0)[c("cell_id","lower","upper")],take(P)[c("cell_id","lower","upper")]);j<-match(l$cell_id,q$cell_id);ix<-which(!is.na(j))
  l$lower[ix]<-q$lower[j[ix]];l$upper[ix]<-q$upper[j[ix]];l$posterior_source[ix]<-ifelse(l$depth[ix]==1,"PERFECT_ONE","PERFECT_TWO")
 }else if(e=="E1"){
  q<-take(U);ix<-which(l$depth==2);j<-match(l$cell_id[ix],q$report_id);l$lower[ix]<-q$lower[j];l$upper[ix]<-q$upper[j];l$posterior_source[ix]<-q$source[j]
 }
 lp<-L[li[[keys(key,f0)]],];j<-match(keys(l,c("tree_id","path")),keys(lp,c("tree_id","path")));check(!anyNA(j)&&identical(l$cell_id,lp$cell_id[j])&&identical(l$depth,lp$depth[j])&&identical(l$q_first,lp$q_first[j])&&identical(l$q_second,lp$q_second[j])&&identical(l$posterior_source,lp$posterior_source[j])&&close(l$lower,lp$lower[j])&&close(l$upper,lp$upper[j]),"REF32_REPORT_LEAF")
 ids<-t$tree_id;z<-split(l,factor(l$tree_id,levels=ids))
 for(k in seq_len(nrow(K))){
  k0<-K[k,];q<-C[C$profile_id==k0$profile_id,];kw<-c("STOP"=0,"q01"=k0$m_q01,"q02"=k0$m_q02,"q03"=k0$m_q03);sl<-lapply(z,function(a)unname(kw[a$q_first]+kw[a$q_second]))
  kk<-keys(cbind(key,k0["profile_id"]),f1);vv<-V[vi[[kk]],];mm<-M[mi[[kk]],];gg<-G[gi[[kk]],];f<-F[if(is.null(fi[[kk]]))integer(0)else fi[[kk]],,drop=FALSE]
  if(is.null(fi[[kk]]))f<-F[FALSE,]
  expected<-list()
  for(comp in comps)for(side in c("CERTIFIED","POSSIBLE"))expected[[length(expected)+1L]]<-ref_region(z,sl,t,comp,side)
  ex<-do.call(rbind,expected);if(is.null(ex))check(nrow(f)==0,"REF32_REGION_EMPTY")else{
   ff<-c("comparison","bound","tree_id");check(nrow(ex)==nrow(f)&&setequal(keys(ex,ff),keys(f,ff)),"REF32_REGION_SET")
   j<-match(keys(ex,ff),keys(f,ff));check(close(ex$cost_from,f$cost_from[j])&&close(ex$cost_to,f$cost_to[j])&&identical(ex$include_from,f$include_from[j])&&identical(ex$include_to,f$include_to[j]),"REF32_REGION_ENDPOINT")
  }
  for(j in seq_len(nrow(q))){
   c0<-q[j,];cost<-c0$scale;v<-vv[vv$cost_id==c0$cost_id,];v<-v[match(ids,v$tree_id),]
   lower<-vapply(seq_along(z),function(h)max(z[[h]]$lower+cost*sl[[h]]),0.0);upper<-vapply(seq_along(z),function(h)max(z[[h]]$upper+cost*sl[[h]]),0.0)
   check(close(v$lower,lower)&&close(v$upper,upper)&&identical(v$class,t$class)&&near_ref(as.matrix(v[c("scale","c_q01","c_q02","c_q03")]),matrix(rep(as.numeric(c0[c("scale","c_q01","c_q02","c_q03")]),each=nrow(v)),ncol=4),tol),"REF32_TREE_VALUE")
   for(h in seq_along(z)){u<-z[[h]];w<-match(v$worst_upper_path[h],u$path);check(!is.na(w)&&close(v$worst_upper_questions[h],u$depth[w])&&close(v$worst_upper_cost[h],sl[[h]][w]*cost)&&close(v$upper[h],u$upper[w]+cost*sl[[h]][w]),"REF32_TREE_PATH")}
   ans<-matrix(0,3,2)
   for(h in seq_along(men)){
    m<-mm[mm$cost_id==c0$cost_id&mm$menu==men[h],];ok<-which(ref_menu31(t,men[h]));s<-match(m$selected_tree,ids)
    ans[h,]<-c(min(lower[ok]),min(upper[ok]))
    check(s%in%ok&&close(c(m$lower,m$upper),ans[h,])&&close(upper[s],m$upper)&&identical(m$selected_class,t$class[s]),"REF32_MENU")
    check(m$selected_max_questions==max(z[[s]]$depth)&&m$selected_worst_path==v$worst_upper_path[s]&&m$selected_worst_questions==v$worst_upper_questions[s]&&close(m$selected_worst_cost,v$worst_upper_cost[s])&&m$eligible_trees==sum(lower[ok]<=m$upper+REFM32)&&m$certified_unique==(m$upper+REFM32<min(c(Inf,lower[setdiff(ok,s)]))),"REF32_MENU_WITNESS")
    check(close(unlist(m[c("scale","c_q01","c_q02","c_q03")]),unlist(c0[c("scale","c_q01","c_q02","c_q03")])),"REF32_MENU_COST")
   }
   gain<-gg[gg$cost_id==c0$cost_id,];check(close(unlist(gain[c("root_lower","root_upper","one_lower","one_upper","static_lower","static_upper","adaptive_lower","adaptive_upper")]),c(b$lower,b$upper,as.vector(t(ans))))&&close(unlist(gain[c("scale","c_q01","c_q02","c_q03")]),unlist(c0[c("scale","c_q01","c_q02","c_q03")])),"REF32_GAIN_BASE")
   pairs<-rbind(c(b$lower,b$upper),ans[1:2,]);for(h in 1:3){
    n<-c("net","second","adaptive")[h];bounds<-pmax(0,pairs[h,]-rev(ans[3,]));check(close(unlist(gain[paste0(n,"_gain_",c("lower","upper"))]),bounds),"REF32_GAIN")
    for(side in c("CERTIFIED","POSSIBLE")){
     y<-f[f$comparison==comps[h]&f$bound==side,];hit<-any((cost>y$cost_from|(cost==y$cost_from&y$include_from))&(cost<y$cost_to|(cost==y$cost_to&y$include_to)))
     target<-bounds[if(side=="CERTIFIED")1 else 2]>REFM32;check(hit==target,"REF32_REGION_GRID")
    }
   }
  }
 }
 cat("II-M32 independent tree/menu/region report",id,p,e,"PASS\n");flush.console()
}
cat("II-M32 independent report PASS\n")
