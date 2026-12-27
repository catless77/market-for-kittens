args<-commandArgs(TRUE);d<-if(length(args))args[1]else"expected";out<-if(length(args)>1)args[2]else"preview/II-M12-sensitivity.png"
r<-function(n)read.csv(file.path(d,paste0(n,".csv")),stringsAsFactors=FALSE)
D<-r("design");S<-r("solutions");G<-r("contrasts");X<-r("exit");R<-r("runway")
dir.create(dirname(out),showWarnings=FALSE,recursive=TRUE)
png(out,width=1680,height=1160,res=140)
par(mfrow=c(2,2),mar=c(5.2,5.5,4.2,1.3),oma=c(2.4,0,3.8,0),las=1,cex=.91)
navy<-"#245aa4";teal<-"#128471";gold<-"#b97719";gray<-"#8d98a9";red<-"#ab4650"
anchors<-c("low_heavy_J1_B20","high_heavy_J2_B26","low_heavy_J3_B26")
labels<-c("Low-heavy\nJ1 B20","High-heavy\nJ2 B26","Low-heavy\nJ3 B26")
a<-S[S$case_id%in%D$case_id[D$panel=="factorial"]&S$information=="none"&S$objective=="mandate",]
m<-c("basic","evidence","full");N<-sapply(anchors,function(sc)sapply(m,function(m)sum(a$scenario==sc&a$menu==m&a$status=="OPTIMAL_CERTIFIED")))
b<-barplot(N,beside=TRUE,names.arg=labels,col=c(gray,navy,teal),ylim=c(0,39),border=NA,ylab="Feasible cells / 32",main="A. Capabilities and entry feasibility",cex.names=.88)
text(b,N+1.3,N,cex=.9);legend("topleft",c("Basic","Evidence","Full + training"),fill=c(gray,navy,teal),bty="n",cex=.8,ncol=1)
a<-merge(D[D$panel=="fallback",],X,by=c("case_id","scenario","cash"))
plot(c(0,.36),range(c(0,a$gain_hi))+.005*c(-1,1),type="n",xlab="Outside flow utility per period",ylab="Maximin gap over immediate exit",main="B. Immediate fallback frontier",xaxt="n")
axis(1,at=seq(0,.36,.06),labels=formatC(seq(0,.36,.06),format="f",digits=2));abline(h=0,lty=3,col=gray)
for(i in 2:3){
  cash<-4
  x<-a[a$scenario==anchors[i]&a$cash==cash,];x<-x[order(x$outside_reward),]
  lines(x$outside_reward,pmax(0,(x$gain_lo+x$gain_hi)/2),col=c(navy,teal)[i-1],type="b",lwd=if(cash==4)2 else 1.4,lty=if(cash==4)1 else 2,pch=if(cash==4)16 else 1)
}
legend("topright",legend=c("High-heavy J2 B26","Low-heavy J3 B26","Cash 4 and 6 overlap"),col=c(navy,teal,NA),lty=c(1,1,0),bty="n",cex=.82)
a<-R[R$menu=="full",]
plot(c(2.85,5.15),c(3.8,7.2),type="n",xlab="Horizon (periods)",ylab="First feasible cash (0–6 tested)",main="C. Longer horizon requires runway",xaxt="n",yaxt="n")
axis(1,at=3:5);axis(2,at=4:7,labels=c("4","5","6","None"),las=1);abline(h=6.6,lty=3,col=gray)
for(i in 1:2){
  x<-a[a$scenario==anchors[i],];x<-x[order(x$H),]
  y<-x$first_tested
  lines(x$H,y,type="b",pch=c(17,16)[i],lwd=2,col=c(navy,teal)[i])
  no<-is.na(y);if(any(no))points(x$H[no],rep(7,sum(no)),pch=4,lwd=2,col=c(navy,teal)[i],cex=1.2)
}
legend("bottomright",c("Low-heavy J1 B20","High-heavy J2 B26"),col=c(navy,teal),pch=c(17,16),lty=1,bty="n",cex=.8)
a<-merge(D[D$panel=="information",],G[G$axis=="information"&G$from_information=="none"&G$objective=="minimax_regret"&G$from_menu=="full_no_exit",],by=c("case_id","scenario","cash"))
acc<-c(.5,.65,.8,1)
N<-sapply(acc,function(k)c(sum(a$signal_accuracy==k&a$probe_fee==0&a$to_information=="free_relative"&a$gain_class=="GAIN_CERTIFIED"),sum(a$signal_accuracy==k&a$probe_fee==0&a$to_information=="probe_relative"&a$gain_class=="GAIN_CERTIFIED"),sum(a$signal_accuracy==k&a$probe_fee==.1&a$to_information=="probe_relative"&a$gain_class=="GAIN_CERTIFIED")))
b<-barplot(N,beside=TRUE,col=c(teal,navy,gold),names.arg=c("50%","65%","80%","100%"),ylim=c(0,5.25),border=NA,xlab="Diagnostic class accuracy",ylab="Contexts with lower regret / 4",main="D. Information without outside option",yaxt="n")
axis(2,at=0:4);text(b,N+.13,N,cex=.85)
legend("topleft",c("Free early signal","Probe: fee 0","Probe: fee .10"),fill=c(teal,navy,gold),ncol=1,bty="n",cex=.82)
mtext("II-M12  |  Decision frontiers under alternative assumptions",outer=TRUE,side=3,line=1.5,font=2,cex=1.35)
mtext("Constructed finite model. Tested cells are not observations; cash and utility units are synthetic. Eps = 0.000001.",outer=TRUE,side=1,line=.65,cex=.84)
dev.off()
