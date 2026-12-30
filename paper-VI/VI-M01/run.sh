#!/usr/bin/env bash
# Full independent replay in a new scratch output directory outside this payload.
set -euo pipefail
export LC_ALL=C LANG=C
here=$(cd -P -- "$(dirname -- "$0")" && pwd)
[[ "$#" == 1 ]] || { echo "Usage: $0 /path/to/NEW-output-directory" >&2; exit 2; }
for cmd in nim ruby shasum; do command -v "$cmd" >/dev/null || { echo "Missing $cmd" >&2; exit 1; }; done
parent=$(cd -P -- "$(dirname -- "$1")" && pwd)
out="$parent/$(basename -- "$1")"
case "$out/" in "$here/"*) echo 'Output must be outside sealed payload' >&2; exit 1;; esac
[[ ! -e "$out" && ! -L "$out" ]] || { echo 'Output path must not exist' >&2; exit 1; }
mkdir -- "$out"
bash "$here/verify.sh"
echo "REPLAY environment: $(nim --version | head -1); $(ruby --version)"
mkdir -p "$out/build" "$out/raw" "$out/analysis"
ruby "$here/roster.rb" "$out/frozen"
(cd "$out"; grep '  frozen/' "$here/ROSTER-FREEZE.sha256" | shasum -a 256 -c -)
ruby "$here/verify_roster.rb" "$out/frozen"
nim c -d:release --overflowChecks:on --boundChecks:on --assertions:on --nimcache:"$out/build/nimcache" --out:"$out/build/engine" "$here/engine.nim" >"$out/build/compile.log" 2>&1 || { cat "$out/build/compile.log" >&2; exit 1; }
echo 'COMPILE_PASS Nim overflow/bounds/assertions explicitly enabled'
for bank in central isolated challenge; do
 case "$bank" in central) roster=cells.tsv;; isolated) roster=isolated-cells.tsv;; challenge) roster=challenges.tsv;; esac
 mkdir -p "$out/raw/$bank"
 "$out/build/engine" "$out/frozen/$roster" "$out/raw/$bank"
 ruby "$here/oracle.rb" "$out/frozen/$roster" "$out/raw/$bank"
done
ruby "$here/check_challenges.rb" "$out/raw/challenge"
bash "$here/mutants.sh" "$out/build/engine" "$out/frozen/challenges.tsv" "$out/mutants"
ruby "$here/analyze.rb" "$out/frozen" "$out/raw" "$out/analysis"
ruby "$here/audit_analysis.rb" "$out/frozen" "$out/raw" "$out/analysis"
(cd "$out"; shasum -a 256 -c "$here/DATA-UNCOMPRESSED.sha256")
echo 'REPLAY_PASS 17/17 regenerated tables and JSON summaries byte-identical'
