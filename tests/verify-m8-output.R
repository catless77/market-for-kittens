# Independent aggregate verification of actual exhaustive finite outputs; no production sources.
args<-commandArgs(TRUE);out<-if(length(args))args[1]else"results-m8";m5<-if(length(args)>1)args[2]else"results-m5";m6<-if(length(args)>2)args[3]else"results-m6";m7<-if(length(args)>3)args[4]else"results-m7"
r<-function(n,dir=out,coords=FALSE){f<-file.path(dir,n);h<-names(read.csv(f,nrows=1,check.names=FALSE));read.csv(f,stringsAsFactors=FALSE,check.names=FALSE,na.strings=c("","NA"),colClasses=if(coords)ifelse(grepl("^(start_)?u_",h),"character",NA)else NA)}
n<-0L;ck<-function(ok,msg){if(!isTRUE(ok))stop("FAIL M8 OUTPUT: ",msg,call.=FALSE);n<<-n+1L}
near<-function(a,b,tol=1e-8){if(length(a)!=length(b)||any(xor(is.na(a),is.na(b))))return(FALSE);i<-!is.na(a);all(abs(a[i]-b[i])<=tol*pmax(1,abs(a[i]),abs(b[i])))};key<-function(d,k)do.call(paste,c(unname(as.list(d[k])),sep="|"))
ar<-function(f)readRDS(file.path(out,f))
for(i in 5:7){q<-r(paste0("m",i,"_input_receipt.csv"));paths<-file.path(c(m5,m6,m7)[i-4],q$file);ck(all(file.info(paths)$size==q$bytes)&&identical(unname(tools::md5sum(paths)),q$md5),"upstream receipt")}
z<-r("worlds.csv");bids<-r("systematic_worlds.csv")$world;g<-r("m6_grid.csv");pol<-r("policies.csv");ct<-r("m8-contexts.csv");b<-r("bank_scenarios.csv",coords=TRUE);aa<-r("anchors.csv",coords=TRUE);l<-r("adversarial_search.csv",coords=TRUE)
ref<-ar("reference_metrics.rds");sys<-ar("systematic_metrics.rds");st<-ar("static_flags.rds");bv<-ar("bank_metrics.rds")
met<-c("Wcap","Wserved","served","Wshare","capacity");objs<-met[1:3];pn<-sprintf("p%02d",1:16);points<-c("center","W_corner","G_corner","B_corner",sprintf("H%02d",1:6));sp<-c("center","H01","H02");mark<-"FINITE_ADVERSARIAL_SYNTHETIC_NOT_EMPIRICAL_OR_CONTINUOUS_CERTIFICATE";u<-grep("^u_",names(b),value=TRUE)
ck(identical(dim(ref),c(6360L,99L,10L,5L))&&identical(dim(sys),c(1060L,99L,3L,16L,5L))&&identical(dim(st),c(6360L,99L,2L))&&identical(dim(bv),c(nrow(b),16L,5L)),"exact array dimensions")
ck(identical(dimnames(ref)[[3]],points)&&identical(dimnames(sys)[[3]],sp)&&identical(dimnames(sys)[[4]],pn)&&identical(dimnames(bv)[[1]],b$id)&&identical(dimnames(bv)[[2]],pn)&&identical(z$world,seq_len(6360))&&identical(bids,which(z$seed==270501)),"exact array identities")
up<-r("m5_world_features.csv",m6);ck(identical(key(z,c("scope","cell","market","seed")),key(up,c("scope","cell","market","seed")))&&all(vapply(c("F","A","C","D","V","q0","royalty"),function(k)near(z[[k]],up[[k]]),logical(1))),"upstream exposure correspondence")
ck(identical(unname(sys[,,,16,]),unname(ref[bids,,sp,])),"reference reuse")
physical<-function(v,maxcap){a<-matrix(v,ncol=5,dimnames=list(NULL,met));non<-a[,"capacity"]>1e-8;ck(all(is.finite(a[,c(1:3,5)]))&&all(a[,1]>=-1e-8&a[,1]<=a[,5]+1e-8&a[,5]<=maxcap+1e-8&a[,2]>=-1e-8&a[,2]<=a[,3]+1e-8&a[,3]<=1+1e-8)&&identical(is.na(a[,4]),!non)&&near(a[non,4],a[non,1]/a[non,5]),"metric domain and capacity ratio")}
physical(ref,1.6);physical(sys,1.6);physical(bv,rep(ct$capacity_limit[match(b$context,ct$context)],16))
ck(all(bv[b$context=="w_zero",,"Wcap"]==0&bv[b$context=="w_zero",,"Wserved"]==0),"zero initial W invariant")
axes<-c("fixed","post","cost","loss","reference");cfg<-setNames(lapply(axes,function(k)r(paste0("m6-",k,".csv"),m6)),axes)
for(i in seq_len(nrow(g))){x<-lapply(axes,function(k)cfg[[k]][cfg[[k]]$level==g[[k]][i],]);names(x)<-axes;q<-ifelse(is.na(up$q0),0,up$q0);ql<-pmax(0,q-x$reference$q_width);au<-if(x$post$relation=="ordered")0 else pmin(1,q+x$post$local_width)-ql
  upper<-function(k)(1-up$royalty)*(up$F*(x$fixed[[paste0(k,"_hi")]]-x$fixed$w_lo)+up$A*au)-up$D*(if(x$cost$relation=="coupled")0 else x$cost[[paste0(k,"_lo")]]-x$reference$w_cost_hi)-up$V*(x$loss[[paste0(k,"_lo")]]-x$loss$w_hi)
  a<-upper("g");d<-upper("b");ck(all(st[,i,"weak"]==(a<=1e-7&d<=1e-7))&&all(st[,i,"strict"]==(a< -1e-7&d< -1e-7)),"independent box dominance")}
