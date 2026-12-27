R = Rscript
export LC_ALL := C
export LANG := C
.PHONY: qualify baseline test verify mutants reproduce run plot
.NOTPARALLEL:
qualify: baseline test verify mutants reproduce
	@echo "II-M10 QUALIFIED: exact conditional affine frontiers, independently bounded interval endpoints, matched-world robustness, M09 correspondence"
baseline:
	cd baseline && shasum -a 256 -c INPUT-SHA256SUMS
	bash tests/check-baseline.sh
test:
	$(R) --vanilla tests/test-core.R
verify:
	$(R) --vanilla verify.R expected config
mutants:
	$(R) --vanilla tests/test-mutants.R
reproduce:
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT HUP INT TERM; \
	  $(R) --vanilla run.R "$$tmp" config; \
	  for f in expected/*.csv; do cmp "$$f" "$$tmp/$$(basename "$$f")"; done; \
	  echo "PASS: nine fresh CSVs byte-identical to independently verified frozen outputs"
run: baseline
	$(R) --vanilla run.R results config
plot:
	$(R) --vanilla plot.R results-plots/II-M10-frontiers.png
