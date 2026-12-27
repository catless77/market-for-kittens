# Independent aggregate verifier. Does not source production code.
args<-commandArgs(TRUE);out<-if(length(args))args[1]else"results-m9";m5<-if(length(args)>1)args[2]else"results-m5"
r<-function(n,dir=out)read.csv(file.path(dir,n),stringsAsFactors=FALSE,check.names=FALSE,na.strings=c("","NA"))
n<-0L;ck<-function(x,msg){if(!isTRUE(x))stop("FAIL M9 OUTPUT: ",msg,call.=FALSE);n<<-n+1L}
near<-function(a,b,tol=1e-8){a<-as.numeric(a);b<-as.numeric(b);if(length(a)!=length(b)||any(xor(is.na(a),is.na(b))))return(FALSE);i<-!is.na(a);all(abs(a[i]-b[i])<=tol*pmax(1,abs(a[i]),abs(b[i])))}
key<-function(d,k)do.call(paste,c(unname(as.list(d[k])),sep="|"))
mark<-"CONDITIONAL_SYNTHETIC_RELATIONAL_MODEL_NOT_EMPIRICAL_OR_CAUSAL";eps<-1e-9;cl<-c("W","G","X","B")
rec<-r("m5_input_receipt.csv");path<-file.path(m5,rec$file);ck(all(file.info(path)$size==rec$bytes)&&identical(unname(tools::md5sum(path)),rec$md5),"actual M5 input receipts")
for(f in c(paste0("m9-",c("levels","defaults","constants","panels","contexts","selection"),".csv"),"m9-evidence.csv"))ck(identical(unname(tools::md5sum(file.path(out,f))),unname(tools::md5sum(file.path(if(f=="m9-evidence.csv")"data"else"config",f)))),"frozen source snapshot")
world<-r("worlds.csv");main<-r("m5_factorial_grid.csv");stress<-r("m5_stress_grid.csv");grid<-rbind(main,stress[names(main)])
raw<-rbind(transform(r("factorial_raw.csv",m5),scope="main"),transform(r("stress_raw.csv",m5),scope="stress"));raw<-raw[match(key(world,c("scope","cell","market","seed")),key(raw,c("scope","cell","market","seed"))),]
g<-grid[match(raw$cell,grid$cell),];ck(nrow(world)==6360&&identical(world$world,seq_len(6360))&&!anyNA(raw$market)&&!anyDuplicated(key(world,c("scope","cell","market","seed"))),"complete M5 world identities")
expected<-data.frame(enrolled=raw$enrolled,royalty=g$royalty,F=(raw$upfront+raw$recurring)/raw$enrolled,A=raw$assessed_post/raw$enrolled,D=raw$delivery/raw$enrolled,V=raw$gross/raw$enrolled,q0=ifelse(raw$assessed_post>0,(raw$collected_post/raw$enrolled)/(raw$assessed_post/raw$enrolled),NA_real_),completed=raw$completed,placed=raw$placed,monthly_offer_cap=raw$monthly_offer_cap,anchor=raw$anchor,salary_scale=g$salary_scale,salary=raw$anchor*g$salary_scale,complete=raw$completed/raw$enrolled,vac=24*raw$monthly_offer_cap/raw$enrolled,due=ifelse(raw$placed>0,raw$assessed_post/raw$placed,NA_real_),q=ifelse(raw$assessed_post>0,raw$collected_post/raw$assessed_post,0))
for(k in names(expected))ck(near(world[[k]],expected[[k]]),"independent raw exposure bridge")
ctx<-r("contexts.csv");param<-r("context_parameters.csv");lv<-r("m9-levels.csv");def<-r("m9-defaults.csv");pa<-r("m9-panels.csv");cx<-r("m9-contexts.csv");sel<-r("m9-selection.csv")
ck(nrow(ctx)==4651&&identical(ctx$context_id,seq_len(nrow(ctx)))&&identical(ctx$context_id,param$context_id)&&!anyDuplicated(ctx$context),"exact context identities")
for(f in def$factor){a<-lv[lv$factor==f,];for(k in unique(a$parameter)){b<-a[a$parameter==k,];ck(near(param[[k]],b$value[match(ctx[[f]],b$level)]),"independent parameter mapping")}}
for(des in c("core","response")){pp<-pa[pa$panel==des,];ls<-setNames(strsplit(pp$levels,"|",fixed=TRUE),pp$factor);z<-ctx[ctx$design==des,];ex<-expand.grid(ls,KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE);ck(identical(key(z,pp$factor),key(ex,pp$factor)),"exact factorial order");for(k in setdiff(def$factor,pp$factor))ck(all(z[[k]]==def$level[def$factor==k]),"panel default")}
for(i in seq_len(nrow(cx))){z<-ctx[ctx$context==cx$context[i],];v<-setNames(def$level,def$factor);if(!is.na(cx$overrides[i]))for(x in strsplit(cx$overrides[i],"|",fixed=TRUE)[[1]]){s<-strsplit(x,"=",fixed=TRUE)[[1]];v[s[1]]<-s[2]};ck(nrow(z)==1&&z$design==cx$design[i]&&identical(unname(unlist(z[def$factor])),unname(v)),"explicit structural design")}
d<-r("scenarios.csv");ck(nrow(d)==213720&&identical(d$scenario,seq_len(nrow(d)))&&!anyDuplicated(key(d,c("world","context_id")))&&all(d$market==world$market[d$world])&&all(d$design==ctx$design[d$context_id]),"unique exact scenario mapping")
for(j in seq_len(nrow(ctx))){i<-which(d$context_id==j);k<-c("scope","cell","seed");want<-if(ctx$design[j]=="sweep")world$world else world$world[key(world,k)%in%key(sel[sel$design==if(ctx$design[j]=="stress")"stress"else"panel",],k)];ck(identical(d$world[i],want),"complete context world coverage")}
o<-readRDS(file.path(out,"paired_metrics.rds"));a<-o$actual;b<-o$truth;ca<-o$class_actual;cb<-o$class_truth;e<-o$effects;N<-nrow(d);w<-world[d$world,];p<-param[d$context_id,]
ck(identical(dim(a),dim(b))&&nrow(a)==N&&ncol(a)==51&&identical(dim(ca),c(N,4L,17L))&&identical(dim(ca),dim(cb))&&identical(dim(e),c(N,20L))&&all(is.finite(a))&&all(is.finite(b))&&all(is.finite(ca))&&all(is.finite(cb))&&all(is.finite(e)),"complete finite metric arrays")
share<-cbind(W=(1-p$fac)*p$c0,G=p$fac*p$c1,X=(1-p$fac)*(1-p$c0),B=p$fac*(1-p$c1));L<-cbind(p$lC1,p$lC1,p$lC0,p$lC0);Q<-cbind(p$qC1,p$qC1,p$qC0,p$qC0)
complete<-share*L*w$complete;known<-share*cbind(0,1,0,p$kB);adopt<-cbind(0,p$adopt,0,p$adopt*(p$kB+(1-p$kB)*.5));would<-complete*adopt
fixed<-share*w$F;hidden<-fixed*cbind(0,0,p$hidden,p$hidden);refund<-p$recover*(fixed*(1-L)+hidden);net<-fixed+hidden-refund;delivery<-share*w$D*L*(p$cost_base+Q*p$cost_gain)
# Independent direct identities for every row and class, not just selected trace cases.
for(side in c("actual","truth")){
  x<-o[[side]];q<-o[[paste0("class_",side)]]
  vv<-list(enrolled=share,complete=complete,known_support=known,would_false=would,hidden_charge=hidden,refund=refund,fixed_net=net,delivery=delivery)
  for(k in names(vv))ck(near(q[,,k],vv[[k]]),"full class composition and fee correspondence")
  ck(all(x[,"applicants"]>=-eps&x[,"screened"]<=x[,"applicants"]+eps&x[,"verified"]<=x[,"screened"]+eps&x[,"detected"]+x[,"false_flags"]<=x[,"verified"]+eps&x[,"interviewed"]<=x[,"screened"]-x[,"detected"]-x[,"false_flags"]+eps&x[,"passed"]<=x[,"interviewed"]+eps&x[,"hires"]<=x[,"passed"]+eps&x[,"hires"]<=x[,"vacancies"]+eps&x[,"interviewed"]<=p$interview_slots*x[,"vacancies"]+eps&x[,"retained"]<=x[,"hires"]+eps),"full aggregated physical domains")
  ck(all(x[,c("applicants","screened","verified","detected","false_flags","interviewed","passed","hires","retained","vacancies","performance_fail","discovery_sep","post_detected","low_skill_hires","false_claim_hires","outside_hires","mentored_hires","always_mentored_hires")]>=-eps)&&near(x[,"vacancies"],x[,"vacant"]+x[,"hires"])&&near(x[,"hires"],x[,"retained"]+x[,"performance_fail"]+x[,"discovery_sep"])&&all(x[,"vacancies"]>=p$vac_scale*w$vac-eps&x[,"vacancies"]<=p$vac_scale*w$vac+p$reopen*(x[,"performance_fail"]+x[,"discovery_sep"])+eps),"flow accounting and vacancy floor")
  ck(near(x[,"mentored_applicants"],rowSums(complete))&&near(x[,"outside_applicants"],w$complete*p$out_ratio)&&near(x[,"applicants"],rowSums(complete)+w$complete*p$out_ratio)&&near(x[,"known_support_enrolled"],rowSums(known))&&near(x[,"support_enrolled"],p$fac)&&near(x[,"would_false_applicants"],rowSums(would)),"fixed population and adoption")
  ck(near(x[,"hires"],x[,"outside_hires"]+x[,"mentored_hires"])&&near(x[,"retained"],x[,"outside_retained"]+x[,"mentored_retained"])&&all(x[,"outside_retained"]<=x[,"outside_hires"]+eps&x[,"always_mentored_retained"]<=x[,"always_mentored_hires"]+eps&x[,"always_mentored_hires"]<=x[,"mentored_hires"]+eps&x[,"always_mentored_hires"]<=x[,"mentored_applicants"]-x[,"would_false_applicants"]+eps),"fixed truthful groups")
  ck(all(q[,,"hires"]<=q[,,"complete"]+eps&q[,,"retained"]<=q[,,"hires"]+eps&q[,,"false_hires"]<=q[,,"hires"]+eps)&&near(rowSums(q[,,"hires"]),x[,"mentored_hires"])&&near(rowSums(q[,,"retained"]),x[,"mentored_retained"])&&near(rowSums(q[,,"false_hires"]),x[,"false_claim_hires"]),"class physical ledger")
  due<-ifelse(is.na(w$due),0,w$due);ck(all(rowSums(q[is.na(w$due),,"hires",drop=FALSE])==0)&&near(q[,,"post_assessed"],q[,,"hires"]*due)&&near(q[,,"post_collected"],due*w$q*(q[,,"retained"]+(q[,,"hires"]-q[,,"retained"])*p$post_fail)),"full contingent cash reconstruction")
  rev<-q[,,"fixed_net"]+q[,,"post_collected"];roy<-rev*w$royalty;ck(near(q[,,"royalty"],roy)&&near(q[,,"contribution"],rev-roy-q[,,"delivery"])&&near(q[,,"learner_cash"],q[,,"wages"]-rev),"full class commercial ledger")
  map<-c(mentored_wages="wages",fixed_net="fixed_net",refund="refund",post_assessed="post_assessed",post_collected="post_collected",delivery="delivery",platform_royalty="royalty",mentor_contribution="contribution",mentee_cash="learner_cash")
  for(k in names(map))ck(near(x[,k],rowSums(q[,,map[k]])),"full class-to-market financial ledger")
  ck(near(x[,"screen_cost"],x[,"screened"]*w$salary*p$screen_c)&&near(x[,"verification_cost"],x[,"verified"]*w$salary*p$verify_c)&&near(x[,"assessment_cost"],x[,"interviewed"]*w$salary*p$test_c)&&near(x[,"onboarding_cost"],x[,"hires"]*w$salary*p$hire_c)&&near(x[,"separation_cost"],(x[,"performance_fail"]+x[,"discovery_sep"])*w$salary*p$separate_c),"full employer cost components")
  ck(near(x[,"nonwage_cost"],rowSums(x[,c("screen_cost","verification_cost","assessment_cost","onboarding_cost","separation_cost")]))&&near(x[,"wages"],x[,"outside_wages"]+x[,"mentored_wages"])&&near(x[,"wages"],w$salary*(x[,"retained"]*p$tenure_ret+(x[,"hires"]-x[,"retained"])*p$tenure_sep))&&all(x[,"productivity"]>=x[,"wages"]*p$prod_lo-eps&x[,"productivity"]<=x[,"wages"]*p$prod_hi+1e-7),"aggregate wage and output bounds")
  ck(near(x[,"employer_surplus"],x[,"productivity"]-x[,"wages"]-x[,"nonwage_cost"])&&near(x[,"resource_balance"],x[,"productivity"]-x[,"nonwage_cost"]-x[,"delivery"])&&near(x[,"resource_balance"],rowSums(x[,c("employer_surplus","mentee_cash","outside_wages","mentor_contribution","platform_royalty")])),"independent partial-resource and transfer identity")
  ck(all(x[w$vac==0,c("screened","verified","interviewed","hires","retained","nonwage_cost","post_assessed","post_collected")]==0)&&all(x[w$vac==0,"trust_final"]==.8),"no vacancies no employer process")
  ck(all(x[,"trust_initial"]==.8&x[,"trust_final"]>=0&x[,"trust_final"]<=1+eps)&&all(x[p$learn==0|p$verify==0,"trust_final"]==.8),"learning domain and no observation boundary")
  if(side=="truth")ck(all(x[,c("false_applicants","detected","false_claim_hires","discovery_sep","post_detected")]==0),"suppressed false claims")else ck(near(x[,"false_applicants"],rowSums(would))&&all(x[,"false_claim_hires"]<=x[,"false_applicants"]+eps),"actual false adoption bounds")
}
fix<-c("applicants","mentored_applicants","outside_applicants","support_enrolled","known_support_enrolled","would_false_applicants","fixed_net","refund","delivery")
ck(near(a[,fix],b[,fix])&&near(a[a[,"would_false_applicants"]==0,],b[a[,"would_false_applicants"]==0,])&&near(ca[a[,"would_false_applicants"]==0,,],cb[a[,"would_false_applicants"]==0,,]),"paired exact cohort and no-fabrication identity")
delta<-a-b
ee<-cbind(hire_change=delta[,"hires"],retained_change=delta[,"retained"],low_skill_hire_change=delta[,"low_skill_hires"],false_claim_hires=a[,"false_claim_hires"],outside_hire_loss=-delta[,"outside_hires"],outside_retained_loss=-delta[,"outside_retained"],always_mentored_hire_loss=-delta[,"always_mentored_hires"],always_mentored_retained_loss=-delta[,"always_mentored_retained"],mentored_hire_gain=delta[,"mentored_hires"],mentored_retained_gain=delta[,"mentored_retained"],employer_nonwage_cost_excess=delta[,"nonwage_cost"]/w$salary,employer_surplus_loss=-delta[,"employer_surplus"]/w$salary,outside_wage_loss=-delta[,"outside_wages"]/w$salary,mentee_cash_gain=delta[,"mentee_cash"]/w$salary,mentor_contribution_gain=delta[,"mentor_contribution"]/w$salary,platform_royalty_gain=delta[,"platform_royalty"]/w$salary,resource_balance_gain=delta[,"resource_balance"]/w$salary,false_flags_change=delta[,"false_flags"],vacancy_change=delta[,"vacancies"],trust_change=delta[,"trust_final"])
ck(identical(colnames(ee),colnames(e))&&near(ee,e),"every matched signed effect")
rm(delta,ee);gc()
cat("Independent full physical, class, employer, and paired ledgers passed\n")
# Summaries: independently validate each value and attaining ID against full arrays.
hull<-r("effect_hulls.csv");type<-r("type_contrasts.csv");st<-r("stress_pairs.csv");sens<-r("sensitivity.csv");pol<-r("policy_robustness.csv");ms<-sort(unique(d$market),method="radix")
for(z in list(hull,type,st,sens,pol))ck(all(z$interpretation==mark),"interpretation markers")
identify<-function(x,ids,h){
  good<-is.finite(x);v<-x[good];ck(h$records==length(x)&&h$defined==length(v)&&h$negative==sum(v< -eps)&&h$positive==sum(v>eps)&&h$zero==sum(abs(v)<=eps),"summary signed counts")
  if(!length(v))ck(all(is.na(unlist(h[c("lo","hi","mean","lo_id","hi_id")]))),"undefined empty contrast")
  else ck(near(h$lo,min(v))&&near(h$hi,max(v))&&near(h$mean,mean(v))&&h$lo_id%in%ids[good]&&h$hi_id%in%ids[good]&&near(x[match(h$lo_id,ids)],min(v))&&near(x[match(h$hi_id,ids)],max(v)),"summary extrema and attaining IDs")
}
cc<-ctx$context[d$context_id];cc[d$design%in%c("core","response")]<-"ALL_CONTEXTS";groups<-data.frame(design=d$design,context=cc,market=d$market)
ss<-unique(groups[c("design","context")]);hk<-key(hull,c("design","context","market","metric"));tk<-key(type,c("design","context","market","side","pair","metric"))
ck(nrow(hull)==9900&&!anyDuplicated(hk)&&nrow(type)==5400&&!anyDuplicated(tk),"summary coverage")
for(j in seq_len(nrow(ss))){
  h<-ss[j,];base<-which(d$design==h$design&cc==h$context)
  for(m in c(ms,"ALL_SPECIALTIES_RANGE")){
    i<-if(m=="ALL_SPECIALTIES_RANGE")base else base[d$market[base]==m]
    for(k in colnames(e)){rr<-hull[match(paste(h$design,h$context,m,k,sep="|"),hk),];identify(e[i,k],d$scenario[i],rr)}
    if(m=="ALL_SPECIALTIES_RANGE")next
    for(side in c("actual","truth"))for(pair in c("B-G","X-W")){
      p0<-strsplit(pair,"-",fixed=TRUE)[[1]];q<-o[[paste0("class_",side)]];x<-q[i,p0[1],"enrolled"];y<-q[i,p0[2],"enrolled"];ok<-x>0&y>0
      for(k in c("contribution","retained","complete")){z<-rep(NA_real_,length(i));z[ok]<-(q[i[ok],p0[1],k]/x[ok]-q[i[ok],p0[2],k]/y[ok]);if(k=="contribution")z<-z/w$salary[i];rr<-type[match(paste(h$design,h$context,m,side,pair,k,sep="|"),tk),];identify(z,d$scenario[i],rr)}
    }
  }
}
sk<-key(st,c("context","market","metric"));ck(nrow(st)==2970&&!anyDuplicated(sk),"stress coverage")
for(co in unique(st$context))for(m in ms){i<-which(d$design=="stress"&cc==co&d$market==m);j<-which(d$design=="stress"&cc=="stress_base"&d$market==m);j<-j[match(d$world[i],d$world[j])];ck(!anyNA(j)&&identical(d$world[i],d$world[j]),"exact stress same-world pairing")
  for(k in unique(st$metric)){rr<-st[match(paste(co,m,k,sep="|"),sk),];identify(e[i,k]-e[j,k],d$scenario[i],rr)}}