gi<-match(b$regime,g$regime);ck(all(b$market==z$market[b$world])&&all(b$weak==st[cbind(b$world,gi,1)])&&all(b$strict==st[cbind(b$world,gi,2)])&&near(b$init_W,ct$w_initial[match(b$context,ct$context)]),"bank context and static flags")
bkey<-key(b,c("domain","context","regime","world",u));ck(!anyDuplicated(bkey)&&identical(b$id,sprintf("B%06d",seq_len(nrow(b))))&&all(as.matrix(data.frame(lapply(b[u],as.numeric)))>=0&as.matrix(data.frame(lapply(b[u],as.numeric)))<=1),"canonical unique feasible coordinates")
ak<-function(d)key(d,c("regime","world",u));base<-b[b$domain=="adaptive",];bk<-ak(base);ck(all(ak(aa)%in%bk)&&all(ak(l)%in%bk),"common bank contains every anchor and winner")
lc<-l;lc[u]<-l[paste0("start_",u)];si<-match(ak(lc),bk);fi<-match(ak(l),bk);ck(!anyNA(si)&&!anyNA(fi)&&all(l$attempted>=0&l$attempted<=40&l$accepted>=0&l$accepted<=20&l$accepted<=l$attempted),"local start and move counts")
score<-function(idx){j<-match(base$id[idx],b$id);k<-match(l$attack_policy,pn);m<-match(ifelse(grepl("share",l$target),"Wshare",l$target),met);bv[cbind(j,k,m)]}
ck(near(score(si),l$initial_score)&&near(score(fi),l$final_score)&&all(l$final_score<=l$initial_score+1e-8),"local scores replay and monotonicity")
# Challenge coordinates and deterministic independent seed selection.
fixed<-b[b$origin=="fixed_challenge",];ms<-sort(unique(z$market),method="radix");mc<-r("m5_factorial_grid.csv")$cell;sc<-r("m5_stress_grid.csv")$cell
ck(nrow(fixed)==99*10*2*9&&!anyDuplicated(key(fixed,c("context","regime","world")))&&all(z$seed[fixed$world]==270506),"challenge coverage")
j<-match(fixed$market,ms);main<-z$scope[fixed$world]=="main";ck(all(z$cell[fixed$world]==ifelse(main,mc[(17*fixed$regime+11*j)%%length(mc)+1],sc[(7*fixed$regime+3*j)%%length(sc)+1])),"challenge deterministic cells")
# All anchor scores independently checked against raw grid minima (allow 1e-8 tie selection).
targets<-c(objs,"weak_share","strict_share");aidx<-split(seq_len(nrow(aa)),key(aa,c("regime","origin","source_policy","market","target")))
for(i in seq_len(nrow(g)))for(src in c("ref",pn))for(m in ms){
  isref<-src=="ref";w<-if(isref)which(z$market==m)else which(z$market[bids]==m);wi<-if(isref)w else bids[w];vv<-if(isref)ref[w,i,,]else sys[w,i,,src,];ss<-st[wi,i,];ph<-if(isref)points else sp
  for(t in targets){v<-vv[,,if(grepl("share",t))"Wshare"else t];if(grepl("share",t))v[!ss[,if(t=="weak_share")"weak"else"strict"],]<-NA
    a<-aa[aidx[[paste(g$regime[i],if(isref)"reference_anchor"else"systematic_anchor",if(isref)"p16"else src,m,t,sep="|")]],]
    if(all(is.na(v))){ck(nrow(a)==0,"undefined anchor");next}
    ck(nrow(a)==1&&near(a$anchor_score,min(v,na.rm=TRUE))&&near(a$anchor_score,v[match(a$world,wi),match(a$point,ph)]),"attaining anchor minimum")
  }
}
cat("Anchor and common-bank checks passed\n")
pmeta<-expand.grid(world=bids,regime=g$regime,point=sp,stringsAsFactors=FALSE);pmeta$id<-key(transform(pmeta,p="P"),c("p","regime","world","point"));pmeta$market<-z$market[pmeta$world];pmeta$init_W<-1/3;pmeta$weak<-rep(as.vector(st[bids,,"weak"]),3);pmeta$strict<-rep(as.vector(st[bids,,"strict"]),3)
sv<-array(sys,c(nrow(pmeta),16,5),dimnames=list(NULL,pn,met))
domains<-c("systematic",unique(b$domain));roll<-r("policy_robustness.csv");fals<-r("falsification.csv");rk<-key(roll,c("domain","market","subset","policy"))
ck(!anyDuplicated(rk)&&all(roll$interpretation==mark)&&all(fals$interpretation==mark),"unique marked summaries")
# Independently verify all summary rows and attaining witnesses.
for(domain in domains){
  bm<-b$domain==domain;mm<-if(domain=="systematic")pmeta else b[bm,];v<-if(domain=="systematic")sv else bv[bm,,,drop=FALSE]
  best<-lapply(objs,function(o)do.call(pmax,as.data.frame(v[,,o])));names(best)<-objs
  for(m in c("ALL_SPECIALTIES_WORST",ms))for(sub in c("all","weak","strict")){
    i<-which((m=="ALL_SPECIALTIES_WORST"|mm$market==m)&(if(sub=="all")TRUE else mm[[sub]]));rr<-roll[match(paste(domain,m,sub,pn,sep="|"),rk),]
    if(!length(i)){ck(all(is.na(rr$policy)),"empty subset no summary");next}
    ck(all(rr$scenarios==length(i))&&all(rr$empty==colSums(is.na(v[i,,"Wshare"])))&&all(rr$W_displaced==colSums(v[i,,"Wshare"]<.1-1e-8,na.rm=TRUE)),"robust counts")
    for(k in seq_along(pn)){h<-v[i,k,"Wshare"];ck(near(rr$W_share_lo[k],if(all(is.na(h)))NA_real_ else min(h,na.rm=TRUE))&&near(rr$W_share_hi[k],if(all(is.na(h)))NA_real_ else max(h,na.rm=TRUE)),"share hull")
      for(o in objs){x<-v[i,k,o];reg<-best[[o]][i]-x;mn<-paste0("min_",o);rg<-paste0("regret_",o);j<-match(rr[[paste0(mn,"_id")]][k],mm$id);h<-match(rr[[paste0(rg,"_id")]][k],mm$id);q<-match(rr[[paste0(rg,"_best_policy")]][k],pn)
        ck(near(rr[[mn]][k],min(x))&&near(rr[[rg]][k],max(reg))&&j%in%i&&h%in%i&&near(v[j,k,o],min(x))&&near(v[h,q,o]-v[h,k,o],max(reg))&&near(v[h,q,o],best[[o]][h]),"matched regret and attaining witnesses")}
    }
  }
  cat("Robust summaries verified:",domain,"\n")
}
for(i in which(roll$domain=="combined_preservation")){rr<-roll[i,];a<-roll[roll$domain%in%setdiff(domains,"boundary")&roll$market==rr$market&roll$subset==rr$subset&roll$policy==rr$policy,];ck(all(vapply(c("scenarios","empty","W_displaced"),function(k)rr[[k]]==sum(a[[k]]),logical(1))),"combined counts")
  for(o in objs)for(f in c("min","regret")){k<-paste(f,o,sep="_");v<-if(f=="min")min(a[[k]])else max(a[[k]]);q<-which(near(a[[k]],v) | abs(a[[k]]-v)<=1e-8);ck(near(rr[[k]],v)&&rr[[paste0(k,"_id")]]%in%a[[paste0(k,"_id")]][q],"combined extrema")}
}
for(i in split(seq_len(nrow(roll)),key(roll,c("domain","market","subset")))){x<-as.matrix(roll[i,paste0("regret_",objs)]);ck(nrow(x)==16&&all(vapply(seq_along(objs),function(j)all(roll[[paste0("minimax_",objs[j])]][i]==(x[,j]<=min(x[,j])+1e-8)),logical(1))),"minimax")
  p<-sapply(seq_len(nrow(x)),function(j)!any(rowSums(sweep(x,2,x[j,],"-")<=1e-8)==3&rowSums(sweep(x,2,x[j,],"-")< -1e-8)>0));ck(all(p==roll$pareto[i]),"regret Pareto")}
