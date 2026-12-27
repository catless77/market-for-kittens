# Independent array, design, financial, sensitivity, policy and trace correspondence verifier.
# Does not source production code.
args<-commandArgs(TRUE);out<-if(length(args))args[1]else"results-m10";m5<-if(length(args)>1)args[2]else"results-m5"
rd<-function(n)read.csv(file.path(out,paste0(n,".csv")),stringsAsFactors=FALSE,check.names=FALSE,na.strings=c("","NA"))
src<-function(n)read.csv(n,stringsAsFactors=FALSE,check.names=FALSE,na.strings=c("","NA"))
n<-0L;ck<-function(x,msg){if(!isTRUE(x))stop("FAIL independent M10: ",msg,call.=FALSE);n<<-n+1L}
eq<-function(a,b,msg,tol=2e-8){a<-as.numeric(a);b<-as.numeric(b);ck(length(a)==length(b)&&identical(is.na(a),is.na(b))&&all(abs(a-b)<=tol*pmax(1,abs(a),abs(b)),na.rm=TRUE),msg)}
key<-function(d,k=names(d))do.call(paste,c(unname(d[k]),sep="|"))
w<-rd("worlds");d<-rd("scenarios");ct<-rd("contexts");p<-rd("parameters");x<-readRDS(file.path(out,"trajectories.rds"));e<-rd("effects");q<-rd("equilibria");receipt<-rd("m5_input_receipt")
paths<-file.path(m5,receipt$file);ck(all(file.exists(paths))&&all(file.info(paths)$size==receipt$bytes)&&identical(unname(tools::md5sum(paths)),receipt$md5),"actual M5 input receipts")
for(k in c("factors","policies","constants","stress"))ck(identical(rd(paste0("m10-",k)),src(paste0("config/m10-",k,".csv"))),"source snapshot")
ck(identical(rd("m10-evidence"),src("data/m10-evidence.csv")),"evidence snapshot")
for(k in c("factorial","stress"))ck(identical(rd(paste0("m5_",k,"_grid")),src(file.path(m5,paste0(k,"_grid.csv")))),"grid snapshots")
raw<-rbind(transform(src(file.path(m5,"factorial_raw.csv")),scope="main"),transform(src(file.path(m5,"stress_raw.csv")),scope="stress"))
r<-raw[match(key(w,c("scope","cell","market","seed")),key(raw,c("scope","cell","market","seed"))),]
ck(nrow(w)==6360&&!anyNA(r$cell)&&!anyDuplicated(key(w,c("scope","cell","market","seed")))&&identical(w$world,seq_len(nrow(w))),"exact M5 world identity")
g<-rbind(rd("m5_factorial_grid"),rd("m5_stress_grid")[names(rd("m5_factorial_grid"))]);gg<-g[match(w$cell,g$cell),]
eq(w$salary,w$anchor*gg$salary_scale,"salary scaling");eq(w$anchor,r$anchor,"salary anchor");eq(w$enrolled,r$enrolled,"enrolment");eq(w$complete,r$completed/r$enrolled,"completion")
eq(w$vac,24*r$monthly_offer_cap/r$enrolled,"capacity");eq(w$due,ifelse(r$placed>0,r$assessed_post/r$placed,NA),"conditional post exposure")
eq(w$q,ifelse(r$assessed_post>0,r$collected_post/r$assessed_post,0),"collection ratio");eq(w$F,(r$upfront+r$recurring)/r$enrolled,"fixed receipts");eq(w$D,r$delivery/r$enrolled,"delivery");eq(w$royalty,r$royalty_cash/r$gross,"royalty")
f<-rd("m10-factors");pol<-rd("m10-policies");streg<-rd("m10-stress");con<-setNames(rd("m10-constants")$value,rd("m10-constants")$parameter)
axes<-unique(f$factor);lv<-lapply(axes,function(k)unique(f$level[f$factor==k]));names(lv)<-axes;comb<-expand.grid(c(lv,list(policy=pol$policy)),KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE)
ck(identical(key(ct[ct$design=="core",],c(axes,"policy")),key(comb))&&identical(ct$context_id,seq_len(nrow(ct))),"factorial context identity")
base<-c(peer="strong",pressure="strong",participation="adaptive",facilitation="universal",integrity="high",quality="equal",outside="moderate")
ck(all(vapply(names(base),function(k)all(ct[[k]][ct$design!="core"]==base[[k]]),logical(1)))&&identical(ct$context[ct$design=="stress"],unique(streg$context))&&identical(ct$policy[ct$design=="sweep"],c("adaptive","skills")),"noncore context register")
# Independently reconstruct parameters from frozen prior profiles and explicit M10 overrides.
old<-src("config/m9-levels.csv");def<-src("config/m9-defaults.csv");def$level[def$factor=="credential"]<-"weighted";def$level[def$factor=="verification"]<-"none";def$level[def$factor=="assessment"]<-"weak"
base9<-old[old$level==def$level[match(old$factor,def$factor)],]
want<-as.data.frame(matrix(rep(base9$value,each=nrow(ct)),nrow(ct),dimnames=list(NULL,base9$parameter)))
for(k in axes){v<-f[f$factor==k,];for(param in unique(v$parameter)){z<-v[v$parameter==param,];want[[param]]<-z$value[match(ct[[k]],z$level)]}}
want$a_rate<-con[["a_rate"]];want$policy_rate<-con[["policy_rate"]]
for(k in setdiff(names(pol),c("policy","meaning")))want[[k]]<-pol[[k]][match(ct$policy,pol$policy)]
want$horizon<-ifelse(ct$design%in%c("stress","pulse"),con["stress_horizon"],con["horizon"]);want$pulse<-as.integer(ct$design=="pulse")
for(i in seq_len(nrow(streg)))if(streg$parameter[i]!="none")want[ct$design=="stress"&ct$context==streg$context[i],streg$parameter[i]]<-streg$value[i]
ck(setequal(names(want),names(p)),"parameter schema");eq(as.matrix(want[names(p)]),as.matrix(p),"all parameters")
expected<-do.call(rbind,lapply(c("core","sweep","stress","pulse"),function(s){ids<-if(s=="sweep")w$world else w$world[w$seed==270501&w$cell%in%if(s=="core")c(1,48,96)else c(1,48,96,101,103,109)];transform(expand.grid(world=ids,context_id=ct$context_id[ct$design==s],KEEP.OUT.ATTRS=FALSE),design=s)}))
ck(identical(key(expected),key(d,names(expected)))&&identical(d$scenario,seq_len(nrow(d)))&&identical(d$market,w$market[d$world]),"complete world/context coverage")
sides<-c("actual_low","actual_high","truth_low","truth_high");N<-nrow(d);pp<-p[d$context_id,];ww<-w[d$world,]
ck(identical(dim(x$end),c(N,4L,6L))&&identical(dim(x$late)[1:2],c(N,4L))&&identical(dimnames(x$end)[[2]],sides)&&all(vapply(x,function(z)all(is.finite(z)),logical(1))),"array domains")
for(k in 1:4){
  z<-x$start[,k,];eq(z[,"a"],rep(if(k%%2==0)con["a_high"]else con["a_low"],N),"initial propensity");eq(z[,"o"],rep(con["o_init"],N),"initial participation");eq(z[,"trust"],rep(con["trust_init"],N),"initial trust");eq(z[,"audit"],pp$audit_floor,"initial audit");eq(z[,"test"],pp$test_floor,"initial test");eq(z[,"vacancy"],ww$vac*pp$vac_scale,"initial vacancy")
  z<-x$end[,k,];ck(all(z[,1:5]>=-1e-8&z[,1:5]<=1+1e-8)&&all(z[,6]>=0)&&all(x$drift[,k]>=0),"terminal domain")
  for(arr in c("late","mean")){
    y<-x[[arr]][,k,];v<-function(n)y[,n]
    eq(v("applicants"),v("outside_pool")+v("mentored_pool"),"applicant conservation")
    eq(v("hires"),v("outside_hires")+v("mentored_hires"),"hire conservation");eq(v("retained"),v("outside_retained")+v("mentored_retained"),"retained conservation")
    eq(v("hires"),v("retained")+v("fail")+v("discovery_sep"),"separation conservation")
    ck(all(v("novice_retained")<=v("novice_hires")+1e-8&v("novice_hires")<=v("novice_pool")+1e-8&v("novice_pool")<=v("outside_pool")+1e-8&v("hires")<=v("passed")+1e-8&v("passed")<=v("interviewed")+1e-8&v("interviewed")<=v("screened")-v("flags")+1e-8&v("flags")<=v("verified")+1e-8&v("verified")<=v("screened")+1e-8),"physical nested mass constraints")
    ck(all(v("inflation")>=-1e-8&v("inflation")<=1+1e-8&v("false_applicants")<=v("declared_high")+1e-8&v("false_hires")<=v("mentored_hires")+1e-8),"claim constraints")
    eq(v("novice_access"),v("novice_retained")/(ww$complete*pp$out_ratio*(1-pp$exp_o)),"fixed potential access")
    eq(v("nonwage_cost"),v("review_cost")+v("audit_cost")+v("test_cost")+v("hire_cost")+v("separation_cost"),"employer cost")
    eq(v("employer_surplus"),v("product")-v("wages")-v("nonwage_cost"),"employer surplus")
    eq(v("mentor_contribution"),v("fixed_net")+v("post")-v("royalty")-v("delivery"),"mentor contribution")
    eq(v("royalty"),(v("fixed_net")+v("post"))*ww$royalty,"royalty");eq(v("mentee_cash"),v("wages")-v("outside_wages")-v("fixed_net")-v("post"),"mentee cash")
    eq(v("post"),(v("mentored_retained")+(v("mentored_hires")-v("mentored_retained"))*pp$post_fail)*ifelse(is.na(ww$due),0,ww$due/ww$salary)*ww$q,"post collection")
    eq(v("resource_balance"),v("product")-v("nonwage_cost")-v("delivery"),"partial resource ledger")
    eq(v("resource_balance"),v("employer_surplus")+v("mentee_cash")+v("outside_wages")+v("mentor_contribution")+v("royalty"),"transfer cancellation")
    if(k>2)ck(all(y[,c("false_applicants","false_hires","discovery_sep","inflation")]==0),"truth control")
    i<-ww$vac==0;ck(all(y[i,c("screened","verified","interviewed","hires","nonwage_cost","post")]==0),"inactive capacity")
  }
  i<-ww$vac==0;eq(x$end[i,k,],x$start[i,k,],"inactive state no movement")
}
i<-pp$fac==0;for(nm in c("end","late","mean"))for(k in 1:2)eq(x[[nm]][i,k,],x[[nm]][i,k+2,],"no support paired identity")
h<-x$late;actual<-h[,2,];truth<-h[,4,];low<-h[,1,]
calc<-cbind(a_end=x$end[,2,"a"],actual[,c("inflation","novice_access","novice_retained","employer_surplus","nonwage_cost","retained","mentor_contribution")],
 basin_gap=x$end[,2,"a"]-x$end[,1,"a"],inflation_gap=actual[,"inflation"]-low[,"inflation"],novice_loss=truth[,"novice_retained"]-actual[,"novice_retained"],employer_loss=truth[,"employer_surplus"]-actual[,"employer_surplus"],cost_excess=actual[,"nonwage_cost"]-truth[,"nonwage_cost"],resource_gain=actual[,"resource_balance"]-truth[,"resource_balance"])
