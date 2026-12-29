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
	$(PYTHON) verify15.py
mutants: verify
	$(PYTHON) test_mutants15.py
audit:
	$(PYTHON) audit15.py
	$(PYTHON) audit_derived15.py
	$(PYTHON) report15.py --check
tamper:
	$(PYTHON) test_certificates15.py
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; cp econ15.py experiment15.py run15.py derive15.py "$$temp/"; cp -R inputs "$$temp/"; mkdir "$$temp/m15-results"; (cd "$$temp" && $(PYTHON) run15.py m15-results && $(PYTHON) derive15.py); diff -qr m15-results "$$temp/m15-results"; echo "PASS exact five-CSV regeneration."
source-check:
	@set -e; pins="$(CURDIR)/SOURCE-PINS.sha256"; ref="$(CURDIR)/inputs/m14-reference"; cd "$(REPO)"; shasum -a 256 -c "$$pins"; for dir in paper-II/II-M27 paper-II/II-M38 paper-IV/IV-M01 paper-IV/IV-M02 paper-IV/IV-M03 paper-IV/IV-M04 paper-IV/IV-M05 paper-IV/IV-M06 paper-IV/IV-M07 paper-IV/IV-M08 paper-IV/IV-M09 paper-IV/IV-M10 paper-IV/IV-M11 paper-IV/IV-M12 paper-IV/IV-M13 paper-IV/IV-M14; do (cd "$$dir" && shasum -a 256 -c SHA256SUMS >/dev/null); echo "PASS frozen predecessor manifest: $$dir"; done; diff -qr "$$ref" paper-IV/IV-M14; echo "PASS complete embedded frozen IV-M14 directory"
