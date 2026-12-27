#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
cd baseline
shasum -a 256 -c INPUT-SHA256SUMS
match_hash() {
  local actual expected
  actual=$(shasum -a 256 "$1" | cut -d' ' -f1)
  expected=$(awk -v path="$3" '$2==path{print $1}' "$2")
  [[ "$actual" == "$expected" ]] || { echo "BASELINE_CORRESPONDENCE_FAIL $1 $3" >&2; exit 1; }
}
match_hash m08-MODEL.md m08-SHA256SUMS MODEL.md
match_hash m08-m06-core.R m08-SHA256SUMS baseline/m06-core.R
for f in MODEL.md RESEARCH-NOTE.md; do match_hash "m10-$f" m10-SHA256SUMS "$f"; done
for f in design-m09.R queue-m09.R design.R frontier.R; do match_hash "m10-$f" m10-SHA256SUMS "R/$f"; done
match_hash m10-oracle-m09.R m10-SHA256SUMS tests/oracle-m09.R
for f in equilibria.csv profiles.csv samples.csv scenarios.csv; do match_hash "m10-$f" m10-SHA256SUMS "expected/$f"; done
for f in m10-config/*.csv; do match_hash "$f" m10-SHA256SUMS "config/${f##*/}"; done
echo "II-M11 baseline: frozen source/manifest correspondence PASS"
