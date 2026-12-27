R = Rscript
export LC_ALL := C
export LANG := C
.PHONY: qualify verify test mutants reproduce run plot
.NOTPARALLEL:
qualify: verify test mutants reproduce
	@echo "II-M01 QUALIFIED: canonical static model and independent executable checks"
verify:
	$(R) --vanilla verify.R expected config
test:
	$(R) --vanilla tests/test-core.R
mutants:
	$(R) --vanilla tests/test-mutants.R expected
reproduce:
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT HUP INT TERM; \
	  $(R) --vanilla run.R "$$tmp" config; \
	  $(R) --vanilla verify.R "$$tmp" config; \
	  for f in expected/*.csv; do cmp "$$f" "$$tmp/$$(basename "$$f")"; done; \
	  echo "PASS: seven clean generated CSVs byte-identical to frozen expected outputs"
run:
	$(R) --vanilla run.R results config
plot:
	$(R) --vanilla plot.R expected/common_scale.csv results-plots/II-M01-scale.png
