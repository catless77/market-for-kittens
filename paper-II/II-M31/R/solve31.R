solve31<-function(x,dest,panel=NULL,context=NULL){
 y<-subset22(x,SC23,"full");original<-bank23(y);d<-x$X$d;D<-design27();reg<-regimes23()
 prior<-setNames(lapply(c("master","tree","policy_rules","policy_catalog","candidate_catalog","candidate_support","anchors","posteriors","questions","best_question"),old31),c("master","tree","policy_rules","policy_catalog","candidate_catalog","candidate_support","anchors","posteriors","questions","best_question"))
 rootQ<-rd11("baseline/m28/expected","queries");Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
 vd<-vertices31();cd<-paircells31();cells<-unique(cd[c("preference_id","q1","a1","q2","a2","cell_id")])
 for(n in c("design","preference_design","vertex_design","question_design","pair_design","tree_design","leaf_design","cost_design","budget","regimes","coverage"))put(n,switch(n,design=D,preference_design=pref28(),vertex_design=vd,question_design=questions30(),pair_design=cd,tree_design=trees31(),leaf_design=leaves31(),cost_design=costs31(),budget=budget31(),regimes=reg,coverage=old31("coverage")))
 if(!is.null(panel))gate9(panel%in%D$panel,"M31_PANEL")
 if(!is.null(context))gate9(context%in%D$context_id,"M31_CONTEXT")
 for(di in which((is.null(panel)|D$panel%in%panel)&(is.null(context)|D$context_id%in%context))){
  ca<-D[di,];id<-ca$context_id;get<-function(n)prior[[n]][prior[[n]]$context_id==id,]
  seed<-get("master")$environment;master<-NULL
  for(e in seed){
   r<-sub("[|].*$","",e);world<-sub("^[^|]+[|]","",e);z<-extend26(world23(y,original,reg[match(r,reg$regime),],world),ca)
   if(is.null(master))master<-z else{master$worlds<-rbind(master$worlds,z$worlds);master$kernels<-rbind(master$kernels,z$kernels)}
  }
  g<-graph27(d,master,ca,y$ids,"hidden");gate9(identical(g$env,seed),"M31_MASTER");put("master",get("master"));put("tree",get("tree"))
  p<-policybank29(g);pc<-get("policy_catalog");pr<-get("policy_rules");cc<-get("candidate_catalog")
  for(k in pc$policy_id){rid<-register29(p,rule29(g,pr[pr$policy_id==k,]),"M30");gate9(rid==k&&near9(p$G[[k]],as.numeric(pc[pc$policy_id==k,metrics27]),1e-9),"M31_WARM")}
  a0<-get("anchors");A<-vd;for(n in c("lower","upper","lp_upper","convex_upper"))A[[n]]<-NA_real_;A$lower_candidate<-""
  for(i in 1:16){A$lower[i]<-a0$lower[i];A$upper[i]<-a0$upper[i];A$lower_candidate[i]<-a0$lower_candidate[i]}
  save_solve<-function(s,kind,target){
   sid<-paste(id,kind,target,sep=":");key<-data.frame(context_id=id,solve_id=sid)
   put("solves",cbind(key,data.frame(kind=kind,target=target,cap=s$spec$cap,payoff_primal=s$primal,payoff_upper=s$dual,price=s$price,pricing_gap=s$gap,iterations=s$it,phase_status=s$phase),as.data.frame(as.list(s$G))))
   put("solve_support",tag11(key,data.frame(policy_id=s$ids,lambda=s$lambda)))
   put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)))
  }
  eligible<-cc[cc$feasible,];gate9(nrow(eligible)>0,"M31_ELIGIBLE")
  for(i in 17:18){
   a<-A[i,];b<-a;b$lower<-b$upper<-0;sid<-paste(id,"ANCHOR",a$objective_id,sep=":")
   s<-solve_lp30(p,b,ca$cap,sid);save_solve(s,"ANCHOR",a$objective_id)
   A$lp_upper[i]<-s$dual-K28;A$convex_upper[i]<-mean(A$upper[match(c(a$parent1,a$parent2),A$objective_id)]);A$upper[i]<-min(A$lp_upper[i],A$convex_upper[i])
   score<-as.numeric(as.matrix(eligible[min27])%*%weights30(a));j<-which.max(score);A$lower[i]<-score[j];A$lower_candidate[i]<-eligible$candidate_id[j]
  }
  A$gap<-A$upper-A$lower;gate9(all(A$gap>=-TOL24)&&max(A$upper)+20/7<K28,"M31_ANCHOR_INTERVAL");A$status<-ifelse(A$gap<=TOL24,"CLOSED_NUMERIC","BOUNDED")
  put("anchors",tag11(data.frame(context_id=id),A))
  P<-get("posteriors")
  for(i in seq_len(nrow(cells))){
   c0<-cells[i,];b<-A[match(cd$objective_id[cd$cell_id==c0$cell_id],A$objective_id),]
   s<-solve_lp30(p,b,ca$cap,paste(id,"CELL",c0$cell_id,sep=":"));save_solve(s,"CELL",c0$cell_id)
   lo<-max(0,K28-s$dual);m<-mix_hull31(cc,b)
   ps<-P[match(c(paste(c0$preference_id,c0$q1,c0$a1,sep=":"),paste(c0$preference_id,c0$q2,c0$a2,sep=":")),P$cell_id),]
   v<-c(m$upper,ps$upper);j<-which.min(v);hi<-v[j]
   w<-if(j==1)m$support else data.frame(candidate_id=ps$witness_candidate[j-1L],lambda=1)
   gate9(lo<=hi+TOL24&&m$G["D"]<=ca$cap+EPS22,"M31_PAIR_INTERVAL")
   z<-cbind(data.frame(context_id=id),c0,data.frame(lower=lo,upper=hi,gap=hi-lo,status=if(hi-lo<=TOL24)"CLOSED_NUMERIC"else"BOUNDED",hull_upper=m$upper,hull_payoff=m$hull_payoff,hull_offset=m$offset,hull_status=m$status,upper_source=c("HULL","PARENT1","PARENT2")[j],parent1_upper=ps$upper[1],parent2_upper=ps$upper[2]),as.data.frame(as.list(m$G)))
   put("pair_posteriors",z);put("hull_support",tag11(data.frame(context_id=id,cell_id=c0$cell_id),m$support));put("witness_support",tag11(data.frame(context_id=id,cell_id=c0$cell_id),w));if(nrow(m$dual))put("hull_dual",tag11(data.frame(context_id=id,cell_id=c0$cell_id),m$dual))
  }
  for(k in names(p$rules)){
   put("policy_catalog",cbind(data.frame(context_id=id,policy_id=k,source=p$source[match(k,names(p$rules))],first_action=p$rules[[k]]$action[1],rule_count=nrow(p$rules[[k]])),as.data.frame(as.list(p$G[[k]]))))
   put("policy_rules",tag11(data.frame(context_id=id,policy_id=k),p$rules[[k]]))
  }
  cat("context",id,"18 globally priced LPs; 16 pair cells; zero new full replays\n");flush.console();rm(p,g,master);invisible(gc())
 }
 dir.create(dest,recursive=TRUE,showWarnings=FALSE);for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 invisible(Z)
}
