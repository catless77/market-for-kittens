SHELL := /bin/bash
export LC_ALL := C
export LANG := C
.PHONY: baseline test verify mutants reproduce qualify plot
baseline:
	bash tests/check-baseline.sh
test:
	Rscript tests/test-core.R
verify:
	Rscript verify.R expected
	Rscript verify-report.R expected
mutants:
	Rscript tests/test-mutants.R
reproduce:
	@tmp=$$(mktemp -d "$${TMPDIR:-/tmp}/kittens-II-M13.XXXXXX"); trap 'rm -rf "$$tmp"' EXIT; Rscript run.R "$$tmp" && Rscript report.R "$$tmp" && diff -qr expected "$$tmp" && echo "II-M13 reproduction: all 24 CSV tables byte-identical"
qualify: baseline test verify mutants reproduce
plot:
	Rscript plot.R expected preview/II-M13-joint-ambiguity.png
