options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected";out<-if(length(args)>1)args[2]else"preview/II-M29-randomization-cost.png"
O<-read.csv(file.path(dest,"outcomes.csv"));dir.create(dirname(out),showWarnings=FALSE,recursive=TRUE)
panels<-unique(O$panel);labels<-c("H3","H4","H5 hold","H5 rebound","H5 hold + duration","H5 rebound + duration")
cols<-c("#2A6B85","#B34E39");png(out,width=1800,height=1500,res=170,bg="white")
par(mfrow=c(3,2),mar=c(4.0,4.1,3.2,1.3),oma=c(3,3,4.7,0),mgp=c(2.4,.75,0),las=1)
ymax<-ceiling(100*max(O$randomization_cost_upper[O$support=="joint"]))/100
for(i in seq_along(panels)){
 z<-O[O$panel==panels[i]&O$support=="joint",]
 plot(0,0,type="n",xlim=c(1.7,6.3),ylim=c(0,ymax),xaxt="n",xlab="Initial cash tokens",ylab="",main=labels[i],cex.main=1.05);axis(1,at=2:6)
 grid(nx=NA,ny=NULL,col="#E8E8E8")
 for(j in 1:2){
  a<-z[z$preference_id==c("p01","p02")[j],];xx<-a$cash+c(-.09,.09)[j];lo<-a$randomization_cost_lower;hi<-a$randomization_cost_upper
  segments(xx,lo,xx,hi,col=cols[j],lwd=2.4);segments(xx-.045,lo,xx+.045,lo,col=cols[j],lwd=1.6);segments(xx-.045,hi,xx+.045,hi,col=cols[j],lwd=1.6)
  points(xx,(lo+hi)/2,pch=ifelse(a$status=="CLOSED_NUMERIC",16,1),col=cols[j],cex=1.1,lwd=1.7)
 }
}
mtext("Cost of forbidding randomization | certified intervals",outer=TRUE,side=3,line=2.8,cex=1.22,font=2)
mtext("Blue = fixed career weight   |   Red = expanded career weight   |   Filled = numerically closed   |   Open = bounded",outer=TRUE,side=3,line=.8,cex=.83)
mtext("Increase in worst preference sacrifice",outer=TRUE,side=2,line=1.2,cex=.94,las=0)
mtext("Constructed joint support; 10% ever-distress cap. Weighted score units, not employment probabilities or observed effects.",outer=TRUE,side=1,line=1,cex=.78)
dev.off()
