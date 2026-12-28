args<-commandArgs(TRUE);d<-if(length(args))args[1]else"expected";out<-if(length(args)>1)args[2]else"preview/II-M31-adaptive-cost-frontier.png"
S<-read.csv(file.path(d,"summary.csv"));dir.create(dirname(out),showWarnings=FALSE,recursive=TRUE)
png(out,width=1800,height=1240,res=170);par(mfrow=c(2,1),mar=c(4.5,4.2,3.8,1.3),oma=c(2,0,2.1,0),las=1,family="sans",cex=.91)
col<-c("#176B87","#BB613D","#62579D")
for(p in c("p01","p02")){
 s<-S[S$preference_id==p,];x<-seq_len(nrow(s));plot(x,s$net_positive,type="n",ylim=c(0,36),xaxt="n",xlab="Per-question cost (normalized score units; grid spacing not to scale)",ylab="Contexts (of 36)",main=if(p=="p01")"P1 | Fixed career-weight total"else"P2 | Variable career-weight total",cex.main=1.1)
 abline(h=seq(0,36,6),col="#E3E3E3",lty=1);axis(1,at=x,labels=format(s$cost,scientific=FALSE,trim=TRUE),cex.axis=.75)
 for(i in 1:3){
  k<-c("net","second","adaptive")[i];lo<-s[[paste0(k,"_positive")]];hi<-36-s[[paste0(k,"_no_material")]]
  polygon(c(x,rev(x)),c(lo,rev(hi)),border=NA,col=adjustcolor(col[i],alpha.f=.18))
  lines(x,lo,col=col[i],lwd=2.3,lty=i);points(x,lo,col=col[i],pch=c(16,17,15)[i],cex=.8)
 }
 legend("topright",legend=c("Any questioning vs stop","Second question vs up to one","Adaptive vs fixed up to two"),col=col,lty=1:3,pch=c(16,17,15),lwd=2,bty="n",cex=.84)
}
mtext("II-M31  |  Certified material gains from preference elicitation",outer=TRUE,side=3,line=.6,font=2,cex=1.2)
mtext("Lines: certified positive (>1e-6). Shading: additional unresolved contexts. Constructed model, not empirical frequencies.",outer=TRUE,side=1,line=.5,cex=.83)
dev.off()