# Reconstruct falsification counts and maxima with independently matched policy pairs.
fcalc<-function(mm,v,paired=TRUE){nr<-nrow(mm);np<-dim(v)[2];w<-v[,,"Wshare"];empty<-is.na(w);ini<-matrix(rep(mm$init_W,np),nr,np);a<-matrix(rep(mm$weak,np),nr,np)&ini>=.1-1e-8;s<-matrix(rep(mm$strict,np),nr,np)&ini>=.1-1e-8
  q<-list(ifelse(a&!empty,.1-w,NA),ifelse(s&!empty,.1-w,NA),ifelse(s&!empty,ini-w,NA),ifelse(s,as.numeric(empty),NA))
  if(paired)for(spec in list(c("visibility","paid","organic","served"),c("entry","responsive","closed","Wserved"),c("lag","1","3","Wcap"),c("capital","3e+05","1e+05","Wcap"))){ax<-setdiff(c("visibility","entry","lag","capital"),spec[1]);hi<-which(as.character(pol[[spec[1]]])==spec[2]);lo<-which(as.character(pol[[spec[1]]])==spec[3]);lo<-lo[match(key(pol[hi,],ax),key(pol[lo,],ax))];stopifnot(length(hi)==8,!anyNA(lo));q[[length(q)+1]]<-v[,lo,spec[4]]-v[,hi,spec[4]]}
  t(vapply(q,function(x)c(eligible=sum(is.finite(x)),counterexamples=sum(x>1e-8,na.rm=TRUE),largest_violation=if(all(is.na(x)))NA_real_ else max(0,x,na.rm=TRUE)),numeric(3)))}
