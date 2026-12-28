SHELL := /bin/bash
export LC_ALL := C
export LANG := C
export PYTHONDONTWRITEBYTECODE := 1
PYTHON ?= python3
REPO ?= ../../..
.PHONY: qualify evidence verify mutants reproduce source-check
qualify: evidence mutants reproduce
evidence:
	shasum -a 256 -c SHA256SUMS >/dev/null
verify:
	$(PYTHON) verify.py
mutants:
	$(PYTHON) test_mutants.py
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; cp model.py verify.py "$$temp/"; cp -R inputs "$$temp/"; (cd "$$temp" && $(PYTHON) verify.py --write && $(PYTHON) model.py); diff -qr m03-results "$$temp/m03-results"; echo "PASS exact five-CSV regeneration."
source-check:
	@set -e; pins="$(CURDIR)/SOURCE-PINS.sha256"; ref="$(CURDIR)/inputs/m02-reference"; cd "$(REPO)"; shasum -a 256 -c "$$pins"; for dir in paper-II/II-M27 paper-II/II-M38 paper-IV/IV-M01 paper-IV/IV-M02; do (cd "$$dir" && shasum -a 256 -c SHA256SUMS >/dev/null); echo "PASS frozen predecessor manifest: $$dir"; done; cmp "$$ref/model.py" paper-IV/IV-M02/model.py; diff -qr "$$ref/inputs" paper-IV/IV-M02/inputs; cmp "$$ref/IV-M02-dynamic-outcomes.csv" paper-IV/IV-M02/m02-results/dynamic-outcomes.csv; echo "PASS embedded frozen IV-M02 model, complete inputs, outcome CSV"
