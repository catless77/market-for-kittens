SHELL := /bin/bash
export LC_ALL := C
export LANG := C
export PYTHONDONTWRITEBYTECODE := 1
PYTHON ?= python3
REPO ?= ../..
.PHONY: qualify evidence verify mutants regression audit reproduce source-check
qualify: evidence mutants regression audit reproduce
evidence:
	shasum -a 256 -c SHA256SUMS >/dev/null
verify:
	$(PYTHON) verify.py
mutants: verify
	$(PYTHON) test_mutants.py
regression:
	$(PYTHON) regression.py
audit:
	$(PYTHON) audit.py
	$(PYTHON) audit_cooperation.py
	$(PYTHON) claims.py
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; cp geometry.py model8.py experiment.py cooperation.py "$$temp/"; cp -R inputs "$$temp/"; mkdir "$$temp/m08-results"; (cd "$$temp" && $(PYTHON) experiment.py && $(PYTHON) cooperation.py); diff -qr m08-results "$$temp/m08-results"; echo "PASS exact seven-CSV regeneration."
source-check:
	@set -e; pins="$(CURDIR)/SOURCE-PINS.sha256"; ref="$(CURDIR)/inputs/m07-reference"; cd "$(REPO)"; shasum -a 256 -c "$$pins"; for dir in paper-II/II-M27 paper-II/II-M38 paper-IV/IV-M01 paper-IV/IV-M02 paper-IV/IV-M03 paper-IV/IV-M04 paper-IV/IV-M05 paper-IV/IV-M06 paper-IV/IV-M07; do (cd "$$dir" && shasum -a 256 -c SHA256SUMS >/dev/null); echo "PASS frozen predecessor manifest: $$dir"; done; for name in kernel.py moments.py experiment.py audit.py verify.py claims.py test_mutants.py Makefile SHA256SUMS; do cmp "$$ref/$$name" "paper-IV/IV-M07/$$name"; done; diff -qr "$$ref/inputs" paper-IV/IV-M07/inputs; diff -qr "$$ref/m07-results" paper-IV/IV-M07/m07-results; echo "PASS embedded frozen IV-M07 model, checks, inputs, complete results and manifest"
