# The Market for Kittens II — II-M36

**Career Entry under Liquidity Constraints and Uncertain Objectives**  
**v0.36.0-review** · 2026-12-28 · Project attribution: Kedi Nekovič (author declarations pending)

Focused major revision responding to Astra, after the M35 responses to three prior critiques. The paper is a constructed conditional decision-analysis case study, not a labour-market forecast, evaluation of fabrication returns, or independently human-reviewed publication.

## Read and review

- paper.pdf: revised manuscript, including central model and algorithm appendices.
- paper.tex, model-appendix.tex, new-analysis.tex, det-ref.tex, corruption-extension.tex: editable manuscript sources.
- REVIEW-RESPONSE.md: ten response families for Astra; REVIEW-RESPONSE-M35.md: earlier AI reviews.
- REVIEWER-GUIDE.md, SOURCES.md, RESEARCH-NOTE.md: claims, exact evidence, and stopping rule.
- VERIFICATION-RESULTS.txt and verification/: executed checks and logs.

## Reproduce the report (standalone)

With base R, Python 3, Ghostscript, make and standard system utilities:

    make qualify
    make pdf

The first command verifies the selected evidence (252 source files plus 33 original manifests), local reviewer-plan extraction, M35 result hashes, exact regenerated report artifacts and all 25 semantic mutants. No separate source repository or numerical solver package is needed. The second compiles LaTeX twice into build/paper.pdf (does NOT overwrite sealed paper.pdf).

## Replay the computational engines

The optional replay-engine ZIP contains exact manifest-verified II-M27 and II-M28 standalone modules. Extract both archives into the same empty directory so paper-II/II-M27, II-M28 and II-M36 are siblings. For source tree installation inside the existing Git project, use install-II-M36.sh; there is no need to install or commit duplicate engine copies.

    cd paper-II/II-M36
    make qualify
    make replay-new
    make replay-astra-root

The first replay repeats all three M35 full-support experiments, including the 12-query sensitivity panel and the independent rectangular scalar DP. The second reruns the original complete M28 independent pricing and full-world verification (72 problems) and the original reviewed script, which includes the d02 fixed-policy full-world contrast. The M36 checker itself independently uses actual priced dual rows, checks the finite games and evaluates the witness bank with exact tree/vertex enumeration.

To run the original M27 reference verifier separately:

    (cd ../II-M27 && make verify)

Override M27/M28 with explicit paths if needed. The full predecessor programme through M33 is NOT rerun by these commands; evidence for M01–M26 and M29–M33 is selected and manifest-bound. Full computational replay of those earlier modules requires the versioned project and milestone-specific prerequisites. Do not claim exact rational certification or real-world performance.