eq(calc,as.matrix(e[colnames(calc)]),"all paired contrast rows");ck(identical(e$scenario,d$scenario),"effect identity")
stable<-x$drift<=con["tol"];active<-ww$vac>0;endo<-pp$a_rate>0;dist<-active&endo&stable[,1]&stable[,2]&abs(calc[,"basin_gap"])>=con["gap"]&abs(calc[,"inflation_gap"])>=.01
ck(identical(q$active_market,active)&&identical(q$endogenous_propensity,endo)&&identical(as.vector(as.matrix(q[c("stationary_low","stationary_high","stationary_truth_low","stationary_truth_high")])),as.vector(stable))&&identical(q$distinct,dist),"active stationary and distinct classifications")
eq(q$propensity_gap,calc[,"basin_gap"],"equilibrium propensity gap");eq(q$inflation_gap,calc[,"inflation_gap"],"equilibrium inflation gap")
# Full range/sign hulls and extremal source row IDs.
hulls<-rd("hulls");ck(nrow(hulls)==3388L&&!anyDuplicated(key(hulls,c("design","context","market","metric"))),"hull exact row count");ctx<-ct$context[d$context_id];ctx[d$design=="core"]<-ct$policy[d$context_id[d$design=="core"]]
for(j in seq_len(nrow(hulls))){v<-hulls[j,];i<-which(d$design==v$design&ctx==v$context&(v$market=="ALL_SPECIALTIES"|d$market==v$market));y<-calc[i,v$metric]
 eq(c(v$lo,v$hi,v$mean),c(min(y),max(y),mean(y)),"hull extremum and mean")
 ck(v$records==length(i)&&v$defined==length(i)&&v$negative==sum(y< -1e-9)&&v$positive==sum(y>1e-9)&&v$zero==sum(abs(y)<=1e-9)&&v$lo_id==i[which.min(y)]&&v$hi_id==i[which.max(y)]&&v$distinct==sum(dist[i])&&v$stationary_pairs==sum(active[i]&stable[i,1]&stable[i,2]),"hull counts and witnesses")
}
# Independent finite ANOVA using group means, rather than production rowsum tensor.
sens<-rd("sensitivity");ck(nrow(sens)==2070L&&!anyDuplicated(key(sens,c("design","context","market","metric","factor"))),"sensitivity exact row count");bkeys<-unique(sens[c("design","context","market")])
for(j in seq_len(nrow(bkeys))){b<-bkeys[j,];i<-which(d$market==b$market&d$design==b$design&(b$design=="core"|ctx==b$context))
 if(b$design=="core")lev<-data.frame(M5_cell=ww$cell[i],ct[d$context_id[i],c(axes,"policy")]) else{
  i<-i[ww$scope[i]=="main"];lev<-gg[match(ww$cell[i],gg$cell),c("missing","salary_scale","demand","payment","evidence","activity")];lev$seed<-ww$seed[i]
 }
 z<-sens[sens$design==b$design&sens$context==b$context&sens$market==b$market,];ck(nrow(lev)==prod(vapply(lev,function(x)length(unique(x)),integer(1)))&&!anyDuplicated(key(lev))&&nrow(z)==length(unique(z$metric))*ncol(lev),"balanced sensitivity coverage")
 for(k in seq_len(nrow(z))){r<-z[k,];y<-calc[i,r$metric];mu<-mean(y);va<-if(max(y)-min(y)<=1e-12*max(1,max(abs(y))))0 else mean((y-mu)^2)
  f<-mean((tapply(y,lev[[r$factor]],mean)-mu)^2);t<-mean((tapply(y,key(lev,setdiff(names(lev),r$factor)),mean)-mu)^2)
  eq(r$design_variance,va,"sensitivity variance");eq(c(r$first_order,r$total_order),if(va==0)c(NA,NA)else c(f/va,1-t/va),paste("independent sensitivity",r$design,r$context,r$market,r$metric,r$factor,"observed",r$first_order,r$total_order,"expected",if(va==0) NA else f/va,if(va==0) NA else 1-t/va,"variance",va),2e-6)
 }
}
ss<-rd("stress_pairs");baseid<-which(d$design=="stress"&ctx=="base");i<-which(d$design%in%c("stress","pulse"));b<-baseid[match(d$world[i],d$world[baseid])]
ck(identical(ss$scenario,i)&&identical(ss$base,b)&&identical(ss$context,ctx[i]),"stress pairing")
eq(as.matrix(ss[colnames(calc)]),calc[i,]-calc[b,],"stress/pulse contrasts")
pulse<-d$design[i]=="pulse"&active[i]&endo[i]&stable[i,2]&stable[b,2]&abs(calc[i,"a_end"]-calc[b,"a_end"])>=con["gap"]&abs(calc[i,"inflation"]-calc[b,"inflation"])>=.01
ck(identical(ss$persistent_pulse,pulse),"pulse persistence criterion")
reg<-rd("policy_regret");ck(nrow(reg)==165L&&!anyDuplicated(key(reg,c("design","market","objective","policy"))),"policy exact row count")
for(des in c("core","sweep")){
 i<-which(d$design==des);ps<-ct$policy[d$context_id[i]];keys<-key(data.frame(world=d$world[i],ct[d$context_id[i],axes]));pset<-unique(ps)
 j<-sapply(pset,function(z){j<-which(ps==z);i[j[match(unique(keys),keys[j])]]});colnames(j)<-pset
 for(m in unique(reg$market))for(o in unique(reg$objective)){
  ids<-if(m=="ALL_SPECIALTIES")j else j[d$market[j[,1]]==m,,drop=FALSE];perf<-matrix(calc[ids,o],nrow(ids));best<-apply(perf,1,max)
  for(k in seq_along(pset)){r<-reg[reg$design==des&reg$market==m&reg$objective==o&reg$policy==pset[k],];loss<-best-perf[,k]
   ck(nrow(r)==1&&r$records==nrow(ids)&&r$witness==ids[which.max(loss),k],"regret coverage witness");eq(c(r$max_regret,r$minimum),c(max(loss),min(perf[,k])),"matched policy regret")
  }
 }
}
tr<-rd("trace");diag<-rd("local_diagnostics");ids<-unique(tr$scenario)
ck(all(c(1L,which(d$design=="pulse")[1],which(ww$vac==0)[1],which(d$design=="stress"&ctx=="no_support")[1])%in%ids)&&all(table(tr$scenario,tr$side)>0),"prespecified traces")
i<-which(d$design=="sweep"&ctx=="baseline_adaptive")
sel<-c(1L,i[1],which(d$design=="stress"&ctx=="no_support")[1],which(d$design=="pulse")[1],which(ww$vac==0)[1],
 i[which.max(calc[i,"novice_loss"])],i[which.min(calc[i,"novice_loss"])],i[which.max(calc[i,"employer_loss"])],i[which.min(calc[i,"employer_loss"])],which.max(abs(calc[,"basin_gap"])),which.max(abs(calc[,"inflation_gap"])),which.max(calc[,"cost_excess"]))
