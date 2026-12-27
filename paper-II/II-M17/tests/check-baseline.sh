#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
manifest=baseline/m16/SHA256SUMS
count=0
while IFS= read -r p; do
  if [[ "$p" == "$manifest" ]]; then continue; fi
  if [[ "$p" == baseline/m16/* ]]; then rel="${p#baseline/m16/}"; else rel="$p"; fi
  expected=$(awk -v path="$rel" '$2==path{print $1}' "$manifest")
  actual=$(shasum -a 256 "$p" | cut -d' ' -f1)
  [[ -n "$expected" && "$expected" == "$actual" ]] || { echo "M17_BASELINE_FAIL $p" >&2; exit 1; }
  count=$((count+1))
done < <(find baseline -type f | LC_ALL=C sort)
for p in config/*; do
  case "$p" in config/build-equilibrium.R|config/equilibrium.csv|config/equilibrium-contexts.csv|config/selectors.csv|config/EQUILIBRIUM-SHA256) continue;; esac
  expected=$(awk -v path="$p" '$2==path{print $1}' "$manifest")
  actual=$(shasum -a 256 "$p" | cut -d' ' -f1)
  [[ -n "$expected" && "$expected" == "$actual" ]] || { echo "M17_CONFIG_FAIL $p" >&2; exit 1; }
done
shasum -a 256 -c config/EQUILIBRIUM-SHA256
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
Rscript config/build-equilibrium.R "$tmp"
for n in equilibrium equilibrium-contexts selectors; do cmp "config/$n.csv" "$tmp/$n.csv"; done
echo "II-M17 M16 manifest correspondence: $count baseline files + all inherited configs; declared equilibrium design reproduced"
