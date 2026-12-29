# Independent aggregate-completion oracle; enumerates every per-cell missing-outcome
# endpoint assignment (not just the two subgroup ITT endpoints).
args <- commandArgs(trailingOnly=TRUE)
root <- if (length(args)) args[1] else "."
tab <- function(n) read.csv(file.path(root,n),check.names=FALSE,stringsAsFactors=FALSE)
cells <- tab("synthetic-cells.csv")
res <- tab("completion-results.csv")
tol <- 1e-10
checks <- 0L
ck <- function(x,y) {
  stopifnot(length(x)==length(y), all(if(is.numeric(x)) abs(x-y)<tol else x==y))
  checks <<- checks+length(x)
}
pol <- c("NEVER","ALWAYS","PLUS","MINUS")
k <- 0L
for (name in unique(cells$case)) {
  f <- cells[cells$case==name,]
  q <- res[res$case==name,]
  stopifnot(nrow(q)==1, q$synthetic=="YES")
  f$bs <- interaction(f$block,f$S,drop=TRUE)
  # Target weights from all assigned participants, not observed respondents.
  joint <- tapply(f$n_assigned,f$bs,sum)/sum(f$n_assigned)
  map <- as.numeric(joint[as.character(f$bs)])
  p <- sum(f$n_assigned[f$S==1])/sum(f$n_assigned)
  ck(q$p,p)
  # Enumerate independently completed outcomes for every cell.
  missing <- f$n_assigned-f$n_observed
  possibilities <- lapply(missing,function(m) unique(c(0,m)))
  ends <- as.matrix(do.call(expand.grid,possibilities))
  k <- k+nrow(ends)
  metrics <- t(apply(ends,1,function(z) {
    y <- (f$n_success+z)/f$n_assigned
    r <- sapply(c(0,1),function(s) {
      mass <- if(s==1) p else 1-p
      sapply(c(0,1),function(a) sum((y*map)[f$S==s & f$A==a])/mass)
    })
    # r arm x signal; compute direct policy payoffs via chosen arm.
    d0 <- r[2,1]-r[1,1]
    d1 <- r[2,2]-r[1,2]
    base <- sum((y*map)[f$A==0])
    always <- sum((y*map)[f$A==1])-base-.1
    plus <- sum((y*map)[f$A==f$S])-base-p*.1-.02
    minus <- sum((y*map)[f$A!=f$S])-base-(1-p)*.1-.02
    c(r[1,1],r[2,1],r[1,2],r[2,2],d0,d1,(1-p)*d0+p*d1,p*d1,0,always,plus,minus)
  }))
  names <- c("risk00","risk01","risk10","risk11","d0","d1","delta","x",pol)
  colnames(metrics) <- names
  for (v in names[1:8]) {
    ck(q[[paste0(v,"_lo")]],min(metrics[,v]))
    ck(q[[paste0(v,"_hi")]],max(metrics[,v]))
  }
  vals <- metrics[,pol,drop=FALSE]
  oracle <- apply(vals,1,max)
  worst <- apply(vals,2,min)
  regret <- apply(oracle-vals,2,max)
  for (v in pol) {
    ck(q[[paste0(v,"_min")]],min(vals[,v]))
    ck(q[[paste0(v,"_max")]],max(vals[,v]))
    ck(q[[paste0(v,"_regret")]],regret[v])
  }
  for(v in c("PLUS","MINUS")) {
    surplus <- vals[,v]-pmax(vals[,"ALWAYS"],vals[,"NEVER"])
    ck(q[[paste0(v,"_uniform")]],all(surplus>tol))
    ck(q[[paste0(v,"_possible")]],any(surplus>tol))
  }
  ck(q$maximin,paste(pol[worst>=max(worst)-tol],collapse="|"))
  ck(q$minimax,paste(pol[regret<=min(regret)+tol],collapse="|"))
}
planning <- tab("planning.csv")
z <- qnorm(.975)+qnorm(.80)
ck(nrow(planning),36)
ck(planning$n_eff,ceiling(z^2/(planning$p*(1-planning$p)*planning$interaction^2)))
ck(planning$n_nominal,ceiling(planning$n_eff/planning$retention))
ref <- tab("mde-reference.csv")
ck(ref$mde,z/sqrt(ref$hypothetical_n*ref$p*(1-ref$p)))
a <- tab("source-audit.csv")
ck(nrow(a),8)
ck(sum(apply(a[,paste0("criterion_C",1:6)],1,function(x) all(x=="PASS"))),0)
cat(sprintf("PASS independent R oracle: %d cases, %d endpoint completion assignments, %d output checks, 36 precision scenarios, zero admitted.\n",nrow(res),k,checks))
