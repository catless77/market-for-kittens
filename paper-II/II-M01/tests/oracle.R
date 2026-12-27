# Independent reference: does NOT source or invoke R/model.R or R/scenarios.R.
# Canonical inputs are frozen literals, independent from config/*.csv.
# Integer enumeration uses an artificial 100 x 100 x 100 lattice, NOT market data.
die <- function(code,detail="") stop(paste0(code,": ",detail),call.=FALSE)
must <- function(ok,code,detail="") if(!isTRUE(ok)) die(code,detail)
tol <- 1e-10
ref_f <- data.frame(world=rep(c("W1","W2"),each=3),strategy=rep(c("P","V","F"),2),
  opportunity_bp=c(1500L,2400L,3000L,1500L,2400L,3000L),
  rejection_bp=c(500L,500L,500L,500L,500L,2500L),
  retention_bp=c(8500L,9000L,9000L,8500L,9000L,7000L))
ref_p <- data.frame(objective=rep(c("sustain_only","constructed_net"),each=3),
  strategy=rep(c("P","V","F"),2),
  cost_milli=c(0L,0L,0L,10L,70L,20L),
  skill_milli=c(0L,0L,0L,0L,60L,0L),none_milli=rep(0L,6),
  rejected_milli=c(0L,0L,0L,0L,0L,-150L),
  early_exit_milli=c(0L,0L,0L,100L,100L,-150L),sustained_milli=rep(1000L,6))
br <- c("none","rejected","early_exit","sustained")
axes <- list(
  entry=rep(1:100,each=10000),
  screen=rep(rep(1:100,each=100),times=100),
  retain=rep(1:100,times=10000))
