# Independent staged graph reconstruction, fixed-world propagation, and
# primal/dual certificate verification. Does not source production R files.
assert<-function(x,msg){if(!isTRUE(x))stop(msg,call.=FALSE)}
near<-function(a,b,tol=1e-8){if(length(a)!=length(b))return(FALSE); if(!identical(is.na(a),is.na(b)))return(FALSE); a<-a[!is.na(a)];b<-b[!is.na(b)];all(is.finite(a)&is.finite(b)&abs(a-b)<=tol*pmax(1,abs(b)))}
rd<-function(dir,n)read.csv(file.path(dir,paste0(n,".csv")),stringsAsFactors=FALSE,check.names=FALSE)
keys<-function(d,...){cs<-c(...);do.call(paste,c(lapply(d[cs],as.character),sep="|"))}
metric<-c("UL","UR","EL","ER","XL","XR")
endnames<-c("worst_utility","worst_employment","worst_distress","U_lo","U_hi","E_lo","E_hi","X_lo","X_hi")
asnum<-function(d,cs)as.numeric(unlist(d[cs],use.names=FALSE))
belief<-function(p)paste0("p",sprintf("%.17g",p))
nodekey<-function(d)paste(d$state,d$cash,d$belief,sep="|")
make_nodes<-function(state,cash,p)data.frame(state=state,cash=cash,p=p,belief=belief(p))
ref_graph<-function(case,events,liquidity,terminal,discount){
  ee<-events[events$pair==case$pair,];L<-list();N<-list(make_nodes(case$initial,case$cash,.5))
  for(t in seq_len(case$H)){
    n<-N[[t]]; acts<-list(); dest<-list();edges<-list();offset<-0L
    add<-function(ix,a,z,forced=FALSE){
      if(!length(ix))return(invisible(NULL))
      ac<-offset+seq_along(ix);offset<<-offset+length(ix)
      acts[[length(acts)+1L]]<<-data.frame(node=ix,action=a)
      for(j in seq_len(nrow(z))){
        pl<-z$p_left[j];pr<-z$p_right[j];p<-n$p[ix];mix<-p*pl+(1-p)*pr
        good<-which(mix>0);if(!length(good))next
        p<-p[good];q<-mix[good];ii<-ix[good]
        post<-if(pl==pr)p else ifelse(p==0|p==1,p,if(pl==0)0 else if(pr==0)1 else pmin(1,pmax(0,p*pl/q)))
        c1<-if(forced)rep(0,length(ii))else n$cash[ii]+z$cash_delta[j]
        state<-rep(z$to[j],length(ii));r<-rep(z$reward[j],length(ii));bad<-c1<0
        c1[bad]<-0;state[bad]<-"X";r[bad]<-r[bad]-liquidity$distress_entry_loss
        child<-make_nodes(state,c1,post)
        dest[[length(dest)+1L]]<<-child
        edges[[length(edges)+1L]]<<-data.frame(a=ac[good],origin=ii,pl=pl,pr=pr,mix=q,reward=r*discount^(t-1))
      }
      invisible(NULL)
    }
    for(s in unique(n$state)){
      ix<-which(n$state==s)
      if(s=="X"){add(ix,"distress",data.frame(to="X",p_left=1,p_right=1,reward=-liquidity$distress_flow,cash_delta=0),TRUE);next}
      z<-ee[ee$t==t&ee$state==s,]
      if(startsWith(s,"E")){assert(all(z$action=="work"),"ORACLE_WORK");add(ix,"work",z);next}
      eligible<-rep(FALSE,length(ix));truth_eligible<-eligible
      for(a in unique(z$action)){
        za<-z[z$action==a,];ok<-n$cash[ix]>=za$upfront[1];eligible<-eligible|ok
        if(a!="inaccurate_search")truth_eligible<-truth_eligible|ok
        add(ix[ok],a,za)
      }
      # Common graph mask is valid only when truth-only default and all-action
      # default occur at exactly the same histories.
      assert(identical(eligible,truth_eligible),"ORACLE_DEFAULT_MASK")
      add(ix[!eligible],"default",data.frame(to="X",p_left=1,p_right=1,reward=-liquidity$distress_entry_loss,cash_delta=0),TRUE)
    }
    a<-do.call(rbind,acts);e<-do.call(rbind,edges);ch<-do.call(rbind,dest);k<-nodekey(ch)
    keep<-!duplicated(k);N[[t+1L]]<-ch[keep,];e$target<-match(k,k[keep])
    assert(near(as.numeric(rowsum(e$mix,e$a)),rep(1,nrow(a))),"ORACLE_REFERENCE_MASS")
    L[[t]]<-list(a=a,e=e)
  }
  fin<-N[[case$H+1L]];v<-setNames(c(terminal$value,0),c(terminal$state,"X"))[fin$state]*discount^case$H
  list(N=N,L=L,term=cbind(v,startsWith(fin$state,"E"),fin$state=="X"),
    counts=c(sum(vapply(N,nrow,1L)),sum(vapply(L,function(x)nrow(x$a),1L)),sum(vapply(L,function(x)nrow(x$e),1L)),nrow(fin)))
}
ref_price<-function(g,w,set){
  n<-tail(g$N,1)[[1]];v<-2*n$p*as.numeric(g$term%*%w[c(1,3,5)])+2*(1-n$p)*as.numeric(g$term%*%w[c(2,4,6)])
  for(t in rev(seq_along(g$L))){
    x<-g$L[[t]];e<-x$e;p<-g$N[[t]]$p[e$origin]
    q<-rowsum(e$reward*(2*p*e$pl*w[1]+2*(1-p)*e$pr*w[2])+e$mix*v[e$target],e$a)
    score<-as.numeric(q); if(set=="truthful")score[x$a$action=="inaccurate_search"]<- -Inf
    # numeric groups explicitly extended by factor levels, unlike producer.
    v<-as.numeric(tapply(score,factor(x$a$node,levels=seq_len(nrow(g$N[[t]]))),max))
    assert(all(is.finite(v)),"ORACLE_PRICE_SUPPORT")
  }
  v[1]
}
ref_policy<-function(g,r,set){
  L<-R<-1;U<-c(0,0);H<-length(g$L)
  assert(nrow(r)>0&&all(r$t%in%seq_len(H))&&!anyDuplicated(keys(r,"t","state","cash","belief")),"POLICY_KEYS")
  assert(set=="all"||all(r$action!="inaccurate_search"),"POLICY_TRUTHFUL")
  for(t in seq_len(H)){
    n<-g$N[[t]];x<-g$L[[t]];e<-x$e;rr<-r[r$t==t,];active<-which(L+R>0)
    ix<-match(nodekey(n)[active],nodekey(rr))
    assert(length(active)==nrow(rr)&&!anyNA(ix),"POLICY_REACHABILITY")
    a<-match(paste(active,rr$action[ix]),paste(x$a$node,x$a$action))
    assert(!anyNA(a),"POLICY_ACTION")
    e<-e[e$a%in%a,];ml<-L[e$origin]*e$pl;mr<-R[e$origin]*e$pr
    U<-U+c(sum(ml*e$reward),sum(mr*e$reward))
    nnext<-nrow(g$N[[t+1L]]);L<-R<-numeric(nnext)
    ag<-rowsum(cbind(ml,mr),e$target);dest<-as.integer(rownames(ag));L[dest]<-ag[,1];R[dest]<-ag[,2]
  }
  assert(near(c(sum(L),sum(R)),c(1,1)),"POLICY_WORLD_MASS")
  v<-c(U[1]+sum(L*g$term[,1]),U[2]+sum(R*g$term[,1]),sum(L*g$term[,2]),sum(R*g$term[,2]),sum(L*g$term[,3]),sum(R*g$term[,3]))
  v
}
endpoint<-function(v,l,h){
  a<-v[c(1,3,5)]*l+v[c(2,4,6)]*(1-l);b<-v[c(1,3,5)]*h+v[c(2,4,6)]*(1-h)
  c(min(a[1],b[1]),min(a[2],b[2]),max(a[3],b[3]),a[1],b[1],a[2],b[2],a[3],b[3])
}
verify_phase<-function(s,c,d,p,cols,g){
  phase<-c$phase;l<-s$p_lo;h<-s$p_hi;emin<-s$min_employment;xmax<-s$max_distress
  rn<-c("sum","E_lo","E_hi","X_lo","X_hi")
  rhs<-c(1,-emin,-emin,xmax,xmax)
  B<-rbind(rep(0,6),c(0,0,-l,l-1,0,0),c(0,0,-h,h-1,0,0),c(0,0,0,0,l,1-l),c(0,0,0,0,h,1-h))
  if(phase==2){rn<-c(rn,"U_lo","U_hi");rhs<-c(rhs,10,10);B<-rbind(B,c(-l,l-1,0,0,0,0),c(-h,h-1,0,0,0,0))}
  assert(identical(d$row,rn)&&near(d$rhs,rhs),"CERT_ROW")
  y<-d$multiplier;assert(all(is.finite(y))&&all(y[-1]>=-1e-12),"CERT_DUAL_SIGN")
  assert(if(phase==1)sum(y[-1])<=1+1e-12 else sum(y[6:7])>=1-1e-12,"CERT_AUX_DUAL")
  ix<-match(p$column,cols$column)
  assert(nrow(p)>0&&!anyNA(ix)&&!anyDuplicated(ix)&&all(p$lambda>0)&&near(sum(p$lambda),1),"CERT_SUPPORT")
  assert(c$columns>=max(ix)&&c$columns<=nrow(cols)&&c$iterations>=1&&c$iterations<=150&&c$last_lp_iterations>=1,"CERT_DIAGNOSTIC_DOMAIN")
  if(s$scope=="menu")assert(c$columns==nrow(cols),"CERT_MENU_CARDINALITY")
  M<-as.matrix(cols[metric]);v<-as.numeric(crossprod(p$lambda,M[ix,,drop=FALSE]));e<-endpoint(v,l,h)
  vio<-max(0,emin-e[2],e[3]-xmax)
  if(phase==1)assert(c$aux>=-1e-12&&near(c$aux,vio)&&near(c$primal,-c$aux),"CERT_PHASE1_PRIMAL")
  else assert(vio<=1e-7&&c$aux>=0&&near(c$primal,e[1])&&near(c$aux,e[1]+10),"CERT_PHASE2_PRIMAL")
  w<- -as.numeric(crossprod(y,B))
  q<-if(s$scope=="menu")max(as.numeric(M%*%w))else ref_price(g,w,s$set)
  assert(near(q,c$price)&&y[1]+1e-10>=q,"CERT_PRICE")
  ub<-sum(rhs*y)-if(phase==2)10 else 0
  gap<-ub-c$primal
  assert(near(ub,c$upper)&&near(gap,c$gap)&&gap>=-1e-8&&gap<=1e-7,"CERT_BOUND")
  list(v=v,e=e,violation=vio)
}
