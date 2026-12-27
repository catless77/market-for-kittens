options(warn=2)
a<-commandArgs(TRUE);dir<-if(length(a))a[1]else"expected";out<-if(length(a)>1)a[2]else"preview/II-M19-regret.png"
R<-read.csv(file.path(dir,"refined.csv"));F<-read.csv(file.path(dir,"first_actions.csv"))
R<-R[match(c("k001","k002","k003","k007","k008","k009"),R$context_id),]
png(out,width=1680,height=1000,res=155)
par(mfrow=c(1,2),mar=c(5,5,4,1.3),oma=c(2,0,3,0),family="sans",cex=.91)
y<-6:1
plot(NA,xlim=c(0,1.20),ylim=c(.3,6.7),yaxt="n",xlab="Worst-case regret (discounted utility units)",ylab="",main="Closing the regret frontier")
axis(2,y,paste0(rep(c("J1","J2","J3"),2)," / ",rep(c(2,6),each=3)),las=1);grid(nx=NULL,ny=NA,col="#e6e9ee")
segments(R$m18_lower,y,R$m18_upper,y,lwd=5,col="#aab4bf")
points(R$lower,y,pch=21,bg="#257c5c",col="white",cex=1.6)
text(R$lower+.025,y+.29,sprintf("%.4f",R$lower),adj=0,cex=.8,col="#1d5e46")
legend("bottomright",c("M18 certified interval","M19 closed regret value"),lwd=c(5,NA),pch=c(NA,19),col=c("#aab4bf","#257c5c"),bty="n",cex=.8)
mat<-matrix(0,3,6,dimnames=list(c("Basic application","Train","Exit"),paste0(rep(c("J1","J2","J3"),2)," / ",rep(c(2,6),each=3))))
for(i in 1:6){if(R$rounds[i]==0)mat[3,i]<-1 else{f<-F[F$context_id==R$context_id[i],];mat[,i]<-f$probability[match(c("basic","train","stop"),f$action)]}}
cl<-c("#397c9b","#d09a42","#aab4bf");par(mar=c(5.5,4.2,4,1.2))
bp<-barplot(mat*100,col=cl,border=NA,ylim=c(0,116),ylab="Initial action probability (%)",xlab="Initial vacancies / cash tokens",main="Selected minimax-regret policy",las=2)
for(i in 1:6)for(j in 1:3){if(mat[j,i]>.035){text(bp[i],sum(mat[seq_len(j),i])*100-mat[j,i]*50,sprintf("%.1f%%",mat[j,i]*100),cex=.76,col=if(j==1)"white"else"#243342")}}
legend("topright",rownames(mat),fill=cl,border=NA,bty="n",cex=.76,horiz=TRUE,xpd=TRUE,inset=c(-.01,0))
mtext("The Market for Kittens II | M19",outer=TRUE,side=3,line=.8,font=2,cex=1.35)
mtext("Constructed model values; not empirical outcomes. J1/J2: stop-sandwich proof. J3: exact trajectory separation.",outer=TRUE,side=1,line=.1,col="#555555",cex=.85)
dev.off()
