#!/usr/bin/env Rscript
# Independent output checker. Deliberately does not source any model module.
args<-commandArgs(TRUE);out<-if(length(args))args[1]else"results-m11";root<-if(length(args)>1)args[2]else"."
rd<-function(p)read.csv(p,check.names=FALSE,stringsAsFactors=FALSE,na.strings=c("","NA"))
o<-function(p)rd(file.path(out,paste0(p,".csv")));s<-function(p)rd(file.path(root,p))
n<-0L;ck<-function(x,label){if(!isTRUE(x))stop("M11 verification: ",label,call.=FALSE);n<<-n+1L}
eq<-function(x,y,tol=1e-8){identical(dim(x),dim(y))&&length(x)==length(y)&&identical(as.vector(is.na(x)),as.vector(is.na(y)))&&all(abs(x-y)<=tol*pmax(1,abs(x),abs(y)),na.rm=TRUE)}
key<-function(d,k=names(d))do.call(paste,c(unname(d[k]),sep="|"))
receipt<-o("upstream_receipt");p<-file.path(root,receipt$file)
ck(nrow(receipt)==90&&!anyDuplicated(receipt$file)&&all(file.exists(p))&&all(file.info(p)$size==receipt$bytes)&&identical(unname(tools::md5sum(p)),receipt$md5),"90 actual input receipts")
for(z in c("evidence","estimands","hypotheses","axes"))ck(identical(o(z),rd(switch(z,evidence="data/m11-observations.csv",estimands="data/m11-estimands.csv",hypotheses="data/m11-hypotheses.csv",axes="config/m11-axes.csv"))),paste("frozen",z))
ck(nrow(o("estimands"))==15&&all(o("estimands")$status=="NOT_IDENTIFIED")&&identical(o("hypotheses")$status[1:9],s("results/m0_claims.csv")$status),"no empirical promotion")
S<-o("survey_selection");g<-c(1,1.5,2,3,5,10,0);rates<-c(1,.95,.8)
ns<-4200:5000;ns<-ns[2822*2000>=1323*ns&2822*2000<1325*ns]
ck(identical(ns,4260:4266)&&setequal(key(S,c("denominator","gamma","se_min","sp_min")),key(expand.grid(denominator=ns,gamma=g,se_min=rates,sp_min=rates)))&&nrow(S)==441,"survey full design")
for(i in seq_len(nrow(S))){
 r<-S[i,];p<-2822/r$denominator;v<-expand.grid(se=c(r$se_min,1),sp=c(r$sp_min,1));q<-(p+v$sp-1)/(v$se+v$sp-1);q<-q[q>=0&q<=1]
 b<-if(r$gamma==0)c(0,1)else range(plogis(outer(qlogis(q),c(-1,1)*log(r$gamma),"+")))
 ck(eq(c(r$reported,r$qlo,r$qhi,r$lower,r$upper,r$width,r$gamma_majority_tip),c(p,min(q),max(q),b,diff(b),max(1,exp(qlogis(min(q))))))&&r$majority_lower==(b[1]>.5),paste("survey corners",i))
}
A<-o("empirical_sensitivity");fs<-c("denominator","gamma","se_min","sp_min")
ck(nrow(A)==24&&!anyDuplicated(key(A,c("domain","metric","factor"))),"ANOVA coverage")
for(i in seq_len(nrow(A))){r<-A[i,];d<-if(r$domain=="all_gamma")S else S[S$gamma>0,];y<-d[[r$metric]];v<-mean((y-mean(y))^2)
 between<-function(k)mean((tapply(y,k,mean)-mean(y))^2)
 ck(r$cells==nrow(d)&&eq(c(r$design_variance,r$first_order,r$total_order),c(v,between(d[[r$factor]])/v,1-between(key(d,setdiff(fs,r$factor)))/v)),paste("ANOVA",i))}
