args<-commandArgs(TRUE);src<-if(length(args))args[1]else"expected";out<-if(length(args)>1)args[2]else"preview/II-M26-horizon-recovery.png"
rd<-function(n)read.csv(file.path(src,paste0(n,".csv")),stringsAsFactors=FALSE)
L<-rd("horizon_summary");C<-rd("liquidity_cutoffs");F<-rd("focus_summary")
cols<-c(prefix3="#52798B",base4="#273F76",hold5="#C05C32",rebound5="#0F766E")
labs<-c("H3 prefix","H4 original","H5 hold","H5 return")
png(out,width=1680,height=1160,res=145);par(mfrow=c(2,2),mar=c(4.3,4.6,3.8,1.3),oma=c(3,0,3,0),mgp=c(2.5,.7,0),las=1,bty="l",cex=.91)
for(sp in c("nominal","joint")){
 ylim<-if(sp=="nominal")c(0,40)else c(0,23)
 plot(2:6,rep(0,5),type="n",ylim=ylim,xlab="Initial cash tokens",ylab="Guaranteed terminal employment (%)",main=paste(if(sp=="nominal")"A. Nominal:"else"B. Joint stress:","employment only"))
 grid(col="#E8E8E8");for(j in seq_along(cols)){z<-L[L$panel==names(cols)[j]&L$support==sp,];lines(z$cash,100*z$employment_lower,type="b",lwd=2.3,pch=c(1,19,17,15)[j],col=cols[j])};legend("topleft",labs,col=cols,lwd=2.3,pch=c(1,19,17,15),bty="n",cex=.85)
}
z<-C[C$support=="joint"&C$lambda==6&C$panel%in%names(cols),];z<-z[match(names(cols),z$panel),]
b<-barplot(z$first_certified_material,names.arg=labs,col=cols,ylim=c(0,7),ylab="First tested cash with material entry",main="C. Joint stress: participation at lambda = 6",cex.names=.88)
abline(h=2:6,col="#D8D8D8",lty=3);text(b,z$first_certified_material,labels=z$first_certified_material,pos=3,cex=1.15)
plot(2:6,rep(0,5),type="n",ylim=c(0,8),xlab="Initial cash tokens",ylab="Material participation threshold (lambda)",main="D. Joint stress: threshold brackets")
grid(col="#E8E8E8");abline(h=c(3,6),col="#A4A4A4",lty=3)
for(j in seq_along(cols)){z<-L[L$panel==names(cols)[j]&L$support=="joint",];xx<-z$cash+(j-2.5)*.045;mid<-(z$threshold_lower+z$threshold_upper)/2;lines(xx,mid,type="b",pch=c(1,19,17,15)[j],col=cols[j],lwd=1.7);segments(xx,z$threshold_lower,xx,z$threshold_upper,lwd=2,col=cols[j]);segments(xx-.045,z$threshold_lower,xx+.045,z$threshold_lower,col=cols[j]);segments(xx-.045,z$threshold_upper,xx+.045,z$threshold_upper,col=cols[j])}
mtext("II-M26 | Horizon and market-continuation sensitivity",outer=TRUE,side=3,font=2,cex=1.5,line=.7)
mtext("Constructed J3 model, ever-distress cap 10%. Cash and periods are model units. H5 returns/holds are explicit scenarios, not forecasts.",outer=TRUE,side=1,cex=.80,line=1)
dev.off()
