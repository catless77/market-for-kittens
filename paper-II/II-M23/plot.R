options(warn=2)
a<-commandArgs(TRUE);in_dir<-if(length(a))a[1]else"expected";out<-if(length(a)>1)a[2]else"preview/II-M23-joint-stress.png"
r<-function(n)read.csv(file.path(in_dir,paste0(n,".csv")),stringsAsFactors=FALSE)
q<-r("queries");d<-r("design");t<-r("transfer");h<-r("thresholds")
q$cash<-d$cash[match(q$context_id,d$context_id)];q$type<-d$support[match(q$context_id,d$context_id)]
S<-.525793125;col<-c("#2C78A9","#C07C38","#2C816C");lab<-c("Nominal","Corner known","Joint hidden")
dir.create(dirname(out),showWarnings=FALSE,recursive=TRUE)
png(out,width=1680,height=1320,res=160)
par(mfrow=c(2,2),oma=c(2,0,3,0),mar=c(5,5,3.8,1.1),mgp=c(2.7,.7,0),las=1,bty="l",cex=.91,family="sans")
m<-sapply(c(2,6),function(ca)q$E[match(paste(ca,c("nominal","corner","joint"),Inf),paste(q$cash,q$type,q$lambda))]*100)
bp<-barplot(m,beside=TRUE,col=col,border=NA,names.arg=c("Cash 2","Cash 6"),ylim=c(0,26),ylab="Guaranteed terminal employment (%)",main="A. Optimised employment endpoints",axes=FALSE)
axis(2,at=seq(0,25,5));box(bty="l");text(bp,m+.6,labels=sprintf("%.1f",m),cex=.82)
legend("topleft",lab,fill=col,bty="n",cex=.8)
for(ca in c(2,6)){
 v<-t[t$cash==ca&t$lambda==6,]
 regimes<-c("r000","r100","r010","r110","r001","r101","r011","r111")
 a<-v[v$policy=="nominal",];b<-v[v$policy=="joint",];a<-a[match(regimes,a$regime),];b<-b[match(regimes,b$regime),]
 y1<-a$U+6*a$E-S;y2<-b$U+6*b$E-S;yr<-range(c(y1,y2,0));pad<-max(.02,diff(yr)*.12)
 par(mar=c(5.5,5,3.8,1.1))
 plot(1:8,y1,type="p",pch=16,col=col[1],lwd=2,xaxt="n",ylim=yr+c(-pad,pad),xlab="Fixed transition regime (S/R/T)",ylab="Guaranteed U + 6E minus exit",main=paste0(if(ca==2)"B"else"C",". Policy transfer, cash ",ca))
 axis(1,1:8,sub("^r","",regimes),cex.axis=.82);abline(h=0,lty=2,col="grey50")
 points(1:8+.045,y2,type="p",pch=17,lwd=2,col=col[3]);legend("topright",c("Nominal witness","Joint witness","Exit"),col=c(col[c(1,3)],"grey50"),lty=c(0,0,2),pch=c(16,17,NA),bty="n",cex=.8)
}
par(mar=c(5,5.5,3.8,1.1))
z<-h[h$support=="joint",];z<-z[match(c(2,6),z$cash),];plot(c(0,10),c(.5,2.5),type="n",yaxt="n",xlab="Employment preference (lambda)",ylab="",main="D. Material participation thresholds")
axis(2,1:2,c("Cash 2","Cash 6"));segments(z$lower,1:2,z$upper,1:2,lwd=5,col=col[3]);points(c(3.24355517,2.10390389),1:2,pch=18,cex=1.6,col=col[1]);points(z$lower,1:2,pch=16,col=col[3]);points(z$upper,1:2,pch=16,col=col[3]);text((z$lower+z$upper)/2,1:2+.17,sprintf("%.2f-%.2f",z$lower,z$upper),cex=.84);legend("topright",c("M22 nominal threshold","M23 joint bracket"),pch=c(18,16),col=col[c(1,3)],bty="n",cex=.78)
mtext("II-M23 | Joint transition uncertainty (constructed J3 model)",outer=TRUE,side=3,line=.8,font=2,cex=1.24)
mtext("Stress bits: hiring x0.65, retention x0.80, training success x0.60. Fixed shocks; no empirical calibration.",outer=TRUE,side=1,line=.35,cex=.79)
dev.off()
