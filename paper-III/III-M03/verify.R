source("model.R")
# Independent oracle assigns each individual to all compatible final cells,
# explicitly listing sets rather than using Hall inequalities or bit masks.
oracle <- function(x,N) {
  stopifnot(sum(x)<=N)
  choices<-list(1L,2L,c(1L,2L),3L,4L,c(3L,4L),c(1L,3L),c(2L,4L),1:4)
  z<-as.numeric(t(x));z[9]<-z[9]+N-sum(z)
  ans<-matrix(0,nrow=1,ncol=4)
  for(i in seq_along(z))if(z[i]>0)for(j in seq_len(z[i])){
    ans<-unique(do.call(rbind,lapply(choices[[i]],function(k){
      m<-ans;m[,k]<-m[,k]+1;m
    })))
  }
  ans
}
select <- function(w,gl,gh,rl,rh) {
  g<-rowSums(w[,1:2,drop=FALSE]);r<-rowSums(w[,c(1,3),drop=FALSE])
  w[g>=gl&g<=gh&r>=rl&r<=rh,,drop=FALSE]
}
# Exact threshold oracle uses each complete table, not selected min/max.
truth <- function(w) {
  if(!nrow(w))return(list(state="INCONSISTENT",class="UNRESOLVED"))
  a<-w[,1]+w[,2];b<-w[,3]+w[,4]
  if(any(a==0|b==0))return(list(state="GROUP_MAY_BE_EMPTY",class="UNRESOLVED"))
  num<-w[,1]*b-w[,3]*a;den<-a*b
  class<-if(all(20*num>den))"POSITIVE_MATERIAL" else if(all(20*num< -den))"NEGATIVE_MATERIAL"
    else if(all(20*num>= -den & 20*num<=den))"WITHIN_MARGIN" else "UNRESOLVED"
  list(state="BOUNDED",class=class,lower=min(num/den),upper=max(num/den))
}
same <- function(ans,w,state="CONDITIONAL_ON_MARGINS") {
  y<-truth(w)
  stopifnot(identical(ans$classification,y$class))
  if(y$state!="BOUNDED"){
    stopifnot(ans$status==y$state,is.na(ans$lower),is.na(ans$upper))
  }else{
    stopifnot(ans$status==state,abs(ans$lower-y$lower)<1e-12,abs(ans$upper-y$upper)<1e-12)
    for(k in c("lower","upper")){
      v<-as.numeric(ans[[paste0(k,"_witness")]])
      if(state=="CONDITIONAL_ON_CAP")v<-c(v[2],v[1]-v[2],v[4],v[3]-v[4])
      stopifnot(length(v)==4,any(apply(w,1,function(row)all(v==row))),
        abs(v[1]/sum(v[1:2])-v[3]/sum(v[3:4])-ans[[k]])<1e-12)
    }
  }
}
bad<-function(expr)stopifnot(inherits(try(force(expr),silent=TRUE),"try-error"))
zero<-matrix(0,3,3)
# Highlight semantic seams before exhaustive tests (fast mutation detection).
xx<-rbind(c(40,20,0),c(10,30,0),c(0,0,0))
stopifnot(abs(margin_gap(xx,150,90,90,60,60)$lower-1/9)<1e-12,
   abs(margin_gap(xx,150,90,90,60,60)$upper-7/18)<1e-12,
   margin_gap(xx,150,0,150,0,49)$status=="INCONSISTENT",
   coverage_gap(xx,32)$classification=="POSITIVE_MATERIAL",
   coverage_gap(xx,33)$classification=="UNRESOLVED",
   coverage_gap(xx,Inf)$status=="UNBOUNDED_FRAME_CLOSURE",
   margin_gap(zero,2)$status=="GROUP_MAY_BE_EMPTY")
same(margin_gap(zero,2,1,1,0,2),select(oracle(zero,2),1,1,0,2))
edge<-rbind(c(1,19,0),c(0,20,0),c(0,0,0))
stopifnot(margin_gap(edge,40,20,20,1,1)$classification=="WITHIN_MARGIN",
    margin_gap(edge[c(2,1,3),],40,20,20,1,1)$classification=="WITHIN_MARGIN",
    abs(submission_gap(100,100,60,20)$lower+.4)<1e-12,
    abs(submission_gap(100,100,60,20)$upper-.8)<1e-12,
    submission_gap(2,2,0,1)$status=="SUBMITTER_GROUP_MAY_BE_EMPTY")