if(any(dist)){j<-which(dist);sel<-c(sel,j[1],j[which.max(abs(calc[j,"inflation_gap"]))])}
if(any(pulse))sel<-c(sel,ss$scenario[which(pulse)[1]],ss$base[which(pulse)[1]])
ck(identical(ids,sort(unique(sel[!is.na(sel)]))),"exact selected trace witnesses")
if(any(dist))ck(any(dist[ids]),"active distinct witness")
for(id in ids)for(k in 1:4){
 v<-tr[tr$scenario==id&tr$side==sides[k],];ck(identical(v$wave,seq_len(pp$horizon[id])),"complete trace horizon")
 st<-dimnames(x$start)[[3]];mt<-dimnames(x$late)[[3]];nx<-paste0("next_",st)
 eq(as.matrix(v[1,st]),x$start[id,k,],"trace initial");eq(as.matrix(tail(v,1)[nx]),x$end[id,k,],"trace terminal")
 eq(as.matrix(v[-1,st]),as.matrix(v[-nrow(v),nx]),"trace state continuity")
 eq(colMeans(v[mt]),x$mean[id,k,],"full mean correspondence");eq(colMeans(tail(v[mt],con["window"])),x$late[id,k,],"late mean correspondence")
 dr<-abs(as.matrix(v[nx])-as.matrix(v[st]));dr[,6]<-dr[,6]/max(1,ww$vac[id]*pp$vac_scale[id]);eq(max(tail(dr,con["window"])),x$drift[id,k],"late drift correspondence")
 if(ww$vac[id]>0){r<-diag[diag$scenario==id&diag$side==sides[k],];ck(nrow(r)==1&&is.finite(r$spectral_radius)&&r$spectral_radius>=0&&r$stationary==stable[id,k]&&r$residual>=0,"local diagnostic domain")}
}
cat("PASS:",n,"independent M10 full-bank, sensitivity, policy, and trace correspondence checks\n")
