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
	$(PYTHON) verify13.py
mutants: verify
	$(PYTHON) test_mutants.py
audit:
	$(PYTHON) audit13.py
	$(PYTHON) audit_derived.py
	$(PYTHON) audit_conflicts.py
	$(PYTHON) claims.py
tamper:
	$(PYTHON) test_certificates.py
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; cp model13.py experiment.py derive.py conflicts.py "$$temp/"; cp -R inputs "$$temp/"; mkdir "$$temp/m13-results"; (cd "$$temp" && $(PYTHON) experiment.py && $(PYTHON) derive.py && $(PYTHON) conflicts.py); diff -qr m13-results "$$temp/m13-results"; echo "PASS exact six-CSV regeneration."
source-check:
	@set -e; pins="$(CURDIR)/SOURCE-PINS.sha256"; ref="$(CURDIR)/inputs/m12-reference"; cd "$(REPO)"; shasum -a 256 -c "$$pins"; for dir in paper-II/II-M27 paper-II/II-M38 paper-IV/IV-M01 paper-IV/IV-M02 paper-IV/IV-M03 paper-IV/IV-M04 paper-IV/IV-M05 paper-IV/IV-M06 paper-IV/IV-M07 paper-IV/IV-M08 paper-IV/IV-M09 paper-IV/IV-M10 paper-IV/IV-M11 paper-IV/IV-M12; do (cd "$$dir" && shasum -a 256 -c SHA256SUMS >/dev/null); echo "PASS frozen predecessor manifest: $$dir"; done; diff -qr "$$ref" paper-IV/IV-M12; echo "PASS complete embedded frozen IV-M12 directory"
