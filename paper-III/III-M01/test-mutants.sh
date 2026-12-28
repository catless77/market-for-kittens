#!/bin/sh
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp verify.R "$tmp/"
cp -R data "$tmp/"
# Each replacement occurs exactly once or the harness fails. The mutation
# must be rejected by the same independently specified verification.
run_mutant() {
  name=$1
  before=$2
  after=$3
  BEFORE="$before" AFTER="$after" Rscript -e '
    x <- readLines("model.R")
    b <- Sys.getenv("BEFORE"); a <- Sys.getenv("AFTER")
    hit <- grep(b,x,fixed=TRUE)
    stopifnot(length(hit)==1)
    x[hit] <- sub(b,a,x[hit],fixed=TRUE)
    writeLines(x, file.path(commandArgs(TRUE)[1],"model.R"))
  ' "$tmp"
  if (cd "$tmp" && Rscript verify.R > "$name.log" 2>&1); then
    echo "FAIL mutant survived: $name" >&2
    exit 1
  fi
  # The oracle must execute and reject a result, not fail to parse/load.
  grep -Eq 'isTRUE\(all.equal|all\(is.na|p\$breach|is not TRUE' "$tmp/$name.log" || {
    echo "FAIL unrelated rejection: $name" >&2
    cat "$tmp/$name.log" >&2
    exit 1
  }
  printf 'PASS rejected: %s\n' "$name"
}
run_mutant count_upper 'upper = N-b' 'upper = N'
run_mutant ratio_direction 'g_num*num >= g_den*den' 'g_num*num <= g_den*den'
run_mutant refundable_fee 'd+p*alpha*w-(1-p)*r' 'd+p*alpha*w+(1-p)*r'
run_mutant settlement_sign 'B+(p0-p1)*L-refund' 'B+(p1-p0)*L-refund'
run_mutant reserve_equality 'late_before))<reserve)' 'late_before))<=reserve)'
run_mutant mix_worst_world 'function(z) min(v$ever+z*dj)' 'function(z) max(v$ever+z*dj)'
