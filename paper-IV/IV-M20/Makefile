SHELL := /bin/bash
export LC_ALL := C
export LANG := C
export PYTHONDONTWRITEBYTECODE := 1
export PYTHONHASHSEED := 0
PYTHON ?= python3
M19_REF ?= ../IV-M19
export M19_REF
.PHONY: qualify source-check evidence reproduce audit mutants pdf-check predecessor
qualify: source-check evidence reproduce audit mutants pdf-check
source-check:
	$(PYTHON) source_check.py
evidence:
	@$(PYTHON) -c 'from source_check import check,H; print("PASS M20 exact manifest:",check(H,"SHA256SUMS"),"files")'
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; $(PYTHON) sensitivity20.py "$$temp/results"; diff -qr results "$$temp/results"; $(PYTHON) render20.py "$$temp/results" "$$temp/generated"; diff -qr generated "$$temp/generated"; $(PYTHON) revise20.py "$$temp/paper.tex"; cmp paper.tex "$$temp/paper.tex"; echo 'PASS exact results, tables, additive claim register and manuscript regeneration'
audit:
	$(PYTHON) audit20.py
mutants:
	$(PYTHON) test20.py
pdf-check:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; bash build-pdf.sh "$$temp"; if cmp -s paper.pdf "$$temp/paper.pdf"; then echo 'PASS byte-identical PDF regeneration'; else $(PYTHON) verify_pdf19.py paper.pdf "$$temp/paper.pdf"; fi
predecessor:
	$(MAKE) -C "$(M19_REF)" qualify
