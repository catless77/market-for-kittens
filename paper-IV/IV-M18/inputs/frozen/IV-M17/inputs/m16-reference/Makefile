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
	$(PYTHON) verify16.py
mutants: verify
	$(PYTHON) test_mutants16.py
audit:
	$(PYTHON) audit16.py
	$(PYTHON) audit_derived16.py
	$(PYTHON) audit_challenge16.py
	$(PYTHON) report16.py --check
tamper:
	$(PYTHON) test_certificates16.py
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; cp model16.py experiment16.py run16.py derive16.py challenge16.py "$$temp/"; cp -R inputs "$$temp/"; mkdir "$$temp/m16-results"; (cd "$$temp" && $(PYTHON) run16.py m16-results && $(PYTHON) derive16.py && $(PYTHON) challenge16.py m16-results); diff -qr m16-results "$$temp/m16-results"; echo "PASS exact seven-CSV regeneration."
source-check:
	@set -e; pins="$(CURDIR)/SOURCE-PINS.sha256"; ref="$(CURDIR)/inputs/m15-reference"; cd "$(REPO)"; shasum -a 256 -c "$$pins"; for dir in paper-II/II-M27 paper-II/II-M38 paper-IV/IV-M01 paper-IV/IV-M02 paper-IV/IV-M03 paper-IV/IV-M04 paper-IV/IV-M05 paper-IV/IV-M06 paper-IV/IV-M07 paper-IV/IV-M08 paper-IV/IV-M09 paper-IV/IV-M10 paper-IV/IV-M11 paper-IV/IV-M12 paper-IV/IV-M13 paper-IV/IV-M14 paper-IV/IV-M15; do (cd "$$dir" && shasum -a 256 -c SHA256SUMS >/dev/null); echo "PASS frozen predecessor manifest: $$dir"; done; diff -qr "$$ref" paper-IV/IV-M15; echo "PASS complete embedded frozen IV-M15 directory"
