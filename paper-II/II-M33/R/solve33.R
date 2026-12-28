source("R/retry33.R")
solve33<-function(x,dest,panel=NULL,context=NULL){
 y<-subset22(x,SC23,"full");original<-bank23(y);d<-x$X$d;D<-design27();reg<-regimes23()
 prev<-setNames(lapply(c("master","tree","policy_rules","policy_catalog","anchors"),old33),c("master","tree","policy_rules","policy_catalog","anchors"))
 eligible0<-old31("candidate_catalog");P0<-old31("posteriors");P1<-old32("pair_posteriors");R<-rd11("baseline/m28/expected","queries");Z<-list();put<-function(n,z){if(nrow(z))Z[[n]][[length(Z[[n]])+1L]]<<-z}
 geom<-geometry33();vd<-geom$vertices;cd<-geom$cells;N<-imprecision33();cells<-unique(cd[c("noise_id","preference_id","cell_id")])
 decomp<-bind9(lapply(which(vd$source=="NEW"),function(i)tag11(vd[i,"objective_id",drop=FALSE],decomp33(vd[i,]))))
 shared<-list(design=D,preference_design=pref28(),vertex_design=vd,question_design=questions30(),cell_design=cd,anchor_decomposition=decomp,tree_design=trees31(),leaf_design=leaf_design32(),imprecision_design=N,probability_design=probabilities33(),cost_design=costs33(),probability_cost_design=prob_costs33(),coverage=old33("coverage"),regimes=reg,budget=data.frame(global_price_budget=PRICE29,new_full_replay_budget=0L,max_questions=2L,close_tolerance=TOL24,material_margin=MARGIN33))
 for(n in names(shared))put(n,shared[[n]])
 for(di in which((is.null(panel)|D$panel%in%panel)&(is.null(context)|D$context_id%in%context))){
  ca<-D[di,];id<-ca$context_id;get<-function(n)prev[[n]][prev[[n]]$context_id==id,]
  seed<-get("master")$environment;master<-NULL
  for(e in seed){
   r<-sub("[|].*$","",e);world<-sub("^[^|]+[|]","",e);z<-extend26(world23(y,original,reg[match(r,reg$regime),],world),ca)
   if(is.null(master))master<-z else{master$worlds<-rbind(master$worlds,z$worlds);master$kernels<-rbind(master$kernels,z$kernels)}
  }
  g<-graph27(d,master,ca,y$ids,"hidden");gate9(identical(g$env,seed),"M33_MASTER");put("master",get("master"));put("tree",get("tree"))
  p<-policybank29(g);pc<-get("policy_catalog");pr<-get("policy_rules");cc<-eligible0[eligible0$context_id==id,];elig<-cc[cc$feasible,]
  for(k in pc$policy_id){rid<-register29(p,rule29(g,pr[pr$policy_id==k,]),"M32");gate9(rid==k&&near9(p$G[[k]],as.numeric(pc[pc$policy_id==k,metrics27]),1e-9),"M33_WARM")}
  a0<-get("anchors");A<-vd;for(n in c("lower","upper","lp_upper","convex_upper"))A[[n]]<-NA_real_;A$lower_candidate<-"";A$method<-"INHERITED";A$pricing_issue<-""
  for(i in 1:18){A$lower[i]<-a0$lower[i];A$upper[i]<-a0$upper[i];A$lower_candidate[i]<-a0$lower_candidate[i]}
  save_solve<-function(s,kind,target){
   sid<-paste(id,kind,target,sep=":");key<-data.frame(context_id=id,solve_id=sid)
   put("solves",cbind(key,data.frame(kind=kind,target=target,cap=s$spec$cap,payoff_primal=s$primal,payoff_upper=s$dual,price=s$price,pricing_gap=s$gap,iterations=s$it,phase_status=s$phase),as.data.frame(as.list(s$G))))
   put("solve_support",tag11(key,data.frame(policy_id=s$ids,lambda=s$lambda)))
   put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)))
  }
  np<-0L;nc<-0L
  for(i in which(A$source=="NEW")){
   a<-A[i,];q<-decomp[decomp$objective_id==a$objective_id,];j<-match(q$parent,A$objective_id);gate9(all(j<=18)&&near9(as.numeric(crossprod(q$lambda,as.matrix(A[j,paste0("weight_",min27)]))),weights30(a),1e-10),"M33_DECOMPOSE")
   score<-as.numeric(as.matrix(elig[min27])%*%weights30(a));h<-which.max(score);A$lower[i]<-score[h];A$lower_candidate[i]<-elig$candidate_id[h]
   A$convex_upper[i]<-sum(q$lambda*A$upper[j]);A$upper[i]<-A$convex_upper[i];A$method[i]<-"CONVEX_ONLY"
   if(A$upper[i]-A$lower[i]>TOL24){
    b<-a;b$lower<-b$upper<-0;sid<-paste(id,"ANCHOR",a$objective_id,sep=":")
    p0<-try_price33(p,b,ca$cap,sid);s<-p0$s;A$pricing_issue[i]<-p0$issue
    if(is.null(s))A$method[i]<-"NUMERIC_BOUND"else{save_solve(s,"ANCHOR",a$objective_id);np<-np+1L;A$lp_upper[i]<-s$dual-K28;A$upper[i]<-min(A$convex_upper[i],A$lp_upper[i]);A$method[i]<-"PRICED"}
   }
  }
  A$gap<-A$upper-A$lower;gate9(all(A$gap>=-TOL24)&&max(A$upper)+20/7<K28,"M33_ANCHOR_INTERVAL");A$status<-ifelse(A$gap<=TOL24,"CLOSED_NUMERIC","BOUNDED")
  put("anchors",tag11(data.frame(context_id=id),A))
  perfect<-rbind(P0[P0$context_id==id,c("cell_id","lower","upper")],P1[P1$context_id==id,c("cell_id","lower","upper")]);prevlo<-setNames(perfect$lower,perfect$cell_id);r0<-R[R$context_id==id,]
  for(k in which(N$delta>0&N$delta<1)){
   n<-N$noise_id[k];C<-cells[cells$noise_id==n,];wstore<-list();ustore<-list()
   for(i in seq_len(nrow(C))){
    c0<-C[i,];target<-paste(n,c0$cell_id,sep="|");b<-A[match(cd$objective_id[cd$noise_id==n&cd$cell_id==c0$cell_id],A$objective_id),]
    r<-r0[r0$preference_id==c0$preference_id,];rk<-root_candidate32(id,c0$preference_id)
    inherited<-prevlo[c0$cell_id];gate9(length(inherited)==1&&!is.na(inherited),"M33_INHERITED_LOWER")
    m<-mix_hull31(cc,b);w<-m$support;hi<-m$upper;us<-"HULL";parent<-""
    if(r$upper<hi){hi<-r$upper;w<-data.frame(candidate_id=rk,lambda=1);us<-"ROOT"}
    parts<-cell_parts33(c0$cell_id)
    if(length(parts$q)==2){
     keys<-paste(parts$pid,parts$q,parts$a,sep=":");gate9(all(keys%in%names(ustore)),"M33_PARENT_BIND")
     j<-which.min(unlist(ustore[keys]));if(ustore[[keys[j]]]<hi){hi<-ustore[[keys[j]]];w<-wstore[[keys[j]]];us<-"PARENT";parent<-keys[j]}
    }
    lo<-unname(inherited);lp<-NA_real_;method<-"INHERITED_ONLY";issue<-""
    if(hi-lo>TOL24){
     sid<-paste(id,"CELL",target,sep=":");p0<-try_price33(p,b,ca$cap,sid);s<-p0$s;issue<-p0$issue;if(is.null(s))method<-"NUMERIC_BOUND"else{save_solve(s,"CELL",target);nc<-nc+1L;lp<-max(0,K28-s$dual);lo<-max(lo,lp);method<-"PRICED"}
    }
    gate9(lo<=hi+TOL24&&m$G["D"]<=ca$cap+EPS22,"M33_POSTERIOR_INTERVAL")
    prevlo[c0$cell_id]<-lo;wstore[[c0$cell_id]]<-w;ustore[[c0$cell_id]]<-hi
    key<-data.frame(context_id=id,noise_id=n,cell_id=c0$cell_id)
    q<-cbind(data.frame(context_id=id),c0,data.frame(vertices=nrow(b),inherited_lower=unname(inherited),lp_lower=lp,lower=lo,upper=hi,gap=hi-lo,status=if(hi-lo<=TOL24)"CLOSED_NUMERIC"else"BOUNDED",method=method,pricing_issue=issue,root_upper=r$upper,hull_upper=m$upper,hull_payoff=m$hull_payoff,hull_offset=m$offset,hull_status=m$status,upper_source=us,parent_cell=parent))
    put("imprecision_posteriors",q);put("hull_support",tag11(key,m$support));put("witness_support",tag11(key,w));if(nrow(m$dual))put("hull_dual",tag11(key,m$dual))
   }
  }
  for(k in names(p$rules)){
   put("policy_catalog",cbind(data.frame(context_id=id,policy_id=k,source=p$source[match(k,names(p$rules))],first_action=p$rules[[k]]$action[1],rule_count=nrow(p$rules[[k]])),as.data.frame(as.list(p$G[[k]]))))
   put("policy_rules",tag11(data.frame(context_id=id,policy_id=k),p$rules[[k]]))
  }
  cat("II-M33",id,np,"priced anchors of",sum(A$source=="NEW"),";",nc,"priced cells of",nrow(cells),"; zero new full replays\n");flush.console();rm(p,g,master);invisible(gc())
 }
 dir.create(dest,recursive=TRUE,showWarnings=FALSE);for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 invisible(Z)
}
