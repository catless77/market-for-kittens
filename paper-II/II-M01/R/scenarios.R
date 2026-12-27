# Scenario specification and deterministic analytical outputs.
worlds <- c("W1","W2")
strategies <- c("P","V","F")
objectives <- c("sustain_only","constructed_net")
scales_bp <- c(0L,2500L,5000L,7500L,10000L)
funnel_schema <- c("world","strategy","opportunity_bp","rejection_bp","retention_bp")
payoff_schema <- c("objective","strategy","cost_milli","skill_milli","none_milli",
                   "rejected_milli","early_exit_milli","sustained_milli")
key <- function(a,b) paste(a,b,sep=":")
keys <- function(left,right) as.vector(outer(left,right,key))
keys_valid <- function(x,a,b,expected) {
  k <- key(x[[a]],x[[b]])
  !anyNA(k) && !anyDuplicated(k) && setequal(k,expected)
}
integers <- function(x, min_value=-Inf, max_value=Inf)
  is.numeric(x) && all(is.finite(x)) &&
  all(x==trunc(x)) && all(x>=min_value & x<=max_value)

validate_inputs <- function(f,p) {
  gate(identical(names(f),funnel_schema) && identical(names(p),payoff_schema),
       "M01_INPUT_SCHEMA")
  gate(keys_valid(f,"world","strategy",keys(worlds,strategies)), "M01_FUNNEL_KEYS")
  gate(keys_valid(p,"objective","strategy",keys(objectives,strategies)), "M01_PAYOFF_KEYS")
  gate(all(vapply(f[3:5],integers,logical(1),min_value=0,max_value=10000)),
       "M01_INPUT_PROB_BP")
  gate(all(vapply(p[3:4],integers,logical(1),min_value=0,max_value=1000000)) &&
       all(vapply(p[5:8],integers,logical(1),min_value=-1000000,max_value=1000000)),
       "M01_INPUT_PAYOFF_MILLI")
  # The sustain_only object is the indicator of the sustained branch, not
  # an arbitrary payoff scenario with this misleading name.
  t <- p[p$objective=="sustain_only",]
  gate(all(as.matrix(t[3:7])==0) && all(t$sustained_milli==1000),
       "M01_SUSTAIN_OBJECTIVE")
  invisible(TRUE)
}

read_inputs <- function(config="config") {
  f <- read.csv(file.path(config,"funnel.csv"), stringsAsFactors=FALSE,check.names=FALSE)
  p <- read.csv(file.path(config,"payoffs.csv"),stringsAsFactors=FALSE,check.names=FALSE)
  validate_inputs(f,p)
  # Stable row order independent of the order in supplied CSVs.
  f <- f[order(match(f$world,worlds),match(f$strategy,strategies)),]
  p <- p[order(match(p$objective,objectives),match(p$strategy,strategies)),]
  rownames(f) <- rownames(p) <- NULL
  list(funnel=f,payoffs=p)
}

getf <- function(f,w,a) f[f$world==w & f$strategy==a,,drop=FALSE]
getv <- function(p,o,a) p[p$objective==o & p$strategy==a,,drop=FALSE]
fund <- function(z,scale=1) {
  funnel(z$opportunity_bp/10000*scale,z$rejection_bp/10000,z$retention_bp/10000)
}
val <- function(m,z) {
  payoff <- setNames(as.numeric(z[1,c("none_milli","rejected_milli","early_exit_milli",
    "sustained_milli")])/1000,names(m))
  utility(m,payoff,z$cost_milli/1000,z$skill_milli/1000)
}
bindrows <- function(xs) { d <- do.call(rbind,xs); rownames(d)<-NULL; d }

get_scores <- function(f,p,scale_bp=10000L) {
  xs <- list()
  for (o in objectives) for (w in worlds) {
    vals <- vapply(strategies,function(a) val(fund(getf(f,w,a),scale_bp/10000),getv(p,o,a)),numeric(1))
    winners <- is_best(vals)
    for (i in seq_along(strategies)) {
      a <- strategies[i]; z <- getf(f,w,a); m <- fund(z,scale_bp/10000)
      xs[[length(xs)+1L]] <- data.frame(objective=o,world=w,strategy=a,scale_bp=scale_bp,
          opportunity=z$opportunity_bp/10000*scale_bp/10000,
          sustained=unname(m["sustained"]),utility=unname(vals[i]),
          regret=unname(max(vals)-vals[i]),best=unname(winners[i]))
    }
  }
  bindrows(xs)
}

