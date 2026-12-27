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

.PHONY: all verify reproduce data paper clean frontier
all: paper
verify:
	cd public-package && $(R) --vanilla verify-package.R && $(R) --vanilla verify.R expected

frontier:
	$(R) --vanilla frontier.R public-package/anchors.csv generated
	$(R) --vanilla verify-frontier.R public-package/anchors.csv generated

data: verify frontier
	$(R) --vanilla paper-data.R public-package/expected generated

reproduce: verify frontier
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

.PHONY: frontier-mutants frontier-reproduce
frontier-mutants: frontier
	$(R) --vanilla test-frontier-mutants.R

frontier-reproduce: frontier
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT HUP INT TERM; \
	  $(R) --vanilla frontier.R public-package/anchors.csv "$$tmp"; \
	  $(R) --vanilla verify-frontier.R public-package/anchors.csv "$$tmp"; \
	  for f in survey_frontier.csv firm_frontier.csv att_frontier.csv dual_market.csv employer_screen.csv remedy_boundary.csv frontier-values.tex; do cmp "generated/$$f" "$$tmp/$$f"; done; \
	  echo 'PASS: independently checked fresh M15 outputs byte-identical (CSV/TeX)'

.PHONY: review16 review16-reproduce review16-mutants
review16:
	$(R) --vanilla review16.R public-package/anchors.csv generated
	$(R) --vanilla verify-review16.R public-package/anchors.csv generated

data: review16
reproduce: review16

review16-reproduce: review16
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT HUP INT TERM; \
	  $(R) --vanilla review16.R public-package/anchors.csv "$$tmp"; \
	  $(R) --vanilla verify-review16.R public-package/anchors.csv "$$tmp"; \
	  for f in rounding16.csv firm_rounding16.csv participation16.csv truthful_skills16.csv review16-values.tex; do cmp "generated/$$f" "$$tmp/$$f"; done; \
	  echo 'PASS: fresh M16 outputs byte-identical (CSV/TeX)'

review16-mutants: review16
	$(R) --vanilla test-review16-mutants.R
