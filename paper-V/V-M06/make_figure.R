args <- commandArgs(trailingOnly=TRUE)
d <- if(length(args)) args[1] else "results"
a <- read.csv(file.path(d,"cases.csv"),stringsAsFactors=FALSE)
a <- a[a$case %in% c("PS_point","WB_point"),]
b <- read.csv(file.path(d,"reference.csv"),stringsAsFactors=FALSE)
b <- subset(b,c==.2 & d==.03)
png(file.path(d,"identification-bounds.png"),width=1550,height=820,res=150)
par(mfrow=c(1,2),mar=c(5,9,4,1.3),oma=c(2.5,0,1.0,0),family="sans",cex=.91)
col1 <- "#274f81"; col2 <- "#bf6236"
plot(NA,xlim=c(0,.70),ylim=c(.4,4.6),xaxt="n",yaxt="n",xlab="Probability",ylab="",main="Individual endpoint response")
axis(1,at=seq(0,.7,.1),labels=paste0(seq(0,70,10),"%"))
axis(2,at=4:1,labels=c("Per Scholas: benefit","Per Scholas: harm","Coding offer: benefit","Coding offer: harm"),las=1,tick=FALSE,cex.axis=.78)
abline(v=seq(0,.7,.1),col="#e2e5e9",lty=1)
for(i in 1:2){
  y <- 6-2*i
  for(j in 0:1){
    v <- if(j==0) c(a$benefit_lo[i],a$benefit_hi[i]) else c(a$harm_lo[i],a$harm_hi[i])
    cl <- if(j==0) col1 else col2
    segments(v[1],y-j,v[2],y-j,col=cl,lwd=5)
    points(v,c(y-j,y-j),pch=16,col=cl,cex=.8)
    text(mean(v),y-j+.25,paste0(round(v[1]*100,1),"–",round(v[2]*100,1),"%"),cex=.78,col=cl)
  }
}
plot(NA,xlim=c(-.055,.23),ylim=c(.4,8.65),xaxt="n",yaxt="n",xlab="Net information value (endpoint reward units)",ylab="",main="Diagnostic value is not identified")
axis(1,at=seq(-.05,.2,.05)); abline(v=0,col="#666666",lty=2,lwd=1.5)
axis(2,at=8:1,labels=rep(c("Unrestricted","Oriented","Monotone","Both"),2),las=1,tick=FALSE,cex.axis=.8)
for(i in seq_len(nrow(b))){
    y<-9-i; cl<-if(i<=4) col1 else col2
    segments(b$net_lo[i],y,b$net_hi[i],y,col=cl,lwd=4)
    points(c(b$net_lo[i],b$net_hi[i]),c(y,y),pch=16,col=cl,cex=.75)
}
abline(h=4.5,col="#ddd")
legend("bottomright",legend=c("Per Scholas","Coding offer constructed pair"),col=c(col1,col2),lwd=4,bty="n",cex=.77)
mtext("Plug-in / constructed marginals; identification bounds, not confidence intervals. Signal prevalence = 0.5; burden = 0.20; fee = 0.03 (assumed).",outer=TRUE,side=1,line=.5,cex=.8)
dev.off()
