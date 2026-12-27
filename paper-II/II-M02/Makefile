R = Rscript
export LC_ALL := C
export LANG := C
.PHONY: qualify baseline verify test mutants reproduce run plot
.NOTPARALLEL:
qualify: baseline verify test mutants reproduce
	@echo "II-M02 QUALIFIED: deterministic capacity model, M01 slack bridge, independent checks"
baseline:
	cd baseline && shasum -a 256 -c M01-INPUT-SHA256SUMS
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
	  echo "PASS: six fresh CSVs byte-identical to frozen expected outputs"
run: baseline
	$(R) --vanilla run.R results config
plot:
	$(R) --vanilla plot.R results-plots/II-M02-capacity.png
