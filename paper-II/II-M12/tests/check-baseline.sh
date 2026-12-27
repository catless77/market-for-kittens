#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
# Every included predecessor file must match its original M11 manifest.
# The predecessor baseline remains in the relative path expected by M11.
manifest=baseline/m11/SHA256SUMS
count=0
while IFS= read -r p; do
  if [[ "$p" == "$manifest" ]]; then continue; fi
  if [[ "$p" == baseline/m11/* ]]; then rel="${p#baseline/m11/}"; else rel="$p"; fi
  expected=$(awk -v path="$rel" '$2==path{print $1}' "$manifest")
  actual=$(shasum -a 256 "$p" | cut -d' ' -f1)
  [[ -n "$expected" && "$expected" == "$actual" ]] || { echo "M12_BASELINE_CORRESPONDENCE_FAIL $p" >&2; exit 1; }
  count=$((count+1))
done < <(find baseline -type f | LC_ALL=C sort)
bash baseline/m11/tests/check-baseline.sh
echo "II-M12 M11 manifest correspondence: $count included files PASS"
shasum -a 256 -c config/DESIGN-SHA256
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
Rscript config/build-design.R "$tmp"
cmp config/design.csv "$tmp"
echo "II-M12 declared design reproduction PASS"
