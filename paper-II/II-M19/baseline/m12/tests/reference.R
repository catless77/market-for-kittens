# Only manifest-bound independent M11 reference code is imported here.
source("baseline/m11/tests/reference-bank.R")
source("baseline/m11/tests/reference-dynamic.R")
source("baseline/m11/tests/audit.R")
REFEPS<-1e-6
ref_design12<-function(){
  E<-readt("config","design")
  A1<-"low_heavy_J1_B20";A2<-"high_heavy_J2_B26";A3<-"low_heavy_J3_B26"
  make<-function(panel,sc,cash,h=4,o=.18,p=.65,t=2,k=1,a=.8,f=.03){
    x<-expand.grid(scenario=sc,cash=cash,H=h,outside_reward=o,train_success=p,train_tokens=t,pass_scale=k,signal_accuracy=a,probe_fee=f,stringsAsFactors=FALSE)
    cbind(panel=panel,x)
  }
  sc<-readt("baseline","m10-scenarios")$scenario
  d<-bnd(list(make("benchmark",sc,c(0,2,4,6)),make("benchmark",A2,c(1,3,5)),
    make("factorial",c(A1,A2,A3),c(4,6),o=c(0,.36),p=c(.35,.9),t=c(1,3),k=c(.75,1)),
    make("horizon",c(A1,A2),0:6,h=3:5),
    make("information",c(A1,A2),c(4,6),a=c(.5,.65,.8,1),f=c(0,.1)),
    make("fallback",c(A2,A3),c(4,6),o=(0:6)*.06)))
  check(identical(names(E),c("case_id",names(d)))&&identical(E$case_id,sprintf("c%04d",seq_len(nrow(E)))),"REF_DESIGN_SCHEMA")
  # Compare exact rows by normalized numeric representation; producer's
  # order is intentionally not reused. Values are decimal design levels.
  compare(E[names(d)],d,names(d),"REF_DESIGN_COVERAGE")
  E
}
ref_stress12<-function(d,B,k){
  if(k==1)return(B$kernels)
  pool<-ref_bpool(max(d$sc$vacancies));out<-list()
  for(i in seq_len(nrow(B$worlds))){
    w<-B$worlds[i,];s<-d$sc[d$sc$scenario==w$scenario,]
    t<-ref_t11(d,d$worlds[d$worlds$world==w$source_world,],d$regimes[d$regimes$regime==w$source_regime,])
    original<-t$pass
    t$pass<-k*original;t$flag<-t$flag+(original-t$pass)/4
    check(all(t$pass>=0&t$flag>=0&t$pass+t$flag<=1+tol),"REF_STRESS_MASS")
    q<-pool(t);rival<-as.numeric(w[paste0("r_",C)])
    for(j in which(C%in%c("L_basic","L_evidence","H_basic","H_evidence"))){
      n<-rival;n[j]<-n[j]+1;ans<-ref_queue11(n,s,t,d$payoff,q);u<-match(C[j],A)
      hire<-ans$H[u]/n[j];flag<-ans$F[u]/n[j]
      out[[length(out)+1]]<-data.frame(scenario=w$scenario,environment=w$environment,skill=substr(C[j],1,1),action=act[u],hire=hire,flag=flag,reject=1-hire-flag,retain=t$retain[u],
        screen=ans$S[u]/n[j],slots=ans$slots,applications=ans$applications,intake=ans$intake)
    }
  }
  bnd(out)
}
ref_bank12<-function(d){
  B<-ref_bank11(d)
  by<-list("0.75"=ref_stress12(d,B,.75),"1"=B$kernels)
  K<-bnd(lapply(names(by),function(k)cbind(pass_scale=as.numeric(k),by[[k]])))
  list(base=B,kernels=K,by=by)
}
ref_params12<-function(d,c){
  d$dyn$H<-c$H;d$dyn$outside_reward<-c$outside_reward
  d$dyn$train_success<-c$train_success;d$dyn$train_tokens<-c$train_tokens
  d$dyn$signal_accuracy<-c$signal_accuracy;d$dyn$probe_fee<-c$probe_fee
  d
}
ref_modes12<-function(c)if(c$panel=="information")c("none","probe_relative","free_relative")else"none"
ref_menus12<-function(c,m)if(m=="none"&&!(c$panel%in%c("information","fallback")))c("basic","evidence","full","full_no_exit")else c("full","full_no_exit")
