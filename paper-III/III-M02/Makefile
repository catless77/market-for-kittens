.PHONY: qualify generate verify mutants
generate:
	Rscript run.R
verify:
	Rscript verify.R
qualify:
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT; \
	  (cd evidence && shasum -a 256 -c M38-SELECTED-SHA256SUMS); \
	  cp model.R run.R verify.R "$$tmp/"; cp -R data evidence "$$tmp/"; \
	  (cd "$$tmp"; Rscript run.R; Rscript verify.R); \
	  diff -ru generated "$$tmp/generated"; echo 'PASS exact generated CSV replay'
mutants:
	./test-mutants.sh
