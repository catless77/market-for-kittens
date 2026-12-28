SHELL := /bin/bash
export LC_ALL := C
export LANG := C
export PYTHONDONTWRITEBYTECODE := 1
PYTHON ?= python3
REPO ?= ../../..
.PHONY: qualify evidence verify mutants reproduce source-check
qualify: evidence verify mutants reproduce
evidence:
	shasum -a 256 -c SHA256SUMS >/dev/null
verify:
	$(PYTHON) verify.py
mutants:
	$(PYTHON) test_mutants.py
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; cp model.py "$$temp/"; cp -R inputs "$$temp/"; (cd "$$temp" && $(PYTHON) model.py); diff -qr m01-results "$$temp/m01-results"; echo "PASS exact CSV regeneration."
source-check:
	@set -e; pins="$(CURDIR)/SOURCE-PINS.sha256"; cd "$(REPO)"; shasum -a 256 -c "$$pins"; cd paper-II/II-M38; shasum -a 256 -c SHA256SUMS >/dev/null; echo "PASS frozen predecessor manifest."
