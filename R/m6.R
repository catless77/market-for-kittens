# M6 partial identification conditional on synthetic M5 worlds. No identity or conduct data.
M6_MARK <- "CONDITIONAL_SYNTHETIC_BOUNDS_NOT_EMPIRICAL_IDENTIFICATION"
M6_TOL <- 1e-7
M6_SEEDS <- 270501:270506
M6_PAIRS <- list(G_W=c("G","W"),B_W=c("B","W"),B_G=c("B","G"))
M6_AXES <- c("fixed","post","cost","loss","reference")
M6_M5_AXES <- c("missing","salary_scale","demand","payment","evidence","activity")
m6_read_csv <- function(f) read.csv(f,stringsAsFactors=FALSE,check.names=FALSE,na.strings=c("","NA"))
m6_fail <- function(x) stop("M6 admission: ",x,call.=FALSE)
m6_eq <- function(a,b,tol=1e-8) isTRUE(all.equal(a,b,tolerance=tol,check.attributes=FALSE))
m6_near <- function(a,b) all(is.finite(a)&is.finite(b)&abs(a-b)<=1e-8*pmax(1,abs(a),abs(b)))
m6_key <- function(d,cols) do.call(paste,c(d[cols],sep="|"))
m6_config <- function(root=".") {
  a <- setNames(lapply(M6_AXES,function(x)m6_read_csv(file.path(root,"config",paste0("m6-",x,".csv")))),M6_AXES)
  for(x in a) {
    if(anyNA(x)||anyDuplicated(x$level)||!all(x$main %in% c("yes","no"))||!all(x$origin=="synthetic")) m6_fail("invalid assumption register")
  }
  for(n in c("fixed","loss")) for(k in c("w","g","b")) {
    x<-a[[n]]; l<-x[[paste0(k,"_lo")]]; h<-x[[paste0(k,"_hi")]]
    if(any(!is.finite(l)|!is.finite(h)|l<0|l>h))m6_fail("fixed/loss bounds")
  }
  if(any(a$fixed$w_lo!=1|a$fixed$w_hi!=1)||any(a$loss$w_lo!=0|a$loss$w_hi!=0))m6_fail("reference normalization")
  if(any(!a$post$relation %in% c("independent","ordered"))||any(a$post$local_width<0|a$post$local_width>1)||
     any(a$post$relation=="ordered"&a$post$local_width!=1))m6_fail("post bounds")
  if(any(!a$cost$relation %in% c("coupled","independent"))||any(a$cost$g_lo<0|a$cost$b_lo<0|a$cost$g_hi<a$cost$g_lo|a$cost$b_hi<a$cost$b_lo)||
    any(!is.finite(as.matrix(a$cost[c("g_lo","g_hi","b_lo","b_hi")]))))m6_fail("cost bounds")
  if(any(a$reference$q_width<0|a$reference$q_width>1|a$reference$w_cost_lo<0|a$reference$w_cost_hi<a$reference$w_cost_lo)||
     any(!is.finite(as.matrix(a$reference[c("q_width","w_cost_lo","w_cost_hi")]))))m6_fail("reference bounds")
  grid <- do.call(expand.grid,c(lapply(a,function(x)x$level[x$main=="yes"]),list(stringsAsFactors=FALSE,KEEP.OUT.ATTRS=FALSE)))
  if(nrow(grid)!=96L||anyDuplicated(m6_key(grid,M6_AXES)))m6_fail("factorial conduct coverage")
  grid$regime <- seq_len(nrow(grid)); grid$design <- "factorial"; grid$label <- "factorial"
  oat <- m6_read_csv(file.path(root,"config","m6-oat.csv"))
  if(nrow(oat)!=3L||anyNA(oat)||anyDuplicated(oat$label))m6_fail("OAT coverage")
  for(k in M6_AXES) if(!all(oat[[k]] %in% a[[k]]$level))m6_fail("invalid stress combination")
  oat$regime<-100L+seq_len(nrow(oat)); oat$design<-"stress"
  list(a=a,grid=rbind(grid,oat[names(grid)]),oat=oat)
}
# Full M5 admission: exact grids, input snapshots, seed-key cross-product, currency/scope and accounting.
# MD5 receipts are byte-identity aids, not authentication or proof of truth.
m6_load_m5 <- function(root=".",dir="results-m5") {
  x <- m5_read(root)
  snapshots <- c("m5-roster.csv","m5-labour.csv","m5-roster-matches.csv","m5-profile-tariffs.csv","m5-demand.csv","m5-roster-observed.csv")
  for(n in snapshots) {
    f<-c(file.path(root,"data",n),file.path(dir,n))
    if(!all(file.exists(f))||length(unique(unname(tools::md5sum(f))))!=1L)m6_fail(paste("M5 evidence snapshot differs or absent",n))
  }
  grids <- list(main=m6_read_csv(file.path(dir,"factorial_grid.csv")),stress=m6_read_csv(file.path(dir,"stress_grid.csv")))
  ex <- list(main=m5_grid(),stress=m5_stress())
  if(!m6_eq(grids$main,ex$main)||!m6_eq(grids$stress,ex$stress))m6_fail("M5 grid differs from frozen design")
  coverage <- rbind(m5_coverage(x,FALSE),m5_coverage(x,TRUE))
  if(!m6_eq(m6_read_csv(file.path(dir,"coverage.csv")),coverage))m6_fail("M5 coverage differs from evidence")
  valid <- function(raw,g,scope) {
    required <- c("cell","seed","market","currency","roster_slots","known_slots","active_slots","imputed_active","leads","enrolled",
      "enrolled_imputed","completed","offers","monthly_offer_cap","placed","placed_imputed","upfront","recurring","assessed_post","collected_post","gross",
      "post_collected_intake","post_collected_tail","royalty_cash","delivery","contribution","interrupted","cancelled_installments","pending_installments",
      "total_scheduled","attempted_installments","anchor","queue_weight","interpretation")
    if(!all(required %in% names(raw))||nrow(raw)!=nrow(g)*length(M6_SEEDS)*nrow(x$labour))m6_fail("M5 row/schema coverage")
    raw<-raw[required]
    key<-m6_key(raw,c("cell","market","seed"))
    want<-expand.grid(cell=g$cell,market=x$labour$market,seed=M6_SEEDS,stringsAsFactors=FALSE)
    if(anyNA(raw)||anyDuplicated(key)||!setequal(key,m6_key(want,c("cell","market","seed"))))m6_fail("M5 cell/market/seed coverage")
    if(!all(raw$currency=="RUB")||!all(raw$interpretation==M5_MARK))m6_fail("M5 currency/scope")
    nums<-setdiff(required,c("market","currency","interpretation"))
    if(any(!is.finite(as.matrix(raw[nums])))||any(as.matrix(raw[setdiff(nums,"contribution")])<0))m6_fail("M5 invalid numeric data")
    cnt <- c("roster_slots","known_slots","active_slots","imputed_active","leads","enrolled","enrolled_imputed","completed","offers","monthly_offer_cap","placed",
      "placed_imputed","interrupted","cancelled_installments","pending_installments","total_scheduled","attempted_installments")
    if(any(as.matrix(raw[cnt])!=floor(as.matrix(raw[cnt]))))m6_fail("M5 noninteger counts")
    gg<-g[match(raw$cell,g$cell),]
    cc<-coverage[match(paste(raw$market,gg$evidence),paste(coverage$market,coverage$evidence)),]
    expected_active<-pmax(1,floor(cc$roster_count*gg$activity))
    if(any(raw$roster_slots!=cc$roster_count|raw$known_slots!=cc$known_menu_slots|raw$active_slots!=expected_active|
      raw$imputed_active>pmin(raw$active_slots,raw$roster_slots-raw$known_slots)|raw$leads!=2*gg$intake*raw$active_slots|
      raw$monthly_offer_cap!=floor(raw$active_slots*gg$demand)|raw$offers>24*raw$monthly_offer_cap)) m6_fail("M5 roster/demand join")
    if(any(raw$enrolled>raw$leads|raw$completed>raw$enrolled|raw$placed>raw$completed|raw$placed>raw$offers|
      raw$enrolled_imputed>raw$enrolled|raw$placed_imputed>pmin(raw$placed,raw$enrolled_imputed)|
      raw$total_scheduled!=raw$attempted_installments+raw$cancelled_installments+raw$pending_installments))m6_fail("M5 funnel/schedule")
    if(any(raw$collected_post>raw$assessed_post+M6_TOL)||
      !m6_near(raw$gross,raw$upfront+raw$recurring+raw$collected_post)||
      !m6_near(raw$collected_post,raw$post_collected_intake+raw$post_collected_tail)||
      !m6_near(raw$royalty_cash,raw$gross*gg$royalty)||
      !m6_near(raw$delivery,15000*(raw$completed*gg$training+(raw$enrolled-raw$completed)*ceiling(gg$training/2)))||
      !m6_near(raw$contribution,raw$gross-raw$royalty_cash-raw$delivery))m6_fail("M5 cash accounting")
    if(any(raw$enrolled==0 & (raw$gross>0|raw$assessed_post>0|raw$delivery>0)))m6_fail("M5 zero enrollment cash")
    raw$scope<-scope; raw$royalty<-gg$royalty
    raw
  }
  m<-valid(m6_read_csv(file.path(dir,"factorial_raw.csv")),grids$main,"main")
  s<-valid(m6_read_csv(file.path(dir,"stress_raw.csv")),grids$stress,"stress")
  raw<-rbind(m,s); raw<-raw[order(raw$scope,raw$cell,raw$market,raw$seed,method="radix"),]
  z<-raw[c("scope","cell","market","seed","enrolled","royalty")]
  denom<-ifelse(raw$enrolled>0,raw$enrolled,NA_real_)
  z$F<-(raw$upfront+raw$recurring)/denom
  z$A<-raw$assessed_post/denom; z$C<-raw$collected_post/denom
  z$D<-raw$delivery/denom; z$V<-raw$gross/denom; z$reference_contribution<-raw$contribution/denom
  z$q0<-ifelse(z$A>0,z$C/z$A,NA_real_)
  z$defined<-raw$enrolled>0
  z$interpretation<-M6_MARK
  # The zero-A convention is purely algebraic; q0 remains unavailable in exported evidence.
  if(any(z$q0<0 | z$q0>1+1e-10,na.rm=TRUE))m6_fail("M5 collection fraction invalid")
  f<-file.path(dir,c("factorial_grid.csv","stress_grid.csv","factorial_raw.csv","stress_raw.csv","coverage.csv",snapshots))
  receipt<-data.frame(file=basename(f),bytes=file.info(f)$size,md5=unname(tools::md5sum(f)),interpretation="byte_identity_not_authentication")
  list(features=z,grids=grids,receipt=receipt)
}
m6_pars <- function(cfg,g) {
  lapply(M6_AXES,function(k)cfg$a[[k]][match(g[[k]],cfg$a[[k]]$level),,drop=FALSE]) |>
    setNames(M6_AXES)
}
m6_limits <- function(z,p) {
  n<-nrow(z); q0<-ifelse(is.na(z$q0),0,pmin(1,pmax(0,z$q0)))
  WQ<-p$reference$q_width; qwl<-pmax(0,q0-WQ); qwh<-pmin(1,q0+WQ)
  # If A=0 the collection fraction is arbitrary and has exactly zero financial coefficient.
  al<-pmax(0,q0-p$post$local_width); ah<-pmin(1,q0+p$post$local_width)
  ordered<-p$post$relation=="ordered"
  if(ordered){al<-rep(0,n);ah<-qwh}
  mat <- function(w,g,b)cbind(W=rep_len(w,n),G=rep_len(g,n),B=rep_len(b,n))
  pick <- function(tab,b)mat(tab[[paste0("w_",b)]],tab[[paste0("g_",b)]],tab[[paste0("b_",b)]])
  coupled<-p$cost$relation=="coupled"
  kl<-if(coupled) mat(p$reference$w_cost_lo,p$reference$w_cost_lo,p$reference$w_cost_lo) else mat(p$reference$w_cost_lo,p$cost$g_lo,p$cost$b_lo)
  kh<-if(coupled) mat(p$reference$w_cost_hi,p$reference$w_cost_hi,p$reference$w_cost_hi) else mat(p$reference$w_cost_hi,p$cost$g_hi,p$cost$b_hi)
  list(fl=pick(p$fixed,"lo"),fh=pick(p$fixed,"hi"),ql=mat(qwl,al,al),qh=mat(qwh,ah,ah),
    kl=kl,kh=kh,ll=pick(p$loss,"lo"),lh=pick(p$loss,"hi"),ordered=ordered,coupled=coupled)
}
# Exact extrema of affine paired contrast over the box with the explicitly allowed couplings.
# No subtraction of distinct M5 worlds. All monetary coefficients nonnegative.
m6_bounds <- function(z,p) {
  L<-m6_limits(z,p); f<-z$F*(1-z$royalty); a<-z$A*(1-z$royalty); d<-z$D; v<-z$V
  abs_lo<-f*L$fl+a*L$ql-d*L$kh-v*L$lh
  abs_hi<-f*L$fh+a*L$qh-d*L$kl-v*L$ll
  pair<-lapply(M6_PAIRS,function(b) {
    i<-b[1]; j<-b[2]
    qlo<-L$ql[,i]-L$qh[,j]; qhi<-L$qh[,i]-L$ql[,j]
    if(L$ordered && j=="W") qhi<-rep(0,nrow(z))
    klo<-L$kl[,i]-L$kh[,j]; khi<-L$kh[,i]-L$kl[,j]
    if(L$coupled){klo<-rep(0,nrow(z));khi<-klo}
    pre_lo<-f*(L$fl[,i]-L$fh[,j])+a*qlo-d*khi
    pre_hi<-f*(L$fh[,i]-L$fl[,j])+a*qhi-d*klo
    lo<-pre_lo-v*(L$lh[,i]-L$ll[,j]); hi<-pre_hi-v*(L$ll[,i]-L$lh[,j])
    if(any(lo>hi+M6_TOL,na.rm=TRUE))stop("M6 reversed contrast",call.=FALSE)
    list(lo=lo,hi=hi,pre_hi=pre_hi)
  })
  list(pair=pair,abs_lo=abs_lo,abs_hi=abs_hi,limits=L)
}
# Construct a feasible simultaneous endpoint witness, not a second optimization algorithm.
m6_witness <- function(z,p,pair,upper=TRUE) {
  stopifnot(nrow(z)==1,z$defined,length(pair)==2)
  L<-m6_limits(z,p); i<-pair[1];j<-pair[2]
  f<-L$fl[1,];q<-L$ql[1,];k<-L$kl[1,];ell<-L$ll[1,]
  if(upper){f[i]<-L$fh[1,i];q[i]<-L$qh[1,i];k[j]<-L$kh[1,j];ell[j]<-L$lh[1,j]}
  else {f[j]<-L$fh[1,j];q[j]<-L$qh[1,j];k[i]<-L$kh[1,i];ell[i]<-L$lh[1,i]}
  if(L$ordered) {
    # To realize upper alt-W choose q_alt=q_W; to realize lower choose q_alt=0 and q_W its upper.
    if(j=="W" && upper) q["W"]<-q[i]
    if(j!="W") q["W"]<-max(q["W"],q["G"],q["B"])
  }
  if(L$coupled) k[]<-L$kl[1,"W"]
  values<-(1-z$royalty)*(z$F*f+z$A*q)-z$D*k-z$V*ell
  list(f=f,q=q,k=k,ell=ell,payoff=values,difference=unname(values[i]-values[j]))
}
m6_sign <- function(lo,hi,n=rep(1,length(lo)),expected=rep(1,length(lo))) {
  ifelse(n==0|is.na(lo)|is.na(hi),"undefined",
    ifelse(n<expected,"incomplete",
      ifelse(lo>M6_TOL,"strict_positive",
        ifelse(hi< -M6_TOL,"strict_negative",
          ifelse(abs(lo)<=M6_TOL&abs(hi)<=M6_TOL,"tie",
            ifelse(lo>= -M6_TOL,"weak_positive",
              ifelse(hi<=M6_TOL,"weak_negative","ambiguous")))))))
}
m6_floor <- function(pre,v) {
  need<-pmax(0,pre)
  # For positive needed burden at zero V, no finite fraction of V can suffice.
  impossible<-!is.na(need)&!is.na(v)&v==0&need>M6_TOL
  frac<-ifelse(v>0,need/v,ifelse(impossible,Inf,ifelse(is.na(need),NA_real_,0)))
  list(rub=need,fraction=frac,impossible=impossible)
}
# Seed rows consecutive and ordered by seed. Hull extrema and witness IDs are exact finite extrema.
m6_layout <- function(z) {
  k<-length(M6_SEEDS); n<-nrow(z)
  if(n%%k!=0L||!identical(as.integer(z$seed),rep(M6_SEEDS,n/k)))m6_fail("seed layout")
  ix<-seq(1,n,by=k)
  if(!all(rep(m6_key(z[ix,],c("scope","cell","market")),each=k)==m6_key(z,c("scope","cell","market"))))m6_fail("seed cell layout")
  z[ix,c("scope","cell","market")]
}
m6_reduce <- function(lo,hi) {
  k<-length(M6_SEEDS); lm<-t(matrix(lo,nrow=k)); hm<-t(matrix(hi,nrow=k))
  n<-rowSums(!is.na(lm)&!is.na(hm)); if(any(xor(is.na(lm),is.na(hm))))stop("M6 endpoint missingness")
  lm0<-lm;hm0<-hm;lm0[is.na(lm0)]<-Inf;hm0[is.na(hm0)]<- -Inf
  lower<-do.call(pmin,as.data.frame(lm0));upper<-do.call(pmax,as.data.frame(hm0))
  ls<-M6_SEEDS[max.col(-lm0,ties.method="first")];us<-M6_SEEDS[max.col(hm0,ties.method="first")]
  lower[n==0]<-upper[n==0]<-NA_real_;ls[n==0]<-us[n==0]<-NA_integer_
  avl<-rowSums(lm,na.rm=TRUE)/ifelse(n>0,n,NA); avh<-rowSums(hm,na.rm=TRUE)/ifelse(n>0,n,NA)
  data.frame(defined_seeds=n,lower=lower,upper=upper,lower_seed=ls,upper_seed=us,
    mean_seed_lower=avl,mean_seed_upper=avh,status=m6_sign(lower,upper,n,k))
}
m6_cell_set <- function(z,lay,cfg,g) {
  b<-m6_bounds(z,m6_pars(cfg,g))
  r<-lapply(names(b$pair),function(n) {
    a<-b$pair[[n]]; i<-m6_reduce(a$lo,a$hi)
    if(any(i$defined_seeds!=rowSums(t(matrix(z$defined,nrow=length(M6_SEEDS))))))stop("M6 undefined propagation")
    floor<-m6_floor(a$pre_hi,z$V)
    req<-m6_reduce(floor$rub,floor$rub)
    # Inf fractions are allowed as a meaningful impossible-by-fraction status.
    fr<-m6_reduce(floor$fraction,floor$fraction)
    data.frame(regime=g$regime,lay,contrast=n,i,
      governance_floor_rub=if(n=="B_G")NA_real_ else req$upper,
      governance_floor_fraction=if(n=="B_G")NA_real_ else fr$upper)
  })
  # Absolute contribution is secondary, separate from comparative advantage.
  ab<-lapply(c("W","G","B"),function(k) {
    i<-m6_reduce(b$abs_lo[,k],b$abs_hi[,k])
    data.frame(regime=g$regime,lay,contrast=k,i)
  })
  list(pair=do.call(rbind,r),absolute=do.call(rbind,ab))
}
m6_roll <- function(d,governance=TRUE) {
  # All-scope is the union/hull over the two source designs, not a balanced factorial.
  d<-rbind(d,transform(d,scope="all"))
  gs<-split(seq_len(nrow(d)),m6_key(d,c("regime","market","scope","contrast")))
  do.call(rbind,lapply(gs,function(ix) {
    a<-d[ix,]; good<-which(!is.na(a$lower)&!is.na(a$upper))
    il<-if(length(good))good[which.min(a$lower[good])]else NA_integer_
    ih<-if(length(good))good[which.max(a$upper[good])]else NA_integer_
    lower<-a$lower[il]; upper<-a$upper[ih]
    defined<-sum(a$defined_seeds); expected<-nrow(a)*length(M6_SEEDS)
    out<-data.frame(regime=a$regime[1],market=a$market[1],scope=a$scope[1],contrast=a$contrast[1],
      cells=nrow(a),defined_worlds=defined,total_worlds=expected,lower=lower,upper=upper,
      lower_cell=a$cell[il],lower_seed=a$lower_seed[il],upper_cell=a$cell[ih],upper_seed=a$upper_seed[ih],
      status=m6_sign(lower,upper,defined,expected),
      strict_positive_cells=sum(a$status=="strict_positive"),strict_negative_cells=sum(a$status=="strict_negative"),
      weak_positive_cells=sum(a$status=="weak_positive"),weak_negative_cells=sum(a$status=="weak_negative"),
      tie_cells=sum(a$status=="tie"),ambiguous_cells=sum(a$status=="ambiguous"),
      incomplete_cells=sum(a$status %in% c("incomplete","undefined")))
    if(governance) {
      max_or_na<-function(x)if(all(is.na(x)))NA_real_ else max(x,na.rm=TRUE)
      out$governance_floor_rub<-max_or_na(a$governance_floor_rub)
      out$governance_floor_fraction<-max_or_na(a$governance_floor_fraction)
      out$governance_status<-if(a$contrast[1]=="B_G")"not_applicable" else if(defined<expected)"incomplete" else if(is.infinite(out$governance_floor_fraction))"no_finite_fraction_suffices" else "conditional_minimum_for_weak_dominance"
    }
    out
  }))
}
# Pairwise difference bounds imply uniform weak/strict best; don't confuse non-domination with possible joint optimum.
m6_preference <- function(m) {
  gs<-split(m,m6_key(m,c("regime","market","scope")))
  do.call(rbind,lapply(gs,function(a) {
    if(!setequal(a$contrast,names(M6_PAIRS)))stop("M6 missing comparison")
    a<-a[match(names(M6_PAIRS),a$contrast),]
    valid<-all(a$defined_worlds==a$total_worlds)&all(is.finite(a$lower)&is.finite(a$upper))
    # lower margin of each class against each other class with identical M5 worlds.
    lower<-c(W=min(-a$upper[1],-a$upper[2]),G=min(a$lower[1],-a$upper[3]),B=min(a$lower[2],a$lower[3]))
    do.call(rbind,lapply(names(lower),function(k)data.frame(regime=a$regime[1],market=a$market[1],scope=a$scope[1],
      practice=k,worst_pairwise_margin=if(valid)lower[k]else NA_real_,
      uniform_weak_best=if(valid)lower[k]>= -M6_TOL else NA,
      uniform_strict_best=if(valid)lower[k]>M6_TOL else NA,
      max_regret=if(valid)max(0,-lower[k])else NA_real_,
      interpretation=M6_MARK,row.names=NULL)))
  }))
}
m6_universal <- function(p) {
  gs<-split(p,m6_key(p,c("regime","scope","practice")))
  do.call(rbind,lapply(gs,function(a)data.frame(regime=a$regime[1],scope=a$scope[1],practice=a$practice[1],
    specialties=nrow(a),defined_specialties=sum(!is.na(a$uniform_weak_best)),
    weak_best_specialties=sum(a$uniform_weak_best,na.rm=TRUE),strict_best_specialties=sum(a$uniform_strict_best,na.rm=TRUE),
    all_specialties_weak_best=if(anyNA(a$uniform_weak_best))NA else all(a$uniform_weak_best),
    all_specialties_strict_best=if(anyNA(a$uniform_strict_best))NA else all(a$uniform_strict_best))))
}
# Finite-design ANOVA variance shares, balanced full 96x96 cells, no probability weights.
m6_var <- function(x)if(diff(range(x))<=1e-12*max(1,max(abs(x))))0 else mean((x-mean(x))^2)
m6_sens <- function(d,m5g,m6g) {
  gg<-m6g[m6g$design=="factorial",]
  d<-d[d$scope=="main"&d$regime %in% gg$regime,]
  a<-m5g[match(d$cell,m5g$cell),M6_M5_AXES]
  b<-gg[match(d$regime,gg$regime),M6_AXES]
  names(a)<-paste0("M5_",names(a));names(b)<-paste0("M6_",names(b))
  fac<-cbind(a,b); factor_names<-names(fac)
  # Mixed-radix encoding: all interactions are exact unique integer keys over this finite grid.
  codes<-lapply(fac,function(x)match(x,unique(x))-1L); lev<-vapply(codes,function(x)max(x)+1L,integer(1))
  enc<-function(ix,axes) {
    k<-integer(length(ix)); q<-1L
    for(j in axes){k<-k+codes[[j]][ix]*q;q<-q*lev[j]}
    k+1L
  }
  groups<-split(seq_len(nrow(d)),m6_key(d,c("market","contrast")))
  do.call(rbind,lapply(groups,function(ix) {
    n<-length(ix); complete<-n==nrow(m5g)*nrow(gg)&&!anyDuplicated(enc(ix,seq_along(lev)))&&all(d$defined_seeds[ix]==length(M6_SEEDS))
    keys<-lapply(seq_along(lev),function(j)list(one=enc(ix,j),rest=enc(ix,setdiff(seq_along(lev),j))))
    component<-function(y,k) {
      cnt<-as.numeric(rowsum(rep(1,length(y)),k,reorder=FALSE)); ag<-as.numeric(rowsum(y,k,reorder=FALSE))/cnt
      sum(cnt*(ag-mean(y))^2)/length(y)
    }
    do.call(rbind,lapply(c("lower","upper","width"),function(m) {
      y<-if(m=="width")d$upper[ix]-d$lower[ix] else d[[m]][ix]
      valid<-complete&&all(is.finite(y));v<-if(valid)m6_var(y)else NA_real_
      do.call(rbind,lapply(seq_along(keys),function(j) {
        f<-t<-NA_real_; if(valid&&v>0){f<-component(y,keys[[j]]$one)/v;t<-1-component(y,keys[[j]]$rest)/v}
        data.frame(market=d$market[ix[1]],contrast=d$contrast[ix[1]],endpoint=m,factor=factor_names[j],
          cells=n,design_variance=v,first_order=f,total_order=t,
          status=if(!valid)"undefined_incomplete" else if(v==0)"undefined_constant" else "finite_design_not_probability")
      }))
    }))
  }))
}
m6_write <- function(root=".",m5_dir="results-m5",out="results-m6") {
  if(file.exists(out)&&(!dir.exists(out)||length(list.files(out,all.files=TRUE,no..=TRUE))))stop("output directory must be new or empty")
  data<-m6_load_m5(root,m5_dir);z<-data$features;lay<-m6_layout(z);cfg<-m6_config(root)
  # Keep cell-level comparative bounds; absolute contribution rolls aggregate separately, not portfolio totals.
  cells<-abs<-vector("list",nrow(cfg$grid))
  for(i in seq_len(nrow(cfg$grid))) {
    s<-m6_cell_set(z,lay,cfg,cfg$grid[i,]);cells[[i]]<-s$pair;abs[[i]]<-m6_roll(s$absolute,FALSE)
  }
  cb<-do.call(rbind,cells);ab<-do.call(rbind,abs);mb<-m6_roll(cb)
  pr<-m6_preference(mb);uni<-m6_universal(pr)
  si<-m6_sens(cb,data$grids$main,cfg$grid)
  if(!dir.exists(out)&&!dir.create(out,recursive=TRUE))stop("cannot create output")
write<-function(x,n) {
  # Stable radix order for group summaries; cell rows retain the documented paired sequence.
  if(n %in% c("market_bounds.csv","absolute_contribution_bounds.csv","uniform_preference.csv","universal_preference.csv","finite_design_sensitivity.csv")) {
    keys<-intersect(c("regime","market","scope","contrast","practice","endpoint","factor"),names(x))
    x<-x[do.call(order,c(unname(as.list(x[keys])),list(method="radix"))),]
  }
  write.csv(x,file.path(out,n),row.names=FALSE,na="")
}

  write(z,"m5_world_features.csv");write(data$receipt,"m5_input_receipt.csv")
  write(data$grids$main,"m5_factorial_grid.csv");write(data$grids$stress,"m5_stress_grid.csv")
  marked<-function(z){z$interpretation<-M6_MARK;z}
  write(cfg$grid,"m6_grid.csv");write(marked(cb),"cell_bounds.csv");write(marked(mb),"market_bounds.csv")
  write(marked(ab),"absolute_contribution_bounds.csv");write(pr,"uniform_preference.csv");write(marked(uni),"universal_preference.csv")
  write(marked(si),"finite_design_sensitivity.csv")
  write(data.frame(estimand=c("actual_W_vs_G","actual_W_vs_B","actual_G_vs_B","actual_practice_prevalence","actual_differential_accountability_cost","actual_placement_and_collection","actual_profit"),
    status="NOT_IDENTIFIED",reason=c(rep("no comparable independently verified engagement outcomes by practice",3),
    "no representative conduct records and ascertainment model","no verified differential costs or incidence",
    "no representative student cohorts","no financial records or comparable costs")), "empirical_identification.csv")
  files<-c(file.path(root,"config",paste0("m6-",M6_AXES,".csv")),file.path(root,"config","m6-oat.csv"),file.path(root,"data","m6-method-sources.csv"))
  stopifnot(all(file.copy(files,out)))
  writeLines(c(M6_MARK,paste("M5 worlds",nrow(z)),paste("conduct boxes",nrow(cfg$grid)),
    paste("paired world evaluations",nrow(z)*nrow(cfg$grid)*length(M6_PAIRS)),
    paste("cell bounds",nrow(cb)),
    "Finite-union hulls over synthetic worlds; continuous within-box sharp endpoints. No population estimates.",
    "M5 assessed exposure and enrollment matched. No conduct classification, population pooling, optimization advice, or empirical identification.",
    paste("R:",R.version.string)),file.path(out,"SUMMARY.txt"))
  invisible(list(market=mb,preference=pr,sensitivity=si,universal=uni))
}
