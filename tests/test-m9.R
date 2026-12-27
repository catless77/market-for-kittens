for(f in c("m5","m6"))source(paste0("R/",f,".R"),encoding="UTF-8")
source(Sys.getenv("M9_CODE","R/m9.R"))
n<-0L;ck<-function(x,msg){if(!isTRUE(x))stop("FAIL M9: ",msg,call.=FALSE);n<<-n+1L}
eq<-function(x,y,tol=1e-8)length(x)==length(y)&&all(abs(as.numeric(x)-as.numeric(y))<=tol*pmax(1,abs(as.numeric(x)),abs(as.numeric(y))))
cfg<-m9_config();cat<-m9_catalog(cfg);c<-cfg$constants;ps<-cat$parameters[cat$contexts$context=="p01",]
w<-data.frame(world=1,scope="main",cell=1,market="GO",seed=270501,enrolled=100,royalty=.1,F=50000,A=30000,D=40000,V=65000,q0=.6,completed=80,placed=25,monthly_offer_cap=1,anchor=200000,salary_scale=1,salary=200000,complete=.8,vac=.25,due=120000,q=.6)
s<-m9_states();ck(nrow(s)==28&&all(s$Fstar==0|s$group%in%c("G","B"))&&!anyDuplicated(m6_key(s,c("group","Fstar","experience","skill"))),"relational latent taxonomy")
ck(nrow(cat$contexts)==4651&&identical(as.integer(table(factor(cat$contexts$design,levels=c("core","response","sweep","stress")))),c(2304L,2304L,10L,33L)),"exact catalog")
for(i in seq_len(nrow(cat$parameters))){
  p<-cat$parameters[i,];pop<-m9_population(w,p,c,s)
  ck(eq(sum(pop$share),1)&&eq(sum(pop$share[,c("G","B")]),p$fac)&&eq(sum(pop$share[,c("W","X")]),1-p$fac),"support/commercial composition")
  ck(eq(pop$share[,"W"],(1-p$fac)*p$c0)&&eq(pop$share[,"G"],p$fac*p$c1)&&eq(sum(pop$known),p$fac*p$c1+p$fac*(1-p$c1)*p$kB),"conditional integrity and knowledge")
  g<-s$group=="G";b<-s$group=="B";f<-s$Fstar==1
  ck(eq(sum(pop$m[,g&f]),pop$complete[,"G"]*p$adopt)&&eq(sum(pop$m[,b&f]),pop$complete[,"B"]*p$adopt*(p$kB+(1-p$kB)*c$late_adoption)),"adoption conditional on support and prior knowledge")
}
p<-ps;p$fac<-.6;p$c0<-.8;p$c1<-.3;p$kB<-.5;p$adopt<-.65;p$lC0<-.65
pop<-m9_population(w,p,c,s)
ck(eq(pop$share,c(.32,.18,.08,.42))&&eq(sum(pop$known),.39),"hand-calculated dyadic mixture")
ck(eq(sum(pop$m),w$complete*p$out_ratio+sum(pop$complete)),"same outside cohort independent of mentor completion")
# Within declared category a hidden variable cannot change interview probability.
e<-matrix(c(.2,.3,.5,1),1);h<-c(FALSE,FALSE,TRUE,TRUE);x<-m9_interviews(e,h,.7,.8,3)
ck(eq(sum(x),.7)&&eq(x[1,1]/e[1,1],x[1,2]/e[1,2])&&eq(x[1,3]/e[1,3],x[1,4]/e[1,4])&&x[1,3]/e[1,3]>x[1,1]/e[1,1],"observable-only weighted allocation")
ck(eq(m9_interviews(e,h,100,.8,3),e)&&eq(m9_interviews(e,h,0,.8,3),rep(0,4)),"capped allocation boundaries")
ck(eq(m9_interviews(e,h,.8,.8,0),e*.4),"neutral allocation independent of claims")
ck(eq(m9_trust(.8,2,.5,.5),.775)&&eq(m9_trust(.8,0,0,.5),.8)&&eq(m9_trust(.8,2,.5,0),.8),"observed-flag learning")
base<-m9_pair(w,ps,c,TRUE);a<-base$actual$v;b<-base$truth$v
ck(eq(a[,"support_enrolled"],1)&&eq(a[,"known_support_enrolled"],1)&&eq(a[,"false_applicants"],a[,"mentored_applicants"])&&b[,"false_applicants"]==0,"universal support/knowledge/adoption boundary")
ck(all(base$actual$class[1,c("W","X"),"enrolled"]==0)&&eq(base$actual$class[1,"G","enrolled"],.75)&&eq(base$actual$class[1,"B","enrolled"],.25),"universal does not imply client deception")
ck(eq(base$actual$states$declared,pmax(base$actual$states$experience,base$actual$states$Fstar))&&eq(base$truth$states$declared,base$truth$states$experience),"paired true signal intervention")
ck(eq(base$actual$states$pool,base$truth$states$pool),"paired latent population")
for(v in list(base$actual$states,base$truth$states)){
  for(gg in split(seq_len(nrow(v)),paste(v$wave,v$declared))){i<-gg[v$eligible[gg]>0];if(length(i)>1)ck(diff(range(v$interviewed[i]/v$eligible[i]))<1e-8,"interview information seam")}
  ck(eq(v$passed,v$interviewed*ifelse(v$skill==1,ps$pass_hi,ps$pass_lo)),"assessment observation seam")
  ck(eq(v$discovery_sep,(v$hires-v$performance_fail)*v$actual_false*ps$post_detect*c$post_sep_given_detect),"separation conditional on performance survival")
}
ck(a[,"outside_hires"]<b[,"outside_hires"]&&base$effects[,"outside_hire_loss"]>0,"signed outside displacement hand witness")
ck(eq(base$effects[,"employer_surplus_loss"],(b[,"employer_surplus"]-a[,"employer_surplus"])/w$salary),"employer surplus direction")
ck(eq(base$effects[,"resource_balance_gain"],(a[,"resource_balance"]-b[,"resource_balance"])/w$salary),"resource balance direction")
ck(eq(a[,"resource_balance"],a[,"employer_surplus"]+a[,"mentee_cash"]+a[,"outside_wages"]+a[,"mentor_contribution"]+a[,"platform_royalty"]),"transfer cancellation fixture")
ck(eq(a[,"performance_fail"]+a[,"discovery_sep"]+a[,"retained"],a[,"hires"]),"mutually exclusive separation causes")
ck(eq(a[,"mentored_hires"]+a[,"outside_hires"],a[,"hires"]),"candidate partitions")
ck(eq(base$actual$class[1,"B","hidden_charge"],.25*w$F*ps$hidden)&&eq(base$actual$class[1,"G","hidden_charge"],0),"commercial hidden fee not employer support")
ck(eq(a[,"post_collected"],sum(base$actual$class[1,,"post_collected"]))&&a[,"post_collected"]<=a[,"post_assessed"],"contingent cash bound")
ck(eq(a[,"post_collected"],(a[,"mentored_retained"]+(a[,"mentored_hires"]-a[,"mentored_retained"])*ps$post_fail)*w$due*w$q),"retention-linked collection")
ck(eq(a[,"refund"],.25*w$F*ps$hidden*ps$recover),"hidden fee recovery")
p<-ps;p$fac<-0;q<-m9_pair(w,p,c);ck(eq(q$actual$v,q$truth$v)&&all(q$effects==0),"no-fabrication paired identity")
p<-ps;p$adopt<-0;q<-m9_pair(w,p,c);ck(sum(q$actual$v[,"false_applicants"])==0&&eq(q$actual$v,q$truth$v),"instruction not actual fabrication")
p<-ps;p$cred_weight<-0;p$verify<-0;p$post_detect<-0;q<-m9_pair(w,p,c)
same<-setdiff(M9_METRICS,c("false_applicants","false_claim_hires"))
ck(eq(q$actual$v[,same],q$truth$v[,same])&&eq(q$effects[,setdiff(M9_EFFECTS,"false_claim_hires")],rep(0,length(M9_EFFECTS)-1)),"neutral information/no-discovery negative control")
p<-ps;p$verify<-1;p$verify_sens<-1;p$verify_fp<-0;q<-m9_pair(w,p,c)
ck(eq(q$actual$v[,"detected"],q$actual$v[,"mentored_applicants"])&&q$actual$v[,"mentored_hires"]==0&&q$actual$v[,"false_flags"]==0,"perfect verification boundary")
p<-ps;p$learn<-.5;p$verify<-.5;q<-m9_pair(w,p,c,TRUE)
ck(eq(q$actual$states$flags,q$actual$states$verified*ifelse(q$actual$states$actual_false==1,p$verify_sens,p$verify_fp)),"verification false-positive accounting")
ck(q$actual$v[,"trust_final"]<q$truth$v[,"trust_final"]&&eq(q$actual$waves$trust_close, m9_trust(q$actual$waves$trust_open,as.numeric(tapply(q$actual$states$verified*q$actual$states$declared,q$actual$states$wave,sum)),as.numeric(tapply(q$actual$states$flags*q$actual$states$declared,q$actual$states$wave,sum)),p$learn)),"trust responds only to observed audit flags")
p<-ps;p$reopen<-0;q<-m9_pair(w,p,c,TRUE);ck(eq(q$actual$waves$vacancies,rep(w$vac,p$waves)),"closed replacement flow")
q<-m9_pair(w,ps,c,TRUE);ck(eq(q$actual$waves$vac_next,w$vac+ps$reopen*(q$actual$waves$performance_fail+q$actual$waves$discovery_sep)),"replacement vacancy recursion")
w0<-w;w0$vac<-0;w0$due<-NA;w0$q<-0;p<-ps;p$verify<-1;q<-m9_pair(w0,p,c)
ck(all(q$actual$v[,c("screened","verified","interviewed","hires","retained","nonwage_cost","post_assessed","post_collected")]==0)&&q$actual$v[,"trust_final"]==c$trust_initial,"zero vacancy no screening or cash")
wbad<-w;wbad$due<-NA
err<-tryCatch({m9_pair(wbad,ps,c);""},error=conditionMessage)
ck(grepl("missing post exposure cannot accompany hiring",err,fixed=TRUE),"reject missing fee with hires")
# Relative quality is independent of integrity; reverse profile changes competence ordering.
p<-ps;p$qC1<-.2;p$qC0<-.65;pop<-m9_population(w,p,c,s);ck(sum(pop$m[,s$group=="B"&s$skill==1])/pop$complete[,"B"]>sum(pop$m[,s$group=="G"&s$skill==1])/pop$complete[,"G"],"competence not equated with integrity")
# Balanced known fixture: main/interaction; constant metric undef.
lev<-expand.grid(a=0:1,b=0:1);y<-cbind(main=lev$a,interaction=(2*lev$a-1)*(2*lev$b-1),constant=1);z<-m9_indices(y,lev)
ck(eq(z$first_order[z$metric=="main"&z$factor=="a"],1)&&eq(z$total_order[z$metric=="main"&z$factor=="b"],0)&&eq(z$total_order[z$metric=="interaction"],c(1,1))&&all(is.na(z$first_order[z$metric=="constant"])),"finite factorial sensitivity fixture")
ck(identical(m9_hull(c(-1,0,2,NA),1:4)[c("negative","zero","positive","defined")],data.frame(negative=1L,zero=1L,positive=1L,defined=3L)),"signed outcome hull")
cat("PASS:",n,"M9 taxonomy, population, paired information, accounting and sensitivity assertions\n")
