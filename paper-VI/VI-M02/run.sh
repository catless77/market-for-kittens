#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C
here=$(cd -P -- "$(dirname -- "$0")"&&pwd)
[[ "$#" -ge 1 && "$#" -le 2 ]] || { echo "Usage: $0 /path/to/NEW-output-directory [/path/to/market-for-kittens]" >&2;exit 2; }
repo="${2:-$(cd "$here/../.."&&pwd)}"
[[ -d "$repo/paper-VI/VI-M01" && ! -L "$repo/paper-VI/VI-M01" ]] || { echo 'Verified VI-M01 repository required for predecessor limitation replay' >&2;exit 1; }
repo=$(cd -P -- "$repo"&&pwd)
parent=$(cd -P -- "$(dirname -- "$1")"&&pwd)
out="$parent/$(basename -- "$1")"
case "$out/" in "$here/"*|"$repo/"*) echo 'Output must be outside sealed payload and predecessor repo' >&2;exit 1;;esac
[[ ! -e "$out" && ! -L "$out" ]] || { echo 'Output must not exist' >&2;exit 1; }
for cmd in ruby shasum; do command -v "$cmd" >/dev/null||exit 1;done
bash "$here/verify.sh"
(cd "$repo";sha_check="$here/PREDECESSOR.sha256"; shasum -a 256 -c "$sha_check"; bash paper-VI/VI-M01/verify.sh; shasum -a 256 -c paper-VI/VI-M01/PREDECESSOR.sha256)
mkdir "$out"
echo "REPLAY environment: $(ruby --version)"
ruby "$here/roster.rb" > "$out/cells.tsv"
(cd "$out"; grep '  cells.tsv$' "$here/FREEZE.sha256" | shasum -a 256 -c -)
ruby "$here/engine.rb" "$out/cells.tsv" "$out/raw"
ruby "$here/oracle.rb" "$out/cells.tsv" "$out/raw"
ruby "$here/check_challenges.rb"
bash "$here/mutants.sh" "$out/cells.tsv" "$out/mutants"
ruby "$here/check_predecessor.rb" "$repo/paper-VI/VI-M01"
ruby "$here/analyze.rb" "$out/cells.tsv" "$out/raw" "$out/analysis"
ruby "$here/audit_analysis.rb" "$out/cells.tsv" "$out/raw" "$out/analysis"
(cd "$out";shasum -a 256 -c "$here/DATA-UNCOMPRESSED.sha256")
echo 'REPLAY_PASS 11/11 regenerated tables and JSON summaries byte-identical'
