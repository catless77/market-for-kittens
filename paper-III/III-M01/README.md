# The Market for Kittens III — III-M01

**When remedies and reputation interact: selection, contract risk and truthful career decisions in IT mentoring markets**  
v0.1.0 · 2026-12-28 · Controlled review candidate, no empirical verdict.

- RESEARCH-PROTOCOL.md: complete working paper/prospective protocol and mathematical derivations.
- SOURCES.md: predecessor subject hashes, new evidence with limits and source families.
- RESPONSE-REQUEST.md: Russian invitation for factual correction, not sent.
- PAPER-I-ADDENDUM-DRAFT.md: proposed controlled revision, not merged into I-M20.
- model.R, run.R, verify.R: base-R implementation and independent checks.
- test-mutants.sh: optional six semantic mutation rejection checks (sh and R).
- data/: two entirely synthetic witness datasets; no personal records.
- generated/: six generated CSVs; fee scenarios contain only arithmetic on *reported, unverified* price menu terms. Do not use any output as a real-world estimate or recommendation.
- VERIFICATION.txt and SHA256SUMS: executed checks and file identities.

## Reproduce

From the directory containing this README:

    Rscript run.R
    Rscript verify.R

Or use `make qualify` to reproduce CSVs in a fresh temporary directory, compare byte-for-byte, and run independent checks. The code needs only base R (tested with R 4.5.3); the optional reproducibility target requires make and common shell tools. No network, external solver, package installation, or Paper I/II engine needed. The numerical fee and career computations use floating point; finite ratio comparisons use integer-valued cross products within explicit exact-double range limits. These are conditional scenario checks, not estimates/confidence intervals or an independent formal proof.

No public repository has been created or publication sent. Names in the source register concern public source attribution; the individual testimony is unverified. External publication needs accountable author review, independent methodological and factual review, privacy/copyright assessment and license/release approval. No private evidence or images included.
