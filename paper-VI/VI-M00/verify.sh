#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
cd -P -- "$(dirname -- "$0")"
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
for command in shasum awk jq sort find wc; do command -v "$command" >/dev/null || fail "Required command missing: $command"; done
files=(README.md RESEARCH-PROTOCOL.md sources.tsv hypotheses.tsv m01-design.json PREDECESSORS.sha256 verify.sh SHA256SUMS)
expected_hash_files=$(printf '%s\n' "${files[@]}" | grep -vx 'SHA256SUMS' | sort)
[[ $(find . -mindepth 1 -maxdepth 1 -print | wc -l | tr -d '[:space:]') == ${#files[@]} ]] || fail 'Inventory count'
for f in "${files[@]}"; do [[ -f "$f" && ! -L "$f" ]] || fail "Missing regular file $f"; done
# Do not follow manifest paths until exact membership is proven.
awk 'NF!=2 || length($1)!=64 || $1 !~ /^[0-9a-f]+$/ {exit 1}' SHA256SUMS || fail 'Manifest format'
[[ $(awk '{print $2}' SHA256SUMS | sort) == "$expected_hash_files" ]] || fail 'Manifest membership'
shasum -a 256 -c SHA256SUMS
awk -F '\t' '
NR==1 {if ($0!="id\tkind\taccess_date\tdate_or_version\ttitle\turl\tlocator\tadmissible_observation\tnot_identified") exit 1; next}
NF!=9 || seen[$1]++ || $3!="2026-12-30" || $6 !~ /^https:\/\// {exit 1}
{for (i=1;i<=9;i++) if (length($i)==0) exit 1}
$1~/^P0[1-6]$/ {if($2!="PLATFORM_SELF_REPORT" && $2!="PUBLIC_POLICY") exit 1; p++; next}
$1~/^L(0[1-9]|1[0-2])$/ {if($2!="PUBLISHED_RESEARCH" && $2!="WORKING_PAPER") exit 1; l++; next}
{exit 1}
END {if(p!=6||l!=12||NR!=19) exit 1}
' sources.tsv || fail 'Source inventory/schema or evidence classification'
printf 'PASS: 6 platform sources; 12 literature entries; no empirical calibration class\n'
awk -F '\t' '
NR==1 {if($0!="id\tmilestone\tcomparison\tdirectional_hypothesis\tadverse_or_null_result\tprimary_report") exit 1; next}
NF!=6 || $1!=("H" NR-1) {exit 1}
{for(i=1;i<=6;i++) if(length($i)==0) exit 1}
END {if(NR!=8) exit 1}
' hypotheses.tsv || fail 'Hypothesis roster/schema'
printf 'PASS: H1–H7 each includes adverse/null result and outputs\n'
jq -e '
.id == "VI-M01-DESIGN-v0.1" and .disposition == "PROSPECTIVE_SYNTHETIC_ONLY" and
.periods == 2 and .players == ["i","j"] and .actions == ["P","M"] and
.profiles == [["P","P"],["P","M"],["M","P"],["M","M"]] and
(.grid | keys == ["capacity_PM","demand_regime","discount","fixed_cost_M_per_period","generic_conversion_PM","generic_demand_period1","period2_base_demand_ratio","quality_PM","quality_signal_strength","referral_requests_per_enrollee_PM","visibility_weight_M"]) and
(.grid | all(.[]; type=="array" and length>0 and (length==(unique|length)))) and
(.grid.quality_PM==[["3/4","1/4"],["1/2","1/2"],["1/4","3/4"]]) and
(.grid.demand_regime==["FIXED_TOTAL","ADDITIONAL_REFERRAL"]) and
(.grid.quality_signal_strength==[0,1,4]) and
(.grid.referral_requests_per_enrollee_PM==[["0","0"],["1/2","1/2"],["1","1/4"],["1/4","1"]]) and
(.grid | [ .[]|length ] | reduce .[] as $n (1; .*$n))==46656 and
(.required_outputs|length)==10 and (.challenge_cases|length)==11
' m01-design.json >/dev/null || fail 'M01 design structure/roster'
printf 'PASS: 46,656 Cartesian cells × 4 profiles = 186,624 prospective evaluations; no evaluation run\n'
awk 'NF!=2 || length($1)!=64 || $1!~/^[0-9a-f]+$/ {exit 1}
$2=="2r-research-M20-paper/public-package/sources.csv"{p++}
$2=="paper-III/III-M12/PUBLIC-SUMMARY.md"{s++}
$2=="paper-III/III-M12/PROTOCOL.md"{r++}
$2=="paper-III/III-M12/paper.tex"{t++}
END {if(NR!=4||p!=1||s!=1||r!=1||t!=1)exit 1}' PREDECESSORS.sha256 || fail 'Predecessor reference roster'
printf 'PASS: four predecessor pins present (byte check on real checkout is separate)\n'
printf 'VI-M00 DOCUMENT_QUALIFICATION_PASS (not empirical or game qualification)\n'
