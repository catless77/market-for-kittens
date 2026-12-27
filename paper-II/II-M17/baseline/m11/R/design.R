# Frozen M09 queue, and M08 LP. Avoid importing M10's runnable entry point.
source("baseline/m08-m06-core.R")
source("baseline/m10-design-m09.R")
source("baseline/m10-queue-m09.R")
# M10 translates a world from primitives; here do the same amendments for
# tagged-person replay (the original M10 code is frozen for custody).
C11<-CAT9;A11<-AC9;ACT11<-ACT9[ACTIVE9];TYPE11<-TYPE9[ACTIVE9]
TOL11<-1e-7;LOW11<- -20
MET11<-c("U","E","D","X","O","H","V","P","R") # skill/evidence/probe/recovery terminal indicators
ACTION11<-c("wait","basic","evidence","train","build","probe","stop","work","outside","default","distress","recover")
MENUS11<-c("basic","evidence","full","full_no_exit");MODES11<-c("none","probe","free","probe_relative","free_relative")
rd11<-function(dir,n)read.csv(file.path(dir,paste0(n,".csv")),stringsAsFactors=FALSE,check.names=FALSE)
tag11<-function(k,x){a<-k[rep(1L,nrow(x)),,drop=FALSE];rownames(a)<-NULL;rownames(x)<-NULL;cbind(a,x)}
read11<-function(conf="config"){
  d<-read9("baseline/m10-config");d$worlds<-rd11("baseline/m10-config","worlds")
  d$eq<-rd11("baseline","m10-equilibria");d$profiles<-rd11("baseline","m10-profiles");d$sc<-rd11("baseline","m10-scenarios")
  d$slices<-rd11(conf,"slices");d$dyn<-rd11(conf,"dynamics");d$mandate<-rd11(conf,"mandate");c<-rd11(conf,"cash")$cash;ex<-rd11(conf,"extra_cases")
  gate9(nrow(d$slices)>0&&!anyDuplicated(key9(d$slices,c("world","lambda","cost")))&&all(d$slices$world%in%d$worlds$world)&&nonneg9(d$slices$lambda)&&
    # Evidence effort must be common/observable in an uncertainty set.
    length(unique(d$slices$cost))==1&&all(d$slices$cost>=0&d$slices$cost<=.4),"M11_SLICES")
  a<-d$dyn;m<-d$mandate
  gate9(nrow(a)==1&&a$H==4&&prob9(c(a$discount,a$train_success,a$recovery_success,a$high_threshold,a$signal_accuracy))&&a$signal_accuracy>=.5&&
    int9(c(a$train_tokens,a$build_tokens,a$basic_tokens,a$evidence_tokens,a$work_net,a$stop_tokens,a$outside_net,a$recovery_grant))&&
    all(c(a$train_tokens,a$build_tokens,a$basic_tokens,a$evidence_tokens,a$stop_tokens)>=1)&&nonneg9(c(a$default_loss,a$distress_loss,a$recovery_loss,a$probe_fee))&&
    all(is.finite(as.numeric(a[1,])))&&nrow(m)==1&&prob9(as.numeric(m[1,])),"M11_DYNAMICS")
  gate9(length(c)>0&&int9(c)&&int9(ex$cash)&&!anyDuplicated(c)&&all(ex$scenario%in%d$sc$scenario)&&all(c(c,ex$cash)<=12),"M11_CASH")
  d$cases<-unique(rbind(expand.grid(scenario=d$sc$scenario,cash=c,stringsAsFactors=FALSE),ex));d$cases<-d$cases[order(match(d$cases$scenario,d$sc$scenario),d$cases$cash),];rownames(d$cases)<-NULL
  # Each world fixes the same wage and truthful effort, preserving observable
  # rewards when conditioning on history. r_E = r_B in the frozen primitives.
  r<-d$r$retention[match(A11,paste(d$r$type,d$r$action,sep="_"))];gate9(near9(r[c(1,4)],r[c(2,5)]),"M11_RETENTION_PAIR")
  d$retain<-r[c(1,4)];d
}
terms11<-function(d,w,g){
  gg<-g
  if(w$priority_neutral)gg$priority<-1
  if(w$strict_fast&&gg$technology=="strict")gg$eval_tokens<-unique(d$g$eval_tokens[d$g$technology=="light"])[1]
  if(w$strict_cheap&&gg$technology=="strict")gg$eval_cost<-unique(d$g$eval_cost[d$g$technology=="light"])[1]
  t<-terms9(d,gg);inc<-ACT11=="inaccurate";ev<-ACT11=="evidence"
  t$intake<-if(w$intake_equal)rep(1,6)else t$tickets
  exposure<-if(w$exposure_equal)rep(1,6)else t$tickets
  t$weight<-exposure*ifelse(inc|ev,gg$priority,1)
  if(w$screen_parity){t$pass[inc]<-t$pass[ev];t$flag[inc]<-t$flag[ev]}
  t$eval_tokens<-gg$eval_tokens;t$eval_cost<-gg$eval_cost;t
}
cache11<-function(){e<-new.env(parent=emptyenv());function(t){
  k<-paste(sprintf("%.17g",c(t$weight,t$pass)),collapse=",");a<-get0(k,e,inherits=FALSE)
  if(is.null(a)){a<-queue9(t$weight,t$pass)$eval;assign(k,a,e)};a
}}
queue_row11<-function(n,sc,t,p,q){
  X<-n[ACTIVE9];apps<-sum(X*t$tickets);intake<-sum(X*t$intake);B<-max(0,floor((sc$budget-p$intake_tokens*intake)/t$eval_tokens))
  y<-q(X,sc$vacancies,B);S<-y[1:6];H<-y[7:12];F<-S*t$flag
  gate9(all(S>=-1e-10&S<=X+1e-10)&&near9(H,S*t$pass)&&sum(H)<=sc$vacancies+1e-10&&sum(S)<=B+1e-10&&
    p$intake_tokens*intake+t$eval_tokens*sum(S)<=sc$budget+1e-10,"M11_QUEUE")
  list(S=S,H=H,F=F,slots=B,apps=apps,intake=intake)
}
# Structural deduplication: λ may change admitted equilibrium but not the
# truthful tagged-person queue once rivals and regime primitives are fixed.
# No rounding or probability threshold is used to delete a source world.
signature11<-function(rival,t)paste(sprintf("%.17g",c(rival,t$weight,t$pass,t$flag,t$intake,t$eval_tokens)),collapse=";")
bank11<-function(d){
  slices<-orig<-worlds<-kernel<-list();Q<-cache11()
  for(si in seq_len(nrow(d$sc))){
    sc<-d$sc[si,];bank<-new.env(parent=emptyenv());nw<-0L
    for(wi in seq_len(nrow(d$slices))){
      w<-d$slices[wi,];E<-d$eq[d$eq$scenario==sc$scenario&d$eq$world==w$world&d$eq$lambda==w$lambda&d$eq$scope=="all"&d$eq$lo<=w$cost&d$eq$hi>=w$cost,]
      slices[[length(slices)+1L]]<-cbind(sc["scenario"],w,data.frame(pure=nrow(E),status=if(nrow(E))"ADMITTED_PURE"else "NO_PURE_EXCLUDED"))
      for(i in seq_len(nrow(E))){
        r<-E[i,];p<-d$profiles[match(r$profile,d$profiles$profile),];n<-as.numeric(p[paste0("n_",C11)])
        g<-d$g[d$g$regime==r$regime,];t<-terms11(d,d$worlds[d$worlds$world==w$world,],g);q<-Q(t)
        z<-queue_row11(n,sc,t,d$p,q)
        rr<-t$retain;rr[ACT11=="inaccurate"]<-rr[ACT11=="evidence"]-w$lambda*(rr[ACT11=="evidence"]-rr[ACT11=="inaccurate"])
        gate9(prob9(rr)&&near9(c(sum(z$H),sum(z$H*rr),sum(z$F),sum(z$F[ACT11!="inaccurate"]),sum(z$H[ACT11=="inaccurate"]),z$slots,z$apps,z$intake),
          as.numeric(r[c("hires","retained","flags","false_flags","inaccurate_hires","screen_slots","applications","intake")])), "M11_M10_REPLAY")
        for(j in which(n[1:4]>0)){
          rival<-n;rival[j]<-rival[j]-1;gate9(sum(rival)==sc$N-1&&all(rival>=0)&&sum(rival[1:4])==sc$low-1,"M11_TAG")
          sig<-signature11(rival,t);id<-get0(sig,bank,inherits=FALSE)
          if(is.null(id)){
            nw<-nw+1L;id<-sprintf("w%03d",nw);assign(sig,id,bank)
            worlds[[length(worlds)+1L]]<-data.frame(scenario=sc$scenario,environment=id,source_world=w$world,source_lambda=w$lambda,source_profile=r$profile,source_regime=r$regime,source_tag=C11[j],
              setNames(as.list(rival),paste0("r_",C11)))
            # The focal has fixed rivals, but own skill changes the total type
            # composition. Each search begins anew against those same rivals.
            for(a in c(2,3,6,7)){
              nn<-rival;nn[a]<-nn[a]+1;z1<-queue_row11(nn,sc,t,d$p,q);k<-match(a,ACTIVE9);den<-nn[a]
              pr<-c(z1$H[k],z1$F[k])/den
              gate9(all(pr>=0)&&sum(pr)<=1+1e-10,"M11_TAG_PROB")
              kernel[[length(kernel)+1L]]<-data.frame(scenario=sc$scenario,environment=id,skill=TYPE9[a],action=if(ACT9[a]=="basic")"basic"else"evidence",
                hire=pr[1],flag=pr[2],reject=1-sum(pr),retain=d$retain[match(TYPE9[a],c("L","H"))],screen=z1$S[k]/den,
                slots=z1$slots,applications=z1$apps,intake=z1$intake)
            }
          }
          orig[[length(orig)+1L]]<-data.frame(scenario=sc$scenario,world=w$world,lambda=w$lambda,cost=w$cost,profile=r$profile,regime=r$regime,tag=C11[j],environment=id)
        }
      }
    }
    gate9(nw>0,"M11_EMPTY_MARKET")
  }
  B<-list(slices=bind9(slices),origins=bind9(orig),worlds=bind9(worlds),kernels=bind9(kernel))
  B$worlds$source_count<-as.integer(table(factor(key9(B$origins,c("scenario","environment")),levels=key9(B$worlds,c("scenario","environment")))))
  B
}
