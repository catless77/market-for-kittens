.PHONY: qualify generate verify
generate:
	Rscript run.R
verify:
	Rscript verify.R
qualify:
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT; \
	  cp model.R run.R verify.R "$$tmp/"; cp -R data "$$tmp/"; \
	  (cd "$$tmp"; Rscript run.R; Rscript verify.R); \
	  diff -ru generated "$$tmp/generated"; echo 'PASS exact generated CSV replay'

mutants:
	./test-mutants.sh
