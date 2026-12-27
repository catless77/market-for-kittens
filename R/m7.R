# M7: deterministic capacity-pool dynamics on jointly feasible M6 conduct parameters.
M7_MARK <- "FINITE_SYNTHETIC_DYNAMICS_NOT_EMPIRICAL_IDENTIFICATION"
M7_CLASSES <- c("W","G","B")
M7_WITNESSES <- c("center","W_corner","G_corner","B_corner")
M7_EPS <- 1e-8
M7_FACTORS <- c("visibility","entry","lag","capital")
m7_fail <- function(x)stop("M7 admission: ",x,call.=FALSE)
m7_config <- function(root=".") {
  read<-function(n)m6_read_csv(file.path(root,"config",paste0("m7-",n,".csv")))
  d<-read("dynamics"); c0<-read("constants"); s<-read("stress"); b<-read("boxes")
  need<-c("months","initial_capacity","capacity_limit","entry_step","entry_start","entry_utilization","subscription","bid_initial","bid_min","bid_max","bid_cash_fraction","bid_up","bid_down","bid_utilization","exit_streak","exit_reserve","exit_fraction","signal_weight","paid_weight","low_share")
  if(anyNA(d)||anyNA(c0)||anyNA(s)||anyNA(b)||!identical(c0$parameter,need)||any(!is.finite(c0$value)|c0$value<0)||anyDuplicated(c0$parameter))m7_fail("constant register")
  c<-setNames(as.list(c0$value),c0$parameter)
  for(k in c("months","entry_start","exit_streak"))if(c[[k]]<1||c[[k]]!=floor(c[[k]]))m7_fail("integer timing")
  for(k in c("entry_utilization","bid_cash_fraction","bid_utilization","exit_reserve","exit_fraction","signal_weight","paid_weight","low_share"))if(c[[k]]>1)m7_fail("fraction range")
  if(c$initial_capacity<=0||c$capacity_limit<c$initial_capacity||c$entry_step<=0||c$bid_min>c$bid_initial||c$bid_initial>c$bid_max||c$bid_down>1||c$bid_up<1||c$low_share>=1/3)m7_fail("constant range")
  lev<-lapply(M7_FACTORS,function(k)d$level[d$factor==k&d$main=="yes"]);names(lev)<-M7_FACTORS
  if(!identical(lev,list(visibility=c("organic","paid"),entry=c("closed","responsive"),lag=c("1","3"),capital=c("100000","300000"))))m7_fail("factor levels")
  grid<-expand.grid(lev,stringsAsFactors=FALSE,KEEP.OUT.ATTRS=FALSE);grid$lag<-as.integer(grid$lag);grid$capital<-as.numeric(grid$capital)
  grid$policy<-sprintf("p%02d",seq_len(nrow(grid)));grid$months<-c$months;grid$w_initial<-grid$g_initial<-grid$b_initial<-1/3;grid$design<-"policy"
  ref<-grid[grid$visibility=="paid"&grid$entry=="responsive"&grid$lag==3&grid$capital==300000,];ref$policy<-"ref";ref$design<-"reference"
  if(nrow(s)!=3L||anyDuplicated(s$policy)||any(s$months<1|s$months!=floor(s$months))||any(as.matrix(s[c("w_initial","g_initial","b_initial")])<=0)||any(abs(rowSums(s[c("w_initial","g_initial","b_initial")])-1)>1e-12))m7_fail("stress design")
  st<-ref[rep(1,nrow(s)),];st[names(s)[names(s)!="meaning"]]<-s[names(s)[names(s)!="meaning"]];st$design<-"stress"
  if(!identical(b$regime,c(3L,66L,83L)))m7_fail("illustrative box IDs")
  list(constants=c,policies=rbind(ref,grid,st),boxes=b)
}
m7_admit <- function(root=".",m5="results-m5",m6="results-m6") {
  a<-m6_load_m5(root,m5);cfg<-m6_config(root); p<-m7_config(root)
  read<-function(n)m6_read_csv(file.path(m6,n))
  files<-c("m5_world_features.csv","m5_input_receipt.csv","m5_factorial_grid.csv","m5_stress_grid.csv","m6_grid.csv","cell_bounds.csv",paste0("m6-",M6_AXES,".csv"),"m6-oat.csv","m6-method-sources.csv")
  if(!all(file.exists(file.path(m6,files))))m7_fail("M6 required files")
  if(!m6_eq(read("m5_world_features.csv"),a$features)||!m6_eq(read("m5_input_receipt.csv"),a$receipt)||!m6_eq(read("m5_factorial_grid.csv"),a$grids$main)||!m6_eq(read("m5_stress_grid.csv"),a$grids$stress))m7_fail("M6/M5 input correspondence")
  if(!m6_eq(read("m6_grid.csv"),cfg$grid))m7_fail("M6 grid correspondence")
  for(k in c(M6_AXES,"oat"))if(!identical(unname(tools::md5sum(file.path(m6,paste0("m6-",k,".csv")))),unname(tools::md5sum(file.path(root,"config",paste0("m6-",k,".csv"))))))m7_fail("M6 config snapshot")
  if(!identical(unname(tools::md5sum(file.path(m6,"m6-method-sources.csv"))),unname(tools::md5sum(file.path(root,"data","m6-method-sources.csv")))))m7_fail("M6 source snapshot")
  for(i in seq_len(nrow(p$boxes)))if(!m6_eq(p$boxes[i,c("regime",M6_AXES)],cfg$grid[match(p$boxes$regime[i],cfg$grid$regime),c("regime",M6_AXES)]))m7_fail("illustrative box changed")
  cb<-read("cell_bounds.csv");k<-c("regime","scope","cell","market","contrast")
  want<-expand.grid(regime=cfg$grid$regime,world=seq_len(nrow(m6_layout(a$features))),contrast=names(M6_PAIRS),stringsAsFactors=FALSE)
  lay<-m6_layout(a$features);want<-cbind(want[c("regime","contrast")],lay[want$world,])
  if(nrow(cb)!=nrow(want)||anyDuplicated(m6_key(cb,k))||!setequal(m6_key(want,k),m6_key(cb,k))||!all(cb$interpretation==M6_MARK))m7_fail("M6 cell coverage")
  f<-file.path(m6,files);receipt<-data.frame(file=files,bytes=file.info(f)$size,md5=unname(tools::md5sum(f)),interpretation="byte_identity_not_authentication")
  list(m5=a,m6=cfg,m7=p,cells=split(cb,cb$regime),receipt=receipt)
}
# Check all stored M6 paired seed-hull endpoints, witness seeds and completeness against current M5.
m7_check_m6 <- function(z,lay,b,stored) {
  for(k in names(M6_PAIRS)) {
    a<-m6_reduce(b$pair[[k]]$lo,b$pair[[k]]$hi); c<-stored[stored$contrast==k,]
    c<-c[match(m6_key(lay,c("scope","cell","market")),m6_key(c,c("scope","cell","market"))),]
    if(!m6_eq(a,c[names(a)]))m7_fail("M6 paired-bound correspondence")
  }
  invisible(TRUE)
}
# A simultaneous feasible point for every class: no independent use of incompatible pair endpoints.
m7_joint <- function(z,L,mode) {
  if(!mode %in% M7_WITNESSES)stop("M7 invalid witness")
  f<-(L$fl+L$fh)/2; q<-(L$ql+L$qh)/2; k<-(L$kl+L$kh)/2; l<-(L$ll+L$lh)/2
  if(mode!="center") {
    favored<-substr(mode,1,1); f<-L$fl;q<-L$ql;k<-L$kh;l<-L$lh
    f[,favored]<-L$fh[,favored];q[,favored]<-L$qh[,favored];k[,favored]<-L$kl[,favored];l[,favored]<-L$ll[,favored]
  }
  if(L$ordered) {
    if(mode=="center")q[,c("G","B")]<-q[,"W"]/2
    else {q[,"G"]<-pmin(q[,"G"],q[,"W"]);q[,"B"]<-pmin(q[,"B"],q[,"W"])}
  }
  if(L$coupled)k[,]<-(L$kl[,"W"]+L$kh[,"W"])/2
  inside<-function(a,lo,hi)all(a>=lo-M7_EPS&a<=hi+M7_EPS)
  if(!inside(f,L$fl,L$fh)||!inside(q,L$ql,L$qh)||!inside(k,L$kl,L$kh)||!inside(l,L$ll,L$lh)||
     (L$ordered&&any(q[,"G"]>q[,"W"]+M7_EPS|q[,"B"]>q[,"W"]+M7_EPS))||
     (L$coupled&&any(k[,"G"]!=k[,"W"]|k[,"B"]!=k[,"W"])))stop("M7 infeasible simultaneous witness",call.=FALSE)
  list(f=f,q=q,k=k,l=l)
}
m7_pay <- function(z,j,b=NULL) {
  fixed<-(1-z$royalty)*z$F*j$f;post<-(1-z$royalty)*z$A*j$q;delivery<-z$D*j$k;loss<-z$V*j$l
  pi<-fixed+post-delivery-loss
  if(!is.null(b))for(n in names(M6_PAIRS)) {
    k<-M6_PAIRS[[n]]; diff<-pi[,k[1]]-pi[,k[2]];r<-b$pair[[n]]
    if(any(diff<r$lo-1e-6|diff>r$hi+1e-6,na.rm=TRUE))stop("M7 witness outside M6 pair bounds",call.=FALSE)
  }
  list(fixed=fixed,post=post,delivery=delivery,loss=loss,pi=pi)
}
m7_zero <- function(n)matrix(0,n,3,dimnames=list(NULL,M7_CLASSES))
m7_norm <- function(x) x/ifelse(rowSums(x)>M7_EPS,rowSums(x),1)
# Capacity-constrained proportional allocation, with redistribution after saturation.
m7_allocate <- function(cap,weight,demand=rep(1,nrow(cap))) {
  out<-cap*0; rem<-demand
  for(i in 1:3) {
    left<-pmax(cap-out,0);dim(left)<-dim(cap)
    w<-weight*(left>M7_EPS); no<-rowSums(w)<=M7_EPS;w[no,]<-left[no,]
    v<-pmin(left,m7_norm(w)*rem)
    out<-out+v; rem<-pmax(demand-rowSums(out),0)
  }
  if(any(out< -M7_EPS|out>cap+M7_EPS)||any(rowSums(out)>demand+M7_EPS)||any(abs(rowSums(out)-pmin(rowSums(cap),demand))>1e-6))stop("M7 allocation conservation",call.=FALSE)
  out
}
# Vectorized simulation. Parameters are fixed at one coherent point for the whole horizon.
# Pools are normalized capacity mass, not persons; all cash per unit monthly opportunity.
m7_sim <- function(pay,p,c,trace_idx=integer()) {
  n<-nrow(pay$fixed); horizon<-p$months; lag<-p$lag; end<-horizon+lag
  z<-m7_zero(n);init<-sweep(z+1,2,c(p$w_initial,p$g_initial,p$b_initial)*c$initial_capacity,"*")
  K<-init; cash<-K*p$capital; request<-z+c$bid_initial; signal<-streak<-util<-prior<-z
  en_total<-entry_total<-exit_total<-op_total<-inject_total<-withdraw_total<-book_post<-book_loss<-settled_post<-settled_loss<-bid_total<-sub_total<-z
  qpost<-qloss<-vector("list",end); tx<-vector("list",end)
  check<-function(ok,msg)if(!ok)stop(paste("M7 invariant:",msg),call.=FALSE)
  for(t in seq_len(end)) {
    open<-cash;k0<-K;due_post<-if(is.null(qpost[[t]]))z else qpost[[t]];due_loss<-if(is.null(qloss[[t]]))z else qloss[[t]]
    settled_post<-settled_post+due_post;settled_loss<-settled_loss+due_loss
    cash<-cash+due_post-due_loss;withdraw<-exit<-entry<-inject<-sub<-bid<-en<-fixed<-delivery<-z
    if(t<=horizon) {
      # Hard exit before subscription; soft exit conserves remaining capacity and withdraws proportional positive reserves.
      hard<-K>M7_EPS&(cash< -M7_EPS|cash+M7_EPS<c$subscription*K)
      soft<-K>M7_EPS&!hard&streak>=c$exit_streak&cash<c$exit_reserve*p$capital*K
      exit<-K*(hard+(!hard&soft)*c$exit_fraction)
      withdraw<-pmax(cash,0)*exit/ifelse(K>M7_EPS,K,1)
      K<-K-exit; cash<-cash-withdraw
      if(p$entry=="responsive"&&t>=c$entry_start) {
        w<-pmax(signal,0)*(util>=c$entry_utilization)*(K>M7_EPS)
        room<-pmin(c$entry_step,pmax(c$capacity_limit-rowSums(K),0))
        entry<-m7_norm(w)*room;inject<-entry*p$capital;K<-K+entry;cash<-cash+inject
      }
      sub<-c$subscription*K
      check(all(cash+1e-6>=sub|K<=M7_EPS),"subscription affordability")
      cash<-cash-sub
      if(p$visibility=="paid") {
        if(t>1)request<-pmin(pmax(request*ifelse(prior>=0&util<c$bid_utilization,c$bid_up,c$bid_down),c$bid_min),c$bid_max)
        bid<-pmin(request*K,c$bid_cash_fraction*pmax(cash,0));cash<-cash-bid
      }
      organic<-m7_norm(K);paid<-m7_norm(bid);has_bid<-rowSums(bid)>M7_EPS
      weights<-organic
      if(p$visibility=="paid")weights[has_bid,]<-(1-c$paid_weight)*organic[has_bid,]+c$paid_weight*paid[has_bid,]
      margin<-pay$fixed-pay$delivery
      cap<-pmin(K,ifelse(margin< -M7_EPS,pmax(cash,0)/pmax(-margin,M7_EPS),K));dim(cap)<-dim(K)
      en<-m7_allocate(cap,weights); fixed<-pay$fixed*en;delivery<-pay$delivery*en
      cash<-cash+fixed-delivery
      qpost[[t+lag]]<-pay$post*en;qloss[[t+lag]]<-pay$loss*en
      book_post<-book_post+qpost[[t+lag]];book_loss<-book_loss+qloss[[t+lag]]
      check(all(cash>= -1e-6|K<=M7_EPS),"financed intake cash")
      check(all(en<=K+M7_EPS)&all(rowSums(K)<=c$capacity_limit+1e-7),"capacity ceiling")
    }
    op<-due_post-due_loss-sub-bid+fixed-delivery
    if(t<=horizon) {
      rate<-op/ifelse(K>M7_EPS,K,1);rate[K<=M7_EPS]<-0
      signal<-(1-c$signal_weight)*signal+c$signal_weight*rate
      streak<-ifelse(op< -M7_EPS&K>M7_EPS,streak+1,0)
      util<-en/ifelse(K>M7_EPS,K,1);prior<-op
    }
    check(all(abs(cash-(open+op+inject-withdraw))<=1e-7*pmax(1,abs(cash),abs(open),abs(op),abs(inject),abs(withdraw))),"cash ledger")
    check(all(abs(K-(k0+entry-exit))<=1e-8),"capacity ledger")
    check(all(K>=-M7_EPS)&all(en>=-M7_EPS)&all(rowSums(en)<=1+M7_EPS),"nonnegative physical flows")
    en_total<-en_total+en;entry_total<-entry_total+entry;exit_total<-exit_total+exit;op_total<-op_total+op
    inject_total<-inject_total+inject;withdraw_total<-withdraw_total+withdraw;bid_total<-bid_total+bid;sub_total<-sub_total+sub
    if(length(trace_idx)) {
      mat<-list(k_open=k0,cash_open=open,due_post=due_post,due_loss=due_loss,exit=exit,withdraw=withdraw,entry=entry,inject=inject,capacity=K,subscription=sub,
        request=request,bid=bid,enrolled=en,fixed=fixed,delivery=delivery,cash=cash,operating=op,signal=signal,streak=streak,utilization=util)
      tx[[t]]<-data.frame(idx=rep(trace_idx,3),month=t,practice=rep(M7_CLASSES,each=length(trace_idx)),phase=if(t<=horizon)"intake"else"drain",
        lapply(mat,function(x)as.vector(x[trace_idx,,drop=FALSE])),check.names=FALSE)
    }
  }
  close<-function(a,b)all(abs(a-b)<=1e-7*pmax(1,abs(a),abs(b)))
  check(close(book_post,settled_post)&&close(book_loss,settled_loss),"complete settlement drain")
  check(close(cash+withdraw_total,init*p$capital+inject_total+op_total),"terminal financial identity")
  check(close(K,init+entry_total-exit_total),"terminal capacity identity")
  check(close(op_total,pay$pi*en_total-bid_total-sub_total),"static contribution and dynamic operating cost bridge")
  total<-rowSums(K); share<-K/ifelse(total>M7_EPS,total,NA_real_); demand<-rowSums(en_total)/horizon
  list(K=K,share=share,served=demand,enrolled=en_total,entries=entry_total,exits=exit_total,cash=cash,op=op_total,empty=total<=M7_EPS,
    trace=if(length(trace_idx))do.call(rbind,tx)else NULL)
}
# Seed-cell summaries retain the W-share extrema and attaining seeds; no class/headcount pooling.
m7_cell <- function(z,lay,s,p,regime,witness,weak,strict,c) {
  defined<-z$defined;empty<-s$empty&defined;nonempty<-defined&!s$empty
  rn<-function(x)rowSums(t(matrix(x,nrow=length(M6_SEEDS))))
  avg<-function(x){x[!defined]<-NA;rn(ifelse(is.na(x),0,x))/ifelse(rn(!is.na(x))>0,rn(!is.na(x)),NA)}
  share<-s$share;share[!nonempty,]<-NA
  h<-m6_reduce(share[,"W"],share[,"W"])
  lo<-function(x){x[!nonempty]<-NA;m6_reduce(x,x)$lower}
  hi<-function(x){x[!nonempty]<-NA;m6_reduce(x,x)$upper}
  disp<-function(k)nonempty&!is.na(share[,k])&share[,k]<c$low_share-M7_EPS
  decline<-nonempty&!is.na(share[,"W"])&share[,"W"]<p$w_initial-M7_EPS
  # These are finite-world event counts; empty and unavailable worlds never masquerade as zero share.
  data.frame(design=p$design,policy=p$policy,regime=regime,witness=witness,lay,
    defined=rn(defined),nonempty=rn(nonempty),empty=rn(empty),W_share_lo=h$lower,W_share_hi=h$upper,W_lo_seed=h$lower_seed,W_hi_seed=h$upper_seed,
    G_share_lo=lo(share[,"G"]),G_share_hi=hi(share[,"G"]),B_share_lo=lo(share[,"B"]),B_share_hi=hi(share[,"B"]),
    W_share_mean=avg(share[,"W"]),W_capacity_mean=avg(s$K[,"W"]),capacity_mean=avg(rowSums(s$K)),served_mean=avg(s$served),
    W_enrolled_mean=avg(s$enrolled[,"W"]/p$months),entries_mean=avg(rowSums(s$entries)),exits_mean=avg(rowSums(s$exits)),
    operating_mean=avg(rowSums(s$op)),cash_mean=avg(rowSums(s$cash)),deficit_count=rn(defined&rowSums(s$cash< -M7_EPS)>0),
    W_disp_count=rn(disp("W")),G_disp_count=rn(disp("G")),B_disp_count=rn(disp("B")),
    coexist_count=rn(nonempty&!disp("W")&!disp("G")&!disp("B")),W_decline_count=rn(decline),
    static_W_weak=rn(defined&weak),static_W_strict=rn(defined&strict),static_weak_W_displaced=rn(defined&weak&disp("W")),
    static_weak_W_decline=rn(defined&weak&decline),static_strict_W_displaced=rn(defined&strict&disp("W")),
    interpretation=M7_MARK)
}
m7_market <- function(d) {
  keys<-c("design","policy","regime","market");base<-split(seq_len(nrow(d)),m6_key(d,keys))
  sumcols<-c("defined","nonempty","empty","deficit_count","W_disp_count","G_disp_count","B_disp_count","coexist_count","W_decline_count","static_W_weak","static_W_strict","static_weak_W_displaced","static_weak_W_decline","static_strict_W_displaced")
  min_na<-function(x)if(all(is.na(x)))NA_real_ else min(x,na.rm=TRUE)
  max_na<-function(x)if(all(is.na(x)))NA_real_ else max(x,na.rm=TRUE)
  do.call(rbind,lapply(base,function(ix)do.call(rbind,lapply(c("all","main","stress"),function(scope) {
    a<-d[if(scope=="all")ix else ix[d$scope[ix]==scope],]
    expected<-nrow(a)*length(M6_SEEDS); good<-which(!is.na(a$W_share_lo)); il<-if(length(good))good[which.min(a$W_share_lo[good])]else NA_integer_;ih<-if(length(good))good[which.max(a$W_share_hi[good])]else NA_integer_
    valid<-sum(a$defined)==expected;nonempty<-sum(a$nonempty)==expected
    res<-data.frame(a[1,keys],scope=scope,worlds=expected,as.list(colSums(a[sumcols])),
      W_share_lo=a$W_share_lo[il],W_share_hi=a$W_share_hi[ih],W_lo_cell=a$cell[il],W_lo_seed=a$W_lo_seed[il],W_lo_witness=a$witness[il],
      W_hi_cell=a$cell[ih],W_hi_seed=a$W_hi_seed[ih],W_hi_witness=a$witness[ih],
      G_share_lo=min_na(a$G_share_lo),G_share_hi=max_na(a$G_share_hi),B_share_lo=min_na(a$B_share_lo),B_share_hi=max_na(a$B_share_hi),
      W_displacement_all=if(valid&&nonempty)sum(a$W_disp_count)==expected else NA,
      coexistence_all=if(valid&&nonempty)sum(a$coexist_count)==expected else NA,
      W_capacity_mean=if(valid)mean(a$W_capacity_mean)else NA_real_,capacity_mean=if(valid)mean(a$capacity_mean)else NA_real_,served_mean=if(valid)mean(a$served_mean)else NA_real_,
      interpretation=M7_MARK)
    res
  }))))
}
# Complete finite factorials; not a probability distribution over restrictions or policies.
m7_sensitivity <- function(d,a,cfg,pol) {
  metrics<-c("W_capacity_mean","capacity_mean","served_mean","W_share_mean","W_displacement_count_fraction")
  out<-list();i<-0L
  for(design in c("reference","policy")) {
    z<-d[d$design==design&d$scope=="main"&(design=="policy"|d$regime%in%cfg$regime[cfg$design=="factorial"]),]
    x<-a[match(z$cell,a$cell),M6_M5_AXES];names(x)<-paste0("M5_",names(x))
    if(design=="reference") {y<-cfg[match(z$regime,cfg$regime),M6_AXES];names(y)<-paste0("M6_",names(y))}
    else {y<-pol[match(z$policy,pol$policy),M7_FACTORS];names(y)<-paste0("M7_",names(y));y$M6_selected_box<-z$regime}
    fac<-cbind(x,y,joint_witness=z$witness);code<-lapply(fac,function(v)match(v,unique(v))-1L);lev<-vapply(code,function(v)max(v)+1L,integer(1))
    enc<-function(ix,axes){k<-integer(length(ix));m<-1L;for(j in axes){k<-k+code[[j]][ix]*m;m<-m*lev[j]};k}
    for(market in sort(unique(z$market),method="radix")) {
      ix<-which(z$market==market);n<-length(ix);ok<-n==prod(lev)&&!anyDuplicated(enc(ix,seq_along(lev)))&&all(z$defined[ix]==length(M6_SEEDS))
      ks<-lapply(seq_along(lev),function(j)list(one=enc(ix,j),rest=enc(ix,setdiff(seq_along(lev),j))))
      comp<-function(v,k){ct<-as.numeric(rowsum(rep(1,n),k,reorder=FALSE)); av<-as.numeric(rowsum(v,k,reorder=FALSE))/ct;sum(ct*(av-mean(v))^2)/n}
      for(m in metrics) {
        v<-if(m=="W_displacement_count_fraction")z$W_disp_count[ix]/length(M6_SEEDS)else z[[m]][ix]
        valid<-ok&&all(is.finite(v))&&(m!="W_share_mean"||all(z$nonempty[ix]==length(M6_SEEDS)));vr<-if(valid)m6_var(v)else NA_real_
        for(j in seq_along(lev)) {
          i<-i+1L;out[[i]]<-data.frame(design=design,market=market,metric=m,factor=names(fac)[j],cells=n,design_variance=vr,
            first_order=if(valid&&vr>0)comp(v,ks[[j]]$one)/vr else NA_real_,total_order=if(valid&&vr>0)1-comp(v,ks[[j]]$rest)/vr else NA_real_,
            status=if(!valid)"undefined_incomplete"else if(vr==0)"undefined_constant"else"finite_design_not_probability",interpretation=M7_MARK)
        }
      }
    }
  }
  do.call(rbind,out)
}
# Paired policy contrasts on the very same M5 seed-cell and joint point.
# Difference of complete six-seed means; not an individual-seed bound or estimate.
m7_paired_policy <- function(d,pol) {
  p<-pol[pol$design=="policy",];d<-d[d$design=="policy",]
  kk<-c("regime","witness","scope","cell","market");metrics<-c("W_capacity_mean","capacity_mean","served_mean","W_share_mean","empty_fraction","W_displacement_count_fraction")
  blocks<-list();i<-0L
  for(f in M7_FACTORS) {
    levels<-unique(p[[f]]);lo<-p[p[[f]]==levels[1],];hi<-p[p[[f]]==levels[2],];other<-setdiff(M7_FACTORS,f)
    hi<-hi[match(m6_key(lo,other),m6_key(hi,other)),]
    for(q in seq_len(nrow(lo))) {
      x<-d[d$policy==lo$policy[q],];y<-d[d$policy==hi$policy[q],];y<-y[match(m6_key(x,kk),m6_key(y,kk)),]
      if(!identical(m6_key(x,kk),m6_key(y,kk)))stop("M7 policy pairing mismatch")
      valid<-x$defined==length(M6_SEEDS)&y$defined==length(M6_SEEDS)
      values<-cbind(as.matrix(y[metrics[1:4]])-as.matrix(x[metrics[1:4]]),empty_fraction=(y$empty-x$empty)/length(M6_SEEDS),W_displacement_count_fraction=(y$W_disp_count-x$W_disp_count)/length(M6_SEEDS))
      values[!valid,]<-NA;values[x$nonempty!=length(M6_SEEDS)|y$nonempty!=length(M6_SEEDS),"W_share_mean"]<-NA
      gr<-split(seq_len(nrow(x)),m6_key(x,c("regime","market")))
      for(ix in gr)for(scope in c("all","main","stress")) {
        jj<-if(scope=="all")ix else ix[x$scope[ix]==scope];v<-values[jj,,drop=FALSE]
        i<-i+1L;blocks[[i]]<-do.call(rbind,lapply(seq_along(metrics),function(j){a<-v[,j];good<-which(is.finite(a));loi<-if(length(good))good[which.min(a[good])]else NA_integer_;hii<-if(length(good))good[which.max(a[good])]else NA_integer_
          data.frame(factor=f,low_policy=lo$policy[q],high_policy=hi$policy[q],regime=x$regime[jj[1]],market=x$market[jj[1]],scope=scope,metric=metrics[j],paired_cells=length(jj),defined_pairs=length(good),
            lower=a[loi],upper=a[hii],mean_difference=if(length(good)==length(jj))mean(a)else NA_real_,lower_cell=x$cell[jj[loi]],lower_witness=x$witness[jj[loi]],upper_cell=x$cell[jj[hii]],upper_witness=x$witness[jj[hii]],
            positive_pairs=sum(a>1e-8,na.rm=TRUE),negative_pairs=sum(a< -1e-8,na.rm=TRUE),interpretation=M7_MARK)
        }))
      }
    }
  }
  do.call(rbind,blocks)
}
m7_trace_indices <- function(z,g,p) {
  if(p$design=="reference"&&g$regime%in%c(3,66,83,101))which(z$defined&z$seed==270501&z$cell%in%c(1,96,106)&z$market%in%c("GO","QA","DE"))
  else if(p$design=="policy"&&g$regime==66)which(z$defined&z$seed==270501&z$cell==36&z$market=="GO")
  else if(p$design=="stress")which(z$defined&z$seed==270501&z$cell==36&z$market=="QA")else integer()
}
m7_write <- function(root=".",m5="results-m5",m6="results-m6",out="results-m7") {
  if(file.exists(out)&&(!dir.exists(out)||length(list.files(out,all.files=TRUE,no..=TRUE))))stop("output directory must be new or empty")
  a<-m7_admit(root,m5,m6);z<-a$m5$features;lay<-m6_layout(z);c<-a$m7$constants; grid<-a$m6$grid;pol<-a$m7$policies
  blocks<-list();traces<-cases<-list(); i<-j<-0L
  for(gid in seq_len(nrow(grid))) {
    g<-grid[gid,];b<-m6_bounds(z,m6_pars(a$m6,g));m7_check_m6(z,lay,b,a$cells[[as.character(g$regime)]])
    weak<-z$defined&!is.na(b$pair$G_W$hi)&b$pair$G_W$hi<=M6_TOL&b$pair$B_W$hi<=M6_TOL
    strict<-weak&b$pair$G_W$hi< -M6_TOL&b$pair$B_W$hi< -M6_TOL
    ids<-which(pol$design=="reference"|g$regime%in%a$m7$boxes$regime)
    for(w in M7_WITNESSES) {
      joint<-m7_joint(z,b$limits,w);pay<-m7_pay(z,joint,b)
      # Undefined engagement worlds are purely numerical placeholders, explicitly excluded from every metric.
      if(any(!z$defined))pay<-lapply(pay,function(v){v[!z$defined,]<-0;v})
      for(pid in ids) {
        p<-pol[pid,];ix<-m7_trace_indices(z,g,p)
        sim<-m7_sim(pay,p,c,ix);i<-i+1L;blocks[[i]]<-m7_cell(z,lay,sim,p,g$regime,w,weak,strict,c)
        if(length(ix)) {
          j<-j+1L;trace<-sim$trace;keys<-paste(p$policy,g$regime,w,z$scope[ix],z$cell[ix],z$market[ix],z$seed[ix],sep="|")
          trace$case<-keys[match(trace$idx,ix)];trace$idx<-NULL;traces[[j]]<-trace[c("case",setdiff(names(trace),"case"))]
          mat<-function(q)as.vector(q[ix,,drop=FALSE]);ii<-rep(ix,3)
          cases[[j]]<-data.frame(case=rep(keys,3),design=p$design,policy=p$policy,regime=g$regime,witness=w,z[ii,c("scope","cell","market","seed","F","A","D","V","q0","royalty")],practice=rep(M7_CLASSES,each=length(ix)),
            f=mat(joint$f),q=mat(joint$q),k=mat(joint$k),l=mat(joint$l),fixed=mat(pay$fixed),post=mat(pay$post),delivery=mat(pay$delivery),loss=mat(pay$loss),pi=mat(pay$pi))
        }
      }
    }
    if(gid%%10L==0L)cat("M7 boxes completed",gid,"of",nrow(grid),"\n")
  }
  d<-do.call(rbind,blocks);rm(blocks);m<-m7_market(d);sens<-m7_sensitivity(d,a$m5$grids$main,grid,pol);paired<-m7_paired_policy(d,pol)
  if(!dir.exists(out)&&!dir.create(out,recursive=TRUE))stop("cannot create output")
  write<-function(x,name,keys=NULL){if(!is.null(keys))x<-x[do.call(order,c(unname(as.list(x[keys])),list(method="radix"))),];write.csv(x,file.path(out,name),row.names=FALSE,na="")}
  write(d,"cell_outcomes.csv",c("design","policy","regime","witness","scope","cell","market"))
  write(m,"market_outcomes.csv",c("design","policy","regime","market","scope"));write(sens,"sensitivity.csv",c("design","market","metric","factor"));write(paired,"paired_policy.csv",c("factor","low_policy","regime","market","scope","metric"))
  write(do.call(rbind,traces),"monthly_traces.csv",c("case","month","practice"));write(do.call(rbind,cases),"trace_cases.csv",c("case","practice"))
  write(grid,"m6_grid.csv");write(pol,"policies.csv");write(a$m5$grids$main,"m5_factorial_grid.csv");write(a$m5$grids$stress,"m5_stress_grid.csv");write(a$receipt,"m6_input_receipt.csv");write(a$m5$receipt,"m5_input_receipt.csv")
  files<-c(file.path(root,"config",paste0("m7-",c("constants","dynamics","boxes","stress"),".csv")),file.path(root,"data","m7-method-sources.csv"))
  stopifnot(all(file.copy(files,out)))
  write(data.frame(estimand=c("actual_practice_market_shares","actual_relative_profit","actual_entry_exit","actual_auction_and_royalty","actual_governance_effect","equilibrium","continuous_dynamic_identification_region"),status="NOT_IDENTIFIED",interpretation=M7_MARK),"identification_status.csv")
  writeLines(c(M7_MARK,paste("M5 seed-worlds",nrow(z)),paste("reference boxes",nrow(grid)),paste("joint witnesses",length(M7_WITNESSES)),paste("dynamic trajectories",nrow(d)*length(M6_SEEDS)),paste("cell outcomes",nrow(d)),paste("trace cases",length(unique(do.call(rbind,cases)$case))),"Dynamic extrema are over tested joint points and finite M5 worlds only; not sharp continuous dynamic bounds or actual market shares.",paste("R:",R.version.string)),file.path(out,"SUMMARY.txt"))
  invisible(list(market=m,sensitivity=sens))
}
