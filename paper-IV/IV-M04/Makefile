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
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; cp model.py verify.py experiment.py "$$temp/"; cp -R inputs "$$temp/"; (cd "$$temp" && $(PYTHON) verify.py --write && $(PYTHON) experiment.py); diff -qr m04-results "$$temp/m04-results"; echo "PASS exact six-CSV regeneration."
source-check:
	@set -e; pins="$(CURDIR)/SOURCE-PINS.sha256"; ref="$(CURDIR)/inputs/m03-reference"; cd "$(REPO)"; shasum -a 256 -c "$$pins"; for dir in paper-II/II-M27 paper-II/II-M38 paper-IV/IV-M01 paper-IV/IV-M02 paper-IV/IV-M03; do (cd "$$dir" && shasum -a 256 -c SHA256SUMS >/dev/null); echo "PASS frozen predecessor manifest: $$dir"; done; cmp "$$ref/model.py" paper-IV/IV-M03/model.py; diff -qr "$$ref/inputs" paper-IV/IV-M03/inputs; cmp "$$ref/IV-M03-dynamic-outcomes.csv" paper-IV/IV-M03/m03-results/dynamic-bundle-outcomes.csv; echo "PASS embedded frozen IV-M03 model, complete inputs, outcome CSV"
