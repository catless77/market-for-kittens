#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
root="$(cd -- "$(dirname -- "$0")" && pwd -P)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
cp "$root/"{model.R,run.R,verify.R} .
cp -R "$root/evidence" "$root/data" "$root/generated" .
cp model.R original.R
# Mutate one seam at a time; each mutant must be rejected by the same oracle.
while IFS='~' read -r name before after; do
  cp original.R model.R
  python3 - "$before" "$after" <<'PY'
import sys
from pathlib import Path
p=Path("model.R")
s=p.read_text()
old,new=sys.argv[1:]
assert s.count(old)==1,(old,s.count(old))
p.write_text(s.replace(old,new,1))
PY
  if Rscript verify.R > "$name.log" 2>&1; then
    echo "FAIL survived mutant: $name" >&2
    exit 1
  fi
  # The mutation must be a semantic failure, not a syntax/load failure.
  if ! grep -Eq 'is not TRUE|is not true' "$name.log"; then
    cat "$name.log" >&2
    echo "FAIL mutant did not reach a semantic assertion: $name" >&2
    exit 1
  fi
  echo "PASS rejected: $name"
done <<'MUTANTS'
unknown_group_mask~1L,2L,3L,4L,8L,12L,5L,10L,15L~1L,2L,3L,4L,8L,12L,5L,10L,3L
hall_capacity~viable & (B>=demand)~viable & (B>demand)
omit_cap~x[3,3]+cap~x[3,3]+cap+1
gap_sign~ll <- low*N-r*g~ll <- low*N+r*g
empty_group~if(any(g[good]==0|g[good]==N))~if(FALSE)
strict_margin~all(20*ll>dd)~all(20*ll>=dd)
funnel_denominator~lnum<-v1*s0_lo-v0*s1_hi~lnum<-v1*s0_hi-v0*s1_hi
MUTANTS
