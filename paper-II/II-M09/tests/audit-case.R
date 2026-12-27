audit_case<-function(sc,p,M,sub,O,R){
  compare(sub$outcomes,bnd(O),c("profile","regime"),"outcomes")
  nchecked<-sum(vapply(O,nrow,integer(1)));edgechecked<-0
  firm<-sapply(O,function(o)o$firm_payoff);maxfirm<-apply(firm,1,max)
  ST<-EQ<-PL<-SU<-FX<-EX<-W<-DV<-PA<-list()
  for(scope in c("all","truthful")){
    allowed<-if(scope=="all")1:8 else c(1:3,5:7);ok<-rowSums(M[,setdiff(1:8,allowed),drop=FALSE])==0
    e<-edges(M,allowed);e<-e[ok[e$i]&ok[e$j],];n<-nrow(M)
    check(nrow(e)==sum((rowSums(M[ok,allowed,drop=FALSE]>0))*(length(allowed)/2-1)),"edge coverage")
    st<-oo<-list()
    for(k in seq_along(R)){
      o<-O[[k]];pay<-as.matrix(o[paycols]);gain<-pay[cbind(e$j,e$to)]-pay[cbind(e$i,e$from)]
      dw<-o$welfare[e$j]-o$welfare[e$i];df<-o$firm_payoff[e$j]-o$firm_payoff[e$i];da<-o$applicant_payoff[e$j]-o$applicant_payoff[e$i]-gain
      check(all(is.finite(gain)),"finite edges")
      rg<-vapply(split(gain,e$i),function(v)max(0,v),0.0);ar<-rep(NA_real_,n);ar[as.integer(names(rg))]<-rg
      fr<-maxfirm-o$firm_payoff;cn<-ar<=tol;fn<-fr<=tol;eq<-which(ok&cn&fn)
      obs<-sub$strategic[sub$strategic$scope==scope&sub$strategic$regime==R[k],]
      a<-obs[match(p$profile[ok],obs$profile),]
      check(nrow(obs)==sum(ok)&&!anyNA(a$profile),"strategic rows")
      expected<-data.frame(scenario=sc$scenario,scope=scope,profile=p$profile[ok],regime=R[k],applicant_regret=ar[ok],firm_regret=fr[ok],
                           max_regret=pmax(ar[ok],fr[ok]),candidate_nash=cn[ok],firm_nash=fn[ok],pure_nash=(cn&fn)[ok])
      compare(obs[names(expected)],expected,"profile","strategic")
      # Verify exact neighbor identity and maximum gain, allowing ties.
      edgekeys<-paste(p$profile[e$i],C[e$from],C[e$to],p$profile[e$j],sep="|")
      hit<-ar[ok]>tol
      idx<-match(paste(a$profile,a$best_from,a$best_to,a$best_profile,sep="|"),edgekeys)
      check(all(!is.na(idx[hit]))&&all(abs(gain[idx[hit]]-ar[ok][hit])<2e-8),"applicant witness")
      blank<-function(v)all(is.na(v)|v=="")
      check(blank(a$best_from[!hit])&&blank(a$best_to[!hit])&&blank(a$best_profile[!hit]),"unexpected applicant witness")
      fh<-fr[ok]>tol;fk<-match(a$best_firm,R)
      check(all(!is.na(fk[fh]))&&all(abs(firm[cbind(which(ok)[fh],fk[fh])]-maxfirm[ok][fh])<2e-8)&&blank(a$best_firm[!fh]),"firm witness")
      st[[k]]<-expected;oo[[k]]<-o[ok,];edgechecked<-edgechecked+nrow(e)
      pos<-gain>tol;harm<-pos&dw< -tol;inc<-grepl("inaccurate$",C[e$to])
      EX[[length(EX)+1]]<-data.frame(scenario=sc$scenario,scope=scope,regime=R[k],deviations=nrow(e),profitable=sum(pos),harm_welfare=sum(harm),harm_firm=sum(pos&df< -tol),harm_other_applicants=sum(pos&da< -tol),
        profitable_to_inaccurate=sum(pos&inc),harm_welfare_to_inaccurate=sum(harm&inc))
      for(kind in c("any","to_inaccurate")){
        ix<-which(harm&(kind=="any"|inc));ob<-sub$witnesses[sub$witnesses$scope==scope&sub$witnesses$regime==R[k]&sub$witnesses$kind==kind,]
        check(nrow(ob)==as.integer(length(ix)>0),"externality witness presence")
        if(length(ix)){
          q<-match(paste(ob$profile,ob$from,ob$to,ob$neighbor,sep="|"),edgekeys)
          check(!is.na(q)&&q%in%ix&&abs(dw[q]-min(dw[ix]))<2e-8,"externality witness optimal")
          W[[length(W)+1]]<-data.frame(scenario=sc$scenario,scope=scope,regime=R[k],kind=kind,profile=p$profile[e$i[q]],neighbor=p$profile[e$j[q]],from=C[e$from[q]],to=C[e$to[q]],
            private_gain=gain[q],others_gain=da[q],firm_gain=df[q],welfare_gain=dw[q])
        }
      }
      ii<-which(e$i%in%eq)
      if(length(ii))DV[[length(DV)+1]]<-data.frame(scenario=sc$scenario,scope=scope,profile=p$profile[e$i[ii]],regime=R[k],player="applicant",from=C[e$from[ii]],to=C[e$to[ii]],neighbor=p$profile[e$j[ii]],neighbor_regime=R[k],private_gain=gain[ii],welfare_gain=dw[ii])
      if(length(eq))for(j in setdiff(seq_along(R),k))DV[[length(DV)+1]]<-data.frame(scenario=sc$scenario,scope=scope,profile=p$profile[eq],regime=R[k],player="employer",from=R[k],to=R[j],neighbor=p$profile[eq],neighbor_regime=R[j],private_gain=firm[eq,j]-firm[eq,k],welfare_gain=O[[j]]$welfare[eq]-o$welfare[eq])
      i<-which(ok&cn);wr<-range0(o$welfare[i]);ir<-range0(o$inaccurate_count[i])
      FX[[length(FX)+1]]<-data.frame(scenario=sc$scenario,scope=scope,regime=R[k],candidate_nash_count=length(i),min_welfare=wr[1],max_welfare=wr[2],min_inaccurate=ir[1],max_inaccurate=ir[2])
    }
    st<-bnd(st);oo<-bnd(oo);ST[[length(ST)+1]]<-st
    mx<-max(oo$welfare);i<-which(st$pure_nash);j<-which(oo$welfare>=mx-tol)
    fields<-c("scenario","scope","profile","regime","applicant_regret","firm_regret")
    EQ[[length(EQ)+1]]<-cbind(st[i,fields],oo[i,sf],planner_gap=mx-oo$welfare[i])
    PL[[length(PL)+1]]<-cbind(st[j,c(fields,"pure_nash")],oo[j,sf])
    # minimum-regret witness may be any actual minimizer.
    ob<-sub$summary[sub$summary$scope==scope,]
    check(nrow(ob)==1,"summary scope")
    le<-match(paste(ob$least_profile,ob$least_regime),paste(st$profile,st$regime))
    check(!is.na(le)&&abs(st$max_regret[le]-min(st$max_regret))<2e-8,"summary minimum regret")
    su<-data.frame(scenario=sc$scenario,scope=scope,profiles=sum(ok),strategy_profiles=nrow(st),pure_count=length(i),status=if(length(i))"PURE_NASH_FOUND"else "NO_PURE_NASH",
      min_max_regret=min(st$max_regret),least_profile=ob$least_profile,least_regime=ob$least_regime,planner_welfare=mx,planner_count=length(j))
    for(f in sf){rg<-range0(oo[[f]][i]);su[[paste0("min_",f)]]<-rg[1];su[[paste0("max_",f)]]<-rg[2]}
    rg<-range0(mx-oo$welfare[i]);su$min_planner_gap<-rg[1];su$max_planner_gap<-rg[2];SU[[length(SU)+1]]<-su
  }
  for(kind in c("credibility","volume"))for(k in 0:sc$low){
    n<-if(kind=="credibility")c(0,0,sc$low-k,k,0,0,sc$high,0)else c(0,sc$low-k,k,0,0,sc$high,0,0)
    i<-match(countkey(n),apply(M,1,countkey));o<-bnd(lapply(O,function(x)x[i,]))
    PA[[length(PA)+1]]<-cbind(data.frame(path=kind,step=k),o[c("scenario","profile","regime",sf)],firm_best=o$firm_payoff>=max(o$firm_payoff)-tol)
  }
  compare(sub$strategic[names(ST[[1]])],bnd(ST),c("scope","profile","regime"),"strategic coverage")
  for(x in list(list("equilibria",EQ,c("scope","profile","regime")),list("planner",PL,c("scope","profile","regime")),
    list("summary",SU,"scope"),list("fixed_screen",FX,c("scope","regime")),list("externalities",EX,c("scope","regime")),
    list("witnesses",W,c("scope","regime","kind")),list("equilibrium_deviations",DV,c("scope","profile","regime","player","from","to")),
    list("paths",PA,c("path","step","regime")))){
    if(length(x[[2]]))compare(sub[[x[[1]]]],bnd(x[[2]]),x[[3]],x[[1]])else check(nrow(sub[[x[[1]]]])==0,paste(x[[1]],"unexpected rows"))
  }
  c(outcomes=nchecked,edges=edgechecked)
}
