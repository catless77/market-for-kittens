options(warn=2)
a<-commandArgs(TRUE);stopifnot(length(a)==2)
s<-read.csv(file.path(a[1],"summary.csv"),stringsAsFactors=FALSE)
png(a[2],width=1800,height=1360,res=170)
op<-par(mfrow=c(2,2),mar=c(4.7,4.6,3,1),oma=c(3,0,4,0),mgp=c(2.6,.7,0),las=1)
cl<-c("#176C80","#B45822")
for(f in c("IMPRECISION","CORRUPTION"))for(p in c("p01","p02")){
 d<-s[s$family==f&s$preference_id==p&s$profile_id=="k01"&s$scale%in%c(0,.001),]
 stopifnot(nrow(d)>0,all(d$contexts==36))
 xlab<-if(f=="IMPRECISION")"Imprecision band (delta)" else "Transcript-corruption cap (epsilon)"
 ttl<-paste(if(f=="IMPRECISION")"Answer magnitude" else "Corruption probability",if(p=="p01")"- P1" else "- P2")
 plot(NA,xlim=c(0,1),ylim=c(0,36),xaxt="n",yaxt="n",xlab=xlab,ylab="Contexts with material net gain",main=ttl,cex.main=.98)
 axis(1,at=sort(unique(d$param)),labels=if(f=="CORRUPTION")c("0","","","0.1","0.25","0.5","1")else c("0","0.1","0.25","0.5","1"),cex.axis=.75)
 axis(2,at=seq(0,36,6));abline(h=seq(0,36,6),col="#E3E7EA",lty=1)
 for(i in 1:2){
  z<-d[d$scale==c(0,.001)[i],];z<-z[order(z$param),]
  lower<-z$net_positive;upper<-lower+z$net_unresolved
  polygon(c(z$param,rev(z$param)),c(lower,rev(upper)),col=adjustcolor(cl[i],alpha.f=.12),border=NA)
  lines(z$param,upper,col=cl[i],lty=3,lwd=1.5)
  lines(z$param,lower,col=cl[i],lwd=2);points(z$param,lower,pch=c(19,17)[i],col=cl[i],cex=.65)
 }
 if(f=="IMPRECISION"&&p=="p01")legend("topright",legend=c("Zero cost","Cost 0.001 per question"),col=cl,pch=c(19,17),lty=1,bty="n",cex=.8)
}
mtext("II-M33 | When is asking a preference question useful?",outer=TRUE,side=3,line=2,font=2,cex=1.25)
mtext("Solid: certified positive. Dotted: certified + unresolved. Shading: uncertainty in the certification, not a confidence interval.",outer=TRUE,side=1,line=1,cex=.75)
mtext("Constructed 36-context model | separate uncertainty axes | uniform question cost k01 | threshold 10^-6 score units; lines guide the eye between grid points",outer=TRUE,side=1,line=0,cex=.68)
par(op);dev.off()
