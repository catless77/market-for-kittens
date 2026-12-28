# The Market for Kittens II — II-M38

**Career Entry under Liquidity Constraints and Uncertain Objectives**  
**v0.38.0-review** · 2026-12-28 · Kedi Nekovič (project attribution; author declarations pending)

Final bounded editorial response to M37 re-reviews. No production model or predecessor numerical-result bytes changed. We add two matched fresh-hire evaluations and a 32-cell two-world upper-bound/feasible-witness ledger diagnostic that reproduces Astra's focused extensions; no new global optimization campaign.

## Read and reproduce

- paper.pdf: revised paper; editable LaTeX in paper.tex and included sources.
- REVIEW-RESPONSE.md: dispositions; older responses retained.
- reviewer-input/M37: text copies of supplied reviews, R listing, and editorial patch. Text retrieval may normalize bytes; no claim of original attachment byte identity. Temporary signed source links removed. The supplied R listing is retained for transparency, not run as an executable by the author in this milestone.
- m38-results/: 32 ledger bound rows and 2 fresh-hire witness rows with 16 per-regime rows; M38-RESULTS-SHA256SUMS.
- m37-results/, new-results/, evidence/: frozen M37 and predecessor evidence.
- VERIFICATION-RESULTS.txt, verification/: execution receipts.
- SOURCES.md and REVIEWER-GUIDE.md: provenance and scope.

Standalone report check requires base R, Python 3, Ghostscript, make and standard system utilities:

    make qualify
    make pdf

The qualify target verifies original evidence and numeric-result hashes, exact regenerated report artifacts, semantic mutants, the editorial source/evidence correspondence and PDF text checks. The pdf target additionally verifies unique labels, compiles into build/paper.pdf, verifies the resolved Table 2/12 mappings, and does not overwrite the sealed PDF.

## Optional computational replay

Use the separately distributed unchanged market-for-kittens-II-M36-replay-engine.zip (M27/M28 frozen engine). Extract alongside M38 so paper-II/II-M27, II-M28 and II-M38 are siblings. Or use equivalent in-repository modules:

    cd paper-II/II-M38
    make replay-m38
    make replay-m37
    make replay-new
    make replay-astra-root

The new target reconstructs a tiny two-world relaxation for each ledger setting and checks retained feasible lower witnesses, then replays both opening policies to verify the fresh-hire and retention floors; emitted CSVs compare byte-for-byte. The M37 replay target executes its original four optimization queries and two retention evaluations. Other targets repeat M35 sensitivity and joint/rectangular scalar comparisons, and M28 complete root pricing/replay plus Astra's original check. Full M29–M33 production re-optimization requires original modules; it is not included in the replay-engine archive.

Override M27/M28 with explicit paths if needed. No publication or journal submission is implied; author declarations and human review remain distinct.
