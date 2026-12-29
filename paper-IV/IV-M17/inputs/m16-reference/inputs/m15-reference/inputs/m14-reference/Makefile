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
	$(PYTHON) verify14.py
mutants: verify
	$(PYTHON) test_mutants.py
audit:
	$(PYTHON) audit14.py
	$(PYTHON) audit_derived.py
	$(PYTHON) report.py --check
tamper:
	$(PYTHON) test_certificates.py
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; cp model14.py experiment.py derive.py conflicts.py reproduce.py "$$temp/"; cp -R inputs "$$temp/"; (cd "$$temp" && $(PYTHON) reproduce.py "$$temp/replay"); diff -qr m14-results "$$temp/replay/m14-results"; echo "PASS exact six-CSV regeneration."
source-check:
	@set -e; pins="$(CURDIR)/SOURCE-PINS.sha256"; ref="$(CURDIR)/inputs/m13-reference"; cd "$(REPO)"; shasum -a 256 -c "$$pins"; for dir in paper-II/II-M27 paper-II/II-M38 paper-IV/IV-M01 paper-IV/IV-M02 paper-IV/IV-M03 paper-IV/IV-M04 paper-IV/IV-M05 paper-IV/IV-M06 paper-IV/IV-M07 paper-IV/IV-M08 paper-IV/IV-M09 paper-IV/IV-M10 paper-IV/IV-M11 paper-IV/IV-M12 paper-IV/IV-M13; do (cd "$$dir" && shasum -a 256 -c SHA256SUMS >/dev/null); echo "PASS frozen predecessor manifest: $$dir"; done; diff -qr "$$ref" paper-IV/IV-M13; echo "PASS complete embedded frozen IV-M13 directory"
