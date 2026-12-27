args<-commandArgs(TRUE);d<-if(length(args))args[1]else"expected";out<-if(length(args)>1)args[2]else"preview/II-M13-joint-ambiguity.png"
r<-function(n)read.csv(file.path(d,paste0(n,".csv")),stringsAsFactors=FALSE)
A<-r("aggregates");G<-r("contrasts");T<-r("transfer_comparison");PM<-r("transfers")
dir.create(dirname(out),showWarnings=FALSE,recursive=TRUE)
png(out,width=1680,height=1160,res=140)
par(mfrow=c(2,2),mar=c(5,5.5,4.2,1.3),oma=c(2.4,0,3.8,0),las=1,cex=.91)
navy<-"#245aa4";teal<-"#128471";gold<-"#b97719";gray<-"#8d98a9";red<-"#ab4650"
menus<-c("basic","evidence","full","full_no_exit")
n<-sapply(menus,function(m)sum(A$regime=="hidden_none"&A$menu==m&A$objective=="mandate"&A$status=="OPTIMAL_CERTIFIED"))
b<-barplot(n,names.arg=c("Basic","Evidence","Full + skill","No exit"),col=c(gray,navy,teal,gold),ylim=c(0,30),border=NA,ylab="Feasible public contexts / 30",main="A. Jointly robust career mandate")
text(b,n+1,n)
g<-G[G$from_regime=="hidden_none"&G$objective=="minimax_regret"&G$axis%in%c("disclosure","market_signal"),]
rr<-c("train_revealed","screen_revealed","both_revealed","hidden_free","hidden_probe")
n<-sapply(rr,function(r)sapply(c("full","full_no_exit"),function(m)sum(g$to_regime==r&g$to_menu==m&g$gain_class=="GAIN_CERTIFIED")))
b<-barplot(n,beside=TRUE,names.arg=c("Training\nexact","Screen\nexact","Both\nexact","Free\nsignal","Paid\nprobe"),col=c(navy,gold),ylim=c(0,35),border=NA,ylab="Contexts with lower regret / 30",main="B. Value of information (regret)",cex.names=.88)
text(b,n+.9,n,cex=.86);legend("topleft",c("With outside","No outside"),fill=c(navy,gold),bty="n",cex=.86)
a<-T[T$objective=="mandate"&T$hidden_status=="OPTIMAL_CERTIFIED",]
v<-sapply(c("full","full_no_exit"),function(m){q<-a[a$menu==m,];c(sum(q$classification=="TRANSFER_VIOLATES_MANDATE"),sum(q$classification!="TRANSFER_VIOLATES_MANDATE"))})
b<-barplot(v,names.arg=c("With outside","No outside"),col=c(red,teal),ylim=c(0,160),border=NA,ylab="Selected source witnesses / 120",main="C. Parameter-specific policy transfer")
text(b,v[1,]/2,v[1,],col="white",font=2)
text(b,v[1,]+v[2,]/2,v[2,],col="white",font=2)
legend("topright",c("Violates joint mandate","Meets joint mandate"),fill=c(red,teal),bty="n",cex=.80)
j<-PM[PM$context_id=="j030"&PM$group=="both_p06"&PM$objective=="mandate"&PM$menu=="full",]
k<-A[A$context_id=="j030"&A$regime=="hidden_none"&A$objective=="mandate"&A$menu=="full",]
n<-100*c(j$worst_employment,k$worst_employment)
b<-barplot(n,names.arg=c("Optimistic\nparameter policy","Jointly robust\npolicy"),col=c(red,teal),ylim=c(0,20),border=NA,ylab="Worst-world terminal employment (%)",main="D. Transfer example: high-heavy J2 B26")
abline(h=15,lty=2,lwd=1.6,col=gray);text(b,n+.65,sprintf("%.2f%%",n),cex=.93)
text(b[1],15.7,"15% target",col=gray,cex=.85)
mtext("II-M13  |  One adaptive policy across persistent parameter ambiguity",outer=TRUE,side=3,line=1.5,font=2,cex=1.35)
mtext("Constructed finite model. Tested contexts and selected policy witnesses are not observations; results conditional on the admitted joint bank.",outer=TRUE,side=1,line=.65,cex=.81)
dev.off()
