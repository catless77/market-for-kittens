#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
manifest=baseline/m14/SHA256SUMS
count=0
while IFS= read -r p; do
  if [[ "$p" == "$manifest" ]]; then continue; fi
  if [[ "$p" == baseline/m14/* ]]; then rel="${p#baseline/m14/}"; else rel="$p"; fi
  expected=$(awk -v path="$rel" '$2==path{print $1}' "$manifest")
  actual=$(shasum -a 256 "$p" | cut -d' ' -f1)
  [[ -n "$expected" && "$expected" == "$actual" ]] || { echo "M15_BASELINE_FAIL $p" >&2; exit 1; }
  count=$((count+1))
done < <(find baseline -type f | LC_ALL=C sort)
for p in config/{contexts.csv,parameters.csv,build-design.R,DESIGN-SHA256,caps.csv,floors.csv,weights.csv,build-frontier.R,FRONTIER-SHA256}; do
  expected=$(awk -v path="$p" '$2==path{print $1}' "$manifest");actual=$(shasum -a 256 "$p" | cut -d' ' -f1)
  [[ -n "$expected" && "$expected" == "$actual" ]] || exit 1
done
echo "II-M15 M14 manifest correspondence: $count baseline files + 9 inherited design files PASS"
shasum -a 256 -c config/TIMING-SHA256
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
Rscript config/build-timing.R "$tmp"
for n in timing paths; do cmp "config/$n.csv" "$tmp/$n.csv"; done
echo "II-M15 declared timing design reproduction PASS"
