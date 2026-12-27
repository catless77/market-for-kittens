args<-commandArgs(TRUE);out<-if(length(args))args[1] else "results-plots/II-M03-screening.png"
dir.create(dirname(out),recursive=TRUE,showWarnings=FALSE)
s<-read.csv("expected/strata.csv");m<-read.csv("expected/market.csv");c<-read.csv("expected/screening.csv")
png(out,width=1680,height=1320,res=145)
par(mfrow=c(2,2),mai=c(.94,.92,.62,.22),mgp=c(2.2,.7,0),omi=c(.34,0,.52,0),las=1,cex=.91,family="sans")
cols<-c(P="#6C7986",V="#147D92",F="#C67B3B")
x<-s[s$F==100&s$belief=="adaptive"&s$cost==.12&s$mode=="no_refill",]
plot(0,0,type="n",xlim=c(0,100),ylim=c(0,.15),xlab="Vacancy capacity J",ylab="Sustained probability",yaxt="n",main="A. Capacity and candidate outcomes")
axis(2,at=seq(0,.15,.05),labels=paste0(seq(0,15,5),"%"));abline(h=seq(0,.15,.05),col="#E4E8EC")
for(k in names(cols)){d<-x[x$strategy==k,];lines(d$J,d$sustain_prob,col=cols[k],lwd=2.7,type="o",pch=19)}
legend("topleft",c("Passive truthful","Active truthful","Inaccurate claim"),col=cols,lwd=2.6,bty="n",cex=.82)
x<-c[c$F==100&c$belief=="adaptive"&c$cost==.12,]
barplot(x$EVSI,names.arg=c("Plain","Documented","Claim"),ylim=c(0,.27),col=c("#6C7986","#147D92","#C67B3B"),border=NA,
        ylab="EVSI",main="B. Value of sample information")
abline(h=.12,lty=2,lwd=2,col="#353B43");legend("topright","Test cost .12",lty=2,lwd=2,bty="n",cex=.83)
color<-c(adaptive="#147D92",stale="#C67B3B")
draw<-function(col,lab,main,ylim){
  x<-m[m$J==20&m$cost==.12&m$mode=="no_refill",]
  plot(0,0,type="n",xlim=c(0,100),ylim=ylim,xlab="Inaccurate-package entrant share (%)",ylab=lab,main=main)
  abline(h=0,col="#D9DFE5")
  for(k in names(color)){d<-x[x$belief==k,];lines(d$F/3,d[[col]],type="o",pch=19,lwd=2.6,col=color[k])}
  legend("topright",names(color),col=color,lwd=2.6,bty="n",cex=.83)
}
draw("retained","Retained mass","C. Sustained employment",c(0,15))
draw("employer_net","Normalized net utility","D. Realized employer value",c(-3,10))
mtext("II-M03 | Bayesian screening in a contracting market",side=3,outer=TRUE,font=2,cex=1.36,line=.9)
mtext("Constructed scenarios, not estimates. Lines connect grid points. A/B: equal masses. C/D: J=20, no refill, cost .12.",side=1,outer=TRUE,line=.2,cex=.82)
dev.off()
