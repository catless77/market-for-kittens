#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
# Every included predecessor file matches M12's original manifest. The
# earlier baseline tree is retained at the relative paths M12 expects.
manifest=baseline/m12/SHA256SUMS
count=0
while IFS= read -r p; do
  if [[ "$p" == "$manifest" ]]; then continue; fi
  if [[ "$p" == baseline/m12/* ]]; then rel="${p#baseline/m12/}"; else rel="$p"; fi
  expected=$(awk -v path="$rel" '$2==path{print $1}' "$manifest")
  actual=$(shasum -a 256 "$p" | cut -d' ' -f1)
  [[ -n "$expected" && "$expected" == "$actual" ]] || { echo "M13_BASELINE_CORRESPONDENCE_FAIL $p" >&2; exit 1; }
  count=$((count+1))
done < <(find baseline -type f | LC_ALL=C sort)
echo "II-M13 M12 manifest correspondence: $count included files PASS"
shasum -a 256 -c config/DESIGN-SHA256
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
Rscript config/build-design.R "$tmp"
cmp config/contexts.csv "$tmp/contexts.csv"
cmp config/parameters.csv "$tmp/parameters.csv"
echo "II-M13 declared design reproduction PASS"
