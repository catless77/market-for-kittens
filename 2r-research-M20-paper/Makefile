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
GS ?= gs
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
	$(R) --vanilla verify-placement19.R paper.tex
	mkdir -p build "$(TEXMFVAR)" "$(TEXMFCONFIG)" "$(PAR_GLOBAL_TEMP)"
	$(LATEX) $(TEXFLAGS) paper.tex > build/pass-1.log
	$(BIBER) --input-directory=build --output-directory=build paper > build/biber.log
	$(LATEX) $(TEXFLAGS) paper.tex > build/pass-2.log
	$(LATEX) $(TEXFLAGS) paper.tex > build/pass-3.log
	$(GS) -q -dSAFER -dBATCH -dNOPAUSE -sDEVICE=txtwrite -dTextFormat=3 -sOutputFile=build/paper-text.txt build/paper.pdf
	$(R) --vanilla verify-placement19.R paper.tex build/paper-text.txt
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

.PHONY: review17 review17-reproduce review17-mutants
review17:
	$(R) --vanilla review17.R generated
	$(R) --vanilla verify-review17.R generated

data: review17
reproduce: review17

review17-reproduce: review17
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT HUP INT TERM; \
	  $(R) --vanilla review17.R "$$tmp"; \
	  $(R) --vanilla verify-review17.R "$$tmp"; \
	  for f in eligibility17.csv category_rounding17.csv claims17.csv review17-values.tex; do cmp "generated/$$f" "$$tmp/$$f"; done; \
	  echo 'PASS: fresh M17 outputs byte-identical (CSV/TeX)'

review17-mutants: review17
	$(R) --vanilla test-review17-mutants.R


.PHONY: review18 review18-reproduce review18-mutants
review18:
	$(R) --vanilla review18.R generated
	$(R) --vanilla verify-review18.R generated

data: review18
reproduce: review18

review18-reproduce: review18
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT HUP INT TERM; \
	  $(R) --vanilla review18.R "$$tmp"; \
	  $(R) --vanilla verify-review18.R "$$tmp"; \
	  for f in fixed_promotion18.csv benchmark18.csv skills_bridge18.csv review18-values.tex; do cmp "generated/$$f" "$$tmp/$$f"; done; \
	  echo 'PASS: fresh M18 outputs byte-identical (CSV/TeX)'

review18-mutants: review18
	$(R) --vanilla test-review18-mutants.R

.PHONY: review19 review19-reproduce review19-mutants review19-pdf-mutants
review19:
	$(R) --vanilla review19.R generated
	$(R) --vanilla verify-review19.R generated

data: review19
reproduce: review19

review19-reproduce: review19
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT HUP INT TERM; \
	  $(R) --vanilla review19.R "$$tmp"; \
	  $(R) --vanilla verify-review19.R "$$tmp"; \
	  for f in p05_display19.csv p06_ties19.csv finite_frame19.csv claims19.csv review19-values.tex; do cmp "generated/$$f" "$$tmp/$$f"; done; \
	  echo 'PASS: fresh M19 outputs byte-identical (CSV/TeX)'

review19-mutants: review17 review19
	$(R) --vanilla test-review19-mutants.R

review19-pdf-mutants: paper
	$(R) --vanilla test-review19-mutants.R build/paper-text.txt

.PHONY: review20 review20-reproduce review20-mutants review20-pdf-mutants
review20:
	$(R) --vanilla review20.R generated
	$(R) --vanilla verify-review20.R generated

data: review20
reproduce: review20

review20-reproduce: review20
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT HUP INT TERM; \
	  $(R) --vanilla review20.R "$$tmp"; \
	  $(R) --vanilla verify-review20.R "$$tmp"; \
	  for f in reverse_display20.csv wide_frame20.csv specificity20.csv p06_any20.csv claims20.csv review20-values.tex; do cmp "generated/$$f" "$$tmp/$$f"; done; \
	  echo 'PASS: fresh M20 outputs byte-identical (CSV/TeX)'

review20-mutants: review20
	$(R) --vanilla test-review20-mutants.R

review20-pdf-mutants: paper
	$(R) --vanilla test-review19-mutants.R build/paper-text.txt
	$(R) --vanilla test-review20-mutants.R build/paper-text.txt
