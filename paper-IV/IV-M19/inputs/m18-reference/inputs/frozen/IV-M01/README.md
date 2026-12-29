# The Market for Kittens IV — IV-M01
**Research inception and matched finite baseline** · 2026-12-28 · v0.1.0-research

- RESEARCH-PROTOCOL.md: scope, corrected taxonomy, literature, hypotheses, roadmap and stopping rule.
- MODEL.md: timing, exact model, accounting, reference and constructed counterexamples.
- model.py / verify.py: Python-standard-library model and independent implementation.
- inputs/: finite constructed worlds and frozen M38 worked example.
- m01-results/: exact-model outputs formatted to 12 decimal places.
- verification/: fresh M38 qualification receipt and local tests.
- SOURCE-PINS.sha256: frozen predecessor file identities (paths relative to repository root).
- SHA256SUMS: sealed IV-M01 payload inventory.

Run `make qualify` with Python 3 and standard shell/Make utilities. It verifies all checksums, runs the independent state-mass replay and seven semantic mutations, and regenerates all four CSVs in a new temporary directory for byte comparison. For predecessor custody use `make source-check REPO=/path/to/market-for-kittens` (may take a few seconds). No outside packages, datasets or networks required. `make qualify` does not rerun M38's full computational experiments. The included M38 qualification receipt is a fresh report-level run; the standalone IV-M01 test reproduces only the named anchor.

This package is a methodological research start, not a finished paper, empirical claim, worker strategy recommendation, or journal submission. See the protocol for all deferred mechanisms.
