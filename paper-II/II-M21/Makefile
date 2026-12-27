SHELL := /bin/bash
export LC_ALL := C
export LANG := C
.PHONY: baseline test verify mutants reproduce qualify plot
baseline:
	bash tests/check-baseline.sh
test:
	Rscript tests/test-core.R
	Rscript tests/test-exact-real.R
verify:
	Rscript verify.R expected
	Rscript verify-report.R expected
	Rscript verify-refinement.R refinement
	Rscript verify-report.R refinement
	Rscript verify-residuals.R refinement
	Rscript verify-combined.R combined
mutants:
	Rscript tests/test-mutants.R
reproduce:
	@tmp=$$(mktemp -d /tmp/kittens-II-M21.XXXXXX); trap 'rm -rf "$$tmp"' EXIT; Rscript run.R "$$tmp/j2" && Rscript baseline/m20/report.R "$$tmp/j2" && diff -qr expected "$$tmp/j2" && Rscript refine.R "$$tmp/j3" && Rscript baseline/m20/report.R "$$tmp/j3" && Rscript residuals.R "$$tmp/j3" && diff -qr refinement "$$tmp/j3" && Rscript combine.R "$$tmp/j2" "$$tmp/j3" "$$tmp/combined" && diff -qr combined "$$tmp/combined" && echo "II-M21 reproduction: all 37 CSV tables byte-identical"
qualify: baseline test verify mutants reproduce
plot:
	Rscript plot.R expected preview/II-M21-frontiers.png
