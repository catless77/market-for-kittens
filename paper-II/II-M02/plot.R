# Optional figure of the constructed comparative model; no empirical calibration.
args<-commandArgs(trailingOnly=TRUE)
out<-if(length(args))args[1]else"results-plots/II-M02-capacity.png"
source("baseline/m01-model.R");source("R/core.R");source("R/scenarios.R")
d<-read_design();front<-read.csv("expected/capacity_frontiers.csv");dec<-read.csv("expected/decomposition.csv")
dir.create(dirname(out),recursive=TRUE,showWarnings=FALSE)
png(out,width=1680,height=1240,res=144,bg="white")
par(mfrow=c(2,2),mar=c(4.0,4.4,2.4,1.3),oma=c(3.4,.2,3.8,.2),cex=.91,las=1,family="sans")
colors<-c(P="#6C757D",V="#197A68",F="#BC573D");lines0<-c(P=2,V=1,F=3)
z<-params(d,"W1","V_priority")
for(m in M) {
  t<-subset(front,world=="W1"&scenario=="V_priority"&mode==m&a=="V"&b=="F"&status=="INTERIOR_TIE")$tie_J
  J<-sort(unique(c(seq(0,100,.25),t,subset(front,world=="W1"&scenario=="V_priority"&mode==m)$J_lo)))
  mat<-sapply(J,function(j)market(z$N,z$p,z$q,z$r,z$w,j,m)$retained/z$N)
  plot(NA,xlim=c(0,100),ylim=c(0,.29),xaxs="i",yaxt="n",bty="L",
    xlab="Available slots (mass)",ylab="Sustained probability",
    main=paste("W1 | V priority |",if(m=="no_refill")"No refill"else"Refill"),cex.main=1)
  axis(2,at=seq(0,.25,.05),labels=paste0(seq(0,25,5),"%"))
  abline(v=t,col="#A0A7AC",lty=3)
  for(k in 1:3)lines(J,mat[k,],col=colors[k],lwd=2.7,lty=lines0[k])
  text(t,.28,sprintf("Tie J = %.0f",t),cex=.83,col="#404850")
  if(m=="no_refill")legend("topleft",c("P: passive truthful","V: active verifiable","F: inaccurate claim"),
    lty=lines0,lwd=2.5,col=colors,bty="n",cex=.79)
}
k<-subset(dec,world=="W2"&mode=="no_refill"&J==30&scenario%in%c("V_priority","F_priority","V_reach","V_retention"))
short<-c("V priority","F priority","V reach","V retention")
mat<-rbind(k$delta_focal_screened,k$delta_other_screened,k$delta_market_screened)
plot0<-barplot(mat,beside=TRUE,names.arg=short,las=1,cex.names=.78,
  ylim=c(-6,7),col=c("#197A68","#BC573D","#7B8490"),border=NA,
  main="W2 | Screening change vs reference",ylab="Change in candidate mass")
abline(h=0,col="#52616A",lwd=.8)
legend("topright",c("Focal class","Other classes","Market"),fill=c("#197A68","#BC573D","#7B8490"),bty="n",cex=.75)
mat2<-rbind(k$delta_market_started,k$delta_market_retained)
barplot(mat2,beside=TRUE,names.arg=short,las=1,cex.names=.78,
  ylim=c(-2,1.8),col=c("#5A7BA0","#197A68"),border=NA,
  main="W2 | Change in starts and retention",ylab="Change in candidate mass")
abline(h=0,col="#52616A",lwd=.8)
legend("topright",c("Started","Sustained"),fill=c("#5A7BA0","#197A68"),bty="n",cex=.75)
mtext("II-M02 | Capacity, displacement and sustained employment",outer=TRUE,side=3,line=1.8,font=2,cex=1.25,col="#132936")
mtext("Constructed cohort of 300; bottom panels at J = 30, no refill. Divisible mass, not observed counts.",outer=TRUE,side=1,line=.8,cex=.88,col="#4A5056")
dev.off()
cat("FIGURE:",out,"\n")
