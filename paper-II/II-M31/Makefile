SHELL := /bin/bash
export LC_ALL := C
export LANG := C
.PHONY: baseline test verify mutants reproduce qualify plot
baseline:
	bash tests/check-baseline.sh
test:
	Rscript tests/test-core.R
	Rscript tests/test-lp.R
verify:
	bash verify-panels.sh expected
mutants:
	Rscript tests/test-mutants.R
reproduce:
	@tmp=$$(mktemp -d /tmp/kittens-II-M31.XXXXXX); trap 'rm -rf "$$tmp"' EXIT; bash run-panels.sh "$$tmp" && Rscript report.R "$$tmp" && diff -qr expected "$$tmp" && echo "II-M31 reproduction: all CSV tables byte-identical"
qualify: baseline test verify mutants reproduce
plot:
	Rscript plot.R expected preview/II-M31-adaptive-cost-frontier.png
