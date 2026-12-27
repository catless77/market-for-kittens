args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected";out<-if(length(args)>1)args[2]else"preview/II-M22-sensitivity.png"
E<-read.csv(file.path(dir,"endpoints.csv"));W<-read.csv(file.path(dir,"tightened_thresholds.csv"));A<-read.csv(file.path(dir,"advantages.csv"))
png(out,width=1920,height=1400,res=150)
par(mfrow=c(2,2),mar=c(4.5,4.7,3.8,1.5),oma=c(3,0,3,0),family="sans",bg="white",las=1)
cl<-c(J1="#687D8B",J2="#315AA7",J3="#087D79")
z<-E[E$axis=="base",]
plot(NA,xlim=c(2,6),ylim=c(0,24),xlab="Initial cash tokens",ylab="Maximum guaranteed employment (%)",main="Liquidity under full path support",axes=FALSE)
abline(h=seq(0,20,5),col="#E4E8EF");axis(1,at=2:6);axis(2);box(bty="l")
for(j in names(cl)){q<-z[z$J==j,];lines(q$cash,100*q$max_E_lower,col=cl[j],lwd=2.5,pch=16,type="o",cex=.8)}
legend("topleft",names(cl),col=cl,lwd=2.5,pch=16,bty="n")
# Nested market-path support at fixed J3 composition.
z<-E[E$J=="J3"&E$cash%in%c(2,6)&E$axis%in%c("base","path_support"),]
m<-sapply(c("full","mild","flat"),function(s)100*z$max_E_lower[match(paste(c(2,6),s),paste(z$cash,z$path_set))])
b<-barplot(m,beside=TRUE,col=c("#7B8DA9","#087D79"),ylim=c(0,37),names.arg=c("Full","Mild set","Flat only"),ylab="Maximum guaranteed employment (%)",main="Conditional vacancy-path sets (J3)",border=NA)
text(b,as.vector(m)+.9,formatC(as.vector(m),digits=1,format="f"),cex=.8)
legend("topleft",c("Cash 2","Cash 6"),fill=c("#7B8DA9","#087D79"),bty="n")
# Only discrete outside-reward evaluations; dashed connectors guide the eye.
z<-A[A$J=="J3"&A$axis%in%c("base","outside")&A$lambda%in%c(3,6)&A$cash%in%c(2,6),]
plot(NA,xlim=c(0,.36),ylim=c(0,1.35),xlab="Outside reward per period (utility units)",ylab="Optimal advantage over immediate stop",main="Outside option and employment preference",axes=FALSE)
abline(h=seq(0,1.2,.2),col="#E4E8EF");axis(1,at=c(0,.18,.36));axis(2);box(bty="l")
for(cash in c(2,6))for(l in c(3,6)){
 q<-z[z$cash==cash&z$lambda==l,];q<-q[order(q$outside_reward),]
 lines(q$outside_reward,q$advantage_lower,col=if(cash==2)"#315AA7"else"#087D79",lty=if(l==3)2 else 3,lwd=2,type="o",pch=if(l==3)16 else 17)
}
legend("topright",c("Cash 2, lambda 3","Cash 2, lambda 6","Cash 6, lambda 3","Cash 6, lambda 6"),col=rep(c("#315AA7","#087D79"),each=2),lty=rep(c(2,3),2),pch=rep(c(16,17),2),lwd=2,bty="n",cex=.78)
# Tightened baseline material preference thresholds (cash 2 and 6).
z<-W[W$axis=="base"&W$cash%in%c(2,6),];z<-z[order(z$J,z$cash),];y<-rev(seq_len(nrow(z)));plot(NA,xlim=c(0,19),ylim=c(.5,6.6),yaxt="n",xlab="Required employment weight lambda",ylab="",main="Material advantage thresholds (full support)",axes=FALSE)
abline(v=seq(0,18,3),col="#E4E8EF");axis(1,at=seq(0,18,3));axis(2,at=y,labels=paste(z$J,z$cash,sep=" / cash "),las=1,cex.axis=.75);box(bty="l")
segments(z$lambda_lower,y,z$lambda_upper,y,col=cl[z$J],lwd=4);points((z$lambda_lower+z$lambda_upper)/2,y,pch=16,col=cl[z$J],cex=1.1);text(z$lambda_upper+.35,y,formatC(z$lambda_upper,digits=2,format="f"),adj=0,cex=.8)
mtext("II-M22 | Structural sensitivity of robust career-entry choices",outer=TRUE,side=3,line=.8,font=2,cex=1.55)
mtext("Constructed scenarios, not empirical forecasts. Dashed connectors guide the eye between outside-reward probes.",outer=TRUE,side=1,line=.8,cex=.85,col="#555555")
dev.off()
