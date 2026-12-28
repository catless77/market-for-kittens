options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected";out<-if(length(args)>1)args[2]else"preview/II-M27-career-outcomes.png"
D<-read.csv(file.path(dest,"career_maxima.csv"),stringsAsFactors=FALSE);A<-read.csv(file.path(dest,"outcomes.csv"),stringsAsFactors=FALSE)
dir.create(dirname(out),recursive=TRUE,showWarnings=FALSE)
png(out,width=1800,height=1160,res=160)
par(mfrow=c(2,2),mar=c(4.3,4.7,3.8,1.3),oma=c(2.5,0,3.5,0),las=1)
cl<-c(E="#215d93",J="#cc701f",C="#409672",T="#9c58a5");k<-names(cl)
for(pair in list(c("hold5","hold5_duration"),c("rebound5","rebound5_duration"))){
 for(p in pair){
  x<-D[D$panel==p&D$support=="joint",];x<-x[order(x$cash),];plot(NA,xlim=c(2,6),ylim=c(0,max(D[D$H==5&D$support=="joint",paste0(k,"_upper")])*1.15),xlab="Initial liquid cash (tokens)",ylab="Maximum worst-world endpoint",main=switch(p,hold5="Hold tail | rho = 1",hold5_duration="Hold tail | rho = 0.85",rebound5="Rebound tail | rho = 1",rebound5_duration="Rebound tail | rho = 0.85"),xaxt="n")
  axis(1,at=2:6);grid(col="#E6E6E6");for(i in seq_along(k)){m<-k[i];lines(x$cash,x[[paste0(m,"_lower")]],type="b",lwd=2,col=cl[i],pch=i+14)}
  legend("topleft",c("Terminal (E)","Ever hired (J)","Occupancy (C)","Early entry (T)"),col=cl,lwd=2,pch=15:18,bty="n",cex=.83)
 }
}
mtext("II-M27 | Career objectives diverge under fixed-world stress",outer=TRUE,side=3,line=1.5,font=2,cex=1.35)
mtext("Constructed five-period scenarios. Each line is a separate optimum; not one policy. Numerical bounds narrower than line width.",outer=TRUE,side=1,line=.8,cex=.8)
dev.off()
