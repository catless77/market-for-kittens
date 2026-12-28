SHELL := /bin/bash
export LC_ALL := C
R ?= Rscript
PYTHON ?= python3
PDFLATEX ?= $(shell command -v pdflatex 2>/dev/null || echo /Library/TeX/texbin/pdflatex)
GS ?= gs
.PHONY: qualify evidence reproduce mutants pdf pdf-check replay-new replay-astra-root
M27 ?= ../II-M27
M28 ?= ../II-M28
qualify: evidence reproduce mutants pdf-check
evidence:
	$(PYTHON) verify-evidence.py
	$(PYTHON) verify-astra-input.py
	shasum -a 256 -c NEW-RESULTS-SHA256SUMS >/dev/null
	$(R) verify-new.R
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; $(R) synthesize.R evidence "$$temp"; $(R) review-analysis.R evidence "$$temp" new-results; $(R) astra-analysis.R evidence "$$temp" reviewer-input/astra-plan.csv; diff -qr generated "$$temp"; echo 'PASS exact regeneration of report tables, two vector figures and new analysis CSVs.'
mutants:
	$(R) test-mutants.R
	$(R) test-new-mutants.R
	$(R) test-astra-mutants.R
pdf:
	@mkdir -p build
	$(PDFLATEX) -halt-on-error -interaction=nonstopmode -output-directory=build paper.tex >build/pass1.log
	$(PDFLATEX) -halt-on-error -interaction=nonstopmode -output-directory=build paper.tex >build/pass2.log
	@! grep -E 'Overfull|undefined references|Citation .* undefined|LaTeX Error' build/pass2.log
pdf-check:
	$(PYTHON) verify-paper.py paper.pdf

replay-new:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; for script in compare-objectives sensitivity rectangular; do /usr/bin/time -p $(R) "$$script.R" "$(M27)" "$$temp"; done; $(R) verify-new.R "$$temp"; diff -qr new-results "$$temp"; echo 'PASS new full-support experiment reproduction.'

replay-astra-root:
	$(MAKE) -C "$(M28)" verify
	$(R) reviewer-input/II-M34-referee-checks.R "$(CURDIR)" "$(M28)"
