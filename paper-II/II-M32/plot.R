a<-commandArgs(TRUE);d<-if(length(a))a[1]else"expected";out<-if(length(a)>1)a[2]else"preview/II-M32-error-cost.png"
S<-read.csv(file.path(d,"summary.csv"));F<-read.csv(file.path(d,"continuous_regions.csv"));K<-read.csv(file.path(d,"profile_design.csv"))
dir.create(dirname(out),showWarnings=FALSE,recursive=TRUE)
png(out,width=1900,height=1280,res=170);layout(matrix(c(1,2,3,3),2,2,byrow=TRUE),heights=c(1,1.02))
par(mar=c(5.1,4.2,3,1),oma=c(2,0,2.1,0),las=1,cex=.91,family="sans")
cols<-c("#176B87","#BC613D","#62579D")
for(p in c("p01","p02")){
 s<-S[S$profile_id=="k01"&S$preference_id==p,];x<-seq_len(13)
 plot(x,rep(0,13),type="n",ylim=c(0,36),xaxt="n",xlab="Uniform per-question cost (ordered grid)",ylab="Contexts (of 36)",main=if(p=="p01")"P1 | Fixed career-weight total"else"P2 | Variable career-weight total",cex.main=1.03)
 abline(h=seq(0,36,6),col="#E3E3E3");u<-s[s$error_id=="E0",];u<-u[order(u$scale),]
 axis(1,at=x[c(1,3,5,6,7,9,10,11,13)],labels=format(u$scale[c(1,3,5,6,7,9,10,11,13)],scientific=FALSE,trim=TRUE),las=2,cex.axis=.75)
 for(i in 1:3){z<-s[s$error_id==paste0("E",i-1),];z<-z[order(z$scale),];lines(x,z$net_positive,col=cols[i],lwd=2.5,lty=i);points(x,z$net_positive,pch=c(16,17,15)[i],col=cols[i],cex=.75)}
 legend("topright",legend=c("Perfect answers","One possible error","Two possible errors"),col=cols,lwd=2,lty=1:3,pch=c(16,17,15),bty="n",cex=.85)
}
par(mar=c(5,5,3.8,1))
f<-F[F$error_id=="E1"&F$comparison=="ASK_VS_STOP"&F$bound=="CERTIFIED",];f<-f[match(K$profile_id,f$profile_id),];x<-f$cost_to*1e6
labels<-paste(K$profile_id," (",K$m_q01,", ",K$m_q02,", ",K$m_q03,")",sep="")
bp<-barplot(x,names.arg=labels,ylim=c(0,max(x)*1.20),col="#BC613D",border=NA,ylab="Certified cost-scale cutoff (millionths of score)",main="Only d32, P2 survives one possible error | adaptive q03 -> q02 or q01",cex.names=.78)
text(bp,x+4,sprintf("%.1f",x),cex=.87);mtext("Profile (relative multipliers for q01, q02, q03); certified improvement holds below cutoff",side=1,line=2.65,cex=.8)
mtext("II-M32  |  How answer reliability and unequal question costs change information value",outer=TRUE,side=3,line=.6,font=2,cex=1.12)
mtext("Counts: certified material gain > 1e-6 under the declared worst-case error allowance. No empirical frequencies or error rates.",outer=TRUE,side=1,line=.55,cex=.8)
dev.off()