generate <- function(f,p) {
  validate_inputs(f,p)
  masses <- bindrows(lapply(seq_len(nrow(f)),function(i) {
    z <- f[i,]; m <- fund(z)
    data.frame(z,opportunity=z$opportunity_bp/10000,
       rejection_cond=z$rejection_bp/10000,retention_cond=z$retention_bp/10000,
       as.list(m),started=unname(m["early_exit"]+m["sustained"]))
  }))
  scored <- get_scores(f,p)
  zero <- get_scores(f,p,0L)
  score <- function(o,w,a) scored$utility[scored$objective==o & scored$world==w & scored$strategy==a]
  sums <- list(); fronts <- list(); scaling_fronts <- list()
  for (o in objectives) {
    sub <- scored[scored$objective==o,]
    mn <- vapply(strategies,function(a) min(sub$utility[sub$strategy==a]),numeric(1))
    mx <- vapply(strategies,function(a) max(sub$utility[sub$strategy==a]),numeric(1))
    regret_max <- vapply(strategies,function(a) max(sub$regret[sub$strategy==a]),numeric(1))
    sums[[length(sums)+1L]] <- data.frame(objective=o,strategy=strategies,
      worst_utility=unname(mn),best_utility=unname(mx),max_regret=unname(regret_max),
      maximin=is_best(mn),minimax_regret=is_best(-regret_max))
    for (i in 1:(length(strategies)-1L)) for (j in (i+1L):length(strategies)) {
      a <- strategies[i]; b <- strategies[j]
      d1 <- score(o,"W1",a)-score(o,"W1",b)
      d2 <- score(o,"W2",a)-score(o,"W2",b)
      z <- affine_frontier(d1,d2)
      fronts[[length(fronts)+1L]] <- data.frame(objective=o,a=a,b=b,
        diff_W1=d1,diff_W2=d2,slope=z$slope,tie_weight_W1=z$tie_weight,status=z$status)
    }
  }
  # Exact affine break-even scale, separate from the illustrative scale grid.
  for (o in objectives) for (w in worlds) {
    for (i in 1:(length(strategies)-1L)) for (j in (i+1L):length(strategies)) {
      a <- strategies[i]; b <- strategies[j]
      d_full <- score(o,w,a)-score(o,w,b)
      zu <- function(a) zero$utility[zero$objective==o & zero$world==w & zero$strategy==a]
      d_zero <- zu(a)-zu(b)
      z <- affine_frontier(d_full,d_zero)
      scaling_fronts[[length(scaling_fronts)+1L]] <- data.frame(objective=o,world=w,a=a,b=b,
        diff_full=d_full,diff_zero=d_zero,slope=z$slope,tie_scale=z$tie_weight,status=z$status)
    }
  }
  # Isolate q and r changes for F using two specified levels, not estimates
  # of the joint distribution. Both W1/W2 retain the same F opportunity.
  z1 <- getf(f,"W1","F"); z2 <- getf(f,"W2","F")
  gate(z1$opportunity_bp==z2$opportunity_bp, "M01_FACTORIAL_COMMON_P")
  v1 <- fund(getf(f,"W1","V")); v2 <- fund(getf(f,"W2","V"))
  gate(isTRUE(all.equal(v1,v2,tolerance=1e-14)), "M01_FACTORIAL_COMMON_V")
  fact <- list()
  for (wq in worlds) for (wr in worlds) {
    q <- getf(f,wq,"F")$rejection_bp/10000
    r <- getf(f,wr,"F")$retention_bp/10000
    m <- funnel(z1$opportunity_bp/10000,q,r)
    fact[[length(fact)+1L]] <- data.frame(q_level=wq,r_level=wr,
      opportunity=z1$opportunity_bp/10000,rejection_cond=q,retention_cond=r,
      sustained=unname(m["sustained"]),delta_vs_V=unname(m["sustained"]-v1["sustained"]))
  }
  list("funnel.csv"=masses,
       "utility.csv"=scored,
       "decision_summary.csv"=bindrows(sums),
       "world_weight_frontier.csv"=bindrows(fronts),
       "factorial.csv"=bindrows(fact),
       "scale_frontier.csv"=bindrows(scaling_fronts),
       "common_scale.csv"=bindrows(lapply(scales_bp,function(s)get_scores(f,p,s))))
}