M<-o("outcome_missingness");anchors<-c(SURVEY_NOREVEAL=.773,SURVEY_PROB_NO_DIFFICULTY=.48,SURVEY_PROB_FIRED=.031)
ck(nrow(M)==15&&setequal(key(M,c("id","coverage")),key(expand.grid(id=names(anchors),coverage=seq(0,1,.25)))),"missing outcome grid")
for(i in seq_len(nrow(M))){r<-M[i,];p<-anchors[[r$id]];h<-if(p==.48).005 else .0005;b<-range(outer(c(p-h,p+h)*r$coverage,c(0,1-r$coverage),"+"));ck(eq(c(r$reported,r$half_printed,r$lower,r$upper,r$width),c(p,h,b,diff(b))),paste("missing mixture",i))}
R<-o("review_selection");ck(identical(R$gamma,g),"review selection grid")
for(i in seq_len(nrow(R))){r<-R[i,];b<-if(r$gamma==0)c(0,1)else plogis(qlogis(.0052)+c(-1,1)*log(r$gamma));ck(eq(c(r$negative_review_anchor,r$lower,r$upper,r$width),c(.0052,b,diff(b))),paste("review selection",i))}
F<-o("firm_incidence");ck(nrow(F)==72&&setequal(key(F,c("firms_positive","reviews_per_firm","sensitivity","fp")),key(expand.grid(firms_positive=129:130,reviews_per_firm=c(5,20,100,500),sensitivity=c(.25,.5,1),fp=c(0,.002,.01)))),"firm exposure grid")
for(i in seq_len(nrow(F))){r<-F[i,];p<-1-(1-r$firms_positive/200)^(1/r$reviews_per_firm);fe<-p>=r$fp&&p<=r$sensitivity
 ck(r$firms==200&&r$feasible==fe&&eq(c(r$encounter,r$per_exposure_report,r$implied_p),c(r$firms_positive/200,p,if(fe)(p-r$fp)/(r$sensitivity-r$fp)else NA_real_)),paste("firm inversion",i))
 if(fe)ck(eq(1-(1-r$fp-(r$sensitivity-r$fp)*r$implied_p)^r$reviews_per_firm,r$encounter),"firm forward")
}
T<-o("study_missingness");ck(nrow(T)==20&&setequal(key(T,c("old_missing_inv","young_missing_inv")),key(expand.grid(old_missing_inv=0:3,young_missing_inv=0:4))),"all missing study allocations")
for(i in seq_len(nrow(T))){r<-T[i,];a<-5+r$old_missing_inv;b<-18+r$young_missing_inv;ck(eq(c(r$old_sent,r$young_sent,r$old_classified,r$young_classified,r$old_inv,r$young_inv,r$old_rate,r$young_rate,r$difference,r$overall),c(110,110,107,106,a,b,a/110,b/110,(b-a)/110,(a+b)/220)),paste("study",i))}
C<-o("case_capture");counts<-c(STATS_CASES=2602,ANTON_OFFER_2026=2550)
ck(nrow(C)==150&&setequal(key(C,c("anchor","enrollments","valid_fraction","capture_min")),key(expand.grid(anchor=names(counts),enrollments=c(2000,3000,5000,10000,20000),valid_fraction=c(0,.5,1),capture_min=c(0,.25,.5,.8,1)))),"unpooled cohort grid")
for(i in seq_len(nrow(C))){r<-C[i,];k<-counts[[r$anchor]]*r$valid_fraction;t<-0:r$enrollments;t<-t[t>=k&k>=r$capture_min*t];b<-if(length(t))range(t)/r$enrollments else c(NA_real_,NA_real_)
 ck(r$reported_cases==counts[[r$anchor]]&&r$K==k&&r$feasible==(length(t)>0)&&eq(c(r$lower,r$upper,r$causal_lower,r$causal_upper),c(b,b[1]-1,b[2])),paste("integer capture enumeration",i))}
