#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
manifest=baseline/m13/SHA256SUMS
count=0
while IFS= read -r p; do
  if [[ "$p" == "$manifest" ]]; then continue; fi
  if [[ "$p" == baseline/m13/* ]]; then rel="${p#baseline/m13/}"; else rel="$p"; fi
  expected=$(awk -v path="$rel" '$2==path{print $1}' "$manifest")
  actual=$(shasum -a 256 "$p" | cut -d' ' -f1)
  [[ -n "$expected" && "$expected" == "$actual" ]] || { echo "M14_BASELINE_CORRESPONDENCE_FAIL $p" >&2; exit 1; }
  count=$((count+1))
done < <(find baseline -type f | LC_ALL=C sort)
for p in config/contexts.csv config/parameters.csv config/build-design.R config/DESIGN-SHA256; do
  expected=$(awk -v path="$p" '$2==path{print $1}' "$manifest")
  actual=$(shasum -a 256 "$p" | cut -d' ' -f1)
  [[ -n "$expected" && "$expected" == "$actual" ]] || exit 1
done
echo "II-M14 M13 manifest correspondence: $count baseline files + 4 inherited design files PASS"
shasum -a 256 -c config/FRONTIER-SHA256
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
Rscript config/build-frontier.R "$tmp"
for n in caps floors weights; do cmp "config/$n.csv" "$tmp/$n.csv"; done
Rscript config/build-design.R "$tmp"
cmp config/contexts.csv "$tmp/contexts.csv"
cmp config/parameters.csv "$tmp/parameters.csv"
echo "II-M14 declared design reproduction PASS"
