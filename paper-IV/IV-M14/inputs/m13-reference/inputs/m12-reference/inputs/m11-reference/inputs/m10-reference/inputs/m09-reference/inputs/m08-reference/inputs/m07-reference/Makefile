SHELL := /bin/bash
export LC_ALL := C
export LANG := C
export PYTHONDONTWRITEBYTECODE := 1
PYTHON ?= python3
REPO ?= ../..
.PHONY: qualify evidence verify mutants audit reproduce source-check
qualify: evidence mutants reproduce
evidence:
	shasum -a 256 -c SHA256SUMS >/dev/null
verify:
	$(PYTHON) verify.py
mutants:
	$(PYTHON) test_mutants.py
audit:
	$(PYTHON) audit.py
	$(PYTHON) claims.py
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; cp kernel.py moments.py experiment.py audit.py verify.py claims.py "$$temp/"; cp -R inputs "$$temp/"; mkdir "$$temp/m07-results"; (cd "$$temp" && $(PYTHON) verify.py && $(PYTHON) moments.py && $(PYTHON) experiment.py && $(PYTHON) audit.py && $(PYTHON) claims.py); diff -qr m07-results "$$temp/m07-results"; echo "PASS exact five-CSV regeneration."
source-check:
	@set -e; pins="$(CURDIR)/SOURCE-PINS.sha256"; ref="$(CURDIR)/inputs/m06-reference"; cd "$(REPO)"; shasum -a 256 -c "$$pins"; for dir in paper-II/II-M27 paper-II/II-M38 paper-IV/IV-M01 paper-IV/IV-M02 paper-IV/IV-M03 paper-IV/IV-M04 paper-IV/IV-M05 paper-IV/IV-M06; do (cd "$$dir" && shasum -a 256 -c SHA256SUMS >/dev/null); echo "PASS frozen predecessor manifest: $$dir"; done; for name in model.py regions.py experiment.py audit.py verify.py test_mutants.py Makefile SHA256SUMS; do cmp "$$ref/$$name" "paper-IV/IV-M06/$$name"; done; diff -qr "$$ref/inputs" paper-IV/IV-M06/inputs; diff -qr "$$ref/m06-results" paper-IV/IV-M06/m06-results; echo "PASS embedded frozen IV-M06 model, solver, checks, inputs, complete results and manifest"
