# M15: continuous identification boundaries and a conditional two-market model.
# Reads the unchanged M14 public anchor register; writes only M15 review outputs.
args <- commandArgs(TRUE)
stopifnot(length(args)==2)
anchors <- read.csv(args[1], stringsAsFactors=FALSE)
v <- setNames(anchors$value, anchors$id)
dir.create(args[2], recursive=TRUE, showWarnings=FALSE)
out <- function(x,n) write.csv(x,file.path(args[2],paste0(n,".csv")),row.names=FALSE)
tol <- 1e-10
m <- seq_len(ceiling(v["survey_yes"]/(v["survey_rate"]-.0005)))
m <- m[v["survey_yes"]/m >= v["survey_rate"]-.0005 & v["survey_yes"]/m < v["survey_rate"]+.0005]
rmin <- min(v["survey_yes"]/m)
zlo <- function(sp) max(0,(rmin-1+sp)/sp)
survey <- expand.grid(specificity=c(.8,.95,1),coverage=c(.75,.9,1),gamma=c(1,1.5,2))
survey$z_lower <- vapply(survey$specificity,zlo,numeric(1))
survey$lower <- with(survey,coverage*z_lower/(z_lower+gamma*(1-z_lower)))
survey$gamma_critical <- with(survey,(2*coverage-1)*z_lower/(1-z_lower))
survey$coverage_critical <- with(survey,(z_lower+gamma*(1-z_lower))/(2*z_lower))
survey$strict_majority <- survey$lower > .5+tol
out(survey,"survey_frontier")
# The finite survey count range is derived using the same-item premise.
Nf <- as.integer(v["firm_n"])
k <- 0:Nf
k <- k[k/Nf>=v["firm_rate"]-.005 & k/Nf<v["firm_rate"]+.005]
# Unknown total, arbitrary clustering; exact integer cap for a strictly positive threshold.
targets <- c(.01,.05)
firm <- data.frame(threshold=targets,max_b_strict=ceiling(min(k)/(Nf*targets))-1L)
# Known total T, cap h on flags in each positive firm, exact extremal upper bound.
firm$T_example <- 20000
firm$a <- 5L
firm$b <- 500L
firm$max_h_strict <- ceiling(firm$T_example*firm$threshold/max(k))-1L
firm$lower_known <- min(k)/firm$T_example
firm$upper_at_cap <- pmin(max(k)*firm$max_h_strict,firm$T_example-(Nf-max(k))*firm$a)/firm$T_example
out(firm,"firm_frontier")
# Counterfactual interval for the treated, not the observed comparison-group rate.
K <- as.integer(v["case_n"])
cases <- data.frame(id=c("unrestricted","baseline40","baseline60","baseline60_incomplete","mtr","mtr40","mts60"),
 N=5000,lambda=c(1,1,1,.8,1,1,1),base_low=c(0,.35,.55,.55,0,.35,.60),
 base_high=c(1,.45,.65,.65,1,.45,1),mtr=c(FALSE,FALSE,FALSE,FALSE,TRUE,TRUE,FALSE))
