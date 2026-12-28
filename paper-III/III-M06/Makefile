SHELL := /bin/bash
export LC_ALL := C
export LANG := C
export PYTHONDONTWRITEBYTECODE := 1
PYTHON ?= python3
PDFLATEX ?= $(shell command -v pdflatex 2>/dev/null || echo /Library/TeX/texbin/pdflatex)
.PHONY: qualify source-check pdf
qualify:
	$(PYTHON) -B verify.py
source-check:
	@test -n "$(REPO)"
	$(PYTHON) -B verify.py --repo "$(REPO)"
pdf:
	@mkdir -p build
	$(PDFLATEX) -halt-on-error -interaction=nonstopmode -output-directory=build paper.tex >build/pass1.log
	$(PDFLATEX) -halt-on-error -interaction=nonstopmode -output-directory=build paper.tex >build/pass2.log
	@! grep -E 'Overfull|undefined references|LaTeX Error' build/pass2.log
	@echo "Rebuilt PDF at build/paper.pdf (sealed paper.pdf unchanged)"
