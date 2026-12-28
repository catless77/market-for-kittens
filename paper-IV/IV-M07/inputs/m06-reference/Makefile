SHELL := /bin/bash
export LC_ALL := C
export LANG := C
export PYTHONDONTWRITEBYTECODE := 1
PYTHON ?= python3
REPO ?= ../../..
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
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; cp model.py regions.py experiment.py verify.py audit.py "$$temp/"; cp -R inputs "$$temp/"; (cd "$$temp" && $(PYTHON) verify.py && $(PYTHON) experiment.py && $(PYTHON) audit.py); diff -qr m06-results "$$temp/m06-results"; echo "PASS exact six-CSV regeneration."
source-check:
	@set -e; pins="$(CURDIR)/SOURCE-PINS.sha256"; ref="$(CURDIR)/inputs/m05-reference"; cd "$(REPO)"; shasum -a 256 -c "$$pins"; for dir in paper-II/II-M27 paper-II/II-M38 paper-IV/IV-M01 paper-IV/IV-M02 paper-IV/IV-M03 paper-IV/IV-M04 paper-IV/IV-M05; do (cd "$$dir" && shasum -a 256 -c SHA256SUMS >/dev/null); echo "PASS frozen predecessor manifest: $$dir"; done; cmp "$$ref/model.py" paper-IV/IV-M05/model.py; cmp "$$ref/decision.py" paper-IV/IV-M05/decision.py; diff -qr "$$ref/inputs" paper-IV/IV-M05/inputs; cmp "$$ref/IV-M05-SHA256SUMS" paper-IV/IV-M05/SHA256SUMS; cmp "$$ref/IV-M05-fixed-profile-outcomes.csv" paper-IV/IV-M05/m05-results/fixed-profile-outcomes.csv; cmp "$$ref/IV-M05-pure-response-envelopes.csv" paper-IV/IV-M05/m05-results/pure-response-envelopes.csv; echo "PASS embedded frozen IV-M05 model, decision, complete inputs, manifest and two reference CSVs"
