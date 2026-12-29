SHELL := /bin/bash
export LC_ALL := C
export LANG := C
export PYTHONDONTWRITEBYTECODE := 1
export PYTHONHASHSEED := 0
PYTHON ?= python3
REPO ?= ../..
.PHONY: qualify evidence audit mutants reproduce pdf-check source-check predecessor
qualify: evidence audit mutants reproduce pdf-check predecessor
evidence:
	shasum -a 256 -c SHA256SUMS >/dev/null
audit:
	$(PYTHON) audit19.py
	$(PYTHON) audit_register19.py
mutants:
	$(PYTHON) test19.py
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; mkdir "$$temp/results" "$$temp/generated"; $(PYTHON) geometry19.py simultaneous "$$temp/results"; $(PYTHON) geometry19.py physical "$$temp/results"; $(PYTHON) analysis19.py "$$temp/results"; diff -qr m19-results "$$temp/results"; $(PYTHON) derive19.py "$$temp/generated"; diff -qr generated "$$temp/generated"; echo 'PASS byte-identical result and register regeneration'
pdf-check:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; bash build-pdf.sh "$$temp"; if cmp -s paper.pdf "$$temp/paper.pdf"; then echo 'PASS byte-identical PDF regeneration'; else echo 'NOTICE: PDF byte identity differs (potential TeX version or environment difference)'; $(PYTHON) verify_pdf19.py paper.pdf "$$temp/paper.pdf"; fi
predecessor:
	$(MAKE) -C inputs/m18-reference qualify
source-check:
	@set -e; pins="$(CURDIR)/SOURCE-PINS.sha256"; ref="$(CURDIR)/inputs/m18-reference"; cd "$(REPO)"; shasum -a 256 -c "$$pins"; for dir in paper-II/II-M27 paper-II/II-M38 $$(for n in $$(seq -w 1 18); do printf 'paper-IV/IV-M%s ' "$$n"; done); do (cd "$$dir" && shasum -a 256 -c SHA256SUMS >/dev/null); echo "PASS frozen predecessor manifest: $$dir"; done; diff -qr "$$ref" paper-IV/IV-M18; echo 'PASS complete embedded frozen IV-M18 directory'
