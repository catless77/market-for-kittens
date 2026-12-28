# No production M16 source: independent forward-prefix queue, explicit neighbor
# enumeration, and inherited normalized reference history / certificate replay.
source("baseline/m15/tests/reference15.R")
FB_REF<-c("frozen","worker_first","firm_first")
FT_REF<-1e-8
ref_design16<-function(){
  X<-ref_design15();D<-readt("config","feedback-contexts");E<-X$D[X$D$panel=="base"&X$D$cash%in%c(2,6),]
  compare(D,E,"context_id","M16 context")
  F<-readt("config","feedback");check(identical(F$feedback_id,FB_REF)&&identical(F$order,c("none","worker_then_firm","firm_then_worker"))&&identical(F$trigger,c("never","first_vacancy_change","first_vacancy_change"))&&all(F$worker_moves==c(0,1,1)&F$firm_moves==c(0,1,1)),"M16_REF_RULE")
  X$D<-D;X
}
ref_bank16<-function(d,B,P,paths,scenarios){
  old<-ref_bank15(d,B,P,paths,scenarios);W<-K<-S<-list();pool<-ref_bpool(max(d$sc$vacancies))
  for(sc in scenarios){
    ss<-d$sc[d$sc$scenario==sc,];base<-B$base$worlds[B$base$worlds$scenario==sc,]
    for(j in seq_len(nrow(P)))for(i in seq_len(nrow(base))){
      p<-P[j,];w<-base[i,];b<-paste(p$parameter_id,w$environment,sep=":")
      n0<-as.integer(w[paste0("r_",C)]);reg0<-match(w$source_regime,d$regimes$regime)
      tech<-d$worlds[d$worlds$world==w$source_world,];pp<-d$payoff;g<-d$regimes
      terms<-lapply(seq_len(nrow(g)),function(k){
        t<-ref_t11(d,tech,g[k,]);raw<-t$pass;t$pass<-p$pass_scale*raw;t$flag<-t$flag+(raw-t$pass)/4
        for(a in which(act=="inaccurate")){
          e<-which(typ==typ[a]&act=="evidence");t$retain[a]<-t$retain[e]+w$source_lambda*(t$retain[a]-t$retain[e])
        }
        t$effort[act=="evidence"]<-d$slices$cost[1];t$cost<-g$eval_cost[k]
        if(tech$strict_cheap==1&&g$technology[k]=="strict")t$cost<-g$eval_cost[match("light",g$technology)]
        t
      });qs<-lapply(terms,pool);mem<-new.env(parent=emptyenv())
      # Explicit aggregate worker and firm accounting, including both hire flows.
      pay<-function(n,k,J){
        ky<-paste(c(J,k,n),collapse=",");hit<-get0(ky,mem,inherits=FALSE);if(!is.null(hit))return(hit)
        t<-terms[[k]];s<-ss;s$vacancies<-J;y<-ref_queue11(n,s,t,pp,qs[[k]])
        H<-y$H;R<-H*t$retain;F<-y$F;exit<-H-R;xx<-n[-c(1,5)]
        u<-rep(NA_real_,8);u[c(1,5)]<-0
        uu<-pp$wage*(H+pp$discount*R)-pp$discount*pp$worker_separation*exit-pp$worker_flag*F-xx*t$effort
        idx<-match(A,C);u[idx[xx>0]]<-uu[xx>0]/xx[xx>0]
        firm<-sum((t$productivity-pp$wage)*(H+pp$discount*R)-pp$discount*pp$firm_separation*exit-F*ifelse(act=="inaccurate",pp$firm_true_flag,pp$firm_false_flag))-pp$intake_cost*y$intake-t$cost*sum(y$S)
        hit<-list(u=u,firm=firm,y=y);assign(ky,hit,mem);hit
      }
      worker<-function(n,k,J){
        ix<-expand.grid(to=1:8,from=1:8);ix<-ix[ix$from!=ix$to&n[ix$from]>0&substr(C[ix$from],1,1)==substr(C[ix$to],1,1),]
        orig<-pay(n,k,J)$u
        alt<-lapply(seq_len(nrow(ix)),function(a){v<-n;v[ix$from[a]]<-v[ix$from[a]]-1L;v[ix$to[a]]<-v[ix$to[a]]+1L;v})
        delta<-vapply(seq_len(nrow(ix)),function(a)pay(alt[[a]],k,J)$u[ix$to[a]]-orig[ix$from[a]],0.0)
        best<-max(c(0,delta));if(best<=FT_REF)return(list(n=n,from="none",to="none",gain=0,best=best))
        a<-which(delta>FT_REF&delta>=best-FT_REF)[1];list(n=alt[[a]],from=C[ix$from[a]],to=C[ix$to[a]],gain=delta[a],best=best)
      }
      firm<-function(n,k,J){
        v<-sapply(seq_len(nrow(g)),function(a)pay(n,a,J)$firm);delta<-v-v[k];best<-max(delta)
        if(best<=FT_REF)return(list(k=k,gain=0,best=best))
        a<-which(delta>FT_REF&delta>=best-FT_REF)[1];list(k=a,gain=delta[a],best=best)
      }
      for(path in paths$path_id)for(f in FB_REF){
        ww<-old$worlds[old$worlds$scenario==sc&old$worlds$base_environment==b&old$worlds$path_id==path,];env<-paste(f,ww$environment,sep=":");ww$environment<-env
        W[[length(W)+1]]<-cbind(ww,feedback_id=f)
        Js<-old$demand$vacancies[old$demand$scenario==sc&old$demand$path_id==path];n<-n0;k<-reg0
        for(t in seq_along(Js)){
          J<-Js[t];active<-f!="frozen"&&any(Js[seq_len(t)]!=Js[1]);before<-n;prev<-k;fm<-list(k=k,gain=0);wm<-list(n=n,from="none",to="none",gain=0)
          if(active){
            for(who in if(f=="worker_first")c("w","f")else c("f","w")){
              if(who=="w"){wm<-worker(n,k,J);n<-wm$n}else{fm<-firm(n,k,J);k<-fm$k}
            }
          }
          wr<-worker(n,k,J)$best;fr<-firm(n,k,J)$best
          key<-data.frame(scenario=sc,environment=env,t=t,vacancies=J)
          S[[length(S)+1]]<-cbind(key,feedback_id=f,path_id=path,activated=active,initial_regime=g$regime[prev],regime=g$regime[k],worker_from=wm$from,worker_to=wm$to,worker_gain=wm$gain,firm_gain=fm$gain,worker_residual=wr,firm_residual=fr,stationary=wr<=FT_REF&&fr<=FT_REF,
            as.data.frame(as.list(setNames(before,paste0("before_",C)))),as.data.frame(as.list(setNames(n,paste0("after_",C)))))
          for(a in which(C%in%c("L_basic","L_evidence","H_basic","H_evidence"))){
            nn<-n;nn[a]<-nn[a]+1;z<-pay(nn,k,J)$y;u<-match(C[a],A);h<-z$H[u]/nn[a];fl<-z$F[u]/nn[a]
            rr<-d$retention$retention[match(C[a],paste(d$retention$type,d$retention$action,sep="_"))]
            K[[length(K)+1]]<-cbind(key,data.frame(skill=substr(C[a],1,1),action=act[u],hire=h,flag=fl,reject=1-h-fl,retain=rr,screen=z$S[u]/nn[a],slots=z$slots,applications=z$applications,intake=z$intake))
          }
        }
      }
    }
  };list(demand=old$demand,worlds=bnd(W),kernels=bnd(K),trace=bnd(S))
}
ref_subset16<-function(A,f,path=PATHS15_REF){
  w<-A$worlds[A$worlds$feedback_id%in%f&A$worlds$path_id%in%path,];z<-keys(w,c("scenario","environment"))
  list(demand=A$demand,worlds=w,kernels=A$kernels[keys(A$kernels,c("scenario","environment"))%in%z,])
}
ref_context15<-function(d,A,ca,path_ids){
  sc<-ca$scenario;w<-A$worlds[A$worlds$scenario==sc&A$worlds$path_id%in%path_ids,];K<-A$kernels[A$kernels$scenario==sc,];a<-readt("baseline/m11/config","dynamics")
  d$dyn<-as.list(a);for(k in c("H","outside_reward","train_tokens","bridge_net","bridge_reward"))d$dyn[[k]]<-ca[[k]];d$dyn$train_success<-w$train_success
  z<-A$demand[A$demand$scenario==sc,];J<-matrix(z$vacancies[match(paste(rep(w$path_id,4),rep(1:4,each=nrow(w))),paste(z$path_id,z$t))],nrow(w),4)
  # Cache independently reconstructed vectors once per period/category.
  lookup<-list()
  for(t in 1:4)for(skill in 1:2)for(ac in c("basic","evidence")){
    x<-K[K$t==t&K$skill==skill_ref[skill]&K$action==ac,];m<-match(w$environment,x$environment);check(!anyNA(m),"M16_REF_KERNEL_KEY")
    for(col in c("hire","flag","reject","retain"))lookup[[paste(t,skill,ac,col)]]<-x[[col]][m]
  }
  q<-function(skill,ac,col,t)lookup[[paste(t,skill,ac,col)]]
  list(d=d,w=w,J=J,q=q,W=nrow(w),env=w$environment)
}
