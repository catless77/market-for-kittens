new_pool<-function(g,set){
  e<-new.env(parent=emptyenv());e$M<-matrix(numeric(),0,6,dimnames=list(NULL,MET));e$ids<-character();e$rules<-list();e$root<-character()
  e$g<-g;e$set<-set
  e
}
add_column<-function(pool,p,w){
  z<-evaluate_policy(pool$g,p$choice);v<-z$metrics
  gate(close(p$value,sum(w*v)),"M06_PRICE_EVALUATION")
  if(pool$set=="truthful")gate(!any(pool$g$actions$action[p$choice[z$visited]]=="inaccurate_search"),"M06_TRUTHFUL_COLUMN")
  if(nrow(pool$M)){
    same<-which(rowSums(abs(sweep(pool$M,2,v,"-"))>1e-12)==0)
    if(length(same))return(FALSE)
  }
  id<-sprintf("g%04d",nrow(pool$M)+1L)
  pool$M<-rbind(pool$M,v);pool$ids<-c(pool$ids,id);pool$root<-c(pool$root,z$root_action)
  n<-pool$g$nodes[z$visited,];pool$rules[[id]]<-data.frame(column=id,node=n$node,t=n$t,state=n$state,cash=n$cash,belief=n$belief,action=pool$g$actions$action[p$choice[z$visited]])
  TRUE
}
seed_pool<-function(g,set){
  p<-new_pool(g,set)
  ws<-rbind(c(.5,.5,0,0,0,0),c(0,0,.5,.5,0,0),c(0,0,0,0,-.5,-.5),
    c(1,0,0,0,0,0),c(0,1,0,0,0,0),c(0,0,1,0,0,0),c(0,0,0,1,0,0),
    c(0,0,0,0,-1,0),c(0,0,0,0,0,-1))
  for(i in seq_len(nrow(ws)))add_column(p,price(g,ws[i,],set),ws[i,])
  p
}
# Correct small numerical dual sign violations explicitly. The normalization
# dual is then set to a globally priced bound with a numerical safety margin.
project_dual<-function(y,phase){
  y[-1]<-pmax(0,y[-1])
  if(phase==1){
    v<-sum(y[-1]);if(v>1)y[-1]<-y[-1]/v
  } else {
    v<-sum(y[6:7]);if(v<1)y[6]<-y[6]+1-v
  }
  y
}
menu_pool<-function(d,row,set){
  # Include only M05 policies whose initial prior had support in both worlds.
  # Each fixed rule can be replayed under a different actual prior without
  # letting the rule condition on that unknown prior.
  z<-d$menu[d$menu$pair==row$pair&d$menu$H==row$H&d$menu$cash==row$cash&d$menu$initial==row$initial&
    d$menu$prior_left>0&d$menu$prior_left<1&(set=="all"|d$menu$set=="truthful"),]
  cols<-c("left_utility","right_utility","left_employment","right_employment","left_distress","right_distress")
  M<-as.matrix(z[cols]);colnames(M)<-MET
  gate(nrow(M)>0&&all(is.finite(M)),"M06_MENU")
  # Deduplicate metrics, preserving unique candidate source identity and index.
  keep<-!duplicated(data.frame(M))
  M<-M[keep,,drop=FALSE];z<-z[keep,]
  list(M=M,ids=paste0("m",sprintf("%04d",seq_len(nrow(M)))),source=paste(z$prior_left,z$mode,z$policy,sep=":"),
       root=z$action)
}
# Solve one restricted/master phase, extending the global pool by exact pricing.
solve_phase<-function(pool,spec,phase,scope){
  for(iter in 1:150){
    sol<-master(pool$M,spec)
    gate(sol$status=="OPTIMAL","M06_RESTRICTED_MASTER")
    y<-project_dual(sol$y,phase);w<- -as.numeric(crossprod(y,spec$W))
    if(scope=="global")p<-price(pool$g,w,pool$set) else p<-list(value=max(as.numeric(pool$M%*%w)))
    rc<-p$value-y[1]
    # Numerical margin covers short-horizon floating arithmetic/tie tolerance.
    yc<-y;yc[1]<-p$value+1e-9*(1+abs(p$value))
    bound<-sum(spec$b*yc)+spec$constant
    primal<-sol$value+spec$constant
    if(scope=="global"&&bound-primal>CERT_TOL){
      added<-add_column(pool,p,w)
      gate(added,"M06_DUPLICATE_POSITIVE_PRICE")
      next
    }
    gate(bound>=primal-CERT_TOL&&bound-primal<=CERT_TOL,"M06_CERT_GAP")
    K<-nrow(pool$M);lam<-sol$x[seq_len(K)];aux<-sol$x[K+1]
    gate(abs(sum(lam)-1)<CERT_TOL&&all(lam>=-CERT_TOL),"M06_MIXTURE")
    v<-as.numeric(crossprod(lam,pool$M))
    return(list(primal=primal,upper=bound,gap=bound-primal,aux=aux,value=v,
      lam=lam,ids=pool$ids,dual=yc,price=p$value,raw_rc=rc,iterations=iter,columns=K,lp_iterations=sol$iterations))
  }
  stop("M06_COLUMN_GENERATION_LIMIT",call.=FALSE)
}
solve_problem<-function(pool,lo,hi,emin,xmax,scope){
  spec<-master_spec(lo,hi,emin,xmax,1)
  a<-solve_phase(pool,spec,1,scope)
  ep<-endpoint_metrics(a$value,lo,hi)
  vio<-max(0,emin-ep["worst_employment"],ep["worst_distress"]-xmax)
  gate(vio<=a$aux+CERT_TOL&&abs(a$primal+a$aux)<=CERT_TOL,"M06_PHASE1_VIOLATION")
  if(vio>CERT_TOL){
    gate(a$upper< -CERT_TOL,"M06_FEASIBILITY_UNRESOLVED")
    return(list(status="INFEASIBLE_CERTIFIED",phase1=a,phase2=NULL,value=rep(NA_real_,6),ep=rep(NA_real_,9),
      min_violation=a$aux,lower=NA_real_,upper=NA_real_,gap=NA_real_))
  }
  b<-solve_phase(pool,master_spec(lo,hi,emin,xmax,2),2,scope)
  ep<-endpoint_metrics(b$value,lo,hi)
  gate(ep["worst_employment"]>=emin-CERT_TOL&&ep["worst_distress"]<=xmax+CERT_TOL&&
    abs(ep["worst_utility"]-b$primal)<=CERT_TOL,"M06_PHASE2_CONSTRAINT")
  list(status="OPTIMAL_CERTIFIED",phase1=a,phase2=b,value=b$value,ep=ep,min_violation=a$aux,
       lower=unname(ep["worst_utility"]),upper=b$upper,gap=b$upper-unname(ep["worst_utility"]))
}
discrete_menu<-function(pool,lo,hi,emin,xmax){
  M<-pool$M;u<-pmin(lo*M[,1]+(1-lo)*M[,2],hi*M[,1]+(1-hi)*M[,2])
  e<-pmin(lo*M[,3]+(1-lo)*M[,4],hi*M[,3]+(1-hi)*M[,4])
  x<-pmax(lo*M[,5]+(1-lo)*M[,6],hi*M[,5]+(1-hi)*M[,6])
  ok<-which(e>=emin-1e-10&x<=xmax+1e-10)
  if(!length(ok))return(list(status="NO_MENU_POLICY",value=NA_real_,id=NA_character_))
  j<-ok[which.max(u[ok])]
  list(status="FEASIBLE_MENU",value=u[j],id=pool$ids[j])
}
generate<-function(d,log=TRUE){
  graphs<-cols<-rules<-solutions<-certs<-supports<-duals<-comparison<-menus<-list()
  for(ci in seq_len(nrow(d$cases))){
    row<-d$cases[ci,];g<-build_graph(d,row,"all")
    graphs[[ci]]<-data.frame(row,nodes=nrow(g$nodes),actions=nrow(g$actions),edges=nrow(g$edges),terminal=length(g$terminal))
    if(log){cat("graph",row$case,nrow(g$nodes),nrow(g$actions),nrow(g$edges),"\n");flush.console()}
    for(set in c("all","truthful")){
      pool<-seed_pool(g,set);menu<-menu_pool(d,row,set)
      menus[[length(menus)+1L]]<-data.frame(case=row$case,set=set,column=menu$ids,source=menu$source,root_action=menu$root,as.data.frame(menu$M))
      for(pi in seq_len(nrow(d$priors)))for(mi in seq_len(nrow(d$mandates))){
        pri<-d$priors[pi,];m<-d$mandates[mi,]
        common<-data.frame(case=row$case,set=set,interval=pri$interval,mandate=m$mandate,p_lo=pri$p_lo,p_hi=pri$p_hi,
          min_employment=m$min_employment,max_distress=m$max_distress)
        discrete<-discrete_menu(menu,pri$p_lo,pri$p_hi,m$min_employment,m$max_distress)
        out<-list()
        for(scope in c("menu","global")){
          sol<-solve_problem(if(scope=="global")pool else menu,pri$p_lo,pri$p_hi,m$min_employment,m$max_distress,scope)
          out[[scope]]<-sol
          met<-setNames(sol$value,MET);ep<-setNames(sol$ep,c("worst_utility","worst_employment","worst_distress","U_lo","U_hi","E_lo","E_hi","X_lo","X_hi"))
          s<-cbind(common,data.frame(scope=scope,status=sol$status,min_violation=sol$min_violation,
            lower=sol$lower,upper=sol$upper,gap=sol$gap,as.list(met),as.list(ep)))
          solutions[[length(solutions)+1L]]<-s
          for(phase in if(is.null(sol$phase2))1 else 1:2){
            q<-if(phase==1)sol$phase1 else sol$phase2
            spec<-master_spec(pri$p_lo,pri$p_hi,m$min_employment,m$max_distress,phase)
            k<-common[c("case","set","interval","mandate")];k$scope<-scope;k$phase<-phase
            certs[[length(certs)+1L]]<-cbind(k,data.frame(primal=q$primal,upper=q$upper,gap=q$gap,aux=q$aux,price=q$price,raw_rc=q$raw_rc,
              iterations=q$iterations,columns=q$columns,last_lp_iterations=q$lp_iterations))
            take<-which(q$lam>1e-12)
            supports[[length(supports)+1L]]<-cbind(k,data.frame(column=q$ids[take],lambda=q$lam[take]))
            duals[[length(duals)+1L]]<-cbind(k,data.frame(row=rownames(spec$W),rhs=spec$b,multiplier=q$dual))
          }
        }
        f<-out$global;z<-out$menu
        gate(!(z$status=="OPTIMAL_CERTIFIED"&&f$status!="OPTIMAL_CERTIFIED")&&
          (z$status!="OPTIMAL_CERTIFIED"||f$lower>=z$lower-CERT_TOL)&&
          (discrete$status!="FEASIBLE_MENU"||z$status=="OPTIMAL_CERTIFIED"&&z$lower>=discrete$value-CERT_TOL),"M06_NESTING")
        comparison[[length(comparison)+1L]]<-cbind(common,data.frame(discrete_status=discrete$status,discrete_value=discrete$value,discrete_column=discrete$id,
          mixture_menu_status=z$status,mixture_menu_value=z$lower,global_status=f$status,global_value=f$lower,global_upper=f$upper,
          menu_violation=z$min_violation,global_violation=f$min_violation,
          mixing_gain=if(!is.na(discrete$value)&&!is.na(z$lower))max(0,z$lower-discrete$value) else NA_real_,
          expansion_gain=if(!is.na(z$lower)&&!is.na(f$lower))max(0,f$lower-z$lower) else NA_real_))
      }
      cols[[length(cols)+1L]]<-data.frame(case=row$case,set=set,column=pool$ids,root_action=pool$root,as.data.frame(pool$M))
      rules[[length(rules)+1L]]<-cbind(data.frame(case=row$case,set=set),bind(pool$rules))
      if(log){cat("solved",row$case,set,"columns",nrow(pool$M),"\n");flush.console()}
    }
    rm(g,pool);invisible(gc(FALSE))
  }
  list(graphs=bind(graphs),columns=bind(cols),rules=bind(rules),menu_columns=bind(menus),solutions=bind(solutions),
    certificates=bind(certs),support=bind(supports),dual=bind(duals),comparison=bind(comparison))
}
