# Exact integer displays and finite identification extensions. The source values
# are reported labels; the frames, caps and allocations are stipulated examples.
args <- commandArgs(TRUE); out <- if(length(args)) args[1] else "generated"
dir.create(out,recursive=TRUE,showWarnings=FALSE)
a <- rbind(read.csv("public-package/anchors.csv"),read.csv("review17-anchors.csv"),read.csv("review19-anchors.csv"))
get <- function(id) {stopifnot(sum(a$id==id)==1); a$value[a$id==id]}
Y <- get("survey_yes"); yes <- 1000*get("survey_rate"); no <- 1000*get("p05_no")
stopifnot(yes+no==1000,abs(get("c06_current")+get("c06_former")-get("worker_share"))<1e-12,
          get("c06_current")+get("c06_former")+get("c06_never")==1)
m <- Y:(2*Y)
# Rational inequalities, no floating-point rounding policy.
near <- m[2000*Y >= (2*yes-1)*m & 2000*Y < (2*yes+1)*m &
          2000*(m-Y) >= (2*no-1)*m & 2000*(m-Y) < (2*no+1)*m]
comp <- m[1000*Y >= yes*m & 1000*Y < (yes+1)*m]
both <- comp[1000*(comp-Y)>=no*comp & 1000*(comp-Y)<(no+1)*comp]
sets <- list(nearest_half_up_both=near,truncate_yes_complement_no=comp,truncate_both=both)
# Explicit infeasible row encodes the empty denominator set.
display <- do.call(rbind,lapply(names(sets),function(nm) data.frame(rule=nm,denominator=if(length(sets[[nm]])) sets[[nm]] else NA_integer_)))
write.csv(display,file.path(out,"p05_display19.csv"),row.names=FALSE)
qs <- vapply(c("never","sometimes","rarely","often"),function(x)get(paste0("p06_",x)),numeric(1))
bins <- function(n,q,rule) {
 k <- 0:n; x <- 200*k; l <- (2*q-1)*n; u <- (2*q+1)*n
 switch(rule,
  half_up=k[x>=l & x<u],
  half_down=k[x>l & x<=u],
  half_even=k[(x>l & x<u) | (q%%2==0 & (x==l | x==u))],
  truncation=k[100*k>=q*n & 100*k<(q+1)*n],
  stop("invalid rule"))
}
freq <- do.call(rbind,lapply(c("half_up","half_even","half_down","truncation"),function(rule) do.call(rbind,lapply(c(198L,200L),function(n) {
  b <- lapply(qs,function(q) bins(n,q,rule)); combos <- expand.grid(b); good <- combos[rowSums(combos)==n,,drop=FALSE]
  data.frame(rule=rule,n=n,min_sum=sum(vapply(b,min,integer(1))),max_sum=sum(vapply(b,max,integer(1))),solutions=nrow(good),
             witness=if(nrow(good)) paste(as.integer(good[1,]),collapse="/") else "")
}))))
write.csv(freq,file.path(out,"p06_ties19.csv"),row.names=FALSE)
# For fixed F,m, minimum eligible response D minimizes positives; upper attained
# with all possible positive respondents and all eligible nonrespondents positive.
frames <- function(den,rule) {
 F <- seq.int(min(den)-min(den)%/%10,(5*max(den))%/%4)
 rows <- lapply(F,function(f) {
   d <- pmax(den-den%/%10,(4*f+4)%/%5)
   ok <- d<=pmin(den,f); n <- den[ok]; d <- d[ok]; stopifnot(length(n)>0)
   L <- max(0,min(Y-n+d)); U <- max(pmin(Y,d)+f-d)
   data.frame(rule=rule,frame=f,min_yes=L,max_yes=U,lower=L/f,upper=U/f,majority=2*L>f)
 })
 do.call(rbind,rows)
}
f <- rbind(frames(near,"nearest_half_up_both"),frames(sort(union(near,comp)),"union_with_complement"))
write.csv(f,file.path(out,"finite_frame19.csv"),row.names=FALSE)
# Conditional examples linking the finite cap to subgroup assignment and MTR to individual outcomes.
r <- Y/max(near)
k <- 131; h <- 7; T <- 20000; G <- 1000
M <- c(2500,102,100,2298)
claims <- c(outsider_cutoff_perfect=1-(1-r)/(1-1/(2*.8)),
 outsider_cutoff_sp95=1-(1-r)/(.95*(1-1/(2*.8))),
 finite_nonmajority_min=min(f$frame[!f$majority]),finite_nonmajority_max=max(f$frame[!f$majority]),
 finite_min=min(f$lower),finite_frame5000=f$lower[f$frame==5000 & f$rule=="union_with_complement"],
 cap_flags=k*h,aggregate_cap=k*h/T,group_lower=0,group_upper=min(G,k*h)/G,
 mtr_s=sum(M[1:2]),mtr_b=sum(M[c(1,3)]),mtr_harmed=M[3],mtr_att=(M[2]-M[3])/sum(M))
write.csv(data.frame(id=names(claims),value=unname(claims)),file.path(out,"claims19.csv"),row.names=FALSE)
pct <- function(x,n=2) sprintf(paste0("%.",n,"f\\%%"),100*x)
v <- function(id) unname(claims[id])
bindings <- c(OutsiderSpCut=pct(v("outsider_cutoff_sp95"),4),FrameAmbigLo=as.character(v("finite_nonmajority_min")),
 FrameAmbigHi=as.character(v("finite_nonmajority_max")),FrameFiniteMin=pct(v("finite_min"),4),
 FrameFiveThousand=pct(v("finite_frame5000")),CapGroupUpper=pct(v("group_upper"),1))
writeLines(sprintf("\\newcommand{\\%s}{%s}",names(bindings),bindings),file.path(out,"review19-values.tex"))
# Figure retains the strict frontier, explicitly marks infeasible coverage.
pdf(file.path(out,"majority-frontier19.pdf"),width=7,height=3.65,family="Helvetica",useDingbats=FALSE)
par(mar=c(4.2,5.6,1.8,.9),mgp=c(2.4,.65,0))
g <- seq(1,2.2,length.out=300)
plot(NA,xlim=range(g),ylim=c(.65,1.12),xlab="Response-risk ratio bound (Gamma)",ylab="",axes=FALSE,xaxs="i",yaxs="i")
rect(1,1,2.2,1.12,col="#E8EAEC",border=NA); text(1.6,1.09,"Infeasible coverage (>100%)",cex=.8,col="#4C5C69")
axis(1,at=seq(1,2.2,.2));axis(2,at=seq(.65,1.1,.05),labels=paste0(seq(65,110,5),"%"),las=1)
mtext("Coverage threshold",side=2,line=4.0)
mtext("Conditional boundary (not a confidence interval)",side=3,line=.3,cex=.85)
abline(h=1,lty=2,col="grey50")
for(j in seq_along(c(1,.95,.8))){sp<-c(1,.95,.8)[j]; z<-max(0,(r+sp-1)/sp);lines(g,(z+g*(1-z))/(2*z),col=c("#23658B","#B95628","#666666")[j],lty=j,lwd=2)}
legend("bottomright",legend=c("Specificity floor 1.00","Specificity floor 0.95","Specificity floor 0.80"),col=c("#23658B","#B95628","#666666"),lty=1:3,lwd=2,cex=.8,bty="n")
box();dev.off()
cat("PASS: generated M19 joint display, finite-frame, cap-subgroup and monotonicity examples\n")
