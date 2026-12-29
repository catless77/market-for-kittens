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
	$(PYTHON) audit18.py
mutants:
	$(PYTHON) test_editorial18.py
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; $(PYTHON) derive18.py "$$temp"; diff -qr generated "$$temp"; echo 'PASS exact claim register and macro regeneration'
pdf-check:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; bash build-pdf.sh "$$temp"; if cmp -s paper.pdf "$$temp/paper.pdf"; then echo 'PASS byte-identical PDF regeneration'; else echo 'NOTICE: PDF byte identity differs (potential TeX version or environment difference)'; $(PYTHON) verify_pdf18.py paper.pdf "$$temp/paper.pdf"; fi
predecessor:
	$(MAKE) -C inputs/frozen/IV-M17 qualify
source-check:
	@set -e; pins="$(CURDIR)/SOURCE-PINS.sha256"; ref="$(CURDIR)/inputs/frozen/IV-M17"; cd "$(REPO)"; shasum -a 256 -c "$$pins"; for dir in paper-II/II-M27 paper-II/II-M38 $$(for n in $$(seq -w 1 17); do printf 'paper-IV/IV-M%s ' "$$n"; done); do (cd "$$dir" && shasum -a 256 -c SHA256SUMS >/dev/null); echo "PASS frozen predecessor manifest: $$dir"; done; diff -qr "$$ref" paper-IV/IV-M17; echo 'PASS complete embedded frozen IV-M17 directory'