fcheck<-function(domain,x){a<-fals[fals$domain==domain,];a<-a[match(paste0("F",seq_len(nrow(x))),a$target),];ck(near(as.matrix(a[c("eligible","counterexamples","largest_violation")]),x)&&all(a$status==ifelse(x[,2]>0,"COUNTEREXAMPLE_FOUND",ifelse(x[,1]>0,"NOT_FALSIFIED_IN_FINITE_SEARCH","NO_ELIGIBLE_TESTED_SCENARIO"))),"falsification counts, extrema, and status")}
res<-lapply(seq_len(99),function(j){v<-array(ref[,j,,],c(6360*10,1,5),dimnames=list(NULL,"p16",met));mm<-data.frame(init_W=1/3,weak=rep(st[,j,1],10),strict=rep(st[,j,2],10));fcalc(mm,v,FALSE)})
x<-Reduce("+",lapply(res,function(a)a[,1:2]));mx<-sapply(1:4,function(i){v<-sapply(res,function(a)a[i,3]);if(all(is.na(v)))NA_real_ else max(v,na.rm=TRUE)});fcheck("reference_scan",cbind(x,mx))
for(dom in domains){i<-b$domain==dom;fcheck(dom,if(dom=="systematic")fcalc(pmeta,sv)else fcalc(b[i,],bv[i,,,drop=FALSE]))}
# Independent exact metric lookup for selected witnesses and case identity.
lookup<-function(id,p){if(startsWith(id,"B"))return(bv[match(id,b$id),p,]);t<-strsplit(id,"|",fixed=TRUE)[[1]];j<-match(as.integer(t[2]),g$regime);w<-as.integer(t[3]);if(t[1]=="R"){stopifnot(p=="p16");ref[w,j,t[4],]}else sys[match(w,bids),j,t[4],p,]}
for(i in which(fals$status=="COUNTEREXAMPLE_FOUND")){a<-fals[i,];v<-lookup(a$scenario,a$policy);t<-as.integer(substring(a$target,2));if(t<=4){val<-if(t==4)as.numeric(is.na(v["Wshare"]))else v["Wshare"];other<-if(t<3).1 else if(t==4)0 else if(startsWith(a$scenario,"B"))b$init_W[match(a$scenario,b$id)]else 1/3;diff<-if(t==4)val-other else other-val}else{m<-c("served","Wserved","Wcap","Wcap")[t-4];val<-v[m];other<-lookup(a$scenario,a$comparison_policy)[m];diff<-other-val};ck(near(val,a$value)&&near(other,a$comparison_value)&&near(diff,a$largest_violation),"attaining falsification witness")}
w<-r("witness_metrics.csv");for(i in seq_len(nrow(w)))ck(near(unlist(w[i,met]),lookup(w$id[i],w$policy[i])),"trace metric correspondence")
cat("Falsification and witnesses verified\n")
# Alternative balanced marginal group-sums (mixed radix), rather than production tensor permutation.
sens<-r("sensitivity.csv");ds<-c(3,2,2,2,2,2,2,2,3,4,2,3,2,2,2,2);fc<-c(paste0("M5_",c("missing","salary_scale","demand","payment","evidence","activity")),paste0("M6_",axes),"joint_point",paste0("M7_",c("visibility","entry","lag","capital")))
sk<-key(sens,c("market","metric","factor"));ck(nrow(sens)==960&&!anyDuplicated(sk)&&all(sens$interpretation==mark),"sensitivity coverage")
for(m in ms){wi<-which(z$market[bids]==m&z$scope[bids]=="main");wi<-wi[order(z$cell[bids[wi]])];vv<-matrix(sys[wi,1:96,,,],ncol=5);vv<-cbind(vv,as.numeric(is.na(vv[,4])));valid<-colSums(!is.finite(vv))==0;vv[,!valid]<-0;meanv<-colMeans(vv);var<-colMeans(sweep(vv,2,meanv,"-")^2);var[vapply(1:6,function(j)diff(range(vv[,j]))<=1e-12*max(1,max(abs(vv[,j]))),logical(1))]<-0;var[!valid]<-NA
  ix<-seq_len(nrow(vv))-1L;stride<-1L
  for(j in seq_along(ds)){lev<-ds[j];one<-(ix%/%stride)%%lev;other<-(ix%/%(stride*lev))*stride+ix%%stride
    between<-function(k){q<-rowsum(vv,k,reorder=TRUE);colMeans(sweep(q/(nrow(vv)/nrow(q)),2,meanv,"-")^2)}
    f<-between(one)/var;t<-1-between(other)/var;f[is.na(var)|var==0]<-NA;t[is.na(var)|var==0]<-NA
    a<-sens[match(paste(m,c(met,"empty"),fc[j],sep="|"),sk),];ck(all(a$cells==nrow(vv))&&near(a$design_variance,var)&&near(a$first_order,f)&&near(a$total_order,t)&&all(a$status==ifelse(!valid,"undefined_empty_share",ifelse(var==0,"undefined_constant","finite_design_not_probability"))),"independent mixed-radix sensitivity");stride<-stride*lev}
}
ck(all(r("identification_status.csv")$status=="NOT_IDENTIFIED"),"identification boundary")
cat("PASS:",n,"independent M8 output checks across full arrays, anchors, bank, robust summaries, falsification, and sensitivity\n")