# Summaries require source population identity, exact sign counts and valid extremal witnesses.
H<-o("model_hulls");E<-o("empirical_hulls");V<-o("model_facts");hseen<-eseen<-vseen<-integer()
hcheck<-function(d,i,v,ids,tol){
 ck(length(i)==1,"one hull key");r<-d[i,];ok<-is.finite(v);x<-v[ok];id<-as.character(ids[ok]);ck(eq(c(r$records,r$defined,r$negative,r$zero,r$positive),c(length(v),length(x),sum(x< -tol),sum(abs(x)<=tol),sum(x>tol))),paste("hull counts",r$metric))
 if(length(x)){ck(eq(c(r$lo,r$hi,r$mean),c(min(x),max(x),mean(x))),paste("hull statistics",r$metric));ck(r$lo_id%in%id&&r$hi_id%in%id&&eq(x[match(r$lo_id,id)],r$lo)&&eq(x[match(r$hi_id,id)],r$hi),"hull witness")}else ck(all(is.na(r[c("lo","hi","mean","lo_id","hi_id")])),"undefined hull")
}
eh<-function(f,p,m,x,ids=seq_along(x)){i<-which(E$family==f&E$profile==p&E$metric==m);hcheck(E,i,x,ids,1e-9);eseen<<-c(eseen,i)}
h<-function(a,b,c,x,ids=seq_along(x)){i<-which(H$model==a&H$domain==b&H$metric==c);tol<-if(grepl("^RUB",H$unit[i]))1e-4 else 1e-9;ck(H$sign_threshold[i]==tol,"sign threshold");hcheck(H,i,x,ids,tol);hseen<<-c(hseen,i)}
f<-function(a,b,c,x,y){i<-which(V$model==a&V$domain==b&V$metric==c);ck(length(i)==1&&V$count[i]==x&&V$eligible[i]==y,paste("fact",a,b,c));vseen<<-c(vseen,i)}
for(k in g)for(m in c("lower","upper","width","gamma_majority_tip")){i<-which(S$gamma==k);eh("survey",paste0("gamma=",k),m,S[[m]][i],i)}
for(k in names(anchors))for(m in c("lower","upper")){i<-which(M$id==k);eh("missing_outcome",k,m,M[[m]][i],i)}
for(k in c(5,20,100,500)){i<-which(F$reviews_per_firm==k);eh("firm_incidence",paste0("reviews=",k),"implied_p",F$implied_p[i],i)}
for(m in c("old_rate","young_rate","difference","overall"))eh("study","all_missing_allocations",m,T[[m]])
for(k in names(counts))for(N in unique(C$enrollments))for(m in c("lower","upper","causal_lower","causal_upper")){i<-which(C$anchor==k&C$enrollments==N);eh("case_capture",paste0(k,"|N=",N),m,C[[m]][i],i)}
ck(identical(sort(eseen),seq_len(nrow(E))),"all empirical hulls")
X<-o("source_exclusion");ck(nrow(X)==4&&setequal(X$excluded,c("none","platform_survey","hh_employers","habr_employers"))&&all(!X$actual_prevalence_identified)&&all(X$candidate_report==(X$excluded!="platform_survey"))&&all(X$employer_report)&&all(X$source_families==ifelse(X$excluded=="none",3,2)),"source exclusion")
f("M0","source_register","hypotheses",9,nrow(s("results/m0_claims.csv")));f("M0","source_register","numeric_observations",33,nrow(s("results/m0_observations.csv")))
z<-s("results/m1_offer_coverage.csv");for(k in names(counts)){i<-which(z$anchor_id==k);h("M1",k,"implied_enrollment",z$implied_enrollment[i],i)}
h("M1","review_selection","implied_dissatisfaction",s("results/m1_review_selection.csv")$implied_dissatisfaction)
h("M1","hypothetical_fee_examples","break_even_placement",s("results/m1_tariff_break_even.csv")$break_even_placement)
z<-s("results-m2/m2_capacity_constraints.csv");f("M2","expanded_stress","probability_domain_incompatible",sum(z$required_placement>1),nrow(z))
z<-s("results-m2/m2_sign_summary.csv");for(i in seq_len(nrow(z)))for(k in c("negative","positive"))f("M2",z$model_id[i],paste0(z$quantity[i],"_",k),z[[k]][i],z$n[i])
for(spec in list(c("3","paid","paid_weight","light_enrolled","placements","net_diff"),c("3","audit","audit","detected","placements","net_diff"),c("4","delay","start_lag","funding_gap","starts","mentor_net"),c("4","adaptive","adaptive","funding_gap","starts","mentor_net"),c("4","entry","entry_open","funding_gap","starts","mentor_net"))){
 a<-paste0("M",spec[1]);dir<-paste0("results-m",spec[1],"/m",spec[1]);z<-s(paste0(dir,"_paired_",spec[2],".csv"));raw<-s(paste0(dir,"_runs.csv"));k<-setdiff(names(z),c("metric","mean","sd","mcse","minimum","maximum","replicates","interpretation","contrast","low","high"))
 l<-raw[raw[[spec[3]]]==unique(z$low),];u<-raw[raw[[spec[3]]]==unique(z$high),];ids<-key(l,c(k,"seed"));j<-match(ids,key(u,c(k,"seed")));ck(!anyNA(j)&&!anyDuplicated(j),"raw pair matching");u<-u[j,]
 for(m in spec[-(1:3)]){v<-u[[m]]-l[[m]];w<-z[z$metric==m,];gr<-key(l,k);re<-tapply(v,gr,mean);ix<-match(key(w,k),names(re));bound<-tapply(pmax(abs(l[[m]]),abs(u[[m]])),gr,max);ck(!anyNA(ix)&&all(abs(w$mean-re[ix])<=pmax(1e-9,2e-14*bound[ix])),"paired cell arithmetic")
 h(a,paste0(spec[2],"_cell_means"),m,w$mean,key(w,k));h(a,paste0(spec[2],"_matched_seeds"),m,v,ids)}
}
for(path in c("results-m4-comparators/nominal_scenarios.csv","results-m4-wave2/nominal_scenarios.csv","results-m5/nominal_all_tariffs.csv")){z<-s(path);f(if(grepl("m5",path))"M5"else"M4",dirname(path),"unique_tariff_ids",length(unique(z$tariff_id)),nrow(z))}
z<-s("results-m5/missingness_paired_contrasts.csv");x<-s("results-m5/factorial_raw.csv");ids<-paste(z$cell_cheap,z$market,z$seed,sep="|");j<-match(ids,key(x,c("cell","market","seed")));l<-match(paste(z$cell_expensive,z$market,z$seed,sep="|"),key(x,c("cell","market","seed")));ck(!anyNA(j)&&!anyNA(l),"M5 pairs")
for(m in c("enrolled","placed","gross","contribution","collected_post")){v<-x[[m]][l]-x[[m]][j];ck(eq(v,z[[paste0("delta_",m)]]),"M5 delta");h("M5","all_missingness_matched_seeds",paste0("expensive_minus_cheap_",m),v,ids);for(k in unique(z$market)){i<-which(z$market==k);h("M5",paste0("missingness_",k),paste0("expensive_minus_cheap_",m),v[i],ids[i])}}
z<-s("results-m5/coverage.csv");for(k in unique(z$evidence)){i<-which(z$evidence==k);h("M5",paste0("roster_",k),"missing_menu_fraction",z$missing_menu_slots[i]/z$roster_count[i],z$market[i])}
z<-s("results-m6/market_bounds.csv");u<-s("results-m6/universal_preference.csv")
for(k in c("main","stress","all")){for(b in c("B_G","B_W","G_W")){i<-which(z$scope==k&z$contrast==b);ids<-key(z[i,],c("regime","market","scope","contrast"));for(m in c("lower","upper"))h("M6",paste0("legacy_",k),paste0(b,"_",m),z[[m]][i],ids);f("M6",paste0("legacy_",k),paste0(b,"_strict_positive_hull"),sum(z$lower[i]>1e-9),length(i))}
 for(b in c("W","G","B")){i<-which(u$scope==k&u$practice==b);f("M6",paste0("legacy_",k),paste0(b,"_weak_best_all_specialties"),sum(u$all_specialties_weak_best[i]),length(i))}}
