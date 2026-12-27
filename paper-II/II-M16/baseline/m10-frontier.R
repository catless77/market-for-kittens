# Matrix queue replay; shared cache indexed by actual observable weights/pass
# (not by labels). The same queue is reused across retention/cost primitives.
queue_cache10<-function(){
  env<-new.env(hash=TRUE,parent=emptyenv())
  function(t){
    k<-paste(c(t$weight,t$pass),collapse=",")
    q<-get0(k,env,inherits=FALSE)
    if(is.null(q)){q<-queue9(t$weight,t$pass)$eval;assign(k,q,env)}
    q
  }
}
static10<-function(M,sc,t,p,q){
  X<-M[,ACTIVE9,drop=FALSE];N<-rowSums(X);app<-as.vector(X%*%t$tickets);intake<-as.vector(X%*%t$intake)
  B<-pmax(0,floor((sc$budget-p$intake_tokens*intake)/t$eval_tokens))
  Q<-t(vapply(seq_len(nrow(X)),function(i)q(X[i,],sc$vacancies,B[i]),numeric(12)))
  S<-Q[,1:6];H<-Q[,7:12];F<-sweep(S,2,t$flag,"*")
  gate9(all(S>=-TOL9&S<=X+TOL9)&&all(abs(H-sweep(S,2,t$pass,"*"))<TOL9)&&all(rowSums(H)<=sc$vacancies+TOL9)&&
    all(p$intake_tokens*intake+t$eval_tokens*rowSums(S)<=sc$budget+TOL9),"M10_CAPACITY")
  list(X=X,H=H,F=F,S=S,applications=app,intake=intake,slots=B,participants=N,
    resource=p$intake_cost*intake+t$eval_cost*rowSums(S),hires=rowSums(H),inaccurate_hires=rowSums(H[,INC10,drop=FALSE]))
}
affine10<-function(M,z,t,p,r){
  wh<-p$wage+p$discount*(r*p$wage-(1-r)*p$worker_separation)
  fh<-t$prod-p$wage+p$discount*(r*(t$prod-p$wage)-(1-r)*p$firm_separation)
  # Per-category aggregate worker utility at x=0, then divide only occupied.
  u<-sweep(z$H,2,wh,"*")-p$worker_flag*z$F-sweep(z$X,2,t$effort,"*")
  pay<-matrix(0,nrow(M),8);pay[,ACTIVE9]<-ifelse(z$X>0,u/pmax(z$X,1),NA_real_)
  ap<-rowSums(u);fi<-as.vector(z$H%*%fh-z$F%*%t$flagcost)-z$resource
  retained<-as.vector(z$H%*%r)
  list(pay=pay,ap0=ap,firm=fi,w0=ap+fi,retained=retained,hires=z$hires,flags=rowSums(z$F),
       falseflags=rowSums(z$F[,!INC10,drop=FALSE]),applications=z$applications,intake=z$intake,slots=z$slots,
       participants=z$participants,inaccurate_hires=z$inaccurate_hires,inc=rowSums(M[,I10,drop=FALSE]),ev=rowSums(M[,E10,drop=FALSE]))
}
# Given b+s*x<=TOL9, aggregate lower/upper bounds over edges. Candidate
# profiles with no admissible edges are handled by default domain limits.
interval10<-function(n,e,gain,domain,firm_ok,ok){
  gate9(length(gain)==nrow(e)&&all(is.finite(gain)),"M10_GAIN")
  lo<-rep(domain[1],n);hi<-rep(domain[2],n);bad<-rep(FALSE,n)
  ix<-which(e$slope<0)
  if(length(ix)){a<-tapply(gain[ix]-TOL9,e$i[ix],max);i<-as.integer(names(a));lo[i]<-pmax(lo[i],as.vector(a))}
  ix<-which(e$slope>0)
  if(length(ix)){a<-tapply(TOL9-gain[ix],e$i[ix],min);i<-as.integer(names(a));hi[i]<-pmin(hi[i],as.vector(a))}
  bad[e$i[e$slope==0&gain>TOL9]]<-TRUE
  keep<-which(ok&firm_ok&!bad&lo<=hi+1e-13)
  # Treat roundoff of coincident constraints below 1e-13 as a numerical tie.
  lo<-pmax(domain[1],snap10(lo));hi<-pmin(domain[2],snap10(hi))
  keep<-keep[lo[keep]<=hi[keep]]
  list(i=keep,lo=lo[keep],hi=hi[keep])
}
# For each planner profile W_i(x)=w0_i-countE_i*x, compare with the
# maximum intercept among competitors with the same evidence count. This
# preserves all near-tied profiles, not only one representative.
planner10<-function(w0,ev,domain){
  top<-tapply(w0,ev,max);levels<-as.numeric(names(top))
  lo<-rep(domain[1],length(ev));hi<-rep(domain[2],length(ev));bad<-rep(FALSE,length(ev))
  for(k in seq_along(top)){
    b<-as.numeric(top[k])-w0;s<-ev-levels[k]
    lower<-which(s<0);upper<-which(s>0)
    lo[lower]<-pmax(lo[lower],(b[lower]-TOL9)/(-s[lower]))
    hi[upper]<-pmin(hi[upper],(TOL9-b[upper])/s[upper])
    bad<-bad|(s==0&b>TOL9)
  }
  i<-which(!bad&lo<=hi+1e-13);lo<-pmax(domain[1],snap10(lo));hi<-pmin(domain[2],snap10(hi));i<-i[lo[i]<=hi[i]]
  list(i=i,lo=lo[i],hi=hi[i])
}
frame10<-function(p,k,a,i,lo,hi,fr){
  data.frame(profile=p$profile[i],regime=rep(k,length(i)),lo=lo,hi=hi,inaccurate=a$inc[i],evidence=a$ev[i],
    participants=a$participants[i],applications=a$applications[i],intake=a$intake[i],screen_slots=a$slots[i],hires=a$hires[i],
    retained=a$retained[i],flags=a$flags[i],false_flags=a$falseflags[i],inaccurate_hires=a$inaccurate_hires[i],
    applicant0=a$ap0[i],firm=a$firm[i],welfare0=a$w0[i],firm_regret=fr[i],stringsAsFactors=FALSE)
}
pair10<-function(X,Y,domain){
  x<-sort(unique(c(domain,X$lo,X$hi,Y$lo,Y$hi)))
  n<-length(x);data.frame(segment=seq_len(2*n-1),kind=rep(c("point","open"),length.out=2*n-1),
    lo=rep(x,each=2)[seq_len(2*n-1)],hi=rep(x,each=2)[2:(2*n)])
}
active10<-function(z,l,h)which(z$lo<=l&z$hi>=h)
cat10<-function(eq,i){
  n<-length(i);truth<-sum(eq$inaccurate[i]==0)
  c(pure=n,truthful=truth,inaccurate=n-truth,no_pure=as.integer(n==0),truthful_only=as.integer(n>0&&truth==n),
    inaccurate_only=as.integer(n>0&&truth==0),coexist=as.integer(truth>0&&truth<n))
}
segments10<-function(eq,pl,domain){
  s<-pair10(eq,pl,domain)
  C<-t(vapply(seq_len(nrow(s)),function(j){
    i<-active10(eq,s$lo[j],s$hi[j]);k<-active10(pl,s$lo[j],s$hi[j])
    gate9(length(k)>0,"M10_PLANNER_GAP")
    c(cat10(eq,i),planner=length(k),planner_truthful=sum(pl$inaccurate[k]==0))
  },numeric(9)))
  cbind(s,as.data.frame(C))
}
range10<-function(v)if(!length(v))c(NA_real_,NA_real_)else range(v)
sample10<-function(eq,pl,costs){
  bind9(lapply(costs,function(x){
    i<-active10(eq,x,x);j<-active10(pl,x,x);a<-eq[i,];b<-pl[j,]
    W<-a$welfare0-a$evidence*x;P<-b$welfare0-b$evidence*x;best<-max(P)
    nums<-c(cat10(eq,i),planner=length(j),planner_truthful=sum(b$inaccurate==0),
      planner_welfare=best,setNames(range10(a$inaccurate),c("min_inaccurate","max_inaccurate")),
      setNames(range10(a$hires),c("min_hires","max_hires")),setNames(range10(a$retained),c("min_retained","max_retained")),
      setNames(range10(a$applicant0-a$evidence*x),c("min_applicant","max_applicant")),setNames(range10(a$firm),c("min_firm","max_firm")),
      setNames(range10(W),c("min_welfare","max_welfare")),setNames(range10(best-W),c("min_gap","max_gap")))
    data.frame(cost=x,as.list(nums))
  }))
}
# Scope-specific equilibrium intervals plus planner frontier.
block10<-function(p,M,edges,aff,reg,scope,domain,costs){
  n<-nrow(M);ok<-if(scope=="all")rep(TRUE,n)else rowSums(M[,I10,drop=FALSE])==0
  e<-edges[ok[edges$i]&ok[edges$j],];firm<-sapply(aff,function(a)a$firm)
  best<-apply(firm,1,max);eq<-list();full<-list()
  for(k in seq_along(reg)){
    a<-aff[[k]];gain<-a$pay[cbind(e$j,e$to)]-a$pay[cbind(e$i,e$from)];fr<-pmax(0,best-a$firm)
    z<-interval10(n,e,gain,domain,fr<=TOL9,ok)
    eq[[k]]<-frame10(p,reg[k],a,z$i,z$lo,z$hi,fr)
    i<-which(ok);full[[k]]<-frame10(p,reg[k],a,i,rep(0,length(i)),rep(0,length(i)),fr)
  }
  eq<-bind9(eq);all<-bind9(full)
  f<-planner10(all$welfare0,all$evidence,domain)
  pl<-all[f$i,];pl$lo<-f$lo;pl$hi<-f$hi;rownames(pl)<-NULL
  list(equilibria=eq,planner=pl,segments=segments10(eq,pl,domain),samples=sample10(eq,pl,costs))
}
robust10<-function(eq,seg,sc,worlds,lambdas,domain){
  # Use only unrestricted candidate/firm equilibria. For each tested condition
  # (world,lambda), counts are existential over that condition's equilibrium set.
  # No probability distribution is placed on the finite conditions.
  id<-expand.grid(world=worlds,lambda=lambdas,stringsAsFactors=FALSE)
  group<-split(eq,paste(eq$world,eq$lambda,sep="|"))
  empty<-eq[FALSE,]
  z<-sort(unique(c(domain,eq$lo,eq$hi)))
  p<-data.frame(segment=seq_len(2*length(z)-1),kind=rep(c("point","open"),length.out=2*length(z)-1),
    lo=rep(z,each=2)[seq_len(2*length(z)-1)],hi=rep(z,each=2)[2:(2*length(z))])
  p$scenario<-sc
  v<-t(vapply(seq_len(nrow(p)),function(j){
    q<-vapply(seq_len(nrow(id)),function(i){
      e<-group[[paste(id$world[i],id$lambda[i],sep="|")]];if(is.null(e))e<-empty
      a<-active10(e,p$lo[j],p$hi[j]);s<-cat10(e,a)
      c(s["pure"]>0,s["truthful"]>0,s["inaccurate"]>0,s["truthful_only"]>0,s["no_pure"]>0,s["coexist"]>0)
    },logical(6))
    k<-unname(rowSums(q));c(conditions=nrow(id),pure_conditions=k[1],truthful_conditions=k[2],inaccurate_conditions=k[3],truthful_only_conditions=k[4],no_pure_conditions=k[5],coexist_conditions=k[6])
  },numeric(7)))
  cbind(p,as.data.frame(v))
}
# Frontier prefix is the connected initial region, not an implication of
# global monotonicity. Report total open-cell length separately.
frontier_summary10<-function(r,domain){
  bind9(lapply(unique(r$scenario),function(sc){
    z<-r[r$scenario==sc,];good<-z$truthful_only_conditions==z$conditions
    i<-which(!good);first<-if(length(i))i[1]else NA_integer_
    end<-if(!good[1])NA_real_ else if(is.na(first))domain[2]else z$lo[first]
    closed<-if(!good[1])FALSE else if(is.na(first))TRUE else z$kind[first]=="open"
    span<-function(flag)sum((z$hi-z$lo)[z$kind=="open"&flag])
    data.frame(scenario=sc,conditions=z$conditions[1],prefix_start=domain[1],prefix_end=end,prefix_end_included=closed,
      first_failure_kind=if(is.na(first))"none"else z$kind[first],first_failure_lo=if(is.na(first))NA_real_ else z$lo[first],
      first_failure_hi=if(is.na(first))NA_real_ else z$hi[first],truthful_only_span=span(good),
      truthful_exists_all_span=span(z$truthful_conditions==z$conditions),
      inaccurate_possible_span=span(z$inaccurate_conditions>0),no_pure_some_span=span(z$no_pure_conditions>0))
  }))
}
contrasts10<-function(s,worlds){
  z<-list()
  for(w in setdiff(worlds,"baseline"))for(l in unique(s$lambda))for(scope in unique(s$scope))for(x in unique(s$cost)){
    a<-s[s$world==w&s$lambda==l&s$scope==scope&s$cost==x,]
    b<-s[s$world=="baseline"&s$lambda==l&s$scope==scope&s$cost==x,]
    gate9(setequal(a$scenario,b$scenario)&&!anyDuplicated(a$scenario)&&!anyDuplicated(b$scenario),"M10_CONTRAST")
    b<-b[match(a$scenario,b$scenario),];both<-a$pure>0&b$pure>0
    z[[length(z)+1L]]<-data.frame(world=w,lambda=l,scope=scope,cost=x,market_pairs=nrow(a),
      truthful_only_added=sum(a$truthful_only==1&b$truthful_only==0),truthful_only_lost=sum(a$truthful_only==0&b$truthful_only==1),
      inaccurate_possible_removed=sum(a$inaccurate==0&b$inaccurate>0),inaccurate_possible_added=sum(a$inaccurate>0&b$inaccurate==0),
      no_pure_added=sum(a$no_pure==1&b$no_pure==0),no_pure_resolved=sum(a$no_pure==0&b$no_pure==1),both_pure=sum(both),
      all_eq_welfare_better=sum(a$min_welfare[both]>b$max_welfare[both]+TOL9),all_eq_welfare_worse=sum(a$max_welfare[both]<b$min_welfare[both]-TOL9),
      planner_welfare_better=sum(a$planner_welfare>b$planner_welfare+TOL9),planner_welfare_worse=sum(a$planner_welfare<b$planner_welfare-TOL9))
  }
  bind9(z)
}
