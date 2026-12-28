SHELL := /bin/bash
export LC_ALL := C
R ?= Rscript
PYTHON ?= python3
PDFLATEX ?= $(shell command -v pdflatex 2>/dev/null || echo /Library/TeX/texbin/pdflatex)
GS ?= gs
.PHONY: qualify evidence reproduce mutants pdf pdf-check
qualify: evidence reproduce mutants pdf-check
evidence:
	$(PYTHON) verify-evidence.py
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; $(R) synthesize.R evidence "$$temp"; diff -qr generated "$$temp"; echo 'PASS exact regeneration of eleven TeX tables and two vector figures.'
mutants:
	$(R) test-mutants.R
pdf:
	@mkdir -p build
	$(PDFLATEX) -halt-on-error -interaction=nonstopmode -output-directory=build paper.tex >build/pass1.log
	$(PDFLATEX) -halt-on-error -interaction=nonstopmode -output-directory=build paper.tex >build/pass2.log
	@! grep -E 'Overfull|undefined references|Citation .* undefined|LaTeX Error' build/pass2.log
pdf-check:
	$(PYTHON) verify-paper.py paper.pdf
