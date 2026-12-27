# Optional figure of canonical scenario values; base R graphics.
args <- commandArgs(trailingOnly=TRUE)
if(length(args)>2)stop("Usage: Rscript --vanilla plot.R [common_scale.csv] [output.png]")
input <- if(length(args))args[1] else "expected/common_scale.csv"
output <- if(length(args)>1)args[2] else "results-plots/II-M01-scale.png"
x <- read.csv(input,stringsAsFactors=FALSE)
stopifnot(all(c("objective","world","strategy","scale_bp","utility")%in%names(x)))
dir.create(dirname(output),recursive=TRUE,showWarnings=FALSE)
png(output,width=1600,height=1160,res=144,bg="white")
par(mfrow=c(2,2),mar=c(4.0,4.2,2.1,1.3),oma=c(3.1,.2,3.8,.2),
    family="sans",cex=.91,las=1)
acts <- c("P","V","F")
colors <- c(P="#6C757D",V="#197A68",F="#BC573D")
line <- c(P=2,V=1,F=3)
for(o in c("sustain_only","constructed_net")) {
  y <- x[x$objective==o,]
  yr <- range(y$utility)
  yr <- c(min(0,yr[1]),max(0,yr[2]))+c(-.012,.025)
  for(w in c("W1","W2")) {
    z <- y[y$world==w,]
    title <- paste(if(o=="sustain_only")"Sustained employment" else "Constructed net utility",
                   if(w=="W1")"| W1" else "| W2")
    plot(NA,xlim=c(0,1),ylim=yr,xaxs="i",main=title,xlab="Common opportunity multiplier",
         ylab=if(o=="sustain_only")"Probability" else "Normalized utility",bty="L",
         xaxt="n",cex.main=1.0)
    axis(1,at=seq(0,1,.25))
    abline(h=0,col="#B0B5B8",lty=3)
    for(a in acts) {
      v <- z[z$strategy==a,];v<-v[order(v$scale_bp),]
      lines(v$scale_bp/10000,v$utility,col=colors[a],lwd=2.7,lty=line[a])
      points(v$scale_bp/10000,v$utility,col=colors[a],pch=16,cex=.6)
    }
    if(o=="sustain_only"&&w=="W1")
      legend("topleft",c("P: passive truthful","V: active verifiable","F: inaccurate claim"),
             col=colors[acts],lty=line[acts],lwd=2.6,bty="n",cex=.83)
  }
}
mtext("II-M01 | Common-scale stress test",outer=TRUE,side=3,line=1.8,
      font=2,cex=1.35,col="#132936")
mtext("The two worlds are assumed; the common multiplier is not a labour-demand estimate.",
      outer=TRUE,side=1,line=.8,cex=.9,col="#4A5056")
dev.off()
cat("FIGURE:",output,"\n")
