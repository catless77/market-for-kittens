args<-commandArgs(TRUE)
dir<-if(length(args))args[1]else"expected"
out<-if(length(args)>1)args[2]else"preview/II-M20-frontiers.png"
R<-read.csv(file.path(dir,"regions.csv"))
png(out,width=1680,height=900,res=150)
par(mfrow=c(1,2),mar=c(5,5,4,1.5),oma=c(3,0,3,0),family="sans",bg="white",las=1)
cols<-c(d00="#087D79",d10="#315AA7",d10_r025="#A85527")
for(id in c("k003","k009")){
 q<-R[R$context_id==id,]
 plot(NA,xlim=c(0,100*max(q$E)*1.08),ylim=c(0,.56),xlab="Guaranteed sustained employment (%)",ylab="Guaranteed discounted utility",main=if(id=="k003")"J3 - cash 2"else"J3 - cash 6",cex.main=1.3,axes=FALSE)
 abline(h=seq(0,.5,.1),col="#E4E8EF");axis(1);axis(2);box(bty="l")
 for(s in names(cols)){
  x<-q[q$slice==s,];x<-x[order(x$E),]
  lines(100*x$E,x$U,col=cols[s],lwd=if(s=="d00")4 else 2.5,lty=if(s=="d00")1 else if(s=="d10")2 else 1)
  points(100*x$E,x$U,pch=if(s=="d00")1 else if(s=="d10")16 else 17,col=cols[s],cex=.65)
 }
 if(id=="k009"){segments(15,0,15,.211,lty=3,col="#6B7280");text(15,.013,"15% floor",pos=4,cex=.7,col="#6B7280")}
 legend("topright",legend=c("No distress","Distress <= 10%","Distress <= 10% + regret ceiling"),lty=c(1,2,1),lwd=c(4,2.5,2.5),pch=c(1,16,17),col=cols,bty="n",cex=.78)
}
mtext("II-M20 | Guaranteed employment-utility trade-offs",outer=TRUE,side=3,line=0.7,font=2,cex=1.3)
mtext("Feasible lower frontiers (ex ante mixtures); constructed worlds, not empirical forecasts.",outer=TRUE,side=1,line=.9,cex=.85,col="#555555")
dev.off()
