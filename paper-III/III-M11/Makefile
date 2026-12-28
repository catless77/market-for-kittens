SHELL := /bin/bash
export LC_ALL := C
export LANG := C
export PYTHONDONTWRITEBYTECODE := 1
PYTHON ?= python3
PDFPYTHON ?= $(shell if $(PYTHON) -c 'import pypdf' >/dev/null 2>&1; then command -v $(PYTHON); elif test -x "$$HOME/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3"; then printf '%s' "$$HOME/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3"; else echo $(PYTHON); fi)
PDFLATEX ?= $(shell command -v pdflatex 2>/dev/null || echo /Library/TeX/texbin/pdflatex)
.PHONY: qualify source-check pdf
qualify:
	"$(PDFPYTHON)" -B verify.py --full
	$(MAKE) pdf
	"$(PDFPYTHON)" -B verify.py --rebuilt build/technical-record.pdf --main-rebuilt build/paper.pdf
	PDFLATEX="$(PDFLATEX)" "$(PDFPYTHON)" -B test-mutants.py
source-check:
	@test -n "$(REPO)"
	"$(PDFPYTHON)" -B verify.py --repo "$(REPO)" $(if $(PRIOR10),--prior10 "$(PRIOR10)",)
pdf:
	@mkdir -p build
	"$(PDFLATEX)" -halt-on-error -interaction=nonstopmode -output-directory=build paper.tex >build/pass1.log
	"$(PDFLATEX)" -halt-on-error -interaction=nonstopmode -output-directory=build paper.tex >build/pass2.log
	@! grep -E 'Overfull|undefined references|LaTeX Error|Float too large|Citation.*undefined' build/pass2.log
	"$(PDFLATEX)" -halt-on-error -interaction=nonstopmode -output-directory=build technical-record.tex >build/technical-pass1.log
	"$(PDFLATEX)" -halt-on-error -interaction=nonstopmode -output-directory=build technical-record.tex >build/technical-pass2.log
	@! grep -E 'Overfull|undefined references|LaTeX Error|Float too large' build/technical-pass2.log
