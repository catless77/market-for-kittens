args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected";out<-if(length(args)>1)args[2]else"preview/II-M30-information-value.png";dir.create(dirname(out),showWarnings=FALSE,recursive=TRUE)
q<-read.csv(file.path(dest,"questions.csv"));d<-read.csv(file.path(dest,"design.csv"));q<-merge(q,d[c("context_id","support","panel","cash")],by="context_id",sort=FALSE)
png(out,width=1680,height=1160,res=160);layout(matrix(1:3,ncol=1),heights=c(1,1,.18));par(mar=c(5,5,3,1),oma=c(2,0,2,0))
for(pid in c("p01","p02")){
 z<-q[q$preference_id==pid,];qs<-unique(z$question_id);cols<-c("#2D69A0","#D47839","#20846C");ymax<-max(z$gain_upper,1e-5);plot(0,0,xlim=c(.5,36.5),ylim=c(0,ymax*1.1),type="n",xaxt="n",xlab="",ylab="Guaranteed gain (score units)",main=if(pid=="p01")"P1: total career weight fixed at 6/7"else"P2: total career weight in [6/7, 1]",las=1);abline(h=0,col="grey70");abline(v=seq(6.5,30.5,6),col="grey85");axis(1,at=seq(3.5,33.5,6),labels=c("H3","H4","H5 hold","H5 rebound","Hold duration","Rebound duration"),cex.axis=.82)
 for(j in seq_along(qs)){a<-z[z$question_id==qs[j],];x<-match(a$context_id,d$context_id)+(j-(length(qs)+1)/2)*.23;segments(x,a$gain_lower,x,a$gain_upper,col=cols[j],lwd=2);points(x,a$gain_lower,col=cols[j],pch=ifelse(a$support=="nominal",1,16),cex=.65)}

}
par(mar=c(0,0,0,0));plot.new()
legend("center",legend=c("Terminal vs ever hired","Occupancy vs earlier entry","Career weight >= 13/14"),col=c("#2D69A0","#D47839","#20846C"),pch=16,cex=.85,bty="n",horiz=TRUE)
mtext("II-M30 | Worst-answer value of one exact preference question",outer=TRUE,side=3,font=2,cex=1.15)
mtext("Intervals from globally priced LPs + full-support witnesses; open circles = nominal controls. Constructed model.",outer=TRUE,side=1,cex=.75)
dev.off()
