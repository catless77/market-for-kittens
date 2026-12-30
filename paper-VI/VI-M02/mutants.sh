#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
here=$(cd -P -- "$(dirname -- "$0")"&&pwd)
roster="$1";out="$2"
mkdir -p "$out"
awk -F '\t' 'NR==1||$1=="0001"||$1=="0013"||$1=="0027"||$1=="0385"' "$roster" > "$out/cells.tsv"
ruby "$here/engine.rb" "$out/cells.tsv" "$out/baseline"
ruby "$here/oracle.rb" "$out/cells.tsv" "$out/baseline" subset
for m in omit_cap wrong_rival quality_revenue fee_omitted bad_br unsafe_bound; do
 ruby "$here/engine.rb" "$out/cells.tsv" "$out/$m" "$m" >"$out/$m.log"
 set +e
 ruby "$here/oracle.rb" "$out/cells.tsv" "$out/$m" subset >"$out/$m.oracle.log" 2>&1
 rc=$?
 set -e
 [[ "$rc" == 1 ]] && grep -q '^MISMATCH ' "$out/$m.oracle.log" || { cat "$out/$m.oracle.log";echo "MUTANT_NOT_KILLED $m";exit 1; }
 echo "KILLED $m: $(grep -m1 '^MISMATCH ' "$out/$m.oracle.log" | cut -c1-350)"
done
echo 'MUTANTS_PASS 6/6 completed defect executions; exact witness mismatch required'
