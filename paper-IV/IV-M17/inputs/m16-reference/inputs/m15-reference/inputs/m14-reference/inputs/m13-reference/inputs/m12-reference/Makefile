SHELL := /bin/bash
export LC_ALL := C
export LANG := C
export PYTHONDONTWRITEBYTECODE := 1
PYTHON ?= python3
REPO ?= ../..
.PHONY: qualify evidence verify mutants audit tamper reproduce source-check
qualify: evidence mutants audit tamper reproduce
evidence:
	shasum -a 256 -c SHA256SUMS >/dev/null
verify:
	$(PYTHON) verify12.py
mutants: verify
	$(PYTHON) test_mutants.py
audit:
	$(PYTHON) audit12.py
	$(PYTHON) claims.py
tamper:
	$(PYTHON) test_certificates.py
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; cp model12.py experiment.py "$$temp/"; cp -R inputs "$$temp/"; mkdir "$$temp/m12-results"; (cd "$$temp" && $(PYTHON) experiment.py); diff -qr m12-results "$$temp/m12-results"; echo "PASS exact four-CSV regeneration."
source-check:
	@set -e; pins="$(CURDIR)/SOURCE-PINS.sha256"; ref="$(CURDIR)/inputs/m11-reference"; cd "$(REPO)"; shasum -a 256 -c "$$pins"; for dir in paper-II/II-M27 paper-II/II-M38 paper-IV/IV-M01 paper-IV/IV-M02 paper-IV/IV-M03 paper-IV/IV-M04 paper-IV/IV-M05 paper-IV/IV-M06 paper-IV/IV-M07 paper-IV/IV-M08 paper-IV/IV-M09 paper-IV/IV-M10 paper-IV/IV-M11; do (cd "$$dir" && shasum -a 256 -c SHA256SUMS >/dev/null); echo "PASS frozen predecessor manifest: $$dir"; done; diff -qr "$$ref" paper-IV/IV-M11; echo "PASS complete embedded frozen IV-M11 directory"