bad(margin_gap(xx,99));bad(margin_gap(xx,150,91,90));bad(margin_gap(xx,150,r_hi=151))
bad(margin_gap(zero,1001));bad(margin_gap(zero,2.1));bad(margin_gap(zero,2,r_lo=-1))
bad(coverage_gap(xx,-1));bad(coverage_gap(xx,0.5));bad(coverage_gap(xx,1e6))
bad(submission_gap(10,10,3,2,2,10,2,10))
bad(submission_gap(10,10,3,2,3,11,2,10))
# Enumerate all compositions of <=3 observed units among 9 partial labels,
# with 0 or 1 additional uncovered member; then all exact (incl impossible)
# G/P margins, unrestricted margins and several interval patterns.
comps<-function(n,k) {
  if(k==1L)return(matrix(n,nrow=1L))
  do.call(rbind,lapply(0:n,function(i)cbind(i,comps(n-i,k-1L))))
}
num<-0L;cap_tests<-0L;full_tables<-0L
set.seed(20261228)
for(n in 1:3)for(i in seq_len(nrow(comps(n,9L)))){
  x<-matrix(comps(n,9L)[i,],3,3,byrow=TRUE)
  for(N in max(n,2):(n+1)){
    if(N<n||N<2)next
    w<-oracle(x,N);full_tables<-full_tables+1L
    for(g in 0:N)for(r in 0:N){
      e<-select(w,g,g,r,r)
      a<-margin_gap(x,N,g,g,r,r)
      same(a,e)
      stopifnot(a$feasible_margins==as.integer(nrow(e)>0))
      num<-num+1L
    }
    for(j in seq_len(4L)){
      gr<-if(j==1)c(0,N)else sort(sample(0:N,2,replace=TRUE))
      rr<-if(j==1)c(0,N)else sort(sample(0:N,2,replace=TRUE))
      e<-select(w,gr[1],gr[2],rr[1],rr[2])
      a<-margin_gap(x,N,gr[1],gr[2],rr[1],rr[2])
      same(a,e)
      stopifnot(a$feasible_margins==nrow(unique(data.frame(g=rowSums(e[,1:2,drop=FALSE]),
        r=rowSums(e[,c(1,3),drop=FALSE])))))
      num<-num+1L
    }
  }
  if(sum(x[1,])>0&&sum(x[2,])>0){
    for(cap in 0:2){
      # All possible missing counts, not merely the cap. Gap extrema attained
      # at cap; witness should correspond to a table of that or lesser size.
      o<-do.call(rbind,lapply(0:cap,function(k)oracle(x,n+k)))
      same(coverage_gap(x,cap),o,"CONDITIONAL_ON_CAP")
      cap_tests<-cap_tests+1L
    }
  }else stopifnot(coverage_gap(x,2)$status=="GROUP_NOT_ESTABLISHED")
}
# Larger exact margin with no known group: independently fixed margins can
# establish nonempty groups. Maximum input integer cross-products are safe.
large<-rbind(c(50000,450000,0),c(25000,475000,0),c(0,0,0))
a<-margin_gap(large,1e6,5e5,5e5,75000,75000)
stopifnot(abs(a$lower-.05)<1e-12,a$classification=="WITHIN_MARGIN")
# Integer inputs at the supported scale must not overflow R integer products.
storage.mode(large)<-"integer"
a<-coverage_gap(large,0L)
stopifnot(abs(a$lower-.05)<1e-12,a$classification=="WITHIN_MARGIN")
a<-submission_gap(500000L,500000L,50000L,25000L,500000L,500000L,500000L,500000L)
stopifnot(abs(a$lower-.05)<1e-12,a$classification=="WITHIN_MARGIN")
# Independent nested denominator enumeration over small group counts
# (every valid integer submission count within every allowed interval).
intervals<-function(lo,hi)do.call(rbind,lapply(lo:hi,function(a)cbind(a,a:hi)))
funnel_tests<-0L
for(n1 in 1:4)for(n0 in 1:4)for(v1 in 0:n1)for(v0 in 0:n0){
  i1<-intervals(v1,n1);i0<-intervals(v0,n0)
  for(i in seq_len(nrow(i1)))for(j in seq_len(nrow(i0))){
    s1<-i1[i,];s0<-i0[j,]
    ans<-submission_gap(n1,n0,v1,v0,s1[1],s1[2],s0[1],s0[2])
    if(s1[1]==0||s0[1]==0){
      stopifnot(ans$status=="SUBMITTER_GROUP_MAY_BE_EMPTY",is.na(ans$lower))
    }else{
      d<-expand.grid(s1=s1[1]:s1[2],s0=s0[1]:s0[2])
      nu<-v1*d$s0-v0*d$s1;de<-d$s1*d$s0
      class<-if(all(20*nu>de))"POSITIVE_MATERIAL" else if(all(20*nu< -de))"NEGATIVE_MATERIAL"
        else if(all(20*nu>= -de&20*nu<=de))"WITHIN_MARGIN" else "UNRESOLVED"
      stopifnot(ans$status=="CONDITIONAL_ON_SUBMISSION_BOUNDS",
        abs(ans$lower-min(nu/de))<1e-12,abs(ans$upper-max(nu/de))<1e-12,
        ans$classification==class,
        abs(v1/ans$lower_witness[1]-v0/ans$lower_witness[2]-ans$lower)<1e-12,
        abs(v1/ans$upper_witness[1]-v0/ans$upper_witness[2]-ans$upper)<1e-12)
    }
    funnel_tests<-funnel_tests+1L
  }
}
# Admission separation: dashboard metrics never become cohort audit input.
a<-read.csv("generated/empirical-status.csv",stringsAsFactors=FALSE)
stopifnot(identical(a$question,c("H1","H2")),all(a$admitted_cohort_tables==0),
  all(a$status=="EMPIRICAL_IDENTIFICATION_BLOCKED"),all(is.na(a$lower)),all(is.na(a$upper)))
stopifnot(nrow(read.csv("data/aggregate-request-template.csv"))==0L,
  all(read.csv("data/public-dashboard-observations.csv")$admission=="SOURCE_LEVEL_ONLY"))
cat(sprintf("PASS %d fixed/interval margin comparisons (%d observed-size instances); attainable extrema; exact 5pp and inconsistency/empty-group checks\n",num,full_tables))
cat(sprintf("PASS %d bounded-incomplete-frame comparisons over all omitted counts\n",cap_tests))
cat(sprintf("PASS %d nested submission comparisons; administrative attribution not identified\n",funnel_tests))
cat("PASS admission separation: zero empirical cohort tables\n")
