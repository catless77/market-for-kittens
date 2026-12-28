# The Market for Kittens II — II-M37

**Career Entry under Liquidity Constraints and Uncertain Objectives**  
**v0.37.0-review** · 2026-12-28 · Kedi Nekovič (project attribution; author declarations pending)

This bounded revision addresses three re-reviews of M36. It adds full-world fixed-policy retention diagnostics, two matched fractional-ledger contrasts with rescaled controls, exact theoretical counterexamples, participation curves, numerical-margin sensitivity, and presentation repairs. No broad preference-regret extension or real-world calibration is claimed.

## Read and reproduce

- paper.pdf: revised paper; editable LaTeX in paper.tex and included sources.
- REVIEW-RESPONSE.md: dispositions of the three reviews; older response letters retained.
- reviewer-input/: substantive text of the three selected re-reviews; temporary signed source links removed.
- m37-results/: four full-support numeric ledger optimization results and two fixed-policy retention replays; SHA-256 manifest M37-RESULTS-SHA256SUMS.
- generated/: all report artifacts including scope-participation.pdf and new classification/retention tables.
- VERIFICATION-RESULTS.txt, verification/: execution receipts.
- SOURCES.md and REVIEWER-GUIDE.md: provenance and scope.

Standalone report check requires base R, Python 3, Ghostscript, make and standard system utilities:

    make qualify
    make pdf

The qualify target verifies 252 selected files against 33 original milestone manifests, M35 and M37 result digests, exact regenerated artifacts, prior and new semantic mutants, and PDF sanity checks. The pdf target compiles into build/paper.pdf without overwriting the sealed PDF.

## Optional computational replay

Use the separately distributed, unchanged market-for-kittens-II-M36-replay-engine.zip (exact M27/M28 engine modules). Extract it alongside the M37 milestone archive in an empty directory, so paper-II/II-M27, II-M28 and II-M37 are siblings. Or use the equivalent in-repository modules:

    cd paper-II/II-M37
    make replay-m37
    make replay-new
    make replay-astra-root

The replay-m37 target re-executes four full-world scalar queries and both retention witnesses, compares exact emitted CSVs. The other targets repeat M35 sensitivity and joint/rectangular scalar comparisons, and M28 independent complete root pricing/replay plus Astra's original check. Full M29–M33 production re-optimization requires the original modules and is not included in the replay-engine archive.

Override M27/M28 with explicit paths if needed. No external publication, author declarations, or Git commits are implied.
