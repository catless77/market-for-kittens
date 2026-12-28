#!/bin/sh
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp verify.R "$tmp/"
cp -R data evidence "$tmp/"
mutate() {
  name=$1; before=$2; after=$3
  BEFORE="$before" AFTER="$after" Rscript -e '
    x<-readLines("model.R")
    b<-Sys.getenv("BEFORE");a<-Sys.getenv("AFTER")
    hit<-grep(b,x,fixed=TRUE);stopifnot(length(hit)==1)
    x[hit]<-sub(b,a,x[hit],fixed=TRUE)
    writeLines(x,file.path(commandArgs(TRUE)[1],"model.R"))
  ' "$tmp"
  if (cd "$tmp" && Rscript verify.R > "$name.log" 2>&1); then
    echo "FAIL mutant survived: $name" >&2;exit 1
  fi
  grep -Eq 'is not TRUE|isTRUE\(all.equal' "$tmp/$name.log" || { cat "$tmp/$name.log" >&2;exit 1; }
  printf 'PASS rejected: %s\n' "$name"
}
mutate missing_upper 'p1<-x[1,1]+x[1,3]+u+k' 'p1<-x[1,1]+u+k'
mutate missing_lower 'q0<-x[2,1]+x[2,3]+u+w-k' 'q0<-x[2,1]+u+w-k'
mutate lower_strict 'all(20*lo_num>lo_den)' 'all(20*lo_num>=lo_den)'
mutate upper_margin 'all(20*hi_num<=hi_den)' 'all(20*hi_num<hi_den)'
mutate incomplete_scope 'if(r$coverage=="complete_audited_frame")ans$classification' 'if(TRUE)ans$classification'
mutate maturity 'dates[3]-dates[2]>=if(r$question=="H1")210 else 30' 'dates[3]-dates[2]>=0'
