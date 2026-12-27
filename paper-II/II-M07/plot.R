args<-commandArgs(TRUE);out<-if(length(args))args[1] else "preview/II-M07-runway.png"
dir.create(dirname(out),recursive=TRUE,showWarnings=FALSE)
r<-read.csv("expected/runway.csv");s<-read.csv("expected/solutions.csv")
ctx<-c("matched","expensive","stress");p<-c("point","market","structural","full")
z<-subset(r,set=="truthful"&recovery=="off"&mandate=="balanced_entry")
M<-matrix(NA_real_,length(ctx),length(p))
for(i in seq_along(ctx))for(j in seq_along(p))M[i,j]<-z$first_feasible[z$context==ctx[i]&z$ambiguity==p[j]]
v<-subset(s,context=="expensive"&cash==0&set=="truthful"&ambiguity=="market"&mandate=="unconstrained")
v<-v[match(c("off","on"),v$recovery),]
png(out,width=1680,height=820,res=144,type=if(capabilities("cairo"))"cairo" else getOption("bitmapType"))
par(mfrow=c(1,2),oma=c(3,0,4,0),family="sans",bg="white",las=1)
par(mar=c(5,6.6,4.2,1.1))
plot(NA,xlim=c(.5,4.5),ylim=c(.5,3.5),xlab="",ylab="",axes=FALSE,main="Balanced entry: first feasible runway",xaxs="i",yaxs="i")
pal<-colorRampPalette(c("#D9F0EA","#18796E"))(13)
for(i in seq_along(ctx))for(j in seq_along(p)){
  a<-M[i,j];col<-if(is.na(a))"#E8EAED"else pal[a+1]
  rect(j-.49,4-i-.49,j+.49,4-i+.49,col=col,border="white",lwd=2)
  text(j,4-i,if(is.na(a))"NF"else as.character(a),cex=1.15,font=2,col=if(!is.na(a)&&a>=10)"white"else "#183331")
}
axis(1,at=1:4,labels=c("Point","Market","Structural","Full"),tick=FALSE,cex.axis=.82,line=.4)
axis(2,at=3:1,labels=c("Matched U0","Costly U0","Stress U1"),tick=FALSE,cex.axis=.84,line=.4)
mtext("Tokens, 0-12 grid; NF = no feasible cash in grid",side=1,line=2.7,cex=.83)
par(mar=c(5,4.6,4.2,1))
d<-rbind(v$worst_ever_distress,v$worst_terminal_distress)*100
bp<-barplot(d,beside=TRUE,ylim=c(0,135),yaxt="n",col=c("#617185","#18796E"),border=NA,names.arg=c("No recovery","Recovery option"),ylab="Worst-case probability (%)",main="Recovery example: zero initial cash",cex.names=.88)
axis(2,at=seq(0,100,20));text(bp,d+3,sprintf("%.0f%%",d),cex=.85)
legend("top",horiz=TRUE,legend=c("Ever distressed","Terminal distress"),fill=c("#617185","#18796E"),bty="n",cex=.8)
mtext("Truthful, costly context; base market ambiguity",side=1,line=2.7,cex=.82)
mtext("II-M07 | Structural robustness and liquidity recovery",side=3,outer=TRUE,line=2,font=2,cex=1.25)
mtext("Constructed assumptions, four periods. No empirical labour-market probabilities or financial recommendations.",side=1,outer=TRUE,line=1,cex=.84)
dev.off()
