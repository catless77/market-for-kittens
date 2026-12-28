options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected";out<-if(length(args)>1)args[2]else"preview/II-M28-preference-robustness.png"
O<-read.csv(file.path(dest,"outcomes.csv"));P<-read.csv(file.path(dest,"preference_expansion.csv"));X<-read.csv(file.path(dest,"cross_preference.csv"));dir.create(dirname(out),showWarnings=FALSE,recursive=TRUE)
panel<-unique(O$panel);labels<-c("H3","H4","H5 hold","H5 rebound","H5 hold + duration","H5 rebound + duration")
cols<-c("#2A6B85","#B34E39");png(out,width=1800,height=1500,res=170,bg="white")
par(mfrow=c(3,2),mar=c(4.0,4.1,3.2,1.3),oma=c(3,3.0,4.7,0),mgp=c(2.4,.75,0),las=1)
for(i in seq_along(panel)){
 z<-O[O$panel==panel[i]&O$support=="joint",];a<-z[z$preference_id=="p01",];b<-z[z$preference_id=="p02",]
 ylim<-c(0,ceiling(100*max(O$best_finite_upper[O$support=="joint"],O$upper[O$support=="joint"]))/100)
 plot(a$cash,a$upper,type="n",xlim=c(1.9,6.1),ylim=ylim,xaxt="n",xlab="Initial cash tokens",ylab="",main=labels[i],cex.main=1.05);axis(1,at=2:6)
 grid(nx=NA,ny=NULL,col="#E8E8E8")
 lines(a$cash,a$best_finite_upper,col=cols[1],lty=3,lwd=2);points(a$cash,a$best_finite_upper,pch=1,col=cols[1])
 lines(b$cash,b$best_finite_upper,col=cols[2],lty=3,lwd=2);points(b$cash,b$best_finite_upper,pch=1,col=cols[2])
 lines(a$cash,a$upper,col=cols[1],lwd=2.5,type="b",pch=16);lines(b$cash,b$upper,col=cols[2],lwd=2.5,type="b",pch=16)
}
mtext("Minimax preference sacrifice | global policies vs saved M27 candidates",outer=TRUE,side=3,line=2.8,cex=1.22,font=2)
mtext("Blue = fixed career weight   |   Red = expanded career weight   |   Solid = global   |   Dotted = saved candidates",outer=TRUE,side=3,line=.8,cex=.84)
mtext("Worst preference sacrifice",outer=TRUE,side=2,line=1.2,cex=.95,las=0)
mtext("Constructed joint support; 10% ever-distress cap. Score units, not employment probabilities. Solid = global witness upper bound.",outer=TRUE,side=1,line=1,cex=.77)
dev.off()