integer_floor <- function(x) floor(x+tol)
integer_ceil <- function(x) ceiling(x-tol)
cases$S_min <- K
cases$S_max <- ifelse(cases$lambda==0,cases$N,pmin(cases$N,integer_floor(K/cases$lambda)))
cases$B_min <- integer_ceil(cases$N*cases$base_low)
cases$B_max <- integer_floor(cases$N*cases$base_high)
# Feasible MTR requires B<=S. If B_min>S_max, no joint distribution.
cases$compatible <- !cases$mtr | cases$B_min<=cases$S_max
cases$lo <- with(cases,ifelse(mtr,pmax(0,S_min-B_max),(S_min-B_max))/N)
cases$hi <- with(cases,(S_max-B_min)/N)
cases$lo[!cases$compatible] <- NA
cases$hi[!cases$compatible] <- NA
out(cases,"att_frontier")
# Four mentor-offer packages, conditional on applicant participation and employer screen policy.
# A: booking exposure multiplier; F: fixed fee; B: net outcome-linked fee per accepted placement;
# c: service cost; m: visibility spend; h: probability of reaching a screenable placement;
# qE/fE: true/false rejection; qL/fL: true/false learner-remedy; L: remedy loss.
# Example deliberately constructed to exhibit a joint deviation that separate comparisons miss.
dual <- expand.grid(x=0:1,y=0:1)
dual <- dual[order(dual$x,dual$y),]
dual$A <- c(1,1,1,1.5)
dual$F <- .6
dual$B <- .8
dual$c <- ifelse(dual$x==1,.15,.4)
dual$m <- c(0,0,0,.02)
dual$h <- c(.65,.75,.45,.85)
dual$qE <- .4; dual$fE <- .05
dual$qL <- .6; dual$fL <- .05; dual$L <- .5
dual$p <- with(dual,h*(1-ifelse(y==1,qE,fE)))
dual$U <- with(dual,A*(F+B*p-c-ifelse(x==1,qL,fL)*L)-m)
dual$delta <- dual$U-dual$U[dual$x==0 & dual$y==0]
out(dual,"dual_market")
# Employer screen choice, a separate conditional comparison and not social welfare.
screen <- data.frame(policy=c("light","strong"),q=c(.25,.65),f=c(.02,.08),cost=c(.01,.05),pi=.2,H=1,J=.5)
screen$loss <- with(screen,cost+pi*(1-q)*H+(1-pi)*f*J)
out(screen,"employer_screen")
# Exact base comparison in M14's rectangular economic range, not grid mass.
pol <- data.frame(q=c(.5,.75,.75),f=c(0,0,.15),L=1,amin=-.25,amax=.7)
pol$lo <- with(pol,amin-(q-f)*L)
pol$hi <- with(pol,amax-(q-f)*L)
pol$discourages_all <- pol$hi < -tol
out(pol,"remedy_boundary")
# Manuscript bindings from output, so values are reproducible.
pick <- function(sp,c,g) survey[survey$specificity==sp&survey$coverage==c&survey$gamma==g,]
fmt <- function(x,d=2) sprintf(paste0("%.",d,"f"),x)
pp <- function(x) paste0(fmt(100*x),"\\%")
macro <- c(SurveyGammaFull=fmt(pick(1,1,1)$gamma_critical,4),
 SurveyCoverageFull=pp(pick(1,1,1)$coverage_critical),
 SurveyGammaNinety=fmt(pick(1,.9,1)$gamma_critical,4),
 SurveyGammaSp=fmt(pick(.95,1,1)$gamma_critical,4),
 FirmCapOne=firm$max_b_strict[1],FirmCapFive=firm$max_b_strict[2],
 FirmFlagCapFive=firm$max_h_strict[2],FirmFlagUpperFive=pp(firm$upper_at_cap[2]),
 ATTPositive=pp(K/5000),ATTNegativeIncomplete=pp(floor(K/.8)/5000),
 DualZero=fmt(dual$U[1],4),DualY=fmt(dual$delta[2],4),
 DualX=fmt(dual$delta[3],4),DualXY=fmt(dual$delta[4],4),
 DualInteraction=fmt(dual$U[4]-dual$U[3]-dual$U[2]+dual$U[1],4),
 ScreenLight=fmt(screen$loss[1],3),ScreenStrong=fmt(screen$loss[2],3))
# Bind all printed ATT interval endpoints from the verified CSV.
names_att <- c("NoRestriction","BaselineForty","BaselineSixty","Incomplete","Monotone","Selection")
indexes_att <- match(c("unrestricted","baseline40","baseline60","baseline60_incomplete","mtr","mts60"),cases$id)
for(i in seq_along(indexes_att)){
 d <- cases[indexes_att[i],]
 macro <- c(macro,setNames(c(sprintf("%+.2f",100*d$lo),sprintf("%+.2f",100*d$hi)),paste0("Att",names_att[i],c("Lo","Hi"))))
}
writeLines(paste0("\\newcommand{\\",names(macro),"}{",macro,"}"),file.path(args[2],"frontier-values.tex"))
# Continuous majority frontier: feasible region above c_crit, using weakest compatible r.
pdf(file.path(args[2],"majority-frontier.pdf"),width=7,height=3.35,family="Helvetica",useDingbats=FALSE)
par(mar=c(3.7,5.3,1.1,.9),mgp=c(3.1,.65,0))
g <- seq(1,2.2,length.out=300)
plot(NA,xlim=range(g),ylim=c(.65,1.02),xlab="Maximum response-risk ratio imbalance (Gamma)",ylab="Minimum frame coverage",axes=FALSE)
axis(1,at=seq(1,2.2,.2)); axis(2,at=seq(.65,1,.05),labels=paste0(seq(65,100,5),"%"),las=1)
abline(h=1,lty=2,col="grey70")
for(j in seq_along(c(1,.95,.8))){z<-zlo(c(1,.95,.8)[j]); lines(g,(z+g*(1-z))/(2*z),col=c("#236383","#A45A33","#777777")[j],lwd=2,lty=j)}
legend("bottomright",legend=c("Specificity floor 1.00","Specificity floor 0.95","Specificity floor 0.80"),col=c("#236383","#A45A33","#777777"),lty=1:3,lwd=2,bty="n",cex=.83)
box(); dev.off()
cat("PASS: M15 frontier outputs generated\n")
