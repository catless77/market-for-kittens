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
	$(PYTHON) verify17.py
mutants: verify
	$(PYTHON) test_mutants17.py
audit:
	$(PYTHON) audit17.py
	$(PYTHON) audit_counter17.py
	$(PYTHON) audit_derived17.py
	$(PYTHON) report17.py --check
tamper:
	$(PYTHON) test_certificates17.py
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; cp model17.py experiment17.py run17.py counter17.py derive17.py "$$temp/"; cp -R inputs "$$temp/"; mkdir "$$temp/m17-results"; (cd "$$temp" && $(PYTHON) run17.py m17-results && $(PYTHON) counter17.py m17-results && $(PYTHON) derive17.py m17-results); diff -qr m17-results "$$temp/m17-results"; echo "PASS exact nine-CSV regeneration."
source-check:
	@set -e; pins="$(CURDIR)/SOURCE-PINS.sha256"; ref="$(CURDIR)/inputs/m16-reference"; cd "$(REPO)"; shasum -a 256 -c "$$pins"; for dir in paper-II/II-M27 paper-II/II-M38 paper-IV/IV-M01 paper-IV/IV-M02 paper-IV/IV-M03 paper-IV/IV-M04 paper-IV/IV-M05 paper-IV/IV-M06 paper-IV/IV-M07 paper-IV/IV-M08 paper-IV/IV-M09 paper-IV/IV-M10 paper-IV/IV-M11 paper-IV/IV-M12 paper-IV/IV-M13 paper-IV/IV-M14 paper-IV/IV-M15 paper-IV/IV-M16; do (cd "$$dir" && shasum -a 256 -c SHA256SUMS >/dev/null); echo "PASS frozen predecessor manifest: $$dir"; done; diff -qr "$$ref" paper-IV/IV-M16; echo "PASS complete embedded frozen IV-M16 directory"
