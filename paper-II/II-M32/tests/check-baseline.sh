#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
manifest=baseline/m31/SHA256SUMS
count=0
while IFS= read -r p; do
  [[ "$p" == "$manifest" ]] && continue
  if [[ "$p" == baseline/m31/* ]]; then rel="${p#baseline/m31/}"; else rel="$p"; fi
  expected=$(awk -v path="$rel" '$2==path{print $1}' "$manifest")
  actual=$(shasum -a 256 "$p" | cut -d' ' -f1)
  [[ -n "$expected" && "$expected" == "$actual" ]] || { echo "M32_BASELINE_FAIL $p" >&2; exit 1; }
  count=$((count+1))
done < <(find baseline -type f | LC_ALL=C sort)
for p in config/*; do
  expected=$(awk -v path="$p" '$2==path{print $1}' "$manifest")
  actual=$(shasum -a 256 "$p" | cut -d' ' -f1)
  [[ -n "$expected" && "$expected" == "$actual" ]] || { echo "M32_CONFIG_FAIL $p" >&2; exit 1; }
done
cmp R/graph23.R baseline/m23/R/graph23.R
expected=$(awk '$2=="R/graph26.R"{print $1}' "$manifest"); [[ "$(shasum -a 256 R/graph26.R | cut -d' ' -f1)" == "$expected" ]]
for p in R/graph27.R R/lp27.R; do expected=$(awk -v path="$p" '$2==path{print $1}' "$manifest"); [[ "$(shasum -a 256 "$p" | cut -d' ' -f1)" == "$expected" ]]; done
shasum -a 256 -c config/EQUILIBRIUM-SHA256
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
Rscript config/build-equilibrium.R "$tmp"
for n in equilibrium equilibrium-contexts selectors; do cmp "config/$n.csv" "$tmp/$n.csv"; done
echo "II-M32 M31 manifest correspondence: $count baseline files + all inherited configs; declared equilibrium design reproduced"
