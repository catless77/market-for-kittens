SHELL := /bin/bash
export LC_ALL := C
R ?= Rscript
PYTHON ?= python3
PDFLATEX ?= $(shell command -v pdflatex 2>/dev/null || echo /Library/TeX/texbin/pdflatex)
GS ?= gs
.PHONY: qualify evidence reproduce mutants pdf pdf-check replay-new replay-astra-root replay-m37 replay-m38
M27 ?= ../II-M27
M28 ?= ../II-M28
qualify: evidence reproduce mutants pdf-check
evidence:
	$(PYTHON) verify-evidence.py
	$(PYTHON) verify-astra-input.py
	shasum -a 256 -c NEW-RESULTS-SHA256SUMS >/dev/null
	$(R) verify-new.R
	shasum -a 256 -c M37-RESULTS-SHA256SUMS >/dev/null
	shasum -a 256 -c M38-RESULTS-SHA256SUMS >/dev/null
	$(PYTHON) verify-editorial38.py
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; $(R) synthesize.R evidence "$$temp"; $(R) review-analysis.R evidence "$$temp" new-results; $(R) astra-analysis.R evidence "$$temp" reviewer-input/astra-plan.csv; $(R) scope37.R evidence "$$temp" m37-results; diff -qr generated "$$temp"; echo 'PASS exact regeneration of report tables, three vector figures and new analysis CSVs.'
mutants:
	$(R) test-mutants.R
	$(R) test-new-mutants.R
	$(R) test-astra-mutants.R
	$(R) test-scope37-mutants.R
	$(PYTHON) test-editorial38.py
pdf:
	$(PYTHON) verify-editorial38.py *.tex
	@mkdir -p build
	$(PDFLATEX) -halt-on-error -interaction=nonstopmode -output-directory=build paper.tex >build/pass1.log
	$(PDFLATEX) -halt-on-error -interaction=nonstopmode -output-directory=build paper.tex >build/pass2.log
	@! grep -E 'Overfull|multiply defined|multiply-defined labels|undefined references|Citation .* undefined|LaTeX Error' build/pass2.log
	$(PYTHON) -c 'import pathlib,re; s=pathlib.Path("build/paper.aux").read_text(); assert re.search(r"\\newlabel\{tab:ledger\}\{\{2\}",s) and re.search(r"\\newlabel\{tab:fractional-ledger\}\{\{12\}",s)'
pdf-check:
	$(PYTHON) verify-paper.py paper.pdf

replay-new:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; for script in compare-objectives sensitivity rectangular; do /usr/bin/time -p $(R) "$$script.R" "$(M27)" "$$temp"; done; $(R) verify-new.R "$$temp"; diff -qr new-results "$$temp"; echo 'PASS new full-support experiment reproduction.'

replay-astra-root:
	$(MAKE) -C "$(M28)" verify
	$(R) reviewer-input/II-M34-referee-checks.R "$(CURDIR)" "$(M28)"

replay-m37:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; $(R) ledger37.R "$(M27)" "$$temp" d02; $(R) ledger37.R "$(M27)" "$$temp/hold" d14; $(R) retention37.R "$(M27)" evidence/II-M27/expected "$$temp"; diff -qr m37-results "$$temp"; echo 'PASS exact four-optimization and two-retention replay.'

replay-m38:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; $(R) ledger38.R "$(M27)" "$(CURDIR)" "$$temp"; $(R) fresh38.R "$(M27)" evidence/II-M27/expected "$$temp"; diff -qr m38-results "$$temp"; echo 'PASS exact M38 32-case bound and fresh-hire replay.'
