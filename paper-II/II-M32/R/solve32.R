solve32<-function(x,dest,panel=NULL,context=NULL){
 y<-subset22(x,SC23,"full");original<-bank23(y);d<-x$X$d;D<-design27();reg<-regimes23()
 prev<-setNames(lapply(c("master","tree","policy_rules","policy_catalog","anchors","pair_posteriors"),old32),c("master","tree","policy_rules","policy_catalog","anchors","pair_posteriors"))
 prior<-setNames(lapply(c("candidate_catalog","prior_bindings"),old31),c("candidate_catalog","prior_bindings"))
 rootQ<-rd11("baseline/m28/expected","queries");Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
 U<-union32();spec<-union_spec32()
 shared<-list(design=D,preference_design=pref28(),vertex_design=vertices31(),question_design=questions30(),pair_design=paircells31(),tree_design=trees31(),leaf_design=leaf_design32(),error_design=errors32(),profile_design=profiles32(),cost_design=costdesign32(),union_design=U,union_spec=spec,coverage=old32("coverage"),regimes=reg,budget=data.frame(global_price_budget=PRICE29,new_full_replay_budget=0L,max_questions=2L,close_tolerance=TOL24,material_margin=MARGIN32))
 for(n in names(shared))put(n,shared[[n]])
 if(!is.null(panel))gate9(panel%in%D$panel,"M32_PANEL")
 if(!is.null(context))gate9(context%in%D$context_id,"M32_CONTEXT")
 for(di in which((is.null(panel)|D$panel%in%panel)&(is.null(context)|D$context_id%in%context))){
  ca<-D[di,];id<-ca$context_id;get<-function(n)prev[[n]][prev[[n]]$context_id==id,]
  seed<-get("master")$environment;master<-NULL
  for(e in seed){
   r<-sub("[|].*$","",e);world<-sub("^[^|]+[|]","",e);z<-extend26(world23(y,original,reg[match(r,reg$regime),],world),ca)
   if(is.null(master))master<-z else{master$worlds<-rbind(master$worlds,z$worlds);master$kernels<-rbind(master$kernels,z$kernels)}
  }
  g<-graph27(d,master,ca,y$ids,"hidden");gate9(identical(g$env,seed),"M32_MASTER");put("master",get("master"));put("tree",get("tree"))
  p<-policybank29(g);pc<-get("policy_catalog");pr<-get("policy_rules");cc<-prior$candidate_catalog[prior$candidate_catalog$context_id==id,]
  for(k in pc$policy_id){rid<-register29(p,rule29(g,pr[pr$policy_id==k,]),"M31");gate9(rid==k&&near9(p$G[[k]],as.numeric(pc[pc$policy_id==k,metrics27]),1e-9),"M32_WARM")}
  A<-get("anchors");P<-get("pair_posteriors");put("anchors",A)
  for(i in seq_len(nrow(spec))){
   a<-spec[i,];u<-U[U$report_id==a$report_id,];b<-A[match(unique(u$objective_id),A$objective_id),]
   r<-rootQ[rootQ$context_id==id&rootQ$preference_id==a$preference_id,];rk<-root_candidate32(id,a$preference_id)
   pp<-P[match(unique(u$truth_cell),P$cell_id),];gate9(nrow(pp)==3&&!anyNA(pp$cell_id),"M32_UNION_TRUTH")
   cl<-max(pp$lower);k0<-data.frame(context_id=id,report_id=a$report_id)
   base<-data.frame(context_id=id,preference_id=a$preference_id,report_id=a$report_id,source=a$source,vertices=nrow(b),constituent_lower=cl,root_lower=r$lower,root_upper=r$upper,root_candidate=rk)
   if(a$source=="ROOT_EQUIVALENT"){
    lo<-r$lower;hi<-r$upper
    post<-cbind(base,data.frame(lower=lo,upper=hi,gap=hi-lo,status=if(hi-lo<=TOL24)"CLOSED_NUMERIC"else"BOUNDED",lp_lower=NA_real_,hull_upper=NA_real_,hull_payoff=NA_real_,hull_offset=NA_real_,hull_status="NOT_NEEDED",upper_source="ROOT"))
    w<-data.frame(candidate_id=rk,lambda=1)
   }else{
    sid<-paste(id,"UNION",a$report_id,sep=":");key<-data.frame(context_id=id,solve_id=sid)
    s<-solve_lp30(p,b,ca$cap,sid);lp<-max(0,K28-s$dual);lo<-max(lp,cl)
    put("solves",cbind(key,data.frame(kind="UNION",target=a$report_id,cap=s$spec$cap,payoff_primal=s$primal,payoff_upper=s$dual,price=s$price,pricing_gap=s$gap,iterations=s$it,phase_status=s$phase),as.data.frame(as.list(s$G))))
    put("solve_support",tag11(key,data.frame(policy_id=s$ids,lambda=s$lambda)))
    put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)))
    m<-mix_hull31(cc,b);hi<-min(m$upper,r$upper);us<-if(m$upper<=r$upper)"HULL"else"ROOT"
    w<-if(us=="HULL")m$support else data.frame(candidate_id=rk,lambda=1)
    gate9(lo<=hi+TOL24&&m$G["D"]<=ca$cap+EPS22,"M32_UNION_INTERVAL")
    post<-cbind(base,data.frame(lower=lo,upper=hi,gap=hi-lo,status=if(hi-lo<=TOL24)"CLOSED_NUMERIC"else"BOUNDED",lp_lower=lp,hull_upper=m$upper,hull_payoff=m$hull_payoff,hull_offset=m$offset,hull_status=m$status,upper_source=us))
    put("hull_support",tag11(k0,m$support));if(nrow(m$dual))put("hull_dual",tag11(k0,m$dual))
   }
   put("union_posteriors",post);put("witness_support",tag11(k0,w))
  }
  for(k in names(p$rules)){
   put("policy_catalog",cbind(data.frame(context_id=id,policy_id=k,source=p$source[match(k,names(p$rules))],first_action=p$rules[[k]]$action[1],rule_count=nrow(p$rules[[k]])),as.data.frame(as.list(p$G[[k]]))))
   put("policy_rules",tag11(data.frame(context_id=id,policy_id=k),p$rules[[k]]))
  }
  cat("II-M32",id,"8 priced unions, 8 root-equivalent unions; zero new full replays\n");flush.console();rm(p,g,master);invisible(gc())
 }
 dir.create(dest,recursive=TRUE,showWarnings=FALSE);for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 invisible(Z)
}
