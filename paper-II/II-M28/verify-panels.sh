#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
dest="${1:-expected}"
logs=$(mktemp -d /tmp/kittens-II-M28-ref.XXXXXX)
trap 'rm -rf "$logs"' EXIT
panels=(prefix3 base4 hold5 rebound5 hold5_duration rebound5_duration)
# Batch in pairs to bound reference-bank memory.
for ((i=0;i<6;i+=2)); do
  pids=()
  for ((j=i;j<i+2;j++)); do
    panel="${panels[$j]}"
    Rscript verify.R "$dest" "$panel" >"$logs/$panel.log" 2>&1 &
    pids+=("$!")
  done
  failed=0
  for ((j=0;j<2;j++)); do
    if ! wait "${pids[$j]}"; then failed=1; fi
    cat "$logs/${panels[$((i+j))]}.log"
  done
  test "$failed" = 0
done
Rscript verify-report.R "$dest"
