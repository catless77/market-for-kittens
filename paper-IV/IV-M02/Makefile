SHELL := /bin/bash
export LC_ALL := C
export LANG := C
export PYTHONDONTWRITEBYTECODE := 1
PYTHON ?= python3
R ?= Rscript
REPO ?= ../../..
.PHONY: qualify evidence verify mutants reproduce source-check source-replay
qualify: evidence verify mutants reproduce
evidence:
	shasum -a 256 -c SHA256SUMS >/dev/null
verify:
	$(PYTHON) verify.py
mutants:
	$(PYTHON) test_mutants.py
reproduce:
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; cp model.py verify.py "$$temp/"; cp -R inputs "$$temp/"; (cd "$$temp" && $(PYTHON) verify.py --write && $(PYTHON) model.py); diff -qr m02-results "$$temp/m02-results"; echo "PASS exact five-CSV regeneration."
source-check:
	@set -e; pins="$(CURDIR)/SOURCE-PINS.sha256"; cd "$(REPO)"; shasum -a 256 -c "$$pins"; for dir in paper-II/II-M27 paper-II/II-M38 paper-IV/IV-M01; do (cd "$$dir" && shasum -a 256 -c SHA256SUMS >/dev/null); echo "PASS frozen predecessor manifest: $$dir"; done
source-replay: source-check
	@set -e; temp=$$(mktemp -d); trap 'rm -rf "$$temp"' EXIT; $(R) capture-II.R "$(REPO)" "$$temp"; diff -qr inputs/ii-reference "$$temp"; echo "PASS exact frozen II reference capture regeneration."
