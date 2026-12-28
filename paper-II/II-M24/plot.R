options(warn=2)
a<-commandArgs(TRUE);in_dir<-if(length(a))a[1]else"expected";out<-if(length(a)>1)a[2]else"preview/II-M24-action-frontiers.png"
r<-function(n)read.csv(file.path(in_dir,paste0(n,".csv")),stringsAsFactors=FALSE)
f<-r("frontiers");ri<-r("ranking_intervals");th<-r("class_thresholds")
cl<-c("basic","train","build","bridge","wait","stop");labs<-c("Apply","Train","Build","Bridge","Wait","Exit")
color<-c(basic="#287AA9",train="#9B6AB0",build="#C07C38",bridge="#24836E",wait="#A7884D",stop="#65748C")
cashcol<-c("#8AA8BF","#245D8A")
S<-.525793125
dir.create(dirname(out),showWarnings=FALSE,recursive=TRUE)
png(out,width=1760,height=1380,res=160)
par(mfrow=c(2,2),oma=c(2,0,3,0),mar=c(5,5,3.8,1.3),mgp=c(2.7,.7,0),las=1,bty="l",cex=.91,family="sans")
m<-sapply(cl,function(k)sapply(c(2,6),function(ca){z<-f[f$cash==ca&f$support=="joint"&f$class==k&is.infinite(f$lambda),];if(nrow(z))100*z$E else NA_real_}))
m0<-m;m0[is.na(m0)]<-0
bp<-barplot(m0,beside=TRUE,border=NA,col=cashcol,names.arg=labs,ylim=c(0,15),ylab="Guaranteed terminal employment (%)",main="A. Best employment by pure root (joint)",axes=FALSE)
axis(2,at=seq(0,15,3));box(bty="l");labels<-ifelse(is.na(m),"Infeas.",sprintf("%.1f",m));text(bp,m0+.47,labels=labels,cex=.72)
legend("topright",c("Cash 2","Cash 6"),fill=cashcol,bty="n",cex=.85)
# A normalized score gap at lambda=6 with best pure and flexible.
q<-f[f$cash==2&f$support=="nominal"&f$lambda==6,]
q<-q[match(c("stop","wait","build","bridge","basic","flex"),q$class),]
yy<-7*q$lower-S;pal<-c(unname(color[q$class[-6]]),"#D45555")
par(mar=c(5,6.6,3.8,1.3))
bp<-barplot(yy,horiz=TRUE,col=pal,border=NA,names.arg=c("Exit","Wait","Build","Bridge","Apply","Flexible"),xlim=c(0,max(yy)*1.30),xlab="Guaranteed U + 6E minus exit",main="B. Genuine root-mixing gain (cash 2, nominal)")
text(yy+.006,bp,sprintf("%.3f",yy),pos=4,cex=.82)
par(mar=c(5,6.5,4,1.3))
plot(c(0,1),c(.5,5.25),type="n",yaxt="n",xlab="Normalized employment preference (w)",ylab="",main="C. Certified best pure root class")
rows<-data.frame(cash=c(2,2,6,6),support=c("nominal","joint","nominal","joint"));axis(2,4:1,c("Cash 2 nominal","Cash 2 joint","Cash 6 nominal","Cash 6 joint"),cex.axis=.82)
for(i in 1:4){
 z<-ri[ri$cash==rows$cash[i]&ri$support==rows$support[i],];y<-5-i
 rect(0,y-.20,1,y+.20,col="grey88",border=NA)
 for(j in seq_len(nrow(z)))if(nzchar(z$strict_best[j]))rect(z$left[j],y-.20,z$right[j],y+.20,col=color[z$strict_best[j]],border=NA)
 for(j in which(z$flex_strictly_beats_all))segments(z$left[j],y+.29,z$right[j],y+.29,col="#D45555",lwd=4)
}
legend("top",c("Exit","Apply","Bridge","Unresolved","Mixing wins"),fill=c(color[c("stop","basic","bridge")],"grey88","#D45555"),border=NA,bty="n",horiz=TRUE,cex=.73)
par(mar=c(5,5.4,3.8,1.3))
z<-th[th$cash==6&th$class%in%cl[1:5],];plot(c(0,8),c(.5,6.15),type="n",yaxt="n",ylab="",xlab="Material preference threshold (lambda)",main="D. Cash 6: threshold brackets by class")
axis(2,5:1,labs[1:5])
for(i in 1:5)for(j in 1:2){
 v<-z[z$class==cl[i]&z$support==c("nominal","joint")[j],];y<-6-i+if(j==1).12 else -.12;cc<-c("#245D8A","#D45555")[j]
 segments(v$lower,y,v$upper,y,col=cc,lwd=4);points(c(v$lower,v$upper),c(y,y),pch=16,cex=.7,col=cc)
}
legend("topright",c("Nominal","Joint stress"),col=c("#245D8A","#D45555"),lwd=4,bty="n",cex=.85)
mtext("II-M24 | Optimal recourse within first-action classes",outer=TRUE,side=3,line=.8,font=2,cex=1.28)
mtext("Constructed J3 model, four periods, distress cap 10%. Open-cell bounds; no empirical calibration.",outer=TRUE,side=1,line=.35,cex=.8)
dev.off()
