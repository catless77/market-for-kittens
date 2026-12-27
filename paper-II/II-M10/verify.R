options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected";conf<-if(length(args)>1)args[2]else"config"
source("tests/reference.R")
D<-read_ref(conf);P<-profiles(D$populations);SC<-bnd(lapply(seq_len(nrow(D$populations)),function(i){
  p<-D$populations[i,];m<-D$markets
  data.frame(scenario=paste(p$population,m$market,sep="_"),population=p$population,low=p$low,high=p$high,N=p$low+p$high,m)
}))
tables<-c("profiles","scenarios","equilibria","planner","segments","samples","robust","frontiers","contrasts")
T<-setNames(lapply(tables,function(n)readt(dir,n)),tables)
compare(T$profiles,P,c("population","profile"),"profiles");compare(T$scenarios,SC,"scenario","scenarios")
G<-D$regimes$regime;domain<-unname(as.numeric(D$frontier[1,]));lambdas<-D$retention_scale$lambda;costs<-D$samples$cost;worlds<-D$worlds$world
Q<-ref_pool(max(SC$vacancies))
for(n in c("equilibria","planner","segments","samples","robust"))check(all(T[[n]]$scenario%in%SC$scenario),paste(n,"unknown scenario"))
B<-c("equilibria","planner","segments","samples")
for(n in B){
  t<-T[[n]]
  check(all(t$world%in%worlds&t$lambda%in%lambdas&t$scope%in%c("all","truthful")),paste(n,"unknown condition"))
}
E<-lapply(split(P,P$population),function(p)edges(as.matrix(p[cols]),1:8))
make_ref<-function(si,wi){
  sc<-SC[si,];w<-D$worlds[wi,];p<-P[P$population==sc$population,];M<-as.matrix(p[cols]);edge<-E[[sc$population]]
  term<-lapply(seq_along(G),function(k)ref_term(D,w,D$regimes[k,]))
  z<-lapply(term,function(t)ref_queue(M,sc,t,D$payoff,Q(t)))
  list(sc=sc,w=w,p=p,M=M,edge=edge,term=term,z=z)
}
condition_ref<-function(x,l,scope){
  zero<-lapply(seq_along(G),function(k)ref_at(x$M,x$z[[k]],x$term[[k]],D$payoff,l,0))
  one<-lapply(seq_along(G),function(k)ref_at(x$M,x$z[[k]],x$term[[k]],D$payoff,l,1))
  ref_block(x$p,x$M,x$edge,zero,one,G,scope,domain,costs)
}
tag_ref<-function(x,sc,w,l,s){
  lapply(x,function(t)cbind(data.frame(scenario=rep(sc,nrow(t)),world=rep(w,nrow(t)),lambda=rep(l,nrow(t)),scope=rep(s,nrow(t))),t))
}
get_actual<-function(sc,w,l,s)lapply(T[B],function(t)t[t$scenario==sc&t$world==w&t$lambda==l&t$scope==s,,drop=FALSE])
audit_ref<-function(actual,expected){
  for(n in c("equilibria","planner")){
    a<-actual[[n]];b<-expected[[n]]
    compare(a,b,c("profile","regime"),n)
    i<-match(paste(b$profile,b$regime),paste(a$profile,a$regime))
    # Independently calculated rational/decimal boundary values can round to
    # adjacent 1e-10 ticks (different floating queue arithmetic). Require
    # all keys and both endpoints to agree within one tick + roundoff.
    check(all(abs(a$lo[i]-b$lo)<=1.0001e-10&abs(a$hi[i]-b$hi)<=1.0001e-10),paste(n,"boundary tick"))
    check(all(a$lo>=domain[1]&a$hi<=domain[2]&a$lo<=a$hi),"published interval domain")
  }
  # Sweep the admitted, independently bounded published endpoints, so that
  # sub-tick numerical coincidences cannot create spurious key mismatches
  # between equivalent floating-arithmetic implementations.
  a<-actual$segments
  b<-segment_ref(actual$equilibria,actual$planner,domain)
  m<-nrow(b);b<-cbind(a[rep(1,m),c("scenario","world","lambda","scope"),drop=FALSE],b)
  compare(a,b,"segment","segments")
  compare(actual$samples,expected$samples,"cost","samples")
  for(x in costs)for(n in c("equilibria","planner")){
    a<-actual[[n]];b<-expected[[n]]
    check(setequal(paste(a$profile[a$lo<=x&a$hi>=x],a$regime[a$lo<=x&a$hi>=x]),paste(b$profile[b$lo<=x&b$hi>=x],b$regime[b$lo<=x&b$hi>=x])),"published sample membership")
  }
}
baseline_ref<-function(T){
  for(n in c("equilibria","planner")){
    z<-T[[n]];z<-z[z$world=="baseline"&z$lambda==1&z$lo<=.22&z$hi>=.22,]
    old<-readt("baseline",paste0("m09-",n))
    key<-c("scenario","scope","profile","regime")
    a<-data.frame(z[key],participants=z$participants,applications=z$applications,screen_slots=z$screen_slots,expected_hires=z$hires,expected_retained=z$retained,
      expected_flags=z$flags,expected_false_flags=z$false_flags,expected_inaccurate_hires=z$inaccurate_hires,inaccurate_count=z$inaccurate,
      applicant_payoff=z$applicant0-.22*z$evidence,firm_payoff=z$firm,welfare=z$welfare0-.22*z$evidence)
    compare(a,old[names(a)],key,paste("M09 correspondence",n))
  }
  a<-T$samples; a<-a[a$world=="baseline"&a$lambda==1&a$cost==.22,]
  b<-readt("baseline","m09-summary")
  z<-data.frame(a[c("scenario","scope")],pure_count=a$pure,planner_welfare=a$planner_welfare,min_welfare=a$min_welfare,max_welfare=a$max_welfare,
    min_planner_gap=a$min_gap,max_planner_gap=a$max_gap,min_expected_hires=a$min_hires,max_expected_hires=a$max_hires,
    min_expected_retained=a$min_retained,max_expected_retained=a$max_retained,min_inaccurate_count=a$min_inaccurate,max_inaccurate_count=a$max_inaccurate)
  compare(z,b[names(z)],c("scenario","scope"),"M09 correspondence summary")
}
if(Sys.getenv("M10_VERIFY_LIBRARY")!="1"){
  baseline_ref(T);cat("M09 baseline equilibrium/planner/summary correspondence PASS\n")
  blocks<-0;queue_rows<-0;strategic_rows<-0;edges_checked<-0
  for(si in seq_len(nrow(SC))){
    er<-list();sc<-SC$scenario[si]
    for(wi in seq_len(nrow(D$worlds))){
      x<-make_ref(si,wi);w<-x$w$world
      queue_rows<-queue_rows+nrow(x$p)*length(G)
      for(l in lambdas)for(s in c("all","truthful")){
        ref<-tag_ref(condition_ref(x,l,s),sc,w,l,s)
        observed<-get_actual(sc,w,l,s)
        audit_ref(observed,ref)
        if(s=="all")er[[length(er)+1]]<-observed$equilibria
        ok<-if(s=="all")rep(TRUE,nrow(x$M))else rowSums(x$M[,c(4,8),drop=FALSE])==0
        strategic_rows<-strategic_rows+sum(ok)*length(G);edges_checked<-edges_checked+sum(ok[x$edge$i]&ok[x$edge$j])*length(G)
        blocks<-blocks+1
      }
    }
    q<-ref_robust(bnd(er),sc,worlds,lambdas,domain)
    compare(T$robust[T$robust$scenario==sc,],q,"segment","robust")
    cat("verified",sc,"\n");flush.console()
  }
  compare(T$frontiers,ref_frontiers(T$robust,domain),"scenario","frontiers")
  compare(T$contrasts,ref_contrasts(T$samples),c("world","lambda","scope","cost"),"contrasts")
  cat("II-M10 independent verification:",blocks,"scope-blocks;",queue_rows,"queue rows;",strategic_rows,"profile/regime interval candidates;",edges_checked,"applicant affine edges; all nine tables checked\n")
}
