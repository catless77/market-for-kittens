# GNU make; use installed TeX Live, MacTeX or equivalent.
TEXBIN ?= /Library/TeX/texbin
export PATH := $(TEXBIN):$(PATH)
export LC_ALL := en_US.UTF-8
export TEXMFVAR := $(CURDIR)/.texmf-var
export TEXMFCONFIG := $(CURDIR)/.texmf-config
export PAR_GLOBAL_TEMP := $(CURDIR)/.biber-cache
R ?= Rscript
LATEX ?= lualatex
BIBER ?= biber
TEXFLAGS = -interaction=nonstopmode -halt-on-error -file-line-error -output-directory=build

.PHONY: all verify reproduce data paper clean
all: paper
verify:
	cd public-package && $(R) --vanilla verify-package.R && $(R) --vanilla verify.R expected

data: verify
	$(R) --vanilla paper-data.R public-package/expected generated

reproduce: verify
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT HUP INT TERM; \
	  (cd public-package && $(R) --vanilla run.R "$$tmp/reproduced" && $(R) --vanilla verify.R "$$tmp/reproduced" && $(R) --vanilla compare.R expected "$$tmp/reproduced"); \
	  $(R) --vanilla paper-data.R "$$tmp/reproduced" generated

paper: data
	mkdir -p build "$(TEXMFVAR)" "$(TEXMFCONFIG)" "$(PAR_GLOBAL_TEMP)"
	$(LATEX) $(TEXFLAGS) paper.tex > build/pass-1.log
	$(BIBER) --input-directory=build --output-directory=build paper > build/biber.log
	$(LATEX) $(TEXFLAGS) paper.tex > build/pass-2.log
	$(LATEX) $(TEXFLAGS) paper.tex > build/pass-3.log
	@echo "PDF: build/paper.pdf"

clean:
	rm -rf build .texmf-var .texmf-config .biber-cache
