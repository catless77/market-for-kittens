# The Market for Kittens II — II-M35

**Robust Career-Entry Planning under Persistent Market and Preference Uncertainty**  
**v0.35.0-review** · 2026-12-28 · Project attribution: Kedi Nekovič (author declarations pending)

Major revision after the three critiques of M34. The paper is a constructed
decision-analysis case study, not a labour-market estimate, prescription for
fabrication, or independent human-reviewed publication.

## Read and review

- `paper.pdf`: revised 24-page manuscript, including central model and algorithm appendices.
- `paper.tex`, `model-appendix.tex`, `new-analysis.tex`, `det-ref.tex`: editable sources.
- `REVIEW-RESPONSE.md`: 15 issue families, responses and remaining limitations.
- `REVIEWER-GUIDE.md`, `SOURCES.md`, `RESEARCH-NOTE.md`: claim/evidence map, provenance and stopping rule.
- `VERIFICATION-RESULTS.txt`, `verification/`: executed checks and logs.

## Reproduce the report

Run in this directory (base R, Python 3, Ghostscript, make; pdfLaTeX to rebuild):

    make qualify
    make pdf

The first command verifies the selected evidence (241 files plus 33 original
manifest copies), the fresh result hashes and report semantics; regenerates
and byte-compares report artifacts, two vector figures and the new analysis
CSVs; exercises nine inherited and eight new report-layer semantic mutants;
and checks PDF text and numbering. The second compiles the sealed LaTeX source
twice into build/paper.pdf (does NOT overwrite the sealed PDF).

## Replay the fresh experiments

With the original Git repository containing II-M27 and its associated modules,
and the model's R solver dependencies installed:

    make replay-new M27=../II-M27

This runs the joint-score full-support comparison, controlled sensitivity
and scalar zero-cap rectangular DP in a temporary directory, validates the
result rows and compares every freshly emitted CSV byte-for-byte. The operator
can override M27 with an absolute path. Two executions on the same recorded
engine reproduced all 51 fresh CSVs; version/platform serialization differences
need inspection before concluding a substantive discrepancy.

The full prior programme through M33 is **not rerun** by these commands.
Evidence is exact selected source/CSV material and original manifests, not a
complete standalone executable copy of all earlier modules. Their complete
execution requires the original repository and milestone-specific commands.

The new objective and sensitivity code reuse the established graph, pricer
and evaluator; the rectangular variant implements a distinct scalar recursion.
The comparison and sensitivity are limited to one context, not all 36. See
the paper and response for other residuals. All new large-world bounds remain
numerical, not rational certificates.
