R = Rscript
export LC_ALL := C
export LANG := C
.PHONY: qualify baseline test verify mutants reproduce run plot
.NOTPARALLEL:
qualify: baseline test verify mutants reproduce
	@echo "II-M08 QUALIFIED: fixed-world robust information hierarchy, adaptive stopping, history-tree pricing and numerical certificates"
baseline:
	cd baseline && shasum -a 256 -c INPUT-SHA256SUMS
test:
	$(R) --vanilla tests/test-core.R
verify:
	$(R) --vanilla verify.R expected
mutants:
	$(R) --vanilla tests/test-mutants.R
reproduce:
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT HUP INT TERM; \
	  $(R) --vanilla run.R "$$tmp" config; \
	  for f in expected/*.csv; do cmp "$$f" "$$tmp/$$(basename "$$f")"; done; \
	  echo "PASS: ten fresh CSVs byte-identical to independently verified frozen expected outputs"
run: baseline
	$(R) --vanilla run.R results config
plot:
	$(R) --vanilla plot.R results-plots/II-M08-information.png
