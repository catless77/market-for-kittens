R = Rscript
export LC_ALL := C
export LANG := C
.PHONY: qualify baseline verify test mutants reproduce run plot
.NOTPARALLEL:
qualify: baseline test mutants reproduce
	@echo "II-M05 QUALIFIED: M04 observation bridge, persistent-world Bayesian recursion, liquidity, policy-menu frontiers and mandates"
baseline:
	cd baseline && shasum -a 256 -c INPUT-SHA256SUMS
verify:
	$(R) --vanilla verify.R expected config
test:
	$(R) --vanilla tests/test-core.R
mutants:
	$(R) --vanilla verify.R expected config --mutants
reproduce:
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT HUP INT TERM; \
	  $(R) --vanilla run.R "$$tmp" config; \
	  for f in expected/*.csv; do cmp "$$f" "$$tmp/$$(basename "$$f")"; done; \
	  echo "PASS: nine fresh CSVs byte-identical to independently verified frozen expected outputs"
run: baseline
	$(R) --vanilla run.R results config
plot:
	$(R) --vanilla plot.R results-plots/II-M05-runway.png
