#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C GIT_OPTIONAL_LOCKS=0
src="$(cd -P -- "$(dirname -- "$0")" && pwd)"
[[ $# -ge 1 && $# -le 2 ]] || { echo 'Usage: run.sh /absolute/path/to/NEW-output-dir [repo]'; exit 2; }
out="$1"; repo="$(cd -P -- "${2:-$src/../..}" && pwd)"
[[ "$out" = /* && ! -e "$out" && ! -L "$out" ]] || { echo 'Output must be new absolute path'; exit 1; }
parent="$(cd -P -- "$(dirname -- "$out")" && pwd)";out="$parent/$(basename -- "$out")"
case "$out/" in "$repo/"*|"$src/"*) echo 'Output must be outside repository and payload'; exit 1;; esac
bash "$src/verify.sh"
(cd "$repo"; shasum -a 256 -c "$src/PREDECESSOR.sha256")
for prev in VI-M01 VI-M02 VI-M03 VI-M04; do bash "$repo/paper-VI/$prev/verify.sh"; (cd "$repo"; shasum -a 256 -c "$repo/paper-VI/$prev/PREDECESSOR.sha256"); done
mkdir -- "$out"
ruby "$src/roster.rb" "$out"
(cd "$out"; ln -s "$src/DESIGN.json" DESIGN.json; shasum -a 256 -c "$src/FREEZE.sha256"; rm DESIGN.json)
ruby "$src/engine.rb" "$out"
ruby "$src/oracle.rb" "$out"
ruby "$src/analyze.rb" "$out"
ruby "$src/challenges.rb" "$out"
ruby "$src/mutants.rb" "$out"
ruby "$src/check_predecessors.rb" "$out" "$repo"
(cd "$out"; shasum -a 256 -c "$src/DATA-UNCOMPRESSED.sha256")
printf 'REPLAY_PASS: frozen exact bank, independent correspondence, 11 source mutants, M04 limits, byte-identical decoded hashes\n'