count_paths <- function(pb,qb,rb) {
  must(all(c(pb,qb,rb)%%100==0),"M01_ORACLE_LATTICE")
  terminal <- rep(1L,length(axes$entry))
  enter <- axes$entry <= pb/100
  reject <- axes$screen <= qb/100
  retain <- axes$retain <= rb/100
  terminal[enter & reject] <- 2L
  terminal[enter & !reject & !retain] <- 3L
  terminal[enter & !reject & retain] <- 4L
  setNames(tabulate(terminal,nbins=4),br)
}
append_rows <- function(x) {d<-do.call(rbind,x); rownames(d)<-NULL;d}
find_row <- function(df,k,v) {
  mask <- rep(TRUE,nrow(df))
  for(i in seq_along(k)) mask <- mask & df[[k[i]]]==v[i]
  must(sum(mask)==1,"M01_ORACLE_KEY",paste(v,collapse=":"))
  df[mask,,drop=FALSE]
}
# Independent endpoint sign classification for a line segment.
ref_cross <- function(a1,a2) {
  w <- NA_real_; state <- "NO_TIE"
  if(abs(a1)<=1e-12 && abs(a2)<=1e-12) state <- "ALL_TIE"
  else if(abs(a1)<=1e-12) {w<-1;state<-"BOUNDARY_TIE"}
  else if(abs(a2)<=1e-12) {w<-0;state<-"BOUNDARY_TIE"}
  else if(sign(a1)!=sign(a2)) {w<-abs(a2)/(abs(a1)+abs(a2));state<-"INTERIOR_TIE"}
  list(w=w,status=state)
}
ref_build <- function() {
  f <- append_rows(lapply(seq_len(nrow(ref_f)),function(i) {
    z <- ref_f[i,]
    m <- count_paths(z$opportunity_bp,z$rejection_bp,z$retention_bp)/1e6
    data.frame(z,opportunity=z$opportunity_bp/10000,
       rejection_cond=z$rejection_bp/10000,retention_cond=z$retention_bp/10000,
       as.list(m),started=unname(1-m["none"]-m["rejected"]))
  }))
  worlds <- c("W1","W2"); acts <- c("P","V","F"); obs <- c("sustain_only","constructed_net")
  uv <- expand.grid(strategy=acts,world=worlds,objective=obs,
       scale_bp=c(0L,2500L,5000L,7500L,10000L),stringsAsFactors=FALSE)
  uv <- uv[,c("objective","world","strategy","scale_bp")]
  uv$opportunity <- NA_real_; uv$sustained <- NA_real_; uv$utility <- NA_real_
  for(i in seq_len(nrow(uv))) {
    z <- uv[i,]
    m <- find_row(f,c("world","strategy"),c(z$world,z$strategy))
    pay <- find_row(ref_p,c("objective","strategy"),c(z$objective,z$strategy))
    # Independent use of the baseline distribution plus extra no-opportunity
    # mass; scale changes event probabilities, not fixed costs or capital.
    s <- z$scale_bp/10000
    pv <- as.numeric(pay[1,5:8])/1000
    dist <- as.numeric(m[1,br])
    base <- as.numeric(crossprod(dist,pv))
    uv$opportunity[i] <- (1-m$none)*s
    uv$sustained[i] <- m$sustained*s
    uv$utility[i] <- s*base+(1-s)*pv[1]+(pay$skill_milli-pay$cost_milli)/1000
  }
  g <- ave(uv$utility,uv$objective,uv$world,uv$scale_bp,FUN=max)
  uv$regret <- g-uv$utility
  uv$best <- abs(uv$regret)<=1e-12
  b <- uv[uv$scale_bp==10000,]; rownames(b)<-NULL
  sums <- list(); fronts <- list()
  for(o in obs) {
    dm <- matrix(NA_real_,nrow=3,ncol=2,dimnames=list(acts,worlds))
    for(a in acts) for(w in worlds) dm[a,w] <- find_row(b,c("objective","world","strategy"),c(o,w,a))$utility
    lows <- pmin(dm[,1],dm[,2]); highs <- pmax(dm[,1],dm[,2])
    regret <- pmax(max(dm[,1])-dm[,1],max(dm[,2])-dm[,2])
    sums[[length(sums)+1L]] <- data.frame(objective=o,strategy=acts,
      worst_utility=unname(lows),best_utility=unname(highs),max_regret=unname(regret),
      maximin=unname(abs(max(lows)-lows)<=1e-12),minimax_regret=unname(abs(min(regret)-regret)<=1e-12))
    for(pair in combn(acts,2,simplify=FALSE)) {
      d <- unname(dm[pair[1],]-dm[pair[2],])
      # Independent classification via endpoint signs; only canonical scenario
      # roots need be verified here, including explicit NA for no crossing.
      a1 <- d[1]; a2 <- d[2]; w <- NA_real_; state <- "NO_TIE"
      if(abs(a1)<=1e-12 && abs(a2)<=1e-12) state <- "ALL_TIE"
      else if(abs(a1)<=1e-12) {w<-1;state<-"BOUNDARY_TIE"}
      else if(abs(a2)<=1e-12) {w<-0;state<-"BOUNDARY_TIE"}
      else if(sign(a1)!=sign(a2)) {w<-abs(a2)/(abs(a1)+abs(a2));state<-"INTERIOR_TIE"}
      fronts[[length(fronts)+1L]] <- data.frame(objective=o,a=pair[1],b=pair[2],
        diff_W1=a1,diff_W2=a2,slope=a1-a2,tie_weight_W1=w,status=state)
    }
  }
  sf <- list()
  for(o in obs) for(w in worlds) for(pair in combn(acts,2,simplify=FALSE)) {
    a <- pair[1]; b1 <- pair[2]
    points <- vapply(c(10000L,0L),function(s) {
      pick <- function(a) find_row(uv,c("objective","world","strategy","scale_bp"),c(o,w,a,s))$utility
      pick(a)-pick(b1)
    },numeric(1))
    cross <- ref_cross(points[1],points[2])
    sf[[length(sf)+1L]] <- data.frame(objective=o,world=w,a=a,b=b1,diff_full=points[1],diff_zero=points[2],
      slope=points[1]-points[2],tie_scale=cross$w,status=cross$status)
  }
  x <- list()
  for(q1 in 1:2) for(r1 in 1:2) {
    qb <- c(500,2500)[q1]; rb <- c(9000,7000)[r1]
    m <- count_paths(3000,qb,rb)
    y <- unname(m["sustained"])/1e6
    v <- find_row(f,c("world","strategy"),c("W1","V"))$sustained
    x[[length(x)+1L]] <- data.frame(q_level=worlds[q1],r_level=worlds[r1],
      opportunity=.3,rejection_cond=qb/10000,retention_cond=rb/10000,
      sustained=y,delta_vs_V=y-v)
  }
  list("funnel.csv"=f,"utility.csv"=b,"decision_summary.csv"=append_rows(sums),
       "world_weight_frontier.csv"=append_rows(fronts),"factorial.csv"=append_rows(x),
       "scale_frontier.csv"=append_rows(sf),"common_scale.csv"=uv)
}
read_data <- function(path) {
  must(file.exists(path),"M01_VERIFY_MISSING",path)
  read.csv(path,stringsAsFactors=FALSE,check.names=FALSE,na.strings="NA")
}
make_key <- function(d,ks) do.call(paste,c(lapply(d[ks],as.character),sep="|"))
match_table <- function(got,expect,ks,tag) {
  must(identical(names(got),names(expect)),paste0(tag,"_SCHEMA"))
  ka<-make_key(got,ks); ke<-make_key(expect,ks)
  must(length(ka)==length(ke) && !anyDuplicated(ka) && !anyNA(got[ks]) &&
       setequal(ka,ke),paste0(tag,"_KEYS"))
  got<-got[match(ke,ka),,drop=FALSE]
  for(n in names(expect)) {
    e<-expect[[n]]; g<-got[[n]]; code<-paste0(tag,"_",n)
    must(identical(is.na(e),is.na(g)),code,"NA role")
    keep <- !is.na(e)
    if(is.numeric(e)) {
      must(is.numeric(g) && all(is.finite(g[keep])) &&
           all(abs(g[keep]-e[keep])<=tol),code,"numeric values")
    } else must(identical(g[keep],e[keep]),code,"non-numeric values")
  }
  nrow(expect)*ncol(expect)
}
verify_config <- function(config="config") {
  a <- match_table(read_data(file.path(config,"funnel.csv")),ref_f,c("world","strategy"),"M01_CONFIG_FUNNEL")
  b <- match_table(read_data(file.path(config,"payoffs.csv")),ref_p,c("objective","strategy"),"M01_CONFIG_PAYOFF")
  a+b
}
verify_artifacts <- function(out,expected) {
  must(setequal(list.files(out,all.files=TRUE,no..=TRUE),names(expected))&&dir.exists(out),
       "M01_VERIFY_INVENTORY")
  ks <- list("funnel.csv"=c("world","strategy"),
       "utility.csv"=c("objective","world","strategy","scale_bp"),
       "decision_summary.csv"=c("objective","strategy"),
       "world_weight_frontier.csv"=c("objective","a","b"),
       "factorial.csv"=c("q_level","r_level"),
       "scale_frontier.csv"=c("objective","world","a","b"),
       "common_scale.csv"=c("objective","world","strategy","scale_bp"))
  tags <- c("FUNNEL","UTILITY","DECISION","FRONTIER","FACTORIAL","SCALE_FRONTIER","SCALE")
  counts <- vapply(seq_along(expected),function(i) {
    n <- names(expected)[i]
    match_table(read_data(file.path(out,n)),expected[[i]],ks[[n]],paste0("M01_VERIFY_",tags[i]))
  },numeric(1))
  setNames(counts,names(expected))
}
