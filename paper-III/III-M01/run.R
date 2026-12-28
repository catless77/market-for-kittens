source("model.R")
dir.create("generated",showWarnings=FALSE)
write_out <- function(x,name) write.csv(x,file.path("generated",name),row.names=FALSE)
p <- summarize_publication(read.csv("data/publication-worlds.csv"))
write_out(p,"publication-witnesses.csv")
N<-1000; a<-10; b<-200
g<-c(2,4,10,30)
v<-do.call(rbind,lapply(g,function(gamma) {
  z<-ratio_bounds(N,a,b,gamma)
  data.frame(gamma=gamma,lower=z[1]/N,upper=z[2]/N)
}))
names(v)<-c("gamma","lower","upper")
write_out(rbind(data.frame(gamma=Inf,lower=a/N,upper=(N-b)/N),v),"review-bounds.csv")
# Literal terms are reported, not authenticated. Units: thousand RUB.
fee <- expand.grid(p=c(0,.25,.5,.75,1),w=c(100,200,300))
fee$reported_149_50_no_refund <- mapply(function(p,w)expected_fee(149,.5,p,w),fee$p,fee$w)
fee$reported_79_120_no_refund <- mapply(function(p,w)expected_fee(79,1.2,p,w),fee$p,fee$w)
fee$assumed_difference <- fee$reported_149_50_no_refund-fee$reported_79_120_no_refund
write_out(fee,"fee-scenarios.csv")
d <- read.csv("data/career-worlds.csv")
e <- rbind(evaluate_career(d,5),evaluate_career(d,6))
write_out(e,"career-world-results.csv")
g <- do.call(rbind,lapply(split(e,list(e$liquidity,e$policy)),function(x)
    data.frame(liquidity=x$liquidity[1],policy=x$policy[1],ever=min(x$ever),
    deadline=min(x$deadline),worst_breach=max(x$breach),min_terminal_cash=min(x$terminal_cash))))
write_out(g,"career-guarantees.csv")
o <- do.call(rbind,lapply(split(e,e$liquidity),function(x)
    data.frame(liquidity=x$liquidity[1],as.list(mix_opt(x)))))
write_out(o,"career-mixed-optima.csv")
