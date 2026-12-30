#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C LANG=C SOURCE_DATE_EPOCH=1798588800 FORCE_SOURCE_DATE=1
root="$(cd "$(dirname "$0")" && pwd -P)"
out="$(cd "$1" && pwd -P)"
latex="$(command -v pdflatex || true)"
if [[ -z "$latex" && -x /Library/TeX/texbin/pdflatex ]]; then latex=/Library/TeX/texbin/pdflatex; fi
[[ -n "$latex" ]] || { echo 'pdflatex is required (TeX Live, with pgfplots and lmodern)'; exit 2; }
cd "$root"
for n in 1 2 3; do
    "$latex" -interaction=nonstopmode -halt-on-error -output-directory="$out" paper.tex > "$out/pass$n.log" 2>&1 || { tail -60 "$out/pass$n.log"; exit 1; }
done
if grep -E 'Overfull \\[hv]box|LaTeX Warning: (Citation|Reference|There were undefined|Label\\(s\\))|Package rerunfilecheck Warning' "$out/paper.log"; then
    echo 'PDF layout/cross-reference gate failed'; exit 1
fi
echo 'PASS three-pass LaTeX build; no overfull boxes or unresolved references'