cat("Independent finite hulls, type contrasts and stress comparisons passed\n")
# Independent tensor sensitivity: array marginals, not production group sums.
sk<-key(sens,c("design","context","market","metric","factor"));ck(nrow(sens)==8280&&!anyDuplicated(sk),"sensitivity key coverage")
sensmetrics<-unique(sens$metric)
sblock<-function(i,des,co,m,lev){
  dims<-lengths(lev);z<-expand.grid(lev,KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE)
  ck(nrow(z)==length(i),"factorial design size")
  for(metric in sensmetrics){x<-e[i,metric];ar<-array(x,dims);variance<-if(diff(range(x))<=1e-12*max(1,max(abs(x))))0 else sum((x-mean(x))^2)/length(x)
    for(j in seq_along(dims)){
      r0<-sens[match(paste(des,co,m,metric,names(lev)[j],sep="|"),sk),];f<-t<-NA_real_
      if(variance>0){z1<-matrix(aperm(ar,c(j,setdiff(seq_along(dims),j))),nrow=dims[j]);f<-mean((rowMeans(z1)-mean(x))^2)/variance;t<-1-mean((colMeans(z1)-mean(x))^2)/variance}
      ck(r0$cells==length(x)&&near(r0$design_variance,variance)&&near(r0$first_order,f)&&near(r0$total_order,t)&&r0$status==if(variance==0)"undefined_constant"else"finite_design_not_probability","independent tensor sensitivity")
    }
  }
}
for(des in c("core","response"))for(m in ms){i<-which(d$design==des&d$market==m);dd<-pa[pa$panel==des,];lev<-c(list(M5_selected_cell=c(1,48,96)),setNames(strsplit(dd$levels,"|",fixed=TRUE),dd$factor));actual<-cbind(M5_selected_cell=w$cell[i],ctx[d$context_id[i],dd$factor]);ck(identical(key(actual,names(lev)),key(expand.grid(lev,KEEP.OUT.ATTRS=FALSE),names(lev))),"panel tensor order");sblock(i,des,"ALL_CONTEXTS",m,lev)}
axes<-c("missing","salary_scale","demand","payment","evidence","activity")
for(co in ctx$context[ctx$design=="sweep"])for(m in ms){i<-which(d$design=="sweep"&cc==co&d$market==m&w$scope=="main");lev<-c(list(M5_seed=270501:270506),setNames(lapply(main[axes],unique),paste0("M5_",axes)));actual<-main[match(w$cell[i],main$cell),axes];names(actual)<-paste0("M5_",axes);actual<-cbind(M5_seed=w$seed[i],actual);ck(identical(key(actual,names(lev)),key(expand.grid(lev,KEEP.OUT.ATTRS=FALSE),names(lev))),"M5 sensitivity tensor order");sblock(i,"sweep",co,m,lev)}
cat("Independent sensitivity passed\n")
# Matched regret and strongest adverse externalities, no independent weighting across objectives.
pn<-sprintf("p%02d",1:8);ids<-sapply(pn,function(k)which(d$design=="sweep"&cc==k));ck(nrow(ids)==6360&&all(d$world[ids]==rep(seq_len(6360),8)),"policy common world bank")
verify_policy<-function(ids,pol,countname){
wi<-d$world[ids[,1]];ck(all(d$world[ids]==rep(wi,8)),"same-world policy matches")
objs<-c("employer_surplus","outside_retained","mentored_retained");mm<-lapply(objs,function(k){x<-matrix(a[ids,k],nrow(ids),8);if(k=="employer_surplus")x<-x/world$salary[wi];x});names(mm)<-objs;ck(nrow(pol)==88&&!anyDuplicated(key(pol,c("market","policy"))),"policy coverage")
for(m in c(ms,"ALL_SPECIALTIES_WORST")){i<-if(m=="ALL_SPECIALTIES_WORST")seq_len(nrow(ids)) else which(world$market[wi]==m);r0<-pol[match(paste(m,pn),paste(pol$market,pol$policy)),];rr<-matrix(0,8,3)
 for(k in seq_along(objs)){v<-mm[[k]];best<-do.call(pmax,as.data.frame(v));name<-objs[k]
  for(j in 1:8){r1<-r0[j,];reg<-best[i]-v[i,j];rr[j,k]<-max(reg);z<-match(r1[[paste0("min_",name,"_id")]],ids[,j]);h<-match(r1[[paste0("regret_",name,"_id")]],ids[,j]);b0<-match(r1[[paste0("regret_",name,"_best")]],pn)
    ck(r1[[countname]]==length(i)&&near(r1[[paste0("min_",name)]],min(v[i,j]))&&near(r1[[paste0("regret_",name)]],max(reg))&&z%in%i&&h%in%i&&near(v[z,j],min(v[i,j]))&&near(v[h,b0]-v[h,j],max(reg))&&near(v[h,b0],best[h]),"matched maximum regret and witness")
  }
  ck(all(r0[[paste0("minimax_",name)]]==(rr[,k]<=min(rr[,k])+eps)),"minimax ties")
 }
 for(j in 1:8){
   z<-sweep(rr,2,rr[j,],"-");ck(r0$pareto[j]==!any(rowSums(z<=eps)==3&rowSums(z< -eps)>0),"strict Pareto dominance")
   for(k in c("outside_hire_loss","outside_retained_loss","employer_surplus_loss","employer_nonwage_cost_excess","resource_balance_gain")){v<-e[ids[i,j],k];ex<-if(k=="resource_balance_gain")min(v)else max(v);h<-match(r0[[paste0("adverse_",k,"_id")]][j],ids[,j]);ck(near(r0[[paste0("adverse_",k)]][j],ex)&&h%in%i&&near(e[ids[h,j],k],ex),"adverse policy witness")}
 }
}
}
verify_policy(ids,pol,"worlds")
# Broader exploratory panel comparison; independently join by non-policy context tuples and world.
panel<-r("panel_policy_robustness.csv");ck(nrow(panel)==264&&all(panel$interpretation==mark)&&!anyDuplicated(key(panel,c("domain","market","policy"))),"panel policy summary coverage")
policyctx<-ctx[match(pn,ctx$context),];axis<-c("credential","verification","assessment");other<-setdiff(def$factor,axis);pids<-list(sweep=ids)
for(des in c("core","response")){
  i<-which(d$design==des);x<-ctx[d$context_id[i],];byworld<-cbind(world=d$world[i],x[other]);k<-key(byworld,names(byworld));code<-pn[match(key(x,axis),key(policyctx,axis))]
  ck(!anyNA(code),"panel policy factor identity")
  cols<-lapply(pn,function(p){j<-which(code==p);z<-data.frame(key=k[j],id=i[j]);z[order(z$key,method="radix"),]})
  ck(nrow(cols[[1]])==8640&&all(vapply(cols,function(z)identical(z$key,cols[[1]]$key)&&!anyDuplicated(z$key),logical(1))),"matched panel other-factor tuples")
  mat<-do.call(cbind,lapply(cols,function(z)z$id));pids[[des]]<-mat
  verify_policy(mat,panel[panel$domain==des,],"comparison_records")
}
verify_policy(rbind(pids$sweep,pids$core,pids$response),panel[panel$domain=="combined",],"comparison_records")
# Exact trace selection and full emitted wave/class correspondence.
tr<-r("trace_manifest.csv");tv<-r("trace_waves.csv");tc<-r("trace_classes.csv")
fixed<-which(d$design%in%c("sweep","stress")&w$scope=="main"&w$cell==1&w$seed==270501&d$market=="GO")
zero<-which(d$design=="sweep"&cc=="p01"&w$vac==0)[1]
ext<-unlist(lapply(unique(d$design),function(des){i<-which(d$design==des);unlist(lapply(sensmetrics,function(k)i[c(which.min(e[i,k]),which.max(e[i,k]))]))}))
ck(identical(tr$scenario,sort(unique(c(fixed,zero,ext))))&&nrow(tr)==97,"trace prespecified and adverse coverage")
for(i in tr$scenario)for(side in c("actual","truth")){v<-tv[tv$scenario==i&tv$side==side,];q<-tc[tc$scenario==i&tc$side==side,];x<-o[[side]];met<-colnames(x);av<-colMeans(v[met]);av["trust_initial"]<-v$trust_open[1];av["trust_final"]<-tail(v$trust_close,1);ck(nrow(v)==p$waves[i]&&near(av,x[i,]),"actual wave metrics correspond to full array")
  c0<-o[[paste0("class_",side)]];ck(identical(q$group,cl)&&near(as.matrix(q[dimnames(c0)[[3]]]),c0[i,,]),"trace class metrics correspond to full array")}
ck(all(r("identification_status.csv")$status=="NOT_IDENTIFIED"),"empirical boundary")
cat("PASS:",n,"independent M9 full-array, input, sensitivity, policy and trace correspondence checks\n")
