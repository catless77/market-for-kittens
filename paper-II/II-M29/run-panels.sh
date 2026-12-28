#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
dest="${1:-expected}"
shards=$(mktemp -d /tmp/kittens-II-M29-shards.XXXXXX)
trap 'rm -rf "$shards"' EXIT
panels=(prefix3 base4 hold5 rebound5 hold5_duration rebound5_duration)
pids=()
for panel in "${panels[@]}"; do
  Rscript run.R "$shards/$panel" "$panel" >"$shards/$panel.log" 2>&1 &
  pids+=("$!")
done
failed=0
for i in "${!pids[@]}"; do
  if ! wait "${pids[$i]}"; then failed=1; fi
  cat "$shards/${panels[$i]}.log"
done
test "$failed" = 0
Rscript merge.R "$dest" "$shards"
