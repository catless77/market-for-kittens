SHELL := /bin/bash
export LC_ALL := C
export LANG := C
export PYTHONDONTWRITEBYTECODE := 1
export PYTHONHASHSEED := 0
PYTHON ?= python3
M19_REF ?= ../IV-M19
export M19_REF
.PHONY: qualify source-check evidence reproduce mutants pdf-check predecessor
qualify: source-check evidence reproduce mutants pdf-check
source-check:
	$(PYTHON) source_check.py
evidence:
	shasum -a 256 -c SHA256SUMS >/dev/null
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; $(PYTHON) release_checks.py "$$temp/results" "$$temp/generated"; diff -qr m19.1-results "$$temp/results"; diff -qr generated "$$temp/generated"; $(PYTHON) revise191.py "$$temp/paper.tex"; cmp paper.tex "$$temp/paper.tex"; echo 'PASS exact results, additive scalar register, and manuscript regeneration'
mutants:
	$(PYTHON) test191.py
pdf-check:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; bash build-pdf.sh "$$temp"; if cmp -s paper.pdf "$$temp/paper.pdf"; then echo 'PASS byte-identical PDF regeneration'; else $(PYTHON) verify_pdf19.py paper.pdf "$$temp/paper.pdf"; fi
predecessor:
	$(MAKE) -C "$(M19_REF)" qualify
