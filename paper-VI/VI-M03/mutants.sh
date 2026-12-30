#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
here=$(cd -P -- "$(dirname -- "$0")"&&pwd);roster="$1";out="$2"
mkdir -p "$out"
# Deterministic fixture membership by parameter values, chosen before mutant tests.
ruby - "$roster" >"$out/cells.tsv" <<'RUBY'
f=File.open(ARGV[0]);head=f.gets;h=head.chomp.split("\t");a=f.map{|l|[l,h.zip(l.chomp.split("\t")).to_h]}
rules=[
 ->(r){r['bank']=='main'&&r['tech']=='off'&&r['reach']=='open'&&r['seed']=='zero'},
 ->(r){r['bank']=='main'&&r['tech']=='volume'&&r['negative']=='1/2'&&r['reach']=='open'&&r['seed']=='zero'&&r['regime']=='fixed'},
 ->(r){r['bank']=='main'&&r['tech']=='ready_gain'&&r['reach']=='12'&&r['seed']=='j4'&&r['regime']=='additional'},
 ->(r){r['bank']=='paid'&&r['tech']=='quality'&&r['negative']=='1/2'&&r['regime']=='fixed'}]
chosen=rules.map{|z|a.find{|l,r|z.call(r)}||raise('missing witness')}
print head;chosen.sort_by{|l,r|r['cell']}.each{|l,r|print l}
RUBY
ruby "$here/engine.rb" "$out/cells.tsv" "$out/baseline"
ruby "$here/oracle.rb" "$out/cells.tsv" "$out/baseline" subset
for m in ignore_negative uncounted_cancel no_crowdout omit_cap omit_paid_cost raw_lead_generation unbounded_reach recycle_requests bad_br; do
 ruby "$here/engine.rb" "$out/cells.tsv" "$out/$m" "$m" >"$out/$m.log"
 set +e
 ruby "$here/oracle.rb" "$out/cells.tsv" "$out/$m" subset >"$out/$m.oracle.log" 2>&1
 rc=$?
 set -e
 [[ "$rc" == 1 ]] && grep -q '^MISMATCH ' "$out/$m.oracle.log" || { cat "$out/$m.oracle.log";echo "MUTANT_NOT_KILLED $m";exit 1; }
 echo "KILLED $m: $(grep -m1 '^MISMATCH ' "$out/$m.oracle.log" | cut -c1-350)"
done
echo 'MUTANTS_PASS 9/9 completed executable defects rejected by exact mismatch'