z<-s("results-m7/market_outcomes.csv");for(k in c("reference","policy","stress")){i<-which(z$design==k&z$scope=="all");f("M7",paste0("legacy_",k),"W_displacement_records",sum(z$W_disp_count[i]),sum(z$nonempty[i]));f("M7",paste0("legacy_",k),"empty_records",sum(z$empty[i]),sum(z$defined[i]))}
z<-s("results-m7/paired_policy.csv");for(k in c("main","stress","all"))for(b in c("capital","entry","lag","visibility"))for(m in c("W_capacity_mean","served_mean","W_displacement_count_fraction")){i<-which(z$scope==k&z$factor==b&z$metric==m);h("M7",paste0("legacy_",k,"_",b),m,z$mean_difference[i],key(z[i,],c("low_policy","high_policy","regime","market")))}
z<-s("results-m8/falsification.csv");ck(identical(z,o("adversarial_status")),"M8 all status rows");for(i in seq_len(nrow(z)))f("M8",z$domain[i],z$target[i],z$counterexamples[i],z$eligible[i])
d<-s("results-m9/scenarios.csv");ct<-s("results-m9/contexts.csv");w<-s("results-m9/worlds.csv");x<-readRDS(file.path(root,"results-m9/paired_metrics.rds"));delta<-x$actual-x$truth;ctx<-ct$context[d$context_id];salary<-w$salary[d$world]
ee<-list(outside_hire_loss=-delta[,"outside_hires"],outside_retained_loss=-delta[,"outside_retained"],employer_surplus_loss=-delta[,"employer_surplus"]/salary,employer_nonwage_cost_excess=delta[,"nonwage_cost"]/salary,resource_balance_gain=delta[,"resource_balance"]/salary,mentor_contribution_gain=delta[,"mentor_contribution"]/salary)
for(k in c("p01","p08","near","zero","core","response")){i<-if(k%in%c("core","response"))which(d$design==k)else which(ctx==k);for(m in names(ee)){h("M9",k,m,ee[[m]][i],d$scenario[i]);if(k%in%c("p01","p08")){j<-i[w$vac[d$world[i]]>0];h("M9",paste0(k,"_active"),m,ee[[m]][j],d$scenario[j])}}}
rm(x,delta,ee);invisible(gc())
d<-s("results-m10/scenarios.csv");ct<-s("results-m10/contexts.csv");w<-s("results-m10/worlds.csv");p<-s("results-m10/parameters.csv");e<-s("results-m10/effects.csv");x<-readRDS(file.path(root,"results-m10/trajectories.rds"));active<-w$vac[d$world]>0;endo<-p$a_rate[d$context_id]>0;ctx<-ct$context[d$context_id]
distinct<-active&endo&apply(x$drift[,1:2,drop=FALSE],1,max)<=1e-5&abs(x$end[,2,"a"]-x$end[,1,"a"])>=.1&abs(x$late[,2,"inflation"]-x$late[,1,"inflation"])>=.01
# Endogenous high-start actual branch versus matched truthful branch.
ee<-list(novice_loss=x$late[,4,"novice_retained"]-x$late[,2,"novice_retained"],employer_loss=x$late[,4,"employer_surplus"]-x$late[,2,"employer_surplus"],cost_excess=x$late[,2,"nonwage_cost"]-x$late[,4,"nonwage_cost"],inflation=x$late[,2,"inflation"],a_end=x$end[,2,"a"],basin_gap=x$end[,2,"a"]-x$end[,1,"a"],resource_gain=x$late[,2,"resource_balance"]-x$late[,4,"resource_balance"])
for(k in c("baseline_adaptive","baseline_skills","small_outside","core","pulse")){i<-which((if(k%in%c("core","pulse"))d$design==k else ctx==k)&active);f("M10",k,"distinct_active_endpoints",sum(distinct[i]),length(i));for(m in names(ee))h("M10",paste0(k,"_active"),m,ee[[m]][i],d$scenario[i])}
z<-s("results-m10/stress_pairs.csv");i<-which(z$context=="temporary_skills");b<-z$base[i];j<-z$scenario[i];pers<-active[j]&endo[j]&x$drift[j,2]<=1e-5&x$drift[b,2]<=1e-5&abs(ee$a_end[j]-ee$a_end[b])>=.1&abs(ee$inflation[j]-ee$inflation[b])>=.01
f("M10","temporary_skills","persistent_pulse",sum(pers),sum(active[j]))
ck(nrow(H)==228&&identical(sort(hseen),seq_len(nrow(H)))&&nrow(V)==84&&identical(sort(vseen),seq_len(nrow(V))),"all synthesis hulls and facts")
P<-o("policy_robustness");seen<-integer()
pc<-function(model,domain,policy,objective,records,regret,minimum,witness){i<-which(P$model==model&P$domain==domain&P$policy==policy&P$objective==objective);ck(length(i)==1&&eq(c(P$records[i],P$max_regret[i],P$minimum[i]),c(records,regret,minimum))&&P$witness[i]==as.character(witness),"policy correspondence");seen<<-c(seen,i)}
z<-s("results-m8/policy_robustness.csv");z<-z[z$market=="ALL_SPECIALTIES_WORST"&z$subset=="all",];for(i in seq_len(nrow(z)))for(k in c("Wcap","Wserved","served"))pc("M8",z$domain[i],z$policy[i],k,z$scenarios[i],z[[paste0("regret_",k)]][i],z[[paste0("min_",k)]][i],z[[paste0("regret_",k,"_id")]][i])
for(path in c("results-m9/policy_robustness.csv","results-m9/panel_policy_robustness.csv")){z<-s(path);z<-z[z$market=="ALL_SPECIALTIES_WORST",];for(i in seq_len(nrow(z)))for(k in c("employer_surplus","outside_retained","mentored_retained"))pc("M9",if("domain"%in%names(z))paste0("exploratory_",z$domain[i])else"universal_sweep",z$policy[i],k,if("domain"%in%names(z))z$comparison_records[i]else z$worlds[i],z[[paste0("regret_",k)]][i],z[[paste0("min_",k)]][i],z[[paste0("regret_",k,"_id")]][i])}
z<-s("results-m10/policy_regret.csv");z<-z[z$market=="ALL_SPECIALTIES",];for(i in seq_len(nrow(z)))pc("M10",z$design[i],z$policy[i],z$objective[i],z$records[i],z$max_regret[i],z$minimum[i],z$witness[i])
ck(nrow(P)==399&&identical(sort(seen),seq_len(nrow(P))),"all separate policy rows");g<-key(P,c("model","domain","objective"));best<-tapply(P$max_regret,g,min);ck(all(P$minimax==(abs(P$max_regret-best[g])<=1e-9))&&all(P$zero_regret==(abs(P$max_regret)<=1e-9)),"separate minimax objectives")
cat("PASS:",n,"independent M11 output checks (empirical design, all hulls, facts, policies and receipt correspondence)\n")
