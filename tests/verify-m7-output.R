# Independent aggregate/coverage/sensitivity verification. Does not source any production R code.
args<-commandArgs(trailingOnly=TRUE);out<-if(length(args))args[1]else"results-m7";m6<-if(length(args)>1)args[2]else"results-m6"
r<-function(n,dir=out)read.csv(file.path(dir,n),stringsAsFactors=FALSE,check.names=FALSE,na.strings=c("","NA"))
n<-0;check<-function(ok,msg){if(!isTRUE(ok))stop(paste("FAIL M7 OUTPUT:",msg),call.=FALSE);n<<-n+1}
near<-function(a,b,tol=1e-8){if(length(a)!=length(b)||any(xor(is.na(a),is.na(b))))return(FALSE);i<-!is.na(a);all(abs(a[i]-b[i])<=tol*pmax(1,abs(a[i]),abs(b[i])))}
key<-function(d,k)do.call(paste,c(unname(as.list(d[k])),sep="|"))
mark<-"FINITE_SYNTHETIC_DYNAMICS_NOT_EMPIRICAL_IDENTIFICATION";d<-r("cell_outcomes.csv");m<-r("market_outcomes.csv");p<-r("policies.csv");g<-r("m6_grid.csv");a<-r("m5_factorial_grid.csv");st<-r("m5_stress_grid.csv");sens<-r("sensitivity.csv")
check(nrow(d)==661440&&nrow(m)==4680&&nrow(sens)==1200&&nrow(p)==20&&nrow(g)==99,"output counts")
check(all(d$interpretation==mark)&&all(m$interpretation==mark)&&all(sens$interpretation==mark),"interpretation marker")
up<-r("m5_world_features.csv",m6);markets<-sort(unique(up$market));witness<-c("center","W_corner","G_corner","B_corner");cells<-c(a$cell,st$cell)
check(length(markets)==10&&length(cells)==106&&nrow(up)==6360,"input design counts")
comb<-expand.grid(regime=g$regime,policy=p$policy,witness=witness,stringsAsFactors=FALSE);comb<-comb[comb$policy=="ref"|comb$regime%in%c(3,66,83),];comb$design<-p$design[match(comb$policy,p$policy)]
check(nrow(comb)==624,"exact design combinations")
levels<-c("design","policy","regime","witness");dk<-key(d,levels);ck<-key(comb,levels);ct<-table(dk)
check(setequal(names(ct),ck)&&all(ct==1060),"complete policy/regime/witness factorial")
check(!anyDuplicated(key(d,c(levels,"scope","cell","market")))&&all(d$market%in%markets)&&all(d$cell%in%cells)&&all(d$scope==ifelse(d$cell%in%a$cell,"main","stress")),"unique cell identities")
check(all(d$defined>=0&d$defined<=6&d$nonempty>=0&d$empty>=0&d$nonempty+d$empty==d$defined),"world accounting")
shares<-c("W_share_lo","W_share_hi","G_share_lo","G_share_hi","B_share_lo","B_share_hi","W_share_mean")
for(k in shares)check(all(is.na(d[[k]])==(d$nonempty==0))&&all(d[[k]]>=-1e-8&d[[k]]<=1+1e-8,na.rm=TRUE),"bounded conditional shares")
for(k in c("W","G","B"))check(all(d[[paste0(k,"_share_lo")]]<=d[[paste0(k,"_share_hi")]]+1e-8,na.rm=TRUE),"ordered share extrema")
check(all(d$W_share_mean>=d$W_share_lo-1e-8&d$W_share_mean<=d$W_share_hi+1e-8,na.rm=TRUE)&&all(d$W_capacity_mean<=d$capacity_mean+1e-8,na.rm=TRUE),"mean range")
check(all(d$served_mean>=-1e-8&d$served_mean<=1+1e-8,na.rm=TRUE)&&all(d$capacity_mean>=-1e-8&d$capacity_mean<=1.6+1e-8,na.rm=TRUE),"physical ranges")
check(all(d$W_enrolled_mean<=d$served_mean+1e-8,na.rm=TRUE)&&all(d$entries_mean>=0&d$exits_mean>=0,na.rm=TRUE)&&near(d$capacity_mean,1+d$entries_mean-d$exits_mean),"cell capacity conservation")
check(all(d$W_disp_count<=d$nonempty&d$G_disp_count<=d$nonempty&d$B_disp_count<=d$nonempty&d$coexist_count<=d$nonempty&d$W_decline_count<=d$nonempty),"event count bounds")
check(all(d$static_W_strict<=d$static_W_weak&d$static_W_weak<=d$defined&d$static_weak_W_displaced<=pmin(d$static_W_weak,d$W_disp_count)&d$static_weak_W_decline<=pmin(d$static_W_weak,d$W_decline_count)&d$static_strict_W_displaced<=pmin(d$static_W_strict,d$W_disp_count)),"static/dynamic event count bounds")
check(all(d$entries_mean[d$policy%in%p$policy[p$entry=="closed"]]==0,na.rm=TRUE),"closed entry invariant")
# Independently compute per-seed static truthful weak/strict comparison from the M6 parameter register.
axes<-c("fixed","post","cost","loss","reference");cfg<-setNames(lapply(axes,function(k)r(paste0("m6-",k,".csv"),m6)),axes)
uk<-key(up,c("scope","cell","market"));groups<-unique(uk);index<-match(uk,groups);nw<-tabulate(index,length(groups))
check(all(nw==6),"M5 seed matching")
for(i in seq_len(nrow(g))) {
  row<-g[i,];q<-ifelse(is.na(up$q0),0,up$q0);x<-lapply(axes,function(k)cfg[[k]][cfg[[k]]$level==row[[k]],]);names(x)<-axes
  qlo<-pmax(0,q-x$reference$q_width);qh<-pmin(1,q+x$reference$q_width)
  au<-if(x$post$relation=="ordered")rep(0,nrow(up))else pmin(1,q+x$post$local_width)-qlo
  upper<-function(k){f<-x$fixed[[paste0(k,"_hi")]]-x$fixed$w_lo;cost<-if(x$cost$relation=="coupled")0 else x$cost[[paste0(k,"_lo")]]-x$reference$w_cost_hi;loss<-x$loss[[paste0(k,"_lo")]]-x$loss$w_hi;(1-up$royalty)*(up$F*f+up$A*au)-up$D*cost-up$V*loss}
  u<-upper("g");v<-upper("b");weak<-up$defined&!is.na(u)&!is.na(v)&u<=1e-7&v<=1e-7;strict<-weak&u< -1e-7&v< -1e-7
  ww<-as.vector(rowsum(as.integer(weak),index,reorder=TRUE));ss<-as.vector(rowsum(as.integer(strict),index,reorder=TRUE));ix<-which(d$regime==row$regime);j<-match(key(d[ix,],c("scope","cell","market")),groups)
  check(all(d$static_W_weak[ix]==ww[j])&&all(d$static_W_strict[ix]==ss[j]),"independent static dominance per cell")
}
# Every market row reconstructed from its complete cell group. Accept any attaining tied witness.
gk<-c("design","policy","regime","market");gg<-split(seq_len(nrow(d)),key(d,gk));mk<-key(m,gk);check(setequal(names(gg),unique(mk))&&!anyDuplicated(key(m,c(gk,"scope"))),"market group coverage")
countcols<-c("defined","nonempty","empty","deficit_count","W_disp_count","G_disp_count","B_disp_count","coexist_count","W_decline_count","static_W_weak","static_W_strict","static_weak_W_displaced","static_weak_W_decline","static_strict_W_displaced")
for(i in seq_len(nrow(m))) {
  r0<-m[i,];ix<-gg[[mk[i]]];if(r0$scope!="all")ix<-ix[d$scope[ix]==r0$scope];z<-d[ix,];worlds<-length(ix)*6
  check(worlds==r0$worlds&&all(unlist(r0[countcols],use.names=FALSE)==colSums(z[countcols])),"market counts")
  for(k in c("W","G","B"))for(e in c("lo","hi")) {
    f<-paste0(k,"_share_",e);v<-z[[f]];expected<-if(all(is.na(v)))NA_real_ else if(e=="lo")min(v,na.rm=TRUE)else max(v,na.rm=TRUE)
    check(near(expected,r0[[f]]),"market extrema")
    if(k=="W"&&!is.na(expected)) {
      j<-which(z$cell==r0[[paste0("W_",e,"_cell")]]&z$witness==r0[[paste0("W_",e,"_witness")]]&z[[paste0("W_",e,"_seed")]]==r0[[paste0("W_",e,"_seed")]])
      check(length(j)==1&&near(z[[f]][j],expected),"attaining market witness")
    }
  }
  complete<-r0$defined==worlds&&r0$nonempty==worlds
  check(identical(r0$W_displacement_all,if(complete)r0$W_disp_count==worlds else NA)&&identical(r0$coexistence_all,if(complete)r0$coexist_count==worlds else NA),"robust finite classification")
  for(k in c("W_capacity_mean","capacity_mean","served_mean"))check(near(r0[[k]],if(r0$defined==worlds)mean(z[[k]])else NA_real_),"market mean")
}
# Independent sensitivity: group arithmetic using balanced, explicitly labelled factorial tuples.
# Group means from sums and counts; variance of the conditional means (balanced design).
metrics<-c("W_capacity_mean","capacity_mean","served_mean","W_share_mean","W_displacement_count_fraction")
ma<-c("missing","salary_scale","demand","payment","evidence","activity");pa<-c("visibility","entry","lag","capital")
skey<-key(sens,c("design","market","metric","factor"));check(!anyDuplicated(skey),"sensitivity unique keys")
for(design in c("reference","policy"))for(market in markets) {
  ix<-which(d$design==design&d$market==market&d$scope=="main"&(design=="policy"|d$regime%in%g$regime[g$design=="factorial"]));z<-d[ix,]
  x<-a[match(z$cell,a$cell),ma];names(x)<-paste0("M5_",ma)
  if(design=="reference"){y<-g[match(z$regime,g$regime),axes];names(y)<-paste0("M6_",axes)}else{y<-p[match(z$policy,p$policy),pa];names(y)<-paste0("M7_",pa);y$M6_selected_box<-z$regime}
  x<-cbind(x,y,joint_witness=z$witness);check(nrow(z)==if(design=="reference")36864 else 18432,"factorial sample count")
  check(!anyDuplicated(key(x,names(x))),"independent full factorial")
  values<-as.matrix(cbind(z[metrics[1:4]],W_displacement_count_fraction=z$W_disp_count/6));valid<-colSums(!is.finite(values))==0&all(z$defined==6);valid[4]<-valid[4]&&all(z$nonempty==6)
  vv<-vapply(seq_len(ncol(values)),function(j)if(!valid[j])NA_real_ else {v<-values[,j];if(diff(range(v))<=1e-12*max(1,max(abs(v))))0 else sum((v-mean(v))^2)/length(v)},numeric(1))
  v0<-values;v0[,!valid]<-0
  between<-function(k){id<-match(k,unique(k));ct<-tabulate(id);check(length(unique(ct))==1,"balanced sensitivity subgroup");av<-rowsum(v0,id,reorder=TRUE)/ct;colMeans(sweep(av,2,colMeans(v0),"-")^2)}
  for(k in names(x)) {
    first<-between(as.character(x[[k]]));other<-between(key(x,setdiff(names(x),k)))
    for(j in seq_along(metrics)) {
      row<-sens[match(paste(design,market,metrics[j],k,sep="|"),skey),];v<-vv[j];f<-if(!is.na(v)&&v>0)first[j]/v else NA_real_;t<-if(!is.na(v)&&v>0)1-other[j]/v else NA_real_
      status<-if(is.na(v))"undefined_incomplete"else if(v==0)"undefined_constant"else"finite_design_not_probability"
      check(nrow(row)==1&&row$cells==nrow(z)&&near(row$design_variance,v)&&near(row$first_order,f)&&near(row$total_order,t)&&row$status==status,"independent sensitivity")
    }
  }
}
# Independently verify all paired policy contrasts from exact matching cell keys.
pp<-r("paired_policy.csv");check(nrow(pp)==17280&&!anyDuplicated(key(pp,c("factor","low_policy","high_policy","regime","market","scope","metric"))),"paired policy coverage")
pol<-p[p$design=="policy",];dd<-d[d$design=="policy",];pairkey<-c("regime","market","scope","cell","witness");pmetrics<-c("W_capacity_mean","capacity_mean","served_mean","W_share_mean","empty_fraction","W_displacement_count_fraction")
pg<-split(seq_len(nrow(pp)),key(pp,c("factor","low_policy","high_policy")));check(length(pg)==32,"all binary paired axes")
for(ix in pg) {
  rows<-pp[ix,];lo<-pol[pol$policy==rows$low_policy[1],];hi<-pol[pol$policy==rows$high_policy[1],];f<-rows$factor[1];other<-setdiff(pa,f)
  check(all(lo[other]==hi[other])&&lo[[f]]!=hi[[f]],"only one policy factor changes")
  a0<-dd[dd$policy==lo$policy,];b0<-dd[dd$policy==hi$policy,];b0<-b0[match(key(a0,pairkey),key(b0,pairkey)),];check(identical(key(a0,pairkey),key(b0,pairkey)),"exact paired cell keys")
  pairs<-split(seq_len(nrow(a0)),key(a0,c("regime","market")))
  for(j in seq_len(nrow(rows))) {
    rr<-rows[j,];jj<-pairs[[paste(rr$regime,rr$market,sep="|")]];if(rr$scope!="all")jj<-jj[a0$scope[jj]==rr$scope]
    x<-a0[jj,];y<-b0[jj,];m0<-rr$metric
    v<-if(m0=="empty_fraction")(y$empty-x$empty)/6 else if(m0=="W_displacement_count_fraction")(y$W_disp_count-x$W_disp_count)/6 else y[[m0]]-x[[m0]]
    v[x$defined!=6|y$defined!=6]<-NA;if(m0=="W_share_mean")v[x$nonempty!=6|y$nonempty!=6]<-NA
    good<-which(is.finite(v));mn<-if(length(good))min(v[good])else NA_real_;mx<-if(length(good))max(v[good])else NA_real_
    check(rr$paired_cells==length(jj)&&rr$defined_pairs==length(good)&&near(rr$lower,mn)&&near(rr$upper,mx)&&near(rr$mean_difference,if(length(good)==length(jj))mean(v)else NA_real_)&&rr$positive_pairs==sum(v>1e-8,na.rm=TRUE)&&rr$negative_pairs==sum(v< -1e-8,na.rm=TRUE),"paired contrast arithmetic")
    if(length(good))for(e in c("lower","upper")){k<-which(x$cell==rr[[paste0(e,"_cell")]]&x$witness==rr[[paste0(e,"_witness")]]);check(length(k)==1&&near(v[k],rr[[e]]),"paired attaining witness")}
  }
}
# Connect selected independently verified monthly trajectories back to the cell hulls and event counts.
tr<-r("monthly_traces.csv");cases<-r("trace_cases.csv");ts<-split(seq_len(nrow(tr)),tr$case);cs<-split(seq_len(nrow(cases)),cases$case);check(setequal(names(ts),names(cs)),"trace keys")
allkey<-key(d,c(levels,"scope","cell","market"))
for(k in names(cs)) {
  cr<-cases[cs[[k]][1],];j<-match(key(cr,c(levels,"scope","cell","market")),allkey);check(!is.na(j),"trace cell key")
  t<-tr[ts[[k]],];last<-t[t$month==max(t$month),];cap<-setNames(last$capacity,last$practice);ref<-d[j,]
  if(sum(cap)>1e-8){share<-cap/sum(cap);for(cl in c("W","G","B"))check(share[cl]>=ref[[paste0(cl,"_share_lo")]]-1e-8&&share[cl]<=ref[[paste0(cl,"_share_hi")]]+1e-8,"trace terminal share inside cell hull");if(cr$seed==ref$W_lo_seed)check(near(share["W"],ref$W_share_lo),"trace W lower witness");if(cr$seed==ref$W_hi_seed)check(near(share["W"],ref$W_share_hi),"trace W upper witness")}else check(ref$empty>0,"trace empty recorded")
}
check(all(r("identification_status.csv")$status=="NOT_IDENTIFIED"),"empirical boundary")
cat("PASS:",n,"independent M7 full-cell coverage, static comparison, market hull, sensitivity, and trace correspondence checks\n")
