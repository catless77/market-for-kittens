#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
check() {
  local actual="$1" old="$2" h want
  h="$(shasum -a 256 "$actual" | awk '{print $1}')"
  want="$(awk -v path="$old" '$2==path {print $1}' baseline/m09-SHA256SUMS)"
  [[ "$h" == "$want" ]] || { echo "M09 source correspondence mismatch: $actual vs $old" >&2; exit 1; }
  printf 'M09 frozen correspondence: %s : OK\n' "$actual"
}
check R/design-m09.R R/design.R
check R/queue-m09.R R/queue.R
check tests/oracle-m09.R tests/oracle.R
for n in actions markets payoff populations regimes retention screen types; do check "config/$n.csv" "config/$n.csv"; done
for n in equilibria planner summary; do check "baseline/m09-$n.csv" "expected/$n.csv"; done
check baseline/m09-MODEL.md MODEL.md
check baseline/m09-RESEARCH-NOTE.md RESEARCH-NOTE.md
