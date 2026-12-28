SHELL := /bin/bash
export PYTHONDONTWRITEBYTECODE := 1
export LC_ALL := C
PYTHON ?= python3
.PHONY: generate verify qualify mutants source-check
generate:
	$(PYTHON) -B run.py
verify:
	$(PYTHON) -B verify.py
qualify:
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT; \
	  $(PYTHON) -B run.py "$$tmp"; diff -r generated "$$tmp"; \
	  $(PYTHON) -B verify.py; echo 'PASS exact generated CSV replay'
mutants:
	$(PYTHON) -B test-mutants.py
# Caller-supplied repository root; read-only selected evidence reconstruction.
source-check:
	@set -eu; test -n "$(REPO)"; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT; \
	  $(PYTHON) -B extract.py "$(REPO)" "$$tmp"; diff -r evidence "$$tmp"; \
	  echo 'PASS exact selected evidence reconstruction from pinned external predecessor files'
