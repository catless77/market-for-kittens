# M9 relational integrity / two-market expected-cohort flow experiment.
# No individual classifications, estimated prevalence, or tactical optimization.
M9_MARK<-"CONDITIONAL_SYNTHETIC_RELATIONAL_MODEL_NOT_EMPIRICAL_OR_CAUSAL"
M9_TYPES<-c("W","G","X","B")
M9_FACTORS<-c("facilitation","integrity","knowledge","adoption","quality","fulfillment","outside","credential","verification","assessment","learning","retention","commercial","cost","post_collection","discovery","reopening","verification_accuracy","pool","interviews","vacancy","quality_cost","productivity","horizon","observation")
M9_METRICS<-c("applicants","mentored_applicants","outside_applicants","support_enrolled","known_support_enrolled","would_false_applicants","false_applicants","screened","verified","detected","false_flags","interviewed","passed","vacancies","hires","retained","vacant","performance_fail","discovery_sep","post_detected","low_skill_hires","false_claim_hires","outside_hires","outside_retained","always_mentored_hires","always_mentored_retained","mentored_hires","mentored_retained","trust_initial","trust_final","wages","outside_wages","always_mentored_wages","mentored_wages","productivity","screen_cost","verification_cost","assessment_cost","onboarding_cost","separation_cost","nonwage_cost","employer_surplus","fixed_net","refund","post_assessed","post_collected","delivery","platform_royalty","mentor_contribution","mentee_cash","resource_balance")
M9_CLASS<-c("enrolled","complete","known_support","would_false","hires","retained","false_hires","wages","fixed_net","hidden_charge","refund","post_assessed","post_collected","delivery","royalty","contribution","learner_cash")
M9_EFFECTS<-c("hire_change","retained_change","low_skill_hire_change","false_claim_hires","outside_hire_loss","outside_retained_loss","always_mentored_hire_loss","always_mentored_retained_loss","mentored_hire_gain","mentored_retained_gain","employer_nonwage_cost_excess","employer_surplus_loss","outside_wage_loss","mentee_cash_gain","mentor_contribution_gain","platform_royalty_gain","resource_balance_gain","false_flags_change","vacancy_change","trust_change")
M9_SENS<-c("outside_hire_loss","outside_retained_loss","always_mentored_hire_loss","mentored_retained_gain","employer_nonwage_cost_excess","employer_surplus_loss","resource_balance_gain","mentor_contribution_gain","false_claim_hires")
M9_EPS<-1e-9
m9_fail<-function(msg)stop(paste0("M9 admission: ",msg),call.=FALSE)
m9_check<-function(ok,msg)if(!isTRUE(ok))stop(paste0("M9 invariant: ",msg),call.=FALSE)
m9_near<-function(x,y,tol=1e-8){x<-as.numeric(x);y<-as.numeric(y);length(x)==length(y)&&all(is.finite(x)&is.finite(y)&abs(x-y)<=tol*pmax(1,abs(x),abs(y)))}
m9_read<-m6_read_csv
m9_config<-function(root="."){
  cf<-function(n)m9_read(file.path(root,"config",paste0("m9-",n,".csv")))
  lv<-cf("levels");df<-cf("defaults");pa<-cf("panels");cx<-cf("contexts");sel<-cf("selection");cc<-cf("constants")
  if(!identical(df$factor,M9_FACTORS)||!setequal(lv$factor,M9_FACTORS)||anyNA(lv)||any(!is.finite(lv$value))||anyDuplicated(m6_key(lv,c("factor","level","parameter"))))m9_fail("level register")
  byfactor<-split(lv,lv$factor);pm<-list()
  for(f in M9_FACTORS){
    x<-byfactor[[f]];mx<-split(x,x$level);pnames<-mx[[1]]$parameter
    if(any(vapply(mx,function(y)!identical(y$parameter,pnames),logical(1)))||!df$level[df$factor==f]%in%names(mx))m9_fail("uniform parameter schema")
    pm[[f]]<-do.call(rbind,lapply(mx,function(y)setNames(y$value,y$parameter)))
  }
  allp<-unlist(lapply(pm,colnames),use.names=FALSE)
  if(anyDuplicated(allp))m9_fail("unique parameters")
  probs<-c("fac","c0","c1","kB","adopt","qC1","qC0","lC1","lC0","verify","pass_hi","pass_lo","learn","ret_hi","ret_lo","recover","post_fail","post_detect","reopen","verify_sens","verify_fp","exp_m","exp_o","skill_m_lo","skill_m_hi","skill_o_lo","skill_o_hi")
  others<-c("out_ratio","cred_weight","hidden","screen_c","verify_c","test_c","hire_c","separate_c","interview_slots","vac_scale","cost_base","cost_gain","prod_hi","prod_lo","waves","tenure_ret","tenure_sep")
  if(!setequal(allp,c(probs,others))||any(lv$value<0)||any(lv$value[lv$parameter%in%probs]>1))m9_fail("parameter domain")
  for(x in pm){for(k in c("waves","tenure_ret","tenure_sep","interview_slots","vac_scale","out_ratio"))if(k%in%colnames(x)&&any(x[,k]<=0))m9_fail("positive physical scales")}
  if(any(pm$horizon[,"waves"]!=floor(pm$horizon[,"waves"]))||any(pm$assessment[,"pass_hi"]<pm$assessment[,"pass_lo"])||any(pm$retention[,"ret_hi"]<pm$retention[,"ret_lo"])||any(pm$productivity[,"prod_hi"]<pm$productivity[,"prod_lo"])||any(pm$observation[,"tenure_ret"]<pm$observation[,"tenure_sep"]))m9_fail("ordered physical profiles")
  con<-setNames(cc$value,cc$parameter);want<-c(trust_initial=.8,late_adoption=.5,post_sep_given_detect=.5,epsilon=1e-9,chunk=1200)
  if(anyNA(cc)||!identical(names(con),names(want))||!m9_near(con,want))m9_fail("constant register")
  if(!identical(unique(pa$panel),c("core","response"))||anyDuplicated(m6_key(pa,c("panel","factor")))||!all(pa$factor%in%M9_FACTORS)||anyNA(pa))m9_fail("panel register")
  panels<-lapply(c("core","response"),function(n){d<-pa[pa$panel==n,];xs<-strsplit(d$levels,"|",fixed=TRUE);names(xs)<-d$factor;if(any(vapply(names(xs),function(k)anyDuplicated(xs[[k]])>0||!all(xs[[k]]%in%rownames(pm[[k]])),logical(1)))||prod(lengths(xs))!=2304)m9_fail("panel factorial");xs});names(panels)<-c("core","response")
  if(!identical(unique(cx$design),c("sweep","stress"))||anyDuplicated(cx$context)||anyNA(cx[c("design","context","meaning")])||sum(cx$design=="sweep")!=10L||sum(cx$design=="stress")!=33L)m9_fail("context register")
  if(!identical(cx$context[cx$design=="sweep"],c(sprintf("p%02d",1:8),"near","zero"))||!"stress_base"%in%cx$context)m9_fail("sweep pairing coverage")
  if(!identical(unique(sel$design),c("panel","stress"))||anyNA(sel)||anyDuplicated(m6_key(sel,names(sel)))||nrow(sel)!=39L||!identical(sel$cell[sel$design=="panel"],c(1L,48L,96L))||any(sel$seed[sel$design=="panel"]!=270501))m9_fail("world selection")
  list(levels=lv,defaults=setNames(df$level,df$factor),params=pm,panels=panels,context=cx,selection=sel,constants=as.list(con),parameters=allp)
}
m9_catalog<-function(cfg){
  make<-function(d,n,id){
    z<-as.data.frame(matrix(rep(cfg$defaults,each=nrow(d)),nrow(d),length(M9_FACTORS),dimnames=list(NULL,M9_FACTORS)),stringsAsFactors=FALSE)
    for(k in names(d))z[[k]]<-d[[k]]
    data.frame(design=n,context=id,z,stringsAsFactors=FALSE)
  }
  blocks<-lapply(names(cfg$panels),function(n){d<-expand.grid(cfg$panels[[n]],KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE);make(d,n,sprintf("%s%04d",substr(n,1,1),seq_len(nrow(d))))})
  cx<-cfg$context
  extra<-lapply(seq_len(nrow(cx)),function(i){
    s<-cx$overrides[i];d<-list()
    if(!is.na(s)&&nzchar(s)){v<-strsplit(strsplit(s,"|",fixed=TRUE)[[1]],"=",fixed=TRUE);if(any(lengths(v)!=2))m9_fail("override syntax")
      names(v)<-vapply(v,"[",character(1),1);if(anyDuplicated(names(v))||!all(names(v)%in%M9_FACTORS))m9_fail("override factor")
      d<-lapply(v,"[",2);for(k in names(d))if(!d[[k]]%in%rownames(cfg$params[[k]]))m9_fail("override level")}
    q<-as.data.frame(d,stringsAsFactors=FALSE);if(!length(d))q<-data.frame(dummy=1)[,FALSE,drop=FALSE]
    make(q,cx$design[i],cx$context[i])
  })
  cat<-do.call(rbind,c(blocks,extra));cat$context_id<-seq_len(nrow(cat));rownames(cat)<-NULL
  pr<-as.data.frame(do.call(cbind,lapply(M9_FACTORS,function(k)cfg$params[[k]][cat[[k]],,drop=FALSE])));rownames(pr)<-NULL
  stopifnot(nrow(pr)==nrow(cat),!anyNA(pr))
  # Policy rows must differ only in the three declared employer axes.
  po<-cat[cat$design=="sweep"&grepl("^p",cat$context),];axes<-c("credential","verification","assessment")
  if(nrow(po)!=8||anyDuplicated(m6_key(po,axes))||any(vapply(setdiff(M9_FACTORS,axes),function(k)length(unique(po[[k]]))!=1L,logical(1))))m9_fail("common policy contrasts")
  list(contexts=cat,parameters=pr)
}
m9_admit<-function(root=".",dir="results-m5"){
  up<-m6_load_m5(root,dir);cfg<-m9_config(root);catalog<-m9_catalog(cfg)
  raw<-do.call(rbind,lapply(c("main","stress"),function(s){x<-m9_read(file.path(dir,paste0(if(s=="main")"factorial"else"stress","_raw.csv")));x$scope<-s;x}))
  raw<-raw[match(m6_key(up$features,c("scope","cell","market","seed")),m6_key(raw,c("scope","cell","market","seed"))),]
  z<-up$features;g<-rbind(up$grids$main,up$grids$stress[names(up$grids$main)]);gg<-g[match(raw$cell,g$cell),]
  # Check salary anchor against frozen M5 public-source registers; M5 scenario salary scale separate.
  lab<-m9_read(file.path(root,"data/m5-labour.csv"));d<-m9_read(file.path(root,"data/m5-demand.csv"));lr<-lab[match(raw$market,lab$market),];anchor<-lr$reference_rub
  alt<-gg$anchor_mode=="alternative"&!is.na(lr$alternative_rub);anchor[alt]<-lr$alternative_rub[alt]
  for(m in unique(raw$market)){ix<-which(raw$market==m&gg$anchor_mode=="vacancy");v<-d$vacancy_median_rub[d$market==m&!is.na(d$vacancy_median_rub)];if(length(v))anchor[ix]<-v[1]}
  if(anyNA(raw$market)||!m9_near(raw$anchor,anchor)||any(raw$completed<=0|raw$enrolled<=0)||any((raw$placed==0)!=(raw$monthly_offer_cap==0))||any((raw$placed==0)!=(raw$assessed_post==0)))m9_fail("M5 exposure/salary/zero-capacity correspondence")
  w<-data.frame(world=seq_len(nrow(z)),z[c("scope","cell","market","seed","enrolled","royalty","F","A","D","V","q0")],
    completed=raw$completed,placed=raw$placed,monthly_offer_cap=raw$monthly_offer_cap,anchor=anchor,salary_scale=gg$salary_scale,
    salary=anchor*gg$salary_scale,complete=raw$completed/raw$enrolled,vac=24*raw$monthly_offer_cap/raw$enrolled,
    due=ifelse(raw$placed>0,raw$assessed_post/raw$placed,NA_real_),q=ifelse(is.na(z$q0),0,z$q0))
  if(nrow(w)!=6360||any(!is.finite(w$salary)|w$salary<=0|w$complete<=0|w$complete>1|w$vac<0|w$q<0|w$q>1)||any(is.na(w$due)!=(w$vac==0))||any(!is.finite(w$due[!is.na(w$due)])))m9_fail("world domain")
  list(worlds=w,cfg=cfg,catalog=catalog,receipt=up$receipt,grids=up$grids)
}
m9_design<-function(a){
  w<-a$worlds;ctx<-a$catalog$contexts;sel<-a$cfg$selection;key<-c("scope","cell","seed")
  blocks<-lapply(c("core","response","sweep","stress"),function(d){
    ids<-if(d=="sweep")w$world else w$world[m6_key(w,key)%in%m6_key(sel[sel$design==if(d=="stress")"stress"else"panel",],key)]
    cids<-ctx$context_id[ctx$design==d];ans<-expand.grid(world=ids,context_id=cids,KEEP.OUT.ATTRS=FALSE);ans$design<-d;ans
  })
  d<-do.call(rbind,blocks);d$scenario<-seq_len(nrow(d));d$market<-w$market[d$world]
  if(!identical(as.integer(table(factor(d$design,levels=c("core","response","sweep","stress")))),c(69120L,69120L,63600L,11880L)))m9_fail("exact finite design coverage")
  d[c("scenario","design","context_id","world","market")]
}
# Latent Fstar identifies the same participants in both counterfactuals.
m9_states<-function(){
  d<-expand.grid(skill=0:1,experience=0:1,Fstar=0:1,group=c("O",M9_TYPES),KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE)
  d<-d[d$Fstar==0|d$group%in%c("G","B"),];d$state<-seq_len(nrow(d));d
}
m9_mat<-function(n,x)matrix(rep(x,each=n),nrow=n)
m9_sum<-function(x,idx)rowSums(x[,idx,drop=FALSE])
m9_share<-function(p)cbind(W=(1-p$fac)*p$c0,G=p$fac*p$c1,X=(1-p$fac)*(1-p$c0),B=p$fac*(1-p$c1))
m9_population<-function(w,p,c,states=m9_states()){
  n<-nrow(w);share<-m9_share(p);L<-cbind(W=p$lC1,G=p$lC1,X=p$lC0,B=p$lC0);Q<-cbind(W=p$qC1,G=p$qC1,X=p$qC0,B=p$qC0)
  complete<-share*L*w$complete;known<-cbind(W=rep(0,n),G=share[,"G"],X=rep(0,n),B=share[,"B"]*p$kB)
  m<-matrix(0,n,nrow(states))
  for(i in seq_len(nrow(states))){
    s<-states[i,];o<-s$group=="O";num<-if(o)w$complete*p$out_ratio else complete[,s$group]
    ex<-if(o)p$exp_o else p$exp_m
    pre<-if(o)if(s$experience==1)p$skill_o_hi else p$skill_o_lo else if(s$experience==1)p$skill_m_hi else p$skill_m_lo
    skill<-if(o)pre else pre+(1-pre)*Q[,s$group]
    adopt<-if(s$group=="G")p$adopt else if(s$group=="B")p$adopt*(p$kB+(1-p$kB)*c$late_adoption) else 0
    m[,i]<-num*(if(s$experience==1)ex else 1-ex)*(if(s$skill==1)skill else 1-skill)*(if(s$Fstar==1)adopt else 1-adopt)
  }
  m9_check(m9_near(rowSums(share),rep(1,n))&&all(share>=0&complete>=0&complete<=share+M9_EPS),"class shares and completion")
  m9_check(m9_near(rowSums(m),rowSums(complete)+w$complete*p$out_ratio)&&all(m>=0),"latent population partition")
  list(m=m,share=share,L=L,Q=Q,complete=complete,known=known)
}
# Two observed categories, capped proportional allocation; no hidden group or competence in weights.
m9_interviews<-function(eligible,hi,cap,trust,weight){
  h<-m9_sum(eligible,hi);lo<-m9_sum(eligible,!hi);take<-pmin(h+lo,cap)
  wh<-h*(1+weight*trust);raw<-ifelse(wh+lo>0,take*wh/ifelse(wh+lo>0,wh+lo,1),0)
  ih<-pmin(h,pmax(0,take-lo,raw));il<-take-ih
  ans<-eligible;ans[,hi]<-eligible[,hi,drop=FALSE]*ifelse(h>0,ih/ifelse(h>0,h,1),0);ans[,!hi]<-eligible[,!hi,drop=FALSE]*ifelse(lo>0,il/ifelse(lo>0,lo,1),0)
  ans
}
# Employer sees flags and declared experience, not latent truth. Learning rate declines to zero if no audited high claims.
m9_trust<-function(trust,high_audited,high_flags,learn){
  target<-1-high_flags/ifelse(high_audited>0,high_audited,1)
  ifelse(high_audited>0,(1-learn)*trust+learn*target,trust)
}
m9_sim<-function(w,p,c,truth=FALSE,trace=FALSE){
  n<-nrow(w);s<-m9_states();ns<-nrow(s);waves<-unique(p$waves);m9_check(length(waves)==1&&(!trace||n==1),"wave batch")
  pop<-m9_population(w,p,c,s);m<-pop$m;outside<-s$group=="O";mentored<-!outside;always<-mentored&s$Fstar==0
  false<-if(truth)rep(FALSE,ns)else s$Fstar==1
  hi<-s$experience==1|false;highskill<-s$skill==1
  truthmat<-m9_mat(n,as.numeric(false));skillmat<-m9_mat(n,as.numeric(highskill))
  trust<-rep(c$trust_initial,n);vac0<-w$vac*p$vac_scale;vac<-vac0
  total<-matrix(0,n,length(M9_METRICS),dimnames=list(NULL,M9_METRICS));cm<-array(0,c(n,4,length(M9_CLASS)),dimnames=list(NULL,M9_TYPES,M9_CLASS));trace_rows<-wave_rows<-list()
  fixed<-pop$share*w$F;hidden<-fixed*m9_mat(n,c(0,0,1,1))*p$hidden
  refund<-fixed*(1-pop$L)*p$recover+hidden*p$recover
  net<-fixed+hidden-refund;delivery<-pop$share*w$D*pop$L*(p$cost_base+pop$Q*p$cost_gain)
  m9_check(all(net>=0&refund>=0&refund<=fixed+hidden+M9_EPS&delivery>=0),"fixed fee, refund and cost domain")
  for(t in seq_len(waves)){
    # No open position means no employer review, verification, cost, or audit learning.
    screened<-m*as.numeric(vac>0);verified<-screened*p$verify;flags<-verified*(truthmat*p$verify_sens+(1-truthmat)*p$verify_fp);eligible<-screened-flags
    interview<-m9_interviews(eligible,hi,vac*p$interview_slots,trust,p$cred_weight)
    pass<-interview*(skillmat*p$pass_hi+(1-skillmat)*p$pass_lo)
    pass_total<-rowSums(pass);hire<-pass*pmin(1,vac/ifelse(pass_total>0,pass_total,1));hires<-rowSums(hire)
    r<-skillmat*p$ret_hi+(1-skillmat)*p$ret_lo
    fail<-hire*(1-r);post_detected<-hire*truthmat*p$post_detect
    sep<-hire*r*truthmat*p$post_detect*c$post_sep_given_detect;ret<-hire-fail-sep
    months<-ret*p$tenure_ret+(fail+sep)*p$tenure_sep;wage<-months*w$salary
    product<-wage*(skillmat*p$prod_hi+(1-skillmat)*p$prod_lo)
    screen<-rowSums(screened)*w$salary*p$screen_c;vercost<-rowSums(verified)*w$salary*p$verify_c;testcost<-rowSums(interview)*w$salary*p$test_c
    oncost<-hires*w$salary*p$hire_c;sepcost<-rowSums(fail+sep)*w$salary*p$separate_c
    nonwage<-screen+vercost+testcost+oncost+sepcost;employer<-rowSums(product)-rowSums(wage)-nonwage
    nexttrust<-m9_trust(trust,m9_sum(verified,hi),m9_sum(flags,hi),p$learn);nextvac<-vac0+p$reopen*rowSums(fail+sep)
    hh<-function(x)do.call(cbind,lapply(M9_TYPES,function(g)m9_sum(x,s$group==g)))
    ch<-hh(hire);cr<-hh(ret);cf<-hh(hire*truthmat);cw<-hh(wage)
    bad<-is.na(w$due);m9_check(all(rowSums(ch)[bad]<=M9_EPS),"missing post exposure cannot accompany hiring")
    due<-ifelse(bad,0,w$due)
    assessed<-ch*due;post<-(cr+(ch-cr)*p$post_fail)*due*w$q
    roya<-(net+post)*w$royalty;contrib<-net+post-roya-delivery;lcash<-cw-net-post
    v<-cbind(applicants=rowSums(m),mentored_applicants=m9_sum(m,mentored),outside_applicants=m9_sum(m,outside),support_enrolled=p$fac,known_support_enrolled=rowSums(pop$known),
      would_false_applicants=m9_sum(m,s$Fstar==1),false_applicants=m9_sum(m,false),screened=rowSums(screened),verified=rowSums(verified),detected=m9_sum(flags,false),false_flags=m9_sum(flags,!false),
      interviewed=rowSums(interview),passed=pass_total,vacancies=vac,hires=hires,retained=rowSums(ret),vacant=vac-hires,performance_fail=rowSums(fail),discovery_sep=rowSums(sep),post_detected=rowSums(post_detected),
      low_skill_hires=m9_sum(hire,!highskill),false_claim_hires=m9_sum(hire,false),outside_hires=m9_sum(hire,outside),outside_retained=m9_sum(ret,outside),
      always_mentored_hires=m9_sum(hire,always),always_mentored_retained=m9_sum(ret,always),mentored_hires=rowSums(ch),mentored_retained=rowSums(cr),
      trust_initial=trust,trust_final=nexttrust,wages=rowSums(wage),outside_wages=m9_sum(wage,outside),always_mentored_wages=m9_sum(wage,always),mentored_wages=rowSums(cw),productivity=rowSums(product),
      screen_cost=screen,verification_cost=vercost,assessment_cost=testcost,onboarding_cost=oncost,separation_cost=sepcost,nonwage_cost=nonwage,employer_surplus=employer,
      fixed_net=rowSums(net),refund=rowSums(refund),post_assessed=rowSums(assessed),post_collected=rowSums(post),delivery=rowSums(delivery),platform_royalty=rowSums(roya),
      mentor_contribution=rowSums(contrib),mentee_cash=rowSums(lcash),resource_balance=rowSums(product)-nonwage-rowSums(delivery))
    mats<-list(pop$share,pop$complete,pop$known,hh(m*m9_mat(n,as.numeric(s$Fstar))),ch,cr,cf,cw,net,hidden,refund,assessed,post,delivery,roya,contrib,lcash)
    m9_check(identical(colnames(v),M9_METRICS)&&all(is.finite(v)),"metric schema and finite")
    m9_check(all(screened>=-M9_EPS&screened<=m+M9_EPS&verified>=-M9_EPS&verified<=screened+M9_EPS&flags>=-M9_EPS&flags<=verified+M9_EPS&interview>=-M9_EPS&interview<=eligible+M9_EPS&pass>=-M9_EPS&pass<=interview+M9_EPS&hire>=-M9_EPS&hire<=pass+M9_EPS&ret>=-M9_EPS&ret<=hire+M9_EPS),"state flow bounds")
    m9_check(all(v[vac==0,c("screened","verified","interviewed","hires","nonwage_cost"),drop=FALSE]==0)&&all(rowSums(interview)<=vac*p$interview_slots+M9_EPS&hires<=vac+M9_EPS)&&m9_near(hire,ret+fail+sep)&&all(nexttrust>=0&nexttrust<=1+M9_EPS)&&all(nextvac>=0),"capacity, separation, trust conservation")
    m9_check(all(post>=0&post<=assessed+M9_EPS)&&m9_near(v[,"wages"],v[,"outside_wages"]+v[,"mentored_wages"])&&m9_near(v[,"resource_balance"],v[,"employer_surplus"]+v[,"mentee_cash"]+v[,"outside_wages"]+v[,"mentor_contribution"]+v[,"platform_royalty"]),"transfer cancellation")
    total<-total+v;for(j in seq_along(mats))cm[,,j]<-cm[,,j]+mats[[j]]
    if(trace){
      trace_rows[[t]]<-data.frame(wave=t,s,actual_false=as.integer(false),declared=as.integer(hi),pool=as.numeric(m),screened=as.numeric(screened),verified=as.numeric(verified),flags=as.numeric(flags),eligible=as.numeric(eligible),interviewed=as.numeric(interview),passed=as.numeric(pass),hires=as.numeric(hire),performance_fail=as.numeric(fail),post_detected=as.numeric(post_detected),discovery_sep=as.numeric(sep),retained=as.numeric(ret),workmonths=as.numeric(months),wages=as.numeric(wage),productivity=as.numeric(product))
      wave_rows[[t]]<-data.frame(wave=t,v,trust_open=trust,trust_close=nexttrust,vac_next=nextvac)
    }
    trust<-nexttrust;vac<-nextvac
  }
  v<-total/waves;v[,"trust_initial"]<-c$trust_initial;v[,"trust_final"]<-trust
  list(v=v,class=cm/waves,states=if(trace)do.call(rbind,trace_rows)else NULL,waves=if(trace)do.call(rbind,wave_rows)else NULL)
}
m9_effects<-function(a,b,w){
  d<-function(k)a[,k]-b[,k];loss<-function(k)b[,k]-a[,k]
  v<-cbind(hire_change=d("hires"),retained_change=d("retained"),low_skill_hire_change=d("low_skill_hires"),false_claim_hires=a[,"false_claim_hires"],
    outside_hire_loss=loss("outside_hires"),outside_retained_loss=loss("outside_retained"),always_mentored_hire_loss=loss("always_mentored_hires"),always_mentored_retained_loss=loss("always_mentored_retained"),
    mentored_hire_gain=d("mentored_hires"),mentored_retained_gain=d("mentored_retained"),employer_nonwage_cost_excess=d("nonwage_cost")/w$salary,employer_surplus_loss=loss("employer_surplus")/w$salary,
    outside_wage_loss=loss("outside_wages")/w$salary,mentee_cash_gain=d("mentee_cash")/w$salary,mentor_contribution_gain=d("mentor_contribution")/w$salary,platform_royalty_gain=d("platform_royalty")/w$salary,
    resource_balance_gain=d("resource_balance")/w$salary,false_flags_change=d("false_flags"),vacancy_change=d("vacancies"),trust_change=d("trust_final"))
  m9_check(identical(colnames(v),M9_EFFECTS)&&all(is.finite(v)),"paired effect schema")
  v
}
m9_pair<-function(w,p,c,trace=FALSE){
  a<-m9_sim(w,p,c,FALSE,trace);b<-m9_sim(w,p,c,TRUE,trace);v<-m9_effects(a$v,b$v,w)
  fixed<-c("applicants","mentored_applicants","outside_applicants","support_enrolled","known_support_enrolled","would_false_applicants","fixed_net","refund","delivery")
  m9_check(m9_near(a$v[,fixed],b$v[,fixed])&&all(b$v[,c("false_applicants","false_claim_hires","detected","discovery_sep","post_detected")]==0),"paired latent cohort and truth intervention")
  zero<-a$v[,"would_false_applicants"]==0;m9_check(m9_near(a$v[zero,,drop=FALSE],b$v[zero,,drop=FALSE])&&m9_near(a$class[zero,,,drop=FALSE],b$class[zero,,,drop=FALSE]),"no-fabrication identity")
  list(actual=a,truth=b,effects=v)
}
m9_evaluate<-function(a,d){
  n<-nrow(d);actual<-truth<-matrix(NA_real_,n,length(M9_METRICS),dimnames=list(NULL,M9_METRICS));ca<-cb<-array(NA_real_,c(n,4,length(M9_CLASS)),dimnames=list(NULL,M9_TYPES,M9_CLASS));eff<-matrix(NA_real_,n,length(M9_EFFECTS),dimnames=list(NULL,M9_EFFECTS))
  c<-a$cfg$constants
  for(des in unique(d$design)){
    ix<-which(d$design==des);ps<-a$catalog$parameters[d$context_id[ix],,drop=FALSE]
    for(h in unique(ps$waves)){
      ii<-ix[ps$waves==h];for(j in seq(1,length(ii),by=c$chunk)){
        q<-ii[j:min(length(ii),j+c$chunk-1L)];x<-m9_pair(a$worlds[d$world[q],],a$catalog$parameters[d$context_id[q],],c)
        actual[q,]<-x$actual$v;truth[q,]<-x$truth$v;ca[q,,]<-x$actual$class;cb[q,,]<-x$truth$class;eff[q,]<-x$effects
      }
    }
    cat("M9 completed",des,length(ix),"paired scenarios\n")
  }
  list(actual=actual,truth=truth,class_actual=ca,class_truth=cb,effects=eff)
}
m9_sort<-function(d,k){d<-d[do.call(order,c(d[k],list(method="radix"))),,drop=FALSE];rownames(d)<-NULL;d}
m9_hull<-function(x,ids){
  i<-which(is.finite(x))
  if(!length(i))return(data.frame(records=length(x),defined=0L,negative=0L,zero=0L,positive=0L,lo=NA_real_,hi=NA_real_,mean=NA_real_,lo_id=NA_integer_,hi_id=NA_integer_))
  v<-x[i];data.frame(records=length(x),defined=length(i),negative=sum(v< -M9_EPS),zero=sum(abs(v)<=M9_EPS),positive=sum(v>M9_EPS),
    lo=min(v),hi=max(v),mean=mean(v),lo_id=ids[i[which.min(v)]],hi_id=ids[i[which.max(v)]])
}
m9_groups<-function(a,d){
  # Core/response pooled within their declared finite domain; sweep/stress separated by context.
  n<-a$catalog$contexts$context[d$context_id];n[d$design%in%c("core","response")]<-"ALL_CONTEXTS"
  data.frame(design=d$design,context=n,market=d$market)
}
m9_effect_hulls<-function(a,d,e){
  g<-m9_groups(a,d);all<-rbind(g,transform(g,market="ALL_SPECIALTIES_RANGE"));idx<-split(rep(seq_len(nrow(d)),2),m6_key(all,names(g)))
  rows<-lapply(idx,function(i){r<-g[i[1],];if(length(unique(d$market[i]))>1)r$market<-"ALL_SPECIALTIES_RANGE"
    do.call(rbind,lapply(M9_EFFECTS,function(k)cbind(r,metric=k,m9_hull(e[i,k],d$scenario[i]),interpretation=M9_MARK)))})
  m9_sort(do.call(rbind,rows),c(names(g),"metric"))
}
m9_type_contrasts<-function(a,d,v){
  g<-m9_groups(a,d);idx<-split(seq_len(nrow(d)),m6_key(g,names(g)));salary<-a$worlds$salary[d$world]
  rows<-lapply(idx,function(i){h<-g[i[1],];out<-list()
    for(side in c("actual","truth"))for(pair in list(c("B","G"),c("X","W"))){
      cl<-v[[paste0("class_",side)]];x<-cl[i,pair[1],"enrolled"];y<-cl[i,pair[2],"enrolled"];ok<-x>0&y>0
      for(k in c("contribution","retained","complete")){
        dif<-rep(NA_real_,length(i));dif[ok]<-(cl[i[ok],pair[1],k]/x[ok]-cl[i[ok],pair[2],k]/y[ok]);if(k=="contribution")dif<-dif/salary[i]
        out[[length(out)+1]]<-cbind(h,side=side,pair=paste(pair,collapse="-"),metric=k,m9_hull(dif,d$scenario[i]),interpretation=M9_MARK)
      }
    }
    do.call(rbind,out)
  })
  m9_sort(do.call(rbind,rows),c(names(g),"side","pair","metric"))
}
m9_stress_pairs<-function(a,d,e){
  cs<-a$catalog$contexts;ids<-which(d$design=="stress");base<-ids[cs$context[d$context_id[ids]]=="stress_base"]
  ix<-split(ids,d$context_id[ids]);rows<-lapply(ix,function(i){
    b<-base[match(d$world[i],d$world[base])];if(anyNA(b))stop("M9 stress pair coverage")
    do.call(rbind,lapply(sort(unique(d$market[i]),method="radix"),function(m){q<-which(d$market[i]==m);do.call(rbind,lapply(M9_SENS,function(k)cbind(context=cs$context[d$context_id[i[1]]],market=m,metric=k,m9_hull(e[i[q],k]-e[b[q],k],d$scenario[i[q]]),interpretation=M9_MARK))) }))
  })
  m9_sort(do.call(rbind,rows),c("context","market","metric"))
}
# Balanced finite design group sums; equal weights define arithmetic, not a population law.
m9_indices<-function(x,levels){
  n<-nrow(levels);m9_check(n==nrow(x)&&!anyDuplicated(m6_key(levels,names(levels)))&&n==prod(vapply(levels,function(v)length(unique(v)),integer(1))),"balanced sensitivity complete tensor")
  mu<-colMeans(x);var<-vapply(seq_len(ncol(x)),function(j)m6_var(x[,j]),numeric(1))
  between<-function(k){
    id<-match(k,unique(k));ct<-tabulate(id);m9_check(length(unique(ct))==1,"balanced sensitivity marginals")
    s<-rowsum(x,id,reorder=TRUE);colMeans(sweep(s/ct,2,mu,"-")^2)
  }
  rows<-lapply(names(levels),function(k){
    f<-between(as.character(levels[[k]]))/var;t<-1-between(m6_key(levels,setdiff(names(levels),k)))/var
    f[var==0]<-NA;t[var==0]<-NA
    m9_check(all(f>= -1e-8&f<=1+1e-8,na.rm=TRUE)&&all(t>= -1e-8&t<=1+1e-8,na.rm=TRUE),"sensitivity index domain")
    data.frame(metric=colnames(x),factor=k,cells=n,design_variance=var,first_order=f,total_order=t,status=ifelse(var==0,"undefined_constant","finite_design_not_probability"))
  })
  do.call(rbind,rows)
}
m9_sensitivity<-function(a,d,e){
  w<-a$worlds;ctx<-a$catalog$contexts;m<-sort(unique(d$market),method="radix");rows<-list()
  for(des in c("core","response"))for(k in m){
    i<-which(d$design==des&d$market==k);x<-ctx[d$context_id[i],names(a$cfg$panels[[des]]),drop=FALSE];x<-cbind(M5_selected_cell=w$cell[d$world[i]],x)
    r<-m9_indices(e[i,M9_SENS,drop=FALSE],x);rows[[length(rows)+1]]<-cbind(design=des,context="ALL_CONTEXTS",market=k,r,interpretation=M9_MARK)
  }
  for(id in ctx$context_id[ctx$design=="sweep"])for(k in m){
    i<-which(d$context_id==id&d$market==k&w$scope[d$world]=="main");x<-a$grids$main[match(w$cell[d$world[i]],a$grids$main$cell),M6_M5_AXES];names(x)<-paste0("M5_",names(x));x$M5_seed<-w$seed[d$world[i]]
    r<-m9_indices(e[i,M9_SENS,drop=FALSE],x);rows[[length(rows)+1]]<-cbind(design="sweep",context=ctx$context[id],market=k,r,interpretation=M9_MARK)
  }
  m9_sort(do.call(rbind,rows),c("design","context","market","metric","factor"))
}
m9_policy_ids<-function(a,d){
  cs<-a$catalog$contexts;ps<-cs[cs$design=="sweep"&grepl("^p",cs$context),];pol<-ps$context
  ids<-sapply(ps$context_id,function(id)which(d$context_id==id));colnames(ids)<-pol
  out<-list(sweep=ids);axes<-c("credential","verification","assessment")
  for(des in c("core","response")){
    i<-which(d$design==des);x<-cs[d$context_id[i],];pg<-pol[match(m6_key(x,axes),m6_key(ps,axes))]
    keys<-m6_key(cbind(world=d$world[i],x[setdiff(M9_FACTORS,axes)]),c("world",setdiff(M9_FACTORS,axes)))
    k<-keys[pg==pol[1]]
    mat<-sapply(pol,function(p){j<-which(pg==p);if(anyDuplicated(keys[j])||!setequal(k,keys[j]))stop("M9 unmatched panel institutional policies");i[j[match(k,keys[j])]]})
    colnames(mat)<-pol;m9_check(nrow(mat)==8640&&!anyNA(mat),"panel institutional pairing");out[[des]]<-mat
  }
  out$combined<-rbind(out$sweep,out$core,out$response);out
}
m9_policy_roll<-function(a,d,o,ids){
  pol<-colnames(ids)
  w<-a$worlds;wi<-d$world[ids[,1]];m9_check(all(d$world[ids]==rep(wi,ncol(ids))),"exact policy same-world pairs")
  objs<-c("employer_surplus","outside_retained","mentored_retained");met<-lapply(objs,function(k){x<-matrix(o$actual[ids,k],nrow(ids),ncol(ids),dimnames=list(NULL,pol));if(k=="employer_surplus")x<-x/w$salary[wi];x});names(met)<-objs
  r<-lapply(met,function(x)apply(x,1,max)-x)
  rows<-lapply(c("ALL_SPECIALTIES_WORST",sort(unique(w$market),method="radix")),function(m){
    ix<-if(m=="ALL_SPECIALTIES_WORST")seq_along(wi)else which(w$market[wi]==m);rr<-lapply(seq_along(pol),function(j){
      v<-data.frame(market=m,policy=pol[j],worlds=length(ix))
      for(k in objs){x<-met[[k]][ix,j];reg<-r[[k]][ix,j];h<-ix[which.max(reg)];z<-ix[which.min(x)]
        v[[paste0("min_",k)]]<-min(x);v[[paste0("min_",k,"_id")]]<-d$scenario[ids[z,j]]
        v[[paste0("regret_",k)]]<-max(reg);v[[paste0("regret_",k,"_id")]]<-d$scenario[ids[h,j]]
        v[[paste0("regret_",k,"_best")]]<-pol[which.max(met[[k]][h,])]
      }
      for(k in c("outside_hire_loss","outside_retained_loss","employer_surplus_loss","employer_nonwage_cost_excess","resource_balance_gain")){
        x<-o$effects[ids[ix,j],k];h<-if(k=="resource_balance_gain")which.min(x)else which.max(x);v[[paste0("adverse_",k)]]<-x[h];v[[paste0("adverse_",k,"_id")]]<-d$scenario[ids[ix[h],j]]
      }
      v
    });v<-do.call(rbind,rr);reg<-as.matrix(v[paste0("regret_",objs)])
    v$pareto<-vapply(seq_len(nrow(reg)),function(j)!any(vapply(seq_len(nrow(reg)),function(k)all(reg[k,]<=reg[j,]+M9_EPS)&&any(reg[k,]<reg[j,]-M9_EPS),logical(1))),logical(1))
    for(j in seq_along(objs))v[[paste0("minimax_",objs[j])]]<-reg[,j]<=min(reg[,j])+M9_EPS
    v$interpretation<-M9_MARK;v
  })
  m9_sort(do.call(rbind,rows),c("market","policy"))
}
m9_policy<-function(a,d,o){m9_policy_roll(a,d,o,m9_policy_ids(a,d)$sweep)}
# Post-outcome robustness extension, explicitly labeled exploratory in Amendment 008.
m9_panel_policy<-function(a,d,o){
  ids<-m9_policy_ids(a,d)
  v<-do.call(rbind,lapply(c("core","response","combined"),function(des){x<-m9_policy_roll(a,d,o,ids[[des]]);names(x)[names(x)=="worlds"]<-"comparison_records";cbind(domain=des,x)}))
  m9_sort(v,c("domain","market","policy"))
}
m9_trace_ids<-function(a,d,o){
  ctx<-a$catalog$contexts;w<-a$worlds;id<-ctx$context[d$context_id]
  # Deterministic supplementary cases, no outcome-based selection.
  first<-which(d$design=="sweep"&w$scope[d$world]=="main"&w$cell[d$world]==1&w$seed[d$world]==270501&d$market=="GO")
  stress<-which(d$design=="stress"&w$scope[d$world]=="main"&w$cell[d$world]==1&w$seed[d$world]==270501&d$market=="GO")
  zero<-which(d$design=="sweep"&id=="p01"&w$vac[d$world]==0)[1]
  extreme<-unlist(lapply(unique(d$design),function(des){i<-which(d$design==des);unlist(lapply(M9_SENS,function(k)i[c(which.min(o$effects[i,k]),which.max(o$effects[i,k]))]))}))
  sort(unique(c(first,stress,zero,extreme)))
}
m9_traces<-function(a,d,o){
  ids<-m9_trace_ids(a,d,o);ss<-ww<-cl<-list()
  for(i in ids){
    x<-m9_pair(a$worlds[d$world[i],],a$catalog$parameters[d$context_id[i],],a$cfg$constants,TRUE)
    for(side in c("actual","truth")){v<-x[[side]];m9_check(m9_near(v$v,o[[side]][i,])&&m9_near(v$class,o[[paste0("class_",side)]][i,,]),"selected full outcome replay")
      ss[[length(ss)+1]]<-data.frame(scenario=d$scenario[i],side=side,v$states);ww[[length(ww)+1]]<-data.frame(scenario=d$scenario[i],side=side,v$waves);cl[[length(cl)+1]]<-data.frame(scenario=d$scenario[i],side=side,group=M9_TYPES,as.data.frame(v$class[1,,]))}
  }
  list(manifest=transform(d[ids,],interpretation=M9_MARK),states=do.call(rbind,ss),waves=do.call(rbind,ww),classes=do.call(rbind,cl))
}
m9_finish<-function(a,d,o,root,out){
  hull<-m9_effect_hulls(a,d,o$effects);type<-m9_type_contrasts(a,d,o);stress<-m9_stress_pairs(a,d,o$effects);sens<-m9_sensitivity(a,d,o$effects);pol<-m9_policy(a,d,o);panelpol<-m9_panel_policy(a,d,o);trace<-m9_traces(a,d,o)
  if(!dir.exists(out)&&!dir.create(out,recursive=TRUE))stop("cannot create M9 output")
  write<-function(x,n)write.csv(x,file.path(out,n),row.names=FALSE,na="")
  saveRDS(o,file.path(out,"paired_metrics.rds"),compress="gzip",version=3)
  write(a$worlds,"worlds.csv");write(a$catalog$contexts,"contexts.csv");write(cbind(context_id=a$catalog$contexts$context_id,a$catalog$parameters),"context_parameters.csv");write(d,"scenarios.csv");write(m9_states(),"latent_states.csv")
  write(hull,"effect_hulls.csv");write(type,"type_contrasts.csv");write(stress,"stress_pairs.csv");write(sens,"sensitivity.csv");write(pol,"policy_robustness.csv");write(panelpol,"panel_policy_robustness.csv");write(trace$manifest,"trace_manifest.csv");write(trace$states,"trace_states.csv");write(trace$waves,"trace_waves.csv");write(trace$classes,"trace_classes.csv")
  write(a$receipt,"m5_input_receipt.csv");write(a$grids$main,"m5_factorial_grid.csv");write(a$grids$stress,"m5_stress_grid.csv")
  write(data.frame(estimand=c("actual_universal_facilitation","actual_day0_knowledge","actual_false_resume_prevalence","actual_commercial_integrity","actual_training_quality","actual_employer_externalities","causal_policy_effects","actual_social_welfare","equilibrium"),status="NOT_IDENTIFIED",interpretation=M9_MARK),"identification_status.csv")
  paths<-c(file.path(root,"config",paste0("m9-",c("levels","defaults","constants","panels","contexts","selection"),".csv")),file.path(root,"data","m9-evidence.csv"));stopifnot(all(file.copy(paths,out)))
  writeLines(c(M9_MARK,paste("Paired scenarios",nrow(d)),paste("Simulated scenario sides",2*nrow(d)),paste("Finite sensitivity rows",nrow(sens)),paste("Independently replayable trace pairs",nrow(trace$manifest)),paste("Traced waves",nrow(trace$waves)),paste("Traced latent state events",nrow(trace$states)),paste("R:",R.version.string),"No probability distribution over scenario settings, no actual prevalence, causal employer harm or social welfare identified."),file.path(out,"SUMMARY.txt"))
  invisible(list(hull=hull,policy=pol,sensitivity=sens))
}
m9_write<-function(root=".",m5="results-m5",out="results-m9"){
  if(file.exists(out)&&(!dir.exists(out)||length(list.files(out,all.files=TRUE,no..=TRUE))))stop("output directory must be new or empty")
  a<-m9_admit(root,m5);d<-m9_design(a);o<-m9_evaluate(a,d);m9_finish(a,d,o,root,out)
}
