# M8 finite adversarial search over feasible joint M6 coordinates and paired M7 policies.
M8_MARK<-"FINITE_ADVERSARIAL_SYNTHETIC_NOT_EMPIRICAL_OR_CONTINUOUS_CERTIFICATE"
M8_U<-as.vector(outer(c("W","G","B"),c("f","q","k","l"),function(i,j)paste0("u_",j,"_",i)))
M8_METRICS<-c("Wcap","Wserved","served","Wshare","capacity")
M8_OBJECTIVES<-c("Wcap","Wserved","served","weak_share","strict_share")
M8_POINTS<-c(M7_WITNESSES,sprintf("H%02d",1:6));M8_BASE<-c("center","H01","H02")
M8_EPS<-1e-8
m8_fail<-function(x)stop("M8 admission: ",x,call.=FALSE)
m8_config<-function(root=".") {
  c<-m6_read_csv(file.path(root,"config/m8-contexts.csv"));s<-m6_read_csv(file.path(root,"config/m8-search.csv"))
  want<-c("base","long","w_low","w_high","w_low_long","subscription_high","capacity_tight","w_zero","w_seed")
  if(!identical(c$context,want)||anyNA(c)||any(!is.finite(as.matrix(c[2:8])))||any(as.matrix(c[3:5])<0)||any(abs(rowSums(c[3:5])-1)>1e-12)||any(c$months<1|c$months!=floor(c$months)|c$subscription_multiplier<=0|c$capacity_limit<1|c$entry_step<=0)||!identical(c$role,c("core",rep("stress",6),rep("boundary",2))))m8_fail("context register")
  vals<-setNames(s$value,s$parameter);expected<-c(halton_scan=6,halton_base=2,halton_challenge_first=7,halton_challenge_second=8,base_seed=270501,challenge_seed=270506,step_first=.5,step_second=.25,chunk=8000,tolerance=1e-8)
  if(!identical(names(vals),names(expected))||!m6_eq(vals,expected))m8_fail("search register")
  list(contexts=c,search=as.list(vals))
}
m8_admit<-function(root=".",m5="results-m5",m6="results-m6",m7="results-m7") {
  a<-m7_admit(root,m5,m6);a$m8<-m8_config(root)
  files<-c("m5_input_receipt.csv","m6_input_receipt.csv","m5_factorial_grid.csv","m5_stress_grid.csv","m6_grid.csv","policies.csv","cell_outcomes.csv","market_outcomes.csv","sensitivity.csv","paired_policy.csv",paste0("m7-",c("constants","dynamics","boxes","stress","method-sources"),".csv"),"SUMMARY.txt")
  f<-file.path(m7,files);if(!all(file.exists(f)))m8_fail("required M7 artifacts")
  read<-function(n)m6_read_csv(file.path(m7,n))
  if(!m6_eq(read("m5_input_receipt.csv"),a$m5$receipt)||!m6_eq(read("m6_input_receipt.csv"),a$receipt)||!m6_eq(read("m5_factorial_grid.csv"),a$m5$grids$main)||!m6_eq(read("m5_stress_grid.csv"),a$m5$grids$stress)||!m6_eq(read("m6_grid.csv"),a$m6$grid)||!m6_eq(read("policies.csv"),a$m7$policies))m8_fail("M7 upstream and policy correspondence")
  for(k in c("constants","dynamics","boxes","stress","method-sources")) {
    n<-paste0("m7-",k,".csv");path<-file.path(root,if(k=="method-sources")"data"else"config",n)
    if(!identical(unname(tools::md5sum(path)),unname(tools::md5sum(file.path(m7,n)))))m8_fail("M7 frozen snapshot")
  }
  # Read only actual fields needed for all 99 center replays and exact coverage.
  n<-file.path(m7,"cell_outcomes.csv");header<-names(read.csv(n,nrows=1));cols<-c("design","policy","regime","witness","scope","cell","market","defined","nonempty","empty","W_share_lo","W_share_hi","W_lo_seed","W_hi_seed","G_share_lo","G_share_hi","B_share_lo","B_share_hi","W_share_mean","W_capacity_mean","capacity_mean","served_mean","W_enrolled_mean","entries_mean","exits_mean","operating_mean","cash_mean","deficit_count","W_disp_count","G_disp_count","B_disp_count","coexist_count","W_decline_count","static_W_weak","static_W_strict","static_weak_W_displaced","static_weak_W_decline","static_strict_W_displaced","interpretation")
  if(!all(cols%in%header))m8_fail("M7 cell schema")
  d<-read.csv(n,stringsAsFactors=FALSE,colClasses=ifelse(header%in%cols,NA,"NULL"),na.strings=c("","NA"))
  if(nrow(d)!=661440L||anyDuplicated(m6_key(d,c("design","policy","regime","witness","scope","cell","market")))||!all(d$interpretation==M7_MARK))m8_fail("M7 cell coverage")
  d<-d[d$design=="reference"&d$policy=="ref"&d$witness=="center",];if(nrow(d)!=99L*1060L)m8_fail("M7 center coverage")
  a$center<-split(d,d$regime);a$m7receipt<-data.frame(file=files,bytes=file.info(f)$size,md5=unname(tools::md5sum(f)),interpretation="byte_identity_not_authentication")
  a$z<-a$m5$features;if(!all(a$z$defined))m8_fail("current adversarial domain requires defined M5 engagements; not promoted")
  a$pol<-a$m7$policies[a$m7$policies$design=="policy",];a$ref<-a$m7$policies[a$m7$policies$policy=="ref",];a
}
# Exact mixed-radix radical inverse; deterministic coordinates, not probabilities.
m8_halton<-function(index,base){if(index<1||index!=floor(index)||base<2||base!=floor(base))stop("M8 Halton domain");x<-0;f<-1/base;while(index>0){x<-x+f*(index%%base);index<-index%/%base;f<-f/base};x}
m8_u<-function(point,L) {
  n<-nrow(L$fl);u<-matrix(.5,n,12,dimnames=list(NULL,M8_U));
  if(grepl("^H[0-9][0-9]$",point)){i<-as.integer(substring(point,2));v<-vapply(c(2,3,5,7,11,13,17,19,23,29,31,37),function(b)m8_halton(i,b),numeric(1));u[,]<-rep(v,each=n)}
  else if(point!="center") {
    if(!point%in%M7_WITNESSES)stop("M8 unknown point")
    favored<-substr(point,1,1);u[,1:6]<-0;u[,7:12]<-1
    u[,paste0("u_f_",favored)]<-1;u[,paste0("u_q_",favored)]<-1;u[,paste0("u_k_",favored)]<-0;u[,paste0("u_l_",favored)]<-0
    u[rep_len(L$coupled,n),7:9]<-.5
  }
  u
}
# Feasible interpolation is surjective within each independent interval and ordered/shared block.
m8_joint<-function(U,L) {
  n<-nrow(L$fl);if(!is.matrix(U)||!identical(dim(U),c(n,12L))||any(!is.finite(U)|U<0|U>1))stop("M8 coordinate domain",call.=FALSE)
  blend<-function(lo,hi,u){v<-lo+(hi-lo)*u;v[u==0]<-lo[u==0];v[u==1]<-hi[u==1];v[u==.5]<-(lo[u==.5]+hi[u==.5])/2;v}
  f<-blend(L$fl,L$fh,U[,1:3,drop=FALSE]);q<-blend(L$ql,L$qh,U[,4:6,drop=FALSE]);k<-blend(L$kl,L$kh,U[,7:9,drop=FALSE]);l<-blend(L$ll,L$lh,U[,10:12,drop=FALSE])
  ordered<-rep_len(L$ordered,n);coupled<-rep_len(L$coupled,n)
  q[ordered,2:3]<-U[ordered,5:6,drop=FALSE]*q[ordered,1]
  k[coupled,2:3]<-k[coupled,1]
  inside<-function(v,a,b)all(v>=a-1e-8&v<=b+1e-8)
  if(!inside(f,L$fl,L$fh)||!inside(q,L$ql,L$qh)||!inside(k,L$kl,L$kh)||!inside(l,L$ll,L$lh)||any(q[ordered,2]>q[ordered,1]+1e-8|q[ordered,3]>q[ordered,1]+1e-8)||any(k[coupled,2]!=k[coupled,1]|k[coupled,3]!=k[coupled,1]))stop("M8 infeasible joint point",call.=FALSE)
  list(f=f,q=q,k=k,l=l)
}
m8_static<-function(b) {
  x<-b$pair$G_W$hi;y<-b$pair$B_W$hi
  cbind(weak=x<=M6_TOL&y<=M6_TOL,strict=x< -M6_TOL&y< -M6_TOL)
}
m8_slice<-function(b,ix) {
  l<-lapply(b$limits,function(x)if(is.matrix(x))x[ix,,drop=FALSE]else if(length(x)==1)x else x[ix]);p<-lapply(b$pair,function(x)lapply(x,function(v)v[ix]));list(limits=l,pair=p)
}
# Reconstruct limits for arbitrary same-world coordinates, batching by regime.
m8_prepare<-function(a,rows) {
  n<-nrow(rows);lo<-list();for(k in c("fl","fh","ql","qh","kl","kh","ll","lh"))lo[[k]]<-m7_zero(n);lo$ordered<-lo$coupled<-rep(FALSE,n)
  pairs<-lapply(M6_PAIRS,function(x)list(lo=numeric(n),hi=numeric(n)))
  z<-a$z[rows$world,];if(anyNA(z$scope)||!all(rows$regime%in%a$m6$grid$regime))m8_fail("scenario key")
  for(g in unique(rows$regime)){i<-which(rows$regime==g);b<-m6_bounds(z[i,],m6_pars(a$m6,a$m6$grid[match(g,a$m6$grid$regime),]));for(k in names(lo)){if(is.matrix(lo[[k]]))lo[[k]][i,]<-b$limits[[k]]else lo[[k]][i]<-b$limits[[k]]};for(k in names(pairs))for(v in c("lo","hi"))pairs[[k]][[v]][i]<-b$pair[[k]][[v]]}
  list(z=z,b=list(limits=lo,pair=pairs))
}
m8_policy_context<-function(p,c,ctx) {
  p$months<-ctx$months;p$w_initial<-ctx$w_initial;p$g_initial<-ctx$g_initial;p$b_initial<-ctx$b_initial
  c$subscription<-c$subscription*ctx$subscription_multiplier;c$capacity_limit<-ctx$capacity_limit;c$entry_step<-ctx$entry_step
  list(p=p,c=c)
}
m8_run<-function(z,b,U,p,c,ctx,trace_idx=integer()) {
  j<-m8_joint(U,b$limits);pay<-m7_pay(z,j,b);pc<-m8_policy_context(p,c,ctx);s<-m7_sim(pay,pc$p,pc$c,trace_idx)
  v<-cbind(Wcap=s$K[,"W"],Wserved=s$enrolled[,"W"]/pc$p$months,served=s$served,Wshare=s$share[,"W"],capacity=rowSums(s$K))
  if(any(v[,"Wcap"]< -M8_EPS|v[,"Wcap"]>v[,"capacity"]+M8_EPS|v[,"capacity"]>pc$c$capacity_limit+M8_EPS|v[,"Wserved"]< -M8_EPS|v[,"Wserved"]>v[,"served"]+M8_EPS|v[,"served"]>1+M8_EPS|v[,"served"]< -M8_EPS)||any(is.na(v[,"Wshare"])!=(v[,"capacity"]<=M7_EPS))||any(v[,"Wshare"]< -M8_EPS|v[,"Wshare"]>1+M8_EPS,na.rm=TRUE)||any(!is.finite(v[,c(1:3,5)])))stop("M8 metric domain")
  list(v=v,trace=s$trace,joint=j,pay=pay,sim=s)
}
m8_score<-function(v,static,target) {
  out<-rep(Inf,nrow(v));for(t in unique(target)){i<-which(target==t);if(t%in%M8_METRICS)out[i]<-v[i,t]else {eligible<-static[i,if(t=="weak_share")"weak"else"strict"]&!is.na(v[i,"Wshare"]);out[i[eligible]]<-v[i[eligible],"Wshare"]}}
  out
}
# Choose minima per specialty and five targets with deterministic first tie.
m8_anchors<-function(z,ids,regime,points,metrics,static,origin,policy) {
  rows<-list();k<-0L;markets<-sort(unique(z$market[ids]),method="radix")
  for(m in markets)for(t in M8_OBJECTIVES) {
    ix<-which(z$market[ids]==m);ss<-static[ix,,drop=FALSE];best<-Inf;wi<-pi<-NA_integer_
    for(j in seq_along(points)){val<-m8_score(matrix(metrics[ix,j,],nrow=length(ix),dimnames=list(NULL,M8_METRICS)),ss,rep(t,length(ix)));h<-which.min(val);if(length(h)&&is.finite(val[h])&&val[h]<best-M8_EPS){best<-val[h];wi<-ids[ix[h]];pi<-j}}
    if(!is.na(wi)){k<-k+1L;rows[[k]]<-data.frame(world=wi,regime=regime,market=m,point=points[pi],target=t,anchor_score=best,origin=origin,source_policy=policy)}
  }
  do.call(rbind,rows)
}
m8_add_u<-function(a,rows) {
  prep<-m8_prepare(a,rows);U<-matrix(0,nrow(rows),12,dimnames=list(NULL,M8_U));for(p in unique(rows$point)){i<-which(rows$point==p);U[i,]<-m8_u(p,m8_slice(prep$b,i)$limits)};cbind(rows,as.data.frame(U))
}
m8_check_center<-function(z,b,s,a,g) {
  lay<-m6_layout(z);stat<-m8_static(b);x<-m7_cell(z,lay,s,a$ref,g,"center",stat[,"weak"],stat[,"strict"],a$m7$constants);y<-a$center[[as.character(g)]]
  y<-y[match(m6_key(x,c("scope","cell","market")),m6_key(y,c("scope","cell","market"))),]
  if(!m6_eq(x,y[names(x)]))m8_fail("M7 actual reference-center replay")
}
# Systematic common design and full all-seed reference scan. Arrays preserve tested exact outputs.
m8_scan<-function(a) {
  z<-a$z;g<-a$m6$grid;n<-nrow(z);base_ids<-which(z$seed==a$m8$search$base_seed);nb<-length(base_ids);np<-nrow(a$pol);ctx<-a$m8$contexts[1,];c<-a$m7$constants
  ref<-array(NA_real_,c(n,nrow(g),length(M8_POINTS),length(M8_METRICS)),dimnames=list(NULL,as.character(g$regime),M8_POINTS,M8_METRICS))
  base<-array(NA_real_,c(nb,nrow(g),length(M8_BASE),np,length(M8_METRICS)),dimnames=list(NULL,as.character(g$regime),M8_BASE,a$pol$policy,M8_METRICS))
  static<-array(FALSE,c(n,nrow(g),2),dimnames=list(NULL,as.character(g$regime),c("weak","strict")));anchors<-list();k<-0L
  for(gi in seq_len(nrow(g))) {
    b<-m6_bounds(z,m6_pars(a$m6,g[gi,]));m7_check_m6(z,m6_layout(z),b,a$cells[[as.character(g$regime[gi])]]);st<-m8_static(b);static[,gi,]<-st
    for(j in seq_along(M8_POINTS)) {
      u<-m8_u(M8_POINTS[j],b$limits);s<-m8_run(z,b,u,a$ref,c,ctx);ref[,gi,j,]<-s$v
      if(j==1)m8_check_center(z,b,s$sim,a,g$regime[gi]);if(M8_POINTS[j]%in%M8_BASE)base[,gi,match(M8_POINTS[j],M8_BASE),np,]<-s$v[base_ids,]
    }
    k<-k+1L;anchors[[k]]<-m8_anchors(z,seq_len(n),g$regime[gi],M8_POINTS,ref[,gi,,],st,"reference_anchor","p16")
    zb<-z[base_ids,];bb<-m8_slice(b,base_ids)
    for(j in seq_along(M8_BASE)){u<-m8_u(M8_BASE[j],bb$limits);for(p in seq_len(np-1L))base[,gi,j,p,]<-m8_run(zb,bb,u,a$pol[p,],c,ctx)$v}
    for(p in seq_len(np)){k<-k+1L;anchors[[k]]<-m8_anchors(z,base_ids,g$regime[gi],M8_BASE,base[,gi,,p,],st[base_ids,,drop=FALSE],"systematic_anchor",a$pol$policy[p])}
    if(gi%%10==0)cat("M8 systematic and reference boxes completed",gi,"of",nrow(g),"\n")
  }
  list(ref=ref,base=base,static=static,base_ids=base_ids,anchors=m8_add_u(a,do.call(rbind,anchors)))
}
# Projected local search: each move is feasible, and accepted only for strictly smaller harm-target metric.
# Retain exact start, monotone final objective, attempted and accepted counts.
m8_local<-function(a,anchors) {
  ctx<-a$m8$contexts[1,];c<-a$m7$constants;out<-list()
  for(pi in seq_len(nrow(a$pol))) {
    p<-a$pol[pi,];starts<-anchors[anchors$origin=="reference_anchor"|anchors$source_policy==p$policy,]
    prep<-m8_prepare(a,starts);U<-as.matrix(starts[M8_U]);st<-m8_static(prep$b)
    score<-m8_score(m8_run(prep$z,prep$b,U,p,c,ctx)$v,st,starts$target)
    groups<-split(seq_len(nrow(starts)),m6_key(starts,c("regime","market","target")));ix<-vapply(groups,function(i)i[which.min(score[i])],integer(1));ix<-ix[is.finite(score[ix])]
    rows<-starts[ix,];U<-U[ix,,drop=FALSE];b<-m8_slice(prep$b,ix);z<-prep$z[ix,];st<-st[ix,,drop=FALSE];current<-score[ix];initial<-current;initial_u<-U;accepted<-attempted<-integer(length(ix))
    for(step in c(a$m8$search$step_first,a$m8$search$step_second))for(j in 2:11) {
      # Evaluate both signs from the same incumbent; skip identical projected coordinates.
      best<-current;nextu<-U
      for(sign in c(-1,1)) {
        cand<-U;cand[,j]<-pmin(1,pmax(0,U[,j]+sign*step));q<-which(cand[,j]!=U[,j]);if(!length(q))next
        val<-m8_score(m8_run(z[q,],m8_slice(b,q),cand[q,,drop=FALSE],p,c,ctx)$v,st[q,,drop=FALSE],rows$target[q]);attempted[q]<-attempted[q]+1L
        take<-q[which(val<best[q]-M8_EPS)];if(length(take)){best[take]<-val[match(take,q)];nextu[take,]<-cand[take,]}
      }
      changed<-best<current-M8_EPS;accepted<-accepted+as.integer(changed);current<-best;U<-nextu
    }
    if(any(current>initial+M8_EPS))stop("M8 local search monotonicity")
    out[[pi]]<-data.frame(rows[c("world","regime","market","target","point","origin","source_policy")],attack_policy=p$policy,initial_score=initial,final_score=current,attempted=attempted,accepted=accepted,
      setNames(as.data.frame(initial_u),paste0("start_",M8_U)),as.data.frame(U))
    cat("M8 local search completed",p$policy,"starts",nrow(rows),"\n")
  }
  do.call(rbind,out)
}
# Canonical row keys use 17 significant digits: preserve actual latent coordinates, not rounded witnesses.
m8_key<-function(d){formatrow<-function(x)sprintf("%.17g",x);do.call(paste,c(list(d$domain,d$context,d$regime,d$world),lapply(d[M8_U],formatrow),sep="|"))}
m8_bank<-function(a,scan,local) {
  k<-c("world","regime","market",M8_U);ref<-scan$anchors[scan$anchors$origin=="reference_anchor",k]
  anchors<-scan$anchors[k];l<-local[k];base<-rbind(transform(anchors,origin="anchor"),transform(l,origin="adaptive_winner"));base$domain<-"adaptive";base$context<-"base"
  # Fixed challenge coordinates not in search scan, one deterministic main and one stress world per box/specialty.
  markets<-sort(unique(a$z$market),method="radix");grid<-expand.grid(regime=a$m6$grid$regime,market=markets,side=c("main","stress"),stringsAsFactors=FALSE)
  main<-a$m5$grids$main$cell;stress<-a$m5$grids$stress$cell
  j<-match(grid$market,markets);grid$cell<-ifelse(grid$side=="main",main[(17*grid$regime+11*j)%%length(main)+1L],stress[(7*grid$regime+3*j)%%length(stress)+1L]);grid$seed<-a$m8$search$challenge_seed
  grid$world<-match(m6_key(grid,c("cell","market","seed")),m6_key(a$z,c("cell","market","seed")));grid$point<-ifelse(grid$side=="main","H07","H08")
  if(anyNA(grid$world))m8_fail("challenge world key")
  challenge<-m8_add_u(a,grid[c("world","regime","market","point")]);ctx<-a$m8$contexts
  blocks<-list(base);for(i in seq_len(nrow(ctx))) {
    cr<-ctx[i,];domain<-if(cr$role=="boundary")"boundary"else"challenge"
    blocks[[length(blocks)+1L]]<-transform(challenge[k],origin="fixed_challenge",domain=domain,context=cr$context)
    if(cr$context!="base")blocks[[length(blocks)+1L]]<-transform(ref,origin="reference_anchor_stress",domain=if(cr$role=="boundary")"boundary"else"stress",context=cr$context)
  }
  all<-do.call(rbind,blocks);all<-all[!duplicated(m8_key(all)),];all<-all[order(all$domain,all$context,all$regime,all$world,m8_key(all),method="radix"),];all$id<-sprintf("B%06d",seq_len(nrow(all)));all
}
m8_eval_bank<-function(a,bank) {
  n<-nrow(bank);v<-array(NA_real_,c(n,nrow(a$pol),length(M8_METRICS)),dimnames=list(bank$id,a$pol$policy,M8_METRICS));st<-matrix(FALSE,n,2,dimnames=list(NULL,c("weak","strict")))
  for(ctx in a$m8$contexts$context) {
    i<-which(bank$context==ctx);context<-a$m8$contexts[a$m8$contexts$context==ctx,];if(!length(i))next
    for(start in seq(1,length(i),by=a$m8$search$chunk)) {
      ix<-i[start:min(length(i),start+a$m8$search$chunk-1L)];rows<-bank[ix,];p<-m8_prepare(a,rows);U<-as.matrix(rows[M8_U]);st[ix,]<-m8_static(p$b)
      for(k in seq_len(nrow(a$pol)))v[ix,k,]<-m8_run(p$z,p$b,U,a$pol[k,],a$m7$constants,context)$v
    }
    cat("M8 common comparison context",ctx,"scenarios",length(i),"\n")
  }
  list(v=v,static=st)
}
m8_layout<-function(a,scan,bank,eval) {
  # Flatten in exact R array order, one row per scenario; policies remain separate columns.
  g<-a$m6$grid$regime;n<-nrow(a$z);p<-a$pol$policy
  b<-expand.grid(world=scan$base_ids,regime=g,point=M8_BASE,stringsAsFactors=FALSE);b$id<-paste("P",b$regime,b$world,b$point,sep="|");b$market<-a$z$market[b$world];b$context<-"base";b$init_W<-1/3
  st<-scan$static[scan$base_ids,,,drop=FALSE];b$weak<-rep(as.vector(st[,,"weak"]),length(M8_BASE));b$strict<-rep(as.vector(st[,,"strict"]),length(M8_BASE))
  bank$init_W<-a$m8$contexts$w_initial[match(bank$context,a$m8$contexts$context)];bank$weak<-eval$static[,"weak"];bank$strict<-eval$static[,"strict"]
  list(systematic=list(meta=b,v=array(scan$base,c(nrow(b),length(p),length(M8_METRICS)),dimnames=list(NULL,p,M8_METRICS))),bank=list(meta=bank,v=eval$v))
}
# Regret uses identical scenario comparison set: no weighted composite objective or empirical preference prior.
m8_regret<-function(v){best<-apply(v,1,max);r<-best-v;if(any(!is.finite(r)|r< -M8_EPS))stop("M8 regret domain");r}
m8_front<-function(x) { # rows policies, columns distinct maximum-regret objectives
  n<-nrow(x);if(any(!is.finite(x)))return(rep(NA,n));vapply(seq_len(n),function(i)!any(vapply(seq_len(n),function(j)j!=i&&all(x[j,]<=x[i,]+M8_EPS)&&any(x[j,]<x[i,]-M8_EPS),logical(1))),logical(1))
}
m8_policy_roll<-function(meta,v,domain) {
  p<-dimnames(v)[[2]];obj<-c("Wcap","Wserved","served");reg<-lapply(obj,function(k)m8_regret(v[,,k]));names(reg)<-obj
  markets<-c("ALL_SPECIALTIES_WORST",sort(unique(meta$market),method="radix"));out<-list();j<-0L
  for(m in markets)for(subset in c("all","weak","strict")) {
    ix<-which((m=="ALL_SPECIALTIES_WORST"|meta$market==m)&(subset=="all"|if(subset=="weak")meta$weak else meta$strict))
    if(!length(ix))next
    rows<-lapply(seq_along(p),function(k){d<-data.frame(domain=domain,market=m,subset=subset,policy=p[k],scenarios=length(ix),empty=sum(is.na(v[ix,k,"Wshare"])),W_displaced=sum(v[ix,k,"Wshare"]<.1-M8_EPS,na.rm=TRUE),
      W_share_lo=if(all(is.na(v[ix,k,"Wshare"])))NA_real_ else min(v[ix,k,"Wshare"],na.rm=TRUE),W_share_hi=if(all(is.na(v[ix,k,"Wshare"])))NA_real_ else max(v[ix,k,"Wshare"],na.rm=TRUE))
      for(o in obj){x<-v[ix,k,o];r<-reg[[o]][ix,k];d[[paste0("min_",o)]]<-min(x);d[[paste0("min_",o,"_id")]]<-meta$id[ix[which.min(x)]];d[[paste0("regret_",o)]]<-max(r);d[[paste0("regret_",o,"_id")]]<-meta$id[ix[which.max(r)]];d[[paste0("regret_",o,"_best_policy")]]<-p[which.max(v[ix[which.max(r)],,o])]}
      d})
    j<-j+1L;out[[j]]<-do.call(rbind,rows)
  }
  do.call(rbind,out)
}
m8_combine_roll<-function(d) {
  d<-d[d$domain!="boundary",];obj<-c("Wcap","Wserved","served");groups<-split(seq_len(nrow(d)),m6_key(d,c("market","subset","policy")))
  do.call(rbind,lapply(groups,function(i){a<-d[i,];r<-a[1,];r$domain<-"combined_preservation";for(k in c("scenarios","empty","W_displaced"))r[[k]]<-sum(a[[k]])
    r$W_share_lo<-if(all(is.na(a$W_share_lo)))NA_real_ else min(a$W_share_lo,na.rm=TRUE);r$W_share_hi<-if(all(is.na(a$W_share_hi)))NA_real_ else max(a$W_share_hi,na.rm=TRUE)
    for(o in obj){x<-paste0("min_",o);h<-which.min(a[[x]]);r[[x]]<-a[[x]][h];r[[paste0(x,"_id")]]<-a[[paste0(x,"_id")]][h];x<-paste0("regret_",o);h<-which.max(a[[x]]);for(k in c(x,paste0(x,"_id"),paste0(x,"_best_policy")))r[[k]]<-a[[k]][h]};r}))
}
m8_robust<-function(layout) {
  s<-layout$systematic;b<-layout$bank;roll<-list(m8_policy_roll(s$meta,s$v,"systematic"));for(domain in unique(b$meta$domain)){i<-which(b$meta$domain==domain);roll[[length(roll)+1L]]<-m8_policy_roll(b$meta[i,],b$v[i,,,drop=FALSE],domain)}
  d<-do.call(rbind,roll);d<-rbind(d,m8_combine_roll(d));groups<-split(seq_len(nrow(d)),m6_key(d,c("domain","market","subset")));d$pareto<-FALSE
  for(x in c("Wcap","Wserved","served"))d[[paste0("minimax_",x)]]<-FALSE
  for(i in groups){r<-as.matrix(d[i,paste0("regret_",c("Wcap","Wserved","served"))]);d$pareto[i]<-m8_front(r);for(j in seq_len(ncol(r)))d[[paste0("minimax_",c("Wcap","Wserved","served")[j])]][i]<-r[,j]<=min(r[,j])+M8_EPS};d$interpretation<-M8_MARK;d
}
# Falsification only reports feasible tested counterexamples, never proof from absence.
m8_falsify<-function(meta,v,domain,pol) {
  pn<-dimnames(v)[[2]];out<-list();k<-0L;n<-nrow(meta)
  result<-function(id,claim,eligible,violation,val,other,test,comparison) {
    ok<-eligible&is.finite(violation);bad<-ok&violation>M8_EPS;ix<-which(ok);j<-if(length(ix))ix[which.max(violation[ix])]else NA_integer_;found<-any(bad)
    data.frame(domain=domain,target=id,claim=claim,eligible=sum(ok),counterexamples=sum(bad),status=if(found)"COUNTEREXAMPLE_FOUND"else if(any(ok))"NOT_FALSIFIED_IN_FINITE_SEARCH"else"NO_ELIGIBLE_TESTED_SCENARIO",largest_violation=if(length(ix))max(0,violation[j])else NA_real_,scenario=if(found)meta$id[(j-1L)%%n+1L]else NA_character_,policy=if(found)test[j]else NA_character_,comparison_policy=if(found)comparison[j]else NA_character_,value=if(found)val[j]else NA_real_,comparison_value=if(found)other[j]else NA_real_,interpretation=M8_MARK)
  }
  sh<-as.vector(v[,,"Wshare"]);empty<-is.na(sh);init<-rep(meta$init_W,length(pn));weak<-rep(meta$weak,length(pn));strict<-rep(meta$strict,length(pn));test<-rep(pn,each=n);none<-rep(NA_character_,length(sh));limit<-rep(.1,length(sh))
  out[[1]]<-result("F1","weak static W dominance precludes W displacement",weak&init>=.1-M8_EPS&!empty,limit-sh,sh,limit,test,none)
  out[[2]]<-result("F2","strict static W dominance precludes W displacement",strict&init>=.1-M8_EPS&!empty,limit-sh,sh,limit,test,none)
  out[[3]]<-result("F3","strict static W dominance precludes W share decline",strict&init>=.1-M8_EPS&!empty,init-sh,sh,init,test,none)
  out[[4]]<-result("F4","strict static W dominance precludes collapse",strict&init>=.1-M8_EPS,as.numeric(empty),as.numeric(empty),rep(0,length(sh)),test,none)
  if(length(pn)==1)return(do.call(rbind,out))
  for(spec in list(c("F5","visibility","served","paid","organic","paid visibility never reduces served intake"),c("F6","entry","Wserved","responsive","closed","responsive entry never reduces W fulfilled intake"),c("F7","lag","Wcap","1","3","shorter lag never reduces W capacity"),c("F8","capital","Wcap","300000","100000","larger liquidity never reduces W capacity"))) {
    f<-spec[2];testp<-pol[pol[[f]]==if(is.numeric(pol[[f]]))as.numeric(spec[4])else spec[4],];otherp<-pol[pol[[f]]==if(is.numeric(pol[[f]]))as.numeric(spec[5])else spec[5],];axes<-setdiff(M7_FACTORS,f);otherp<-otherp[match(m6_key(testp,axes),m6_key(otherp,axes)),];if(nrow(testp)!=8||anyNA(otherp$policy))stop("M8 paired policies")
    val<-as.vector(v[,testp$policy,spec[3]]);other<-as.vector(v[,otherp$policy,spec[3]]);out[[length(out)+1L]]<-result(spec[1],spec[6],rep(TRUE,length(val)),other-val,val,other,rep(testp$policy,each=n),rep(otherp$policy,each=n))
  }
  do.call(rbind,out)
}
m8_reference_falsify<-function(a,s) {
  n<-nrow(a$z);blocks<-vector("list",nrow(a$m6$grid));for(g in seq_len(nrow(a$m6$grid))){reg<-a$m6$grid$regime[g];meta<-expand.grid(world=seq_len(n),point=M8_POINTS,stringsAsFactors=FALSE);meta$id<-paste("R",reg,meta$world,meta$point,sep="|");meta$init_W<-1/3;meta$weak<-rep(s$static[,g,"weak"],length(M8_POINTS));meta$strict<-rep(s$static[,g,"strict"],length(M8_POINTS));v<-array(s$ref[,g,,],c(nrow(meta),1,length(M8_METRICS)),dimnames=list(NULL,"p16",M8_METRICS));blocks[[g]]<-m8_falsify(meta,v,"reference_scan",a$pol)}
  d<-do.call(rbind,blocks);do.call(rbind,lapply(split(seq_len(nrow(d)),d$target),function(ix){z<-d[ix,];r<-z[if(all(is.na(z$largest_violation)))1L else which.max(z$largest_violation),];r$eligible<-sum(z$eligible);r$counterexamples<-sum(z$counterexamples);r$status<-if(r$counterexamples>0)"COUNTEREXAMPLE_FOUND"else if(r$eligible>0)"NOT_FALSIFIED_IN_FINITE_SEARCH"else"NO_ELIGIBLE_TESTED_SCENARIO";r}))
}
m8_falsification<-function(a,s,layout,pol) {
  x<-list(m8_reference_falsify(a,s),m8_falsify(layout$systematic$meta,layout$systematic$v,"systematic",pol));b<-layout$bank
  for(d in unique(b$meta$domain)){i<-which(b$meta$domain==d);x[[length(x)+1L]]<-m8_falsify(b$meta[i,],b$v[i,,,drop=FALSE],d,pol)}
  do.call(rbind,x)
}
# Balanced complete finite factorial: direct tensor marginal means; no probability over levels.
m8_sensitivity<-function(a,s) {
  f<-c(paste0("M5_",M6_M5_AXES),paste0("M6_",M6_AXES),"joint_point",paste0("M7_",M7_FACTORS));dims<-c(3,2,2,2,2,2,2,2,3,4,2,3,2,2,2,2)
  gridcheck<-function(d,axes) {x<-lapply(d[axes],unique);m6_eq(d[axes],expand.grid(x,KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE))}
  if(!gridcheck(a$m5$grids$main,M6_M5_AXES)||!gridcheck(a$m6$grid[a$m6$grid$design=="factorial",],M6_AXES)||!gridcheck(a$pol,M7_FACTORS))stop("M8 sensitivity factorial order")
  z<-a$z[s$base_ids,];out<-list();i<-0L
  for(m in sort(unique(z$market),method="radix")) {
    ix<-which(z$market==m&z$scope=="main");ix<-ix[order(z$cell[ix])];if(length(ix)!=96L)stop("M8 sensitivity world coverage")
    for(metric in c(M8_METRICS,"empty")) {
      x<-if(metric=="empty")as.numeric(is.na(s$base[ix,1:96,,,"Wshare"]))else as.numeric(s$base[ix,1:96,,,metric]);valid<-all(is.finite(x));var<-if(valid)m6_var(x)else NA_real_;ar<-array(x,dims)
      for(k in seq_along(f)){first<-total<-NA_real_;if(valid&&var>0){t<-matrix(aperm(ar,c(k,setdiff(seq_along(f),k))),nrow=dims[k]);first<-mean((rowMeans(t)-mean(x))^2)/var;total<-1-mean((colMeans(t)-mean(x))^2)/var};i<-i+1L;out[[i]]<-data.frame(market=m,metric=metric,factor=f[k],cells=length(x),design_variance=var,first_order=first,total_order=total,status=if(!valid)"undefined_empty_share"else if(var==0)"undefined_constant"else"finite_design_not_probability",interpretation=M8_MARK)}
    }
  }
  do.call(rbind,out)
}
# Resolve recorded scenario exactly, using the same fixed coordinates for every policy.
m8_resolve<-function(a,s,bank,id) {
  if(startsWith(id,"B")){r<-bank[match(id,bank$id),];if(is.na(r$world))stop("M8 unresolved bank ID");return(r)}
  tok<-strsplit(id,"|",fixed=TRUE)[[1]];if(length(tok)!=4||!tok[1]%in%c("R","P"))stop("M8 unresolved systematic ID")
  r<-data.frame(world=as.integer(tok[3]),regime=as.integer(tok[2]),point=tok[4],context="base",id=id);r$market<-a$z$market[r$world];m8_add_u(a,r)
}
m8_expected<-function(a,s,bank,ev,id,policy) {
  if(startsWith(id,"B"))return(ev$v[match(id,bank$id),policy,])
  tok<-strsplit(id,"|",fixed=TRUE)[[1]];g<-match(as.integer(tok[2]),a$m6$grid$regime);w<-as.integer(tok[3]);p<-tok[4]
  if(tok[1]=="R"){if(policy!="p16")stop("M8 reference policy key");s$ref[w,g,p,]}else s$base[match(w,s$base_ids),g,p,policy,]
}
m8_traces<-function(a,s,bank,ev,robust,falsify) {
  f<-falsify[falsify$status=="COUNTEREXAMPLE_FOUND",];r<-robust[robust$domain=="combined_preservation"&robust$market=="ALL_SPECIALTIES_WORST"&robust$subset=="all",]
  keys<-rbind(data.frame(id=f$scenario,policy=f$policy),data.frame(id=f$scenario,policy=f$comparison_policy))
  for(o in c("Wcap","Wserved","served"))keys<-rbind(keys,data.frame(id=r[[paste0("regret_",o,"_id")]],policy=r$policy),data.frame(id=r[[paste0("regret_",o,"_id")]],policy=r[[paste0("regret_",o,"_best_policy")]]))
  # Fixed supplementary challenge replay: first fixed challenge in every context, both extreme policy IDs;
  # all 16 policies on first base challenge. None chosen based on outcomes.
  for(ctx in a$m8$contexts$context){id<-bank$id[bank$origin=="fixed_challenge"&bank$context==ctx][1];if(!is.na(id))keys<-rbind(keys,data.frame(id=id,policy=if(ctx=="base")a$pol$policy else c("p01","p16")))}
  keys<-unique(keys[!is.na(keys$id)&!is.na(keys$policy),]);keys<-keys[order(keys$id,keys$policy,method="radix"),];tr<-cases<-metrics<-vector("list",nrow(keys))
  for(i in seq_len(nrow(keys))) {
    id<-keys$id[i];p<-a$pol[a$pol$policy==keys$policy[i],];row<-m8_resolve(a,s,bank,id);pr<-m8_prepare(a,row);U<-as.matrix(row[M8_U]);ctx<-a$m8$contexts[a$m8$contexts$context==row$context,];sim<-m8_run(pr$z,pr$b,U,p,a$m7$constants,ctx,1L);ex<-m8_expected(a,s,bank,ev,id,p$policy)
    if(!m6_eq(as.numeric(sim$v),as.numeric(ex)))stop("M8 witness metric correspondence")
    testcase<-paste(id,p$policy,sep="@");tr[[i]]<-data.frame(case=testcase,sim$trace[setdiff(names(sim$trace),"idx")]);coords<-row[rep(1,3),M8_U,drop=FALSE]
    cases[[i]]<-data.frame(case=testcase,id=id,policy=p$policy,context=row$context,regime=row$regime,world=row$world,pr$z[rep(1,3),c("scope","cell","market","seed","F","A","D","V","q0","royalty")],practice=M7_CLASSES,coords,
      f=as.numeric(sim$joint$f),q=as.numeric(sim$joint$q),k=as.numeric(sim$joint$k),l=as.numeric(sim$joint$l),fixed=as.numeric(sim$pay$fixed),post=as.numeric(sim$pay$post),delivery=as.numeric(sim$pay$delivery),loss=as.numeric(sim$pay$loss),pi=as.numeric(sim$pay$pi))
    metrics[[i]]<-data.frame(case=testcase,id=id,policy=p$policy,context=row$context,as.data.frame(sim$v),interpretation=M8_MARK)
  }
  list(cases=do.call(rbind,cases),trace=do.call(rbind,tr),metrics=do.call(rbind,metrics))
}
# RDS arrays use exact IEEE-754 coordinates/metrics; CSV exact coordinate strings are retained for independent replay.
m8_csv_coords<-function(x){for(k in names(x)[grepl("^(start_)?u_",names(x))])x[[k]]<-sprintf("%.17g",x[[k]]);x}
m8_finish<-function(a,s,root,out) {
  local<-m8_local(a,s$anchors);bank<-m8_bank(a,s,local);cat("M8 unique bank rows",nrow(bank),"\n")
  ev<-m8_eval_bank(a,bank);layout<-m8_layout(a,s,bank,ev);robust<-m8_robust(layout);falsify<-m8_falsification(a,s,layout,a$pol);sensitivity<-m8_sensitivity(a,s);trace<-m8_traces(a,s,bank,ev,robust,falsify)
  if(!dir.exists(out)&&!dir.create(out,recursive=TRUE))stop("cannot create output")
  write<-function(x,name){write.csv(m8_csv_coords(x),file.path(out,name),row.names=FALSE,na="")}
  # Arrays are independently checkable full finite scan, not rounded aggregates.
  saveRDS(s$ref,file.path(out,"reference_metrics.rds"),compress="gzip",version=3);saveRDS(s$base,file.path(out,"systematic_metrics.rds"),compress="gzip",version=3);saveRDS(s$static,file.path(out,"static_flags.rds"),compress="gzip",version=3);saveRDS(ev$v,file.path(out,"bank_metrics.rds"),compress="gzip",version=3)
  write(data.frame(world=seq_len(nrow(a$z)),a$z),"worlds.csv");write(data.frame(world=s$base_ids),"systematic_worlds.csv");write(s$anchors,"anchors.csv");write(local,"adversarial_search.csv");write(layout$bank$meta,"bank_scenarios.csv")
  write(robust,"policy_robustness.csv");write(falsify,"falsification.csv");write(sensitivity,"sensitivity.csv");write(trace$cases,"trace_cases.csv");write(trace$trace,"monthly_traces.csv");write(trace$metrics,"witness_metrics.csv")
  write(a$m6$grid,"m6_grid.csv");write(a$pol,"policies.csv");write(a$m5$grids$main,"m5_factorial_grid.csv");write(a$m5$grids$stress,"m5_stress_grid.csv");write(a$m5$receipt,"m5_input_receipt.csv");write(a$receipt,"m6_input_receipt.csv");write(a$m7receipt,"m7_input_receipt.csv")
  paths<-c(file.path(root,"config",c("m8-contexts.csv","m8-search.csv")),file.path(root,"data","m8-method-sources.csv"));stopifnot(all(file.copy(paths,out)))
  write(data.frame(estimand=c("actual_universal_resume_fabrication_instruction","actual_practice_prevalence","actual_policy_effects","continuous_dynamic_robustness","equilibrium","empirical_welfare"),status="NOT_IDENTIFIED",interpretation=M8_MARK),"identification_status.csv")
  writeLines(c(M8_MARK,paste("Reference trajectories",prod(dim(s$ref)[1:3])),paste("Systematic policy trajectory records",prod(dim(s$base)[1:4])),paste("Local selected starts",nrow(local)),paste("Local projected proposals",sum(local$attempted)),paste("Strict local improvements",sum(local$accepted)),paste("Common bank scenarios",nrow(bank)),paste("Common bank policy evaluations",nrow(bank)*nrow(a$pol)),paste("Trace cases",nrow(trace$metrics)),"Reference policy systematic subset reused exactly; all common-bank policies matched on identical scenario keys. No continuous guarantee or empirical estimate.",paste("R:",R.version.string)),file.path(out,"SUMMARY.txt"))
  invisible(list(robust=robust,falsify=falsify,sensitivity=sensitivity))
}
m8_write<-function(root=".",m5="results-m5",m6="results-m6",m7="results-m7",out="results-m8") {
  if(file.exists(out)&&(!dir.exists(out)||length(list.files(out,all.files=TRUE,no..=TRUE))))stop("output directory must be new or empty")
  a<-m8_admit(root,m5,m6,m7);s<-m8_scan(a);m8_finish(a,s,root,out)
}
