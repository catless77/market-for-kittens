options(warn=2)
source("tests/reference33.R")
a<-commandArgs(TRUE);dest<-if(length(a))a[1]else"expected";filter<-if(length(a)>1)a[2]else NULL;shard<-length(a)>2&&a[3]=="shard"
read<-function(n)readt(dest,n);old<-function(n)readt("baseline/m32/expected",n);p31<-function(n)readt("baseline/m31/expected",n);p30<-function(n)readt("baseline/m30/expected",n)
D<-read("design");C<-read("cost_design");CP<-read("probability_cost_design");L<-read("imprecision_leaf_bounds");VI<-read("imprecision_tree_values");VP<-read("probability_tree_values");M<-read("menu_values");G<-read("gains");S<-read("summary");H<-read("net_uncertainty_brackets")
B<-readt("baseline/m28/expected","queries");P0<-p30("posteriors");P1<-p31("pair_posteriors");U<-read("imprecision_posteriors");A0<-old("anchors");CW<-p30("candidate_catalog");WS1<-p31("witness_support");WS2<-old("witness_support");PB<-p30("prior_bindings")
T<-ref_trees31()$trees;Ld<-ref_leaf32();men<-c("ONE_OR_STOP","STATIC_UP_TO_TWO","ADAPTIVE_UP_TO_TWO")
tol<-1e-9;close<-function(x,y)near_ref(as.numeric(x),as.numeric(y),tol)
scope<-function(z,fields,w,n){check(nrow(z)==n&&!anyDuplicated(keys(z,fields))&&setequal(keys(z,fields),keys(w,fields)),"REF33_REPORT_SCOPE")}
if(shard)D<-D[D$context_id==filter|D$panel==filter,]
cc<-expand.grid(context_id=D$context_id,preference_id=c("p01","p02"),stringsAsFactors=FALSE)
ni<-data.frame(family="IMPRECISION",noise_id=sprintf("I%02d",0:4),param=c(0,.1,.25,.5,1))
np<-data.frame(family="CORRUPTION",noise_id=sprintf("P%02d",0:6),param=c(0,.025,.05,.1,.25,.5,1))
dc<-rbind(merge(ni,C,by=NULL),merge(np,CP,by=NULL))
lc<-merge(merge(cc,ni,by=NULL),Ld,by="preference_id")
tc<-merge(merge(cc,T,by="preference_id"),dc,by=NULL);mc<-merge(merge(cc,dc,by=NULL),data.frame(menu=men),by=NULL)
scope(L,c("context_id","noise_id","tree_id","path"),lc,nrow(lc))
scope(VI,c("context_id","noise_id","tree_id","profile_id","cost_id"),tc[tc$family=="IMPRECISION",],sum(tc$family=="IMPRECISION"))
scope(VP,c("context_id","noise_id","tree_id","profile_id","cost_id"),tc[tc$family=="CORRUPTION",],sum(tc$family=="CORRUPTION"))
scope(M,c("context_id","preference_id","family","noise_id","profile_id","cost_id","menu"),mc,nrow(mc))
scope(G,c("context_id","preference_id","family","noise_id","profile_id","cost_id"),merge(cc,dc,by=NULL),nrow(cc)*nrow(dc))
sf<-c("preference_id","family","noise_id","profile_id","cost_id")
scope(S,sf,merge(unique(cc["preference_id"]),dc,by=NULL),2*nrow(dc))
hf<-c("context_id","preference_id","family","profile_id","cost_id")
scope(H,hf,merge(cc,unique(dc[c("family","profile_id","cost_id")]),by=NULL),nrow(cc)*nrow(unique(dc[c("family","profile_id","cost_id")])))
# Perfect uniform grid correspondence to M31 and both no-information
# limits. Compare matching rows rather than requiring full predecessor
# grids for the probability sensitivity subset.
match_old<-function(z,name,fields,cols){
 q<-p31(name);q<-q[q$context_id%in%D$context_id,];z<-z[z$noise_id%in%c("I00","P00")&z$profile_id=="k01",];j<-match(keys(z,fields),keys(q,fields))
 check(!anyNA(j)&&near_ref(as.matrix(z[cols]),as.matrix(q[j,cols]),tol),"REF33_PERFECT_DIAGONAL")
}
match_old(VI,"tree_values",c("context_id","tree_id","cost_id"),c("lower","upper"));match_old(VP,"tree_values",c("context_id","tree_id","cost_id"),c("lower","upper"))
for(f in c("IMPRECISION","CORRUPTION")){match_old(M[M$family==f,],"menu_values",c("context_id","preference_id","cost_id","menu"),c("lower","upper"));match_old(G[G$family==f,],"gains",c("context_id","preference_id","cost_id"),c("net_gain_lower","net_gain_upper","second_gain_lower","second_gain_upper","adaptive_gain_lower","adaptive_gain_upper"))}
check(all(G$net_gain_upper[G$param==1]<=REFM33),"REF33_NO_INFORMATION_CONTROL")
# Independent summary / uncertainty threshold audit.
gs<-split(seq_len(nrow(G)),keys(G,sf));ms<-split(seq_len(nrow(M)),keys(M,sf))
for(i in seq_len(nrow(S))){
 s<-S[i,];k<-keys(s,sf);g<-G[gs[[k]],];m<-M[ms[[k]],];m<-m[m$menu==men[3],]
 check(s$contexts==nrow(g)&&close(unlist(s[c("param","scale","c_q01","c_q02","c_q03")]),unlist(g[1,c("param","scale","c_q01","c_q02","c_q03")])),"REF33_SUMMARY_KEY")
 for(j in c("net","second","adaptive")){
  lo<-g[[paste0(j,"_gain_lower")]];hi<-g[[paste0(j,"_gain_upper")]]
  check(close(unlist(s[paste0(j,c("_positive","_no_material","_unresolved","_max_lower"))]),c(sum(lo>REFM33),sum(hi<=REFM33),sum(lo<=REFM33&hi>REFM33),max(lo))),"REF33_SUMMARY_GAIN")
 }
 check(close(unlist(s[paste0("selected_",c("stop","one","fixed_two","adaptive"))]),vapply(c("STOP","ONE","FIXED_TWO","ADAPTIVE"),function(x)sum(m$selected_class==x),0L)),"REF33_SUMMARY_CLASS")
}
hg<-split(seq_len(nrow(G)),keys(G,hf))
for(i in seq_len(nrow(H))){
 h<-H[i,];g<-G[hg[[keys(h,hf)]],];pos<-g$param[g$net_gain_lower>REFM33];no<-g$param[g$net_gain_upper<=REFM33];x<-if(length(pos))max(pos)else NA_real_;y<-if(length(no))min(no)else NA_real_
 check(isTRUE(all.equal(h$certified_through,x,tolerance=tol))&&isTRUE(all.equal(h$ruled_out_from,y,tolerance=tol))&&h$levels==nrow(g)&&close(unlist(h[c("scale","c_q01","c_q02","c_q03")]),unlist(g[1,c("scale","c_q01","c_q02","c_q03")]))&&(is.na(x)||is.na(y)||x<y),"REF33_BRACKET")
}
# Check conditional expected regret rows independently. For a fixed
# candidate family or guard mixture the adversary's row is the true
# preference-cell vertex, the truthful leaf and ANY observed leaf.
rv<-rbind(ref_cells30()[c("cell_id","objective_id")],ref_pairs31()[c("cell_id","objective_id")])
f0<-c("context_id","preference_id","noise_id");f1<-c(f0,"profile_id")
li<-split(seq_len(nrow(L)),keys(L,f0));ii<-split(seq_len(nrow(VI)),keys(VI,f1));pi<-split(seq_len(nrow(VP)),keys(VP,f1));mi<-split(seq_len(nrow(M)),keys(M,f1));gi<-split(seq_len(nrow(G)),keys(G,f1))
edges<-rbind(c(1L,3L),c(2L,3L),c(1L,2L))
for(i in seq_len(nrow(cc))){
 key<-cc[i,];id<-key$context_id;p<-key$preference_id
 if(!is.null(filter)&&!filter%in%c(id,D$panel[match(id,D$context_id)]))next
 take<-function(z)z[z$context_id==id&z$preference_id==p,]
 t<-T[T$preference_id==p,];l0<-Ld[Ld$preference_id==p,];b<-take(B);perfect<-rbind(take(P0)[c("cell_id","lower","upper")],take(P1)[c("cell_id","lower","upper")]);u<-take(U)
 leaf<-function(v){l<-l0;l$lower<-b$lower;l$upper<-b$upper;if(!is.null(v)){j<-match(l$cell_id,v$cell_id);ix<-which(!is.na(j));l$lower[ix]<-v$lower[j[ix]];l$upper[ix]<-v$upper[j[ix]]};l}
 lf<-leaf(perfect);ids<-t$tree_id;sp<-split(seq_len(nrow(lf)),factor(lf$tree_id,levels=ids))
 c0<-CW[CW$context_id==id&CW$feasible,];GM<-as.matrix(c0[ra28]);rownames(GM)<-c0$candidate_id
 rk<-PB$candidate_id[PB$context_id==id&PB$source=="M28"&PB$source_id==b$query_id&PB$witness_ref==b$witness_run];check(length(rk)==1&&rk%in%rownames(GM),"REF33_PROB_ROOT")
 A<-A0[A0$context_id==id,];V<-as.matrix(A[paste0("weight_",ra28)]);rscore<-GM[rk,]
 source_score<-function(w){check(nrow(w)>0&&all(w$candidate_id%in%rownames(GM))&&all(w$lambda>0)&&abs(sum(w$lambda)-1)<1e-10,"REF33_PROB_SOURCE");as.numeric(crossprod(w$lambda,GM[w$candidate_id,,drop=FALSE]))}
 F<-Q<-matrix(rscore,nrow(lf),5,byrow=TRUE);P0i<-take(P0)
 for(j in seq_len(nrow(lf))){
  l<-lf[j,];if(l$depth==1)F[j,]<-GM[P0i$witness_candidate[match(l$cell_id,P0i$cell_id)],]
  if(l$depth==2){F[j,]<-source_score(WS1[WS1$context_id==id&WS1$cell_id==l$cell_id,]);Q[j,]<-source_score(WS2[WS2$context_id==id&WS2$report_id==l$cell_id,])}
 }
 # Store independent arrays of vertex-specific score bounds.
 zrow<-lapply(sp,function(ix){
  l<-lf[ix,];r<-list()
  for(j in seq_len(nrow(l))){
   v<-if(l$depth[j]==0)sprintf("o%02d",seq_len(if(p=="p01")4 else 8))else rv$objective_id[rv$cell_id==l$cell_id[j]]
   for(h in seq_len(nrow(l)))for(a in v)r[[length(r)+1L]]<-c(j,h,match(a,A$objective_id))
  }
  r<-do.call(rbind,r);a<-r[,3];m<-list(F[ix,,drop=FALSE],Q[ix,,drop=FALSE],matrix(rscore,length(ix),5,byrow=TRUE));H0<-H1<-matrix(0,nrow(r),3)
  for(j in 1:3){H0[,j]<-A$upper[a]-rowSums(V[a,,drop=FALSE]*m[[j]][r[,1],,drop=FALSE]);H1[,j]<-A$upper[a]-rowSums(V[a,,drop=FALSE]*m[[j]][r[,2],,drop=FALSE])}
  list(r=r,H0=H0,H1=H1)
 })
 for(fam in c("IMPRECISION","CORRUPTION")){
  N<-if(fam=="IMPRECISION")ni else np;co<-if(fam=="IMPRECISION")C else CP
  for(k in seq_len(nrow(N))){
   n<-N[k,];q<-n$param;kk0<-cbind(key,n["noise_id"]);l<-if(fam=="CORRUPTION"||q==0)lf else if(q==1)leaf(NULL)else leaf(u[u$noise_id==n$noise_id,])
   if(fam=="IMPRECISION"){lp<-L[li[[keys(kk0,f0)]],];j<-match(keys(l,c("tree_id","path")),keys(lp,c("tree_id","path")));check(!anyNA(j)&&identical(l$cell_id,lp$cell_id[j])&&identical(l$q_first,lp$q_first[j])&&identical(l$q_second,lp$q_second[j])&&identical(l$depth,lp$depth[j])&&close(l$lower,lp$lower[j])&&close(l$upper,lp$upper[j]),"REF33_LEAF")}
   for(profile in unique(co$profile_id)){
    c1<-co[co$profile_id==profile,];kk<-keys(cbind(kk0,data.frame(profile_id=profile)),f1)
    vv<-if(fam=="IMPRECISION")VI[ii[[kk]],]else VP[pi[[kk]],];mm<-M[mi[[kk]],];gg<-G[gi[[kk]],]
    for(j in seq_len(nrow(c1))){
     c2<-c1[j,];v<-vv[vv$cost_id==c2$cost_id,];v<-v[match(ids,v$tree_id),]
     kw<-c("STOP"=0,"q01"=c2$c_q01,"q02"=c2$c_q02,"q03"=c2$c_q03);cost<-unname(kw[l$q_first]+kw[l$q_second])
     check(all(v$param==q)&&identical(v$class,t$class)&&near_ref(as.matrix(v[c("scale","c_q01","c_q02","c_q03")]),matrix(rep(as.numeric(c2[c("scale","c_q01","c_q02","c_q03")]),each=nrow(v)),ncol=4),tol),"REF33_TREE_COST")
     lower<-upper<-numeric(nrow(t))
     for(h in seq_along(sp)){
      ix<-sp[[h]];u0<-l[ix,];c0<-cost[ix];row<-v[h,]
      if(fam=="IMPRECISION"){
       lower[h]<-max(u0$lower+c0);upper[h]<-max(u0$upper+c0);w<-match(row$worst_path,u0$path);check(!is.na(w)&&close(c0[w],row$worst_cost)&&close(u0$upper[w]+c0[w],upper[h]),"REF33_IMPRECISION_PATH")
      }else{
       cl<-max(u0$lower+(1-q)*c0+q*max(c0));rl<-q*(b$lower+max(c0))+(1-q)*min(c0)
       check(close(c(row$lower_cell,row$lower_root),c(cl,rl)),"REF33_PROB_LOWER_COMPONENTS")
       if(length(ix)==1||q==1){lower[h]<-b$lower+max(c0);upper[h]<-b$upper+max(c0);check(row$source=="ROOT_EXACT","REF33_PROB_ENDPOINT")}
       else if(q==0){lower[h]<-max(u0$lower+c0);upper[h]<-max(u0$upper+c0);check(row$source=="PERFECT_INHERITED","REF33_PROB_ENDPOINT")}
       else{
        lower[h]<-max(cl,rl);z<-zrow[[h]];r<-z$r
        A1<-(1-q)*z$H0+q*z$H1+((1-q)*c0[r[,1]]+q*c0[r[,2]])
        eu<-numeric(3)
        for(edge in 1:3){
         theta<-row[[paste0("theta_",edge)]];check(is.finite(theta)&&theta>=0&&theta<=1,"REF33_GUARD_DOMAIN")
         a0<-A1[,edges[edge,1]];sl<-A1[,edges[edge,2]]-a0;ls<-a0+theta*sl;eu[edge]<-max(ls)
         check(close(eu[edge],row[[paste0("edge_upper_",edge)]]),"REF33_GUARD_VALUE")
         # Independent convex optimality certificate (subgradient):
         # near-active slopes must straddle zero, or point outwards
         # at a constrained endpoint. This checks finite guard search,
         # not unrestricted global optimality.
         active<-sl[ls>=eu[edge]-1e-9]
         check((theta<=1e-9&&max(active)>=-1e-9)||(theta>=1-1e-9&&min(active)<=1e-9)||(min(active)<=1e-9&&max(active)>=-1e-9),"REF33_GUARD_OPTIMALITY")
        }
        check(row$source=="GUARDED"&&row$edge%in%1:3&&close(eu[row$edge],min(eu))&&close(row$theta,row[[paste0("theta_",row$edge)]]),"REF33_GUARD_SELECTION")
        upper[h]<-max(0,min(eu));tr<-match(row$worst_truth,u0$path);cr<-match(row$worst_corrupt,u0$path);av<-match(row$worst_vertex,A$objective_id);w<-which(r[,1]==tr&r[,2]==cr&r[,3]==av)
        check(length(w)==1&&close((1-row$theta)*A1[w,edges[row$edge,1]]+row$theta*A1[w,edges[row$edge,2]],upper[h]),"REF33_GUARD_WORST_ROW")
       }
      }
     }
     check(close(v$lower,lower)&&close(v$upper,upper)&&all(lower<=upper+2e-7),"REF33_TREE_VALUE")
     ans<-matrix(0,3,2)
     for(h in seq_along(men)){
      m<-mm[mm$cost_id==c2$cost_id&mm$menu==men[h],];ok<-which(ref_menu31(t,men[h]));s<-match(m$selected_tree,ids);ans[h,]<-c(min(lower[ok]),min(upper[ok]))
      check(s%in%ok&&close(c(m$lower,m$upper),ans[h,])&&close(upper[s],m$upper)&&identical(m$selected_class,t$class[s])&&m$eligible_trees==sum(lower[ok]<=m$upper+REFM33)&&m$certified_unique==(m$upper+REFM33<min(c(Inf,lower[setdiff(ok,s)]))),"REF33_MENU")
     }
     gain<-gg[gg$cost_id==c2$cost_id,];check(close(unlist(gain[c("root_lower","root_upper","one_lower","one_upper","static_lower","static_upper","adaptive_lower","adaptive_upper")]),c(b$lower,b$upper,as.vector(t(ans)))),"REF33_GAIN_BASE")
     pairs<-rbind(c(b$lower,b$upper),ans[1:2,]);for(h in 1:3){name<-c("net","second","adaptive")[h];check(close(unlist(gain[paste0(name,"_gain_",c("lower","upper"))]),pmax(0,pairs[h,]-rev(ans[3,]))),"REF33_GAIN")}
    }
   }
  }
 }
 cat("II-M33 independent imprecision/corruption/tree/menu report",id,p,"PASS\n");flush.console()
}
cat("II-M33 independent report PASS\n")
