# M16 public review extension: rounding alternatives, joint response restrictions,
# and truthful skills-development/capacity witnesses. Base R; no network.
args <- commandArgs(TRUE); stopifnot(length(args)==2L)
a <- read.csv(args[1],stringsAsFactors=FALSE); v <- setNames(a$value,a$id)
dst <- args[2]; dir.create(dst,recursive=TRUE,showWarnings=FALSE)
emit <- function(x,n) write.csv(x,file.path(dst,paste0(n,".csv")),row.names=FALSE)
# Exact integer inequalities, no floating-point rounding function.
num <- v[["survey_yes"]]; d <- as.integer(v[["survey_rate"]]*1000+.5)
m <- 1:ceiling(num/(d/1000-.0005))
near <- m[2000*num >= (2*d-1)*m & 2000*num < (2*d+1)*m]
trun <- m[1000*num >= d*m & 1000*num < (d+1)*m]
Nf <- v[["firm_n"]]; k <- 0:Nf; df <- as.integer(v[["firm_rate"]]*100+.5)
fn <- k[200*k >= (2*df-1)*Nf & 200*k < (2*df+1)*Nf]
ft <- k[100*k >= df*Nf & 100*k < (df+1)*Nf]
rnd <- rbind(data.frame(anchor="P05",rule="nearest_half_up",count=near),data.frame(anchor="P05",rule="truncate",count=trun),
 data.frame(anchor="P06",rule="nearest_half_up",count=fn),data.frame(anchor="P06",rule="truncate",count=ft))
emit(rnd,"rounding16")
# Conservative finite exposure cap under either convention.
firm16 <- data.frame(k_min=min(c(fn,ft)),k_max=max(c(fn,ft)),T=20000,a=5,b=500,h=7)
firm16$upper <- with(firm16,pmin(k_max*h,T-(Nf-k_max)*a)/T)
emit(firm16,"firm_rounding16")
# Robust envelope across both rounding conventions, common-item premise retained.
rlo <- min(num/union(near,trun)); rhi <- max(num/union(near,trun))
x <- expand.grid(coverage=c(.75,.9,1),response_floor=c(0,.5,.8,1),gamma=c(1,2,10),
 sensitivity_floor=c(.95,1),specificity_floor=c(.95,1))
x$z_lo <- with(x,pmax(0,(rlo+specificity_floor-1)/specificity_floor))
x$z_hi <- with(x,pmin(1,rhi/sensitivity_floor))
x$p_lo <- with(x,pmax(z_lo/(z_lo+gamma*(1-z_lo)),response_floor*z_lo))
x$p_hi <- with(x,pmin(z_hi/(z_hi+(1-z_hi)/gamma),1-response_floor*(1-z_hi)))
x$lower <- with(x,coverage*p_lo)
x$upper <- with(x,coverage*p_hi+1-coverage)
x$strict_majority <- x$lower > .5+1e-12
x$strict_minority <- x$upper < .5-1e-12
x$alpha_critical_only <- with(x,.5/(coverage*z_lo))
emit(x,"participation16")
# All applicants truthful. Skill qualification gains; equal hiring probability among
# qualified applicants, fixed potential cohorts and explicit capacity/retention.
skills <- expand.grid(capacity=c(0,50,120),trained=c(FALSE,TRUE))
skills$M <- 100L; skills$O <- 100L; skills$pass_m <- ifelse(skills$trained,.6,.3); skills$pass_o <- .4
skills$ret_m <- ifelse(skills$trained,.85,.7); skills$ret_o <- .8
skills$qualified_m <- with(skills,M*pass_m)
skills$qualified_o <- with(skills,O*pass_o)
skills$hiring_factor <- with(skills,ifelse(qualified_m+qualified_o==0,0,pmin(1,capacity/(qualified_m+qualified_o))))
skills$hires_m <- with(skills,qualified_m*hiring_factor)
skills$hires_o <- with(skills,qualified_o*hiring_factor)
skills$retained_m <- with(skills,hires_m*ret_m)
skills$retained_o <- with(skills,hires_o*ret_o)
skills$total_hires <- with(skills,hires_m+hires_o)
skills$total_retained <- with(skills,retained_m+retained_o)
emit(skills,"truthful_skills16")
# Manuscript bindings from the calculated outputs.
pick <- function(c,a,g) x[x$coverage==c & x$response_floor==a & x$gamma==g & x$sensitivity_floor==1 & x$specificity_floor==1,]
pct <- function(x) paste0(sprintf("%.2f",100*x),"\\%")
p10 <- pick(.75,0,10); p80 <- pick(1,.8,10)
pcrit <- pick(.9,0,10)
s <- function(cap,t) skills[skills$capacity==cap & skills$trained==t,]
fmt <- function(y) sprintf("%.2f",y)
b <- c(RoundTrunc=paste(range(trun),collapse="--"),RoundUnion=paste(range(union(near,trun)),collapse="--"),
 FirmTrunc=paste(range(ft),collapse="--"),FirmCapUpperBoth=paste0(sprintf("%.3f",100*firm16$upper),"\\%"),SurveyStressLo=pct(p10$lower),SurveyStressHi=pct(p10$upper),
 SurveyResponseLo=pct(p80$lower),SurveyResponseHi=pct(p80$upper),
 ResponseNinety=pct(pcrit$alpha_critical_only),
 TruthScarceBeforeM=fmt(s(50,FALSE)$hires_m),TruthScarceAfterM=fmt(s(50,TRUE)$hires_m),
 TruthScarceBeforeO=fmt(s(50,FALSE)$hires_o),TruthScarceAfterO=fmt(s(50,TRUE)$hires_o),
 TruthScarceBeforeR=fmt(s(50,FALSE)$total_retained),TruthScarceAfterR=fmt(s(50,TRUE)$total_retained),
 TruthSlackBeforeR=fmt(s(120,FALSE)$total_retained),TruthSlackAfterR=fmt(s(120,TRUE)$total_retained))
writeLines(paste0("\\newcommand{\\",names(b),"}{",b,"}"),file.path(dst,"review16-values.tex"))
cat("PASS: M16 review-extension outputs generated\n")
# Render the continuous curve using the union's weakest compatible denominator.
# Explicit axis space and embedded "not CI" note; numeric checks use CSVs.
pdf(file.path(dst,"majority-frontier16.pdf"),width=7,height=3.45,family="Helvetica",useDingbats=FALSE)
par(mar=c(4.2,6.2,1.8,.9),mgp=c(2.4,.65,0))
g<-seq(1,2.2,length.out=300)
plot(NA,xlim=range(g),ylim=c(.65,1.02),xlab="Response-risk ratio bound (Gamma)",ylab="",axes=FALSE)
axis(1,at=seq(1,2.2,.2));axis(2,at=seq(.65,1,.05),labels=paste0(seq(65,100,5),"%"),las=1)
mtext("Minimum frame coverage",side=2,line=4.4)
mtext("Conditional threshold (not a confidence interval)",side=3,line=.3,cex=.85)
abline(h=1,lty=2,col="grey70")
for(j in seq_along(c(1,.95,.8))){sp<-c(1,.95,.8)[j];z<-max(0,(rlo+sp-1)/sp);lines(g,(z+g*(1-z))/(2*z),col=c("#236383","#A45A33","#777777")[j],lwd=2,lty=j)}
legend("bottomright",legend=c("Specificity floor 1.00","Specificity floor 0.95","Specificity floor 0.80"),col=c("#236383","#A45A33","#777777"),lty=1:3,lwd=2,bty="n",cex=.83)
box();dev.off()
