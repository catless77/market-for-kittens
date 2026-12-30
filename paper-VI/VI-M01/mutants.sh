#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
here=$(cd -P -- "$(dirname -- "$0")" && pwd)
engine="$1"; roster="$2"; work="$3"
mkdir -p "$work"
for m in referralDouble rawLeadReferral missingCap revenueUnconverted qualityConversion missingCrowdout noDiscount reverseBR wrongRationing; do
  dir="$work/$m"; mkdir -p "$dir"
  "$engine" "$roster" "$dir" "$m" > "$dir/native.log"
  set +e
  ruby "$here/oracle.rb" "$roster" "$dir" >"$dir/oracle.log" 2>&1
  rc=$?
  set -e
  [[ "$rc" == 1 ]] || { cat "$dir/oracle.log" >&2; echo "FAIL mutant $m oracle rc=$rc" >&2; exit 1; }
  grep -m1 '^MISMATCH ' "$dir/oracle.log" >/dev/null || { cat "$dir/oracle.log" >&2; echo "FAIL mutant $m not killed by exact behavioral witness" >&2; exit 1; }
  printf 'KILLED %s: %s\n' "$m" "$(grep -m1 '^MISMATCH ' "$dir/oracle.log")"
done
echo 'MUTANTS_PASS 9/9 real engine mutations; all native runs completed; oracle mismatch required (not crash)'
