R = Rscript
export LC_ALL := C
export LANG := C
.PHONY: qualify baseline verify test mutants reproduce run plot
.NOTPARALLEL:
qualify: baseline verify test mutants reproduce
	@echo "II-M04 QUALIFIED: M03 bridge, finite-horizon career MDP, rectangular robustness, two objectives, independent reference"
baseline:
	cd baseline && shasum -a 256 -c INPUT-SHA256SUMS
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
	  echo "PASS: ten fresh CSVs byte-identical to frozen expected outputs"
run: baseline
	$(R) --vanilla run.R results config
plot:
	$(R) --vanilla plot.R results-plots/II-M04-career.png
