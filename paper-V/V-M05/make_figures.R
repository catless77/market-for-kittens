#!/usr/bin/env Rscript
# Publication figures from sealed scenario tables, not new analyses.
a<-commandArgs(trailingOnly=TRUE);stopifnot(length(a)==1);d<-a[[1]]
read<-function(x)read.csv(file.path(d,x),stringsAsFactors=FALSE)
m<-read("robust-map.csv");cnd<-read("conditional-outside-map.csv")
pal<-c(ROBUST_TRY="#16857A",ROBUST_COMMIT="#386CB0",ROBUST_REDIRECT="#BA5B35",SENSITIVE="#D9DDE2")
sym<-c(ROBUST_TRY="T",ROBUST_COMMIT="C",ROBUST_REDIRECT="R",SENSITIVE=".")
plotmap<-function(z,title){
  plot(NA,xlim=c(0,1),ylim=c(0,1),xaxs="i",yaxs="i",asp=1,xlab="Higher-match prior: technical",ylab="Higher-match prior: adjacent",main=title,xaxt="n",yaxt="n",cex.lab=.9,cex.main=1.05)
  for(i in seq_len(nrow(z))){
    r<-z[i,];col=pal[[r$robust_class]]
    rect(r$p_T-.05,r$p_S-.05,r$p_T+.05,r$p_S+.05,col=col,border="white")
    text(r$p_T,r$p_S,sym[[r$robust_class]],col=if(r$robust_class=="SENSITIVE")"#737984" else "white",cex=.65)
  }
  axis(1,at=seq(0,1,.25),las=1,cex.axis=.75);axis(2,at=seq(0,1,.25),las=1,cex.axis=.75);box()
}
png(file.path(d,"policy-regions.png"),width=2000,height=1500,res=170,type="cairo")
par(mfrow=c(2,3),mar=c(4.5,4.5,2.4,.8),oma=c(.5,.2,3.8,.2),cex=1.0)
for(o in c(.95,1.18,1.4))plotmap(cnd[cnd$o==o,],sprintf("Outside flow = %.2f (8 scenarios/cell)",o))
plotmap(m[m$envelope=="broad",],"Broad envelope (24 scenarios/cell)")
plotmap(m[m$envelope=="local",],"Local envelope (16 scenarios/cell)")
plot.new()
legend("center",legend=c("T: Robust try / continue","C: Robust commit now","R: Robust redirect",".: Sensitive to assumptions"),
       fill=unname(pal),bty="n",cex=1.1,title="Robust class at every node",title.adj=0)
mtext("Paper V - Direction of the optimal first action",outer=TRUE,side=3,line=2.1,font=2,cex=1.5)
mtext("Finite scenario grids | hypothetical utilities | priors describe role fit, not IQ",outer=TRUE,side=3,line=.8,cex=1.03)
dev.off()
png(file.path(d,"one-shot-boundary.png"),width=1400,height=850,res=150,type="cairo")
par(mar=c(5.8,5,4,2))
p<-seq(0,1,length.out=501);g=4;l=2;beta=.97;qh=.8;ql=.2
now<-pmax(0,p*g-(1-p)*l);after<-pmax(0,p*g*qh-(1-p)*l*ql)+pmax(0,p*g*(1-qh)-(1-p)*l*(1-ql))
ceiling<-beta*after-now
plot(p,ceiling,type="l",lwd=3,col="#16857A",ylim=c(-.2,.9),xlab="Prior probability of higher match",ylab="Maximum worthwhile trial cost (utility units)",main="When a one-shot diagnostic is worthwhile",cex.main=1.3,las=1)
abline(h=0,col="#666666");abline(v=1/3,lty=3,col="#777777")
abline(h=.1,lty=2,col="#386CB0");abline(h=.6,lty=2,col="#BA5B35")
polygon(c(p[p>=1/9&p<=2/3],rev(p[p>=1/9&p<=2/3])),c(pmax(0,ceiling[p>=1/9&p<=2/3]),rep(0,sum(p>=1/9&p<=2/3))),col=adjustcolor("#16857A",alpha.f=.12),border=NA)
lines(p,ceiling,lwd=3,col="#16857A")
points(1/3,.776,pch=19,col="#16857A",cex=1.2)
text(1/3,.81,"Peak cost ceiling = 0.776",pos=4,cex=.9)
legend("topright",legend=c("Net cost ceiling","Cost 0.10","Cost 0.60","Prior indifference"),col=c("#16857A","#386CB0","#BA5B35","#777777"),lty=c(1,2,2,3),lwd=c(3,1,1,1),bty="n",cex=.85)
mtext("Example: higher-match gain 4, lower-match loss 2, q+ = .80/.20, discount .97; illustrative, not calibrated.",side=1,line=4.0,cex=.76)
dev.off()
