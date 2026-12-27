# The market for IT career mentoring — M16 joint-review revision

**Version:** 0.16.0-review (2026-12-27). Anonymous working authorship.

Technical manuscript for controlled review. **Not authorized for public release.** Empirical claims are scoped to published content. Numerical results are conditional envelopes and constructed worlds, not population estimates, confidence intervals, or causal estimates. Do not interpret sensitivity-grid frequencies as observed or posterior probabilities. Neither allegations of misconduct nor claims of market-wide benefit are verified by these public inputs.

## Contents

- `paper.tex` — journal-style manuscript, derivations, captions, evidence register, sensitivity design, empirical target checklist and disclosures.
- `references.bib` — BibLaTeX references with DOIs and original source URLs.
- `paper-data.R` — builds LaTeX result bindings and vector figures from verified CSVs; also cross-checks the displayed potential-outcome witnesses and source-deletion counts.
- `generated/` — pre-generated bindings and plots.
- `public-package/` — unchanged M14 public-only package, including source register, explicit numerical anchors, model, separately implemented checker, expected nine CSV tables and technical report, comparison utility and inventory manifest.
- `Makefile` — verification, reproduction and manuscript compilation.

## Build

Requires R >= 4.3 (base R only; qualified with 4.5.3), GNU Make, and a modern TeX Live installation with LuaLaTeX, Biber, Libertinus OpenType fonts, fontspec, unicode-math, biblatex and the usual article/publishing packages. A full MacTeX installation includes the necessary TeX toolchain. On macOS, if using Homebrew, `brew install --cask mactex` is one installation option; use your existing R (e.g. the Nix-installed Rscript). A fresh installation is unnecessary if these commands already work:

```sh
Rscript --version
/Library/TeX/texbin/lualatex --version
/Library/TeX/texbin/biber --version
```

From the extracted manuscript root:

```sh
make verify      # inventory and expected outputs, independent checker
make reproduce   # new temporary run; verify and byte-compare expected outputs
make paper       # rebuild bindings/figures from those verified expected outputs and compile
open build/paper.pdf  # macOS
```

On other systems, set `TEXBIN` to the TeX Live binary directory (or `TEXBIN=` if the tested tools are already on PATH). Run in a UTF-8 environment; the Makefile uses en_US.UTF-8, consistent with the qualified macOS build. No external data or packages are fetched by the computational run. Once system dependencies are installed, the paper builds offline. Numeric outputs should reproduce; PDF byte identity across tool versions or runs is not guaranteed because PDF creation metadata and rendering can vary. The supplied expected CSVs and report are independently checked before each build. If the exact byte comparison differs across R versions or platforms, inspect the discrepancy; do not silently waive it.

## Scope and pre-release checks

The public companion deliberately excludes private transcripts, individual tariff datasets and earlier private simulation inputs/results. This paper is not a retrospective preregistration or a new estimate of actual prevalence. Verify current and historical source material, translations and source rights separately; the manifest verifies bytes, not external facts. Independent human statistical and industry review, factual-response opportunity for affected parties, funding/conflict/AI disclosures, rights-holder approval (including proposed reuse terms), and release authorization remain outstanding. See the manuscript declarations and `public-package/REUSE.md`. This is not a legal determination or an instruction to make hiring decisions about named people.

## M15 review revision (2026-12-27)

This directory is a new review candidate derived from M14 paper source at
a60308e452fb731e89fd366dadc9ba9d865504db. The M14 public-only package is
unchanged. This is not a new release, a new population estimate, or independent
human peer review.

New files:
- `frontier.R`: generates majority, exposure, causal sign and policy frontiers,
  plus the four-package linked incentive witness and a conditional employer
  screening comparison; uses only the frozen M14 anchors and explicit scenario
  assumptions.
- `verify-frontier.R`: independent checks of threshold boundaries, count
  feasibility, witness calculations, and manuscript bindings, without sourcing
  the generator.
- `generated/*_frontier.csv`, `dual_market.csv`, `employer_screen.csv`,
  `remedy_boundary.csv`, `frontier-values.tex`, `majority-frontier.pdf`:
  new review outputs.

Run `make frontier` then `make paper` (which includes both the frozen M14
verification and M15 generation/checking). `make reproduce` reproduces the old
M14 data and regenerates the new frontiers. The M15 calculations are deliberately
not a calibrated equilibrium or a claim that restrictions are plausible for 2R.

Optional additional public assurance:

```sh
make frontier-reproduce  # fresh calculation, independent verification, byte comparison of CSV/TeX
make frontier-mutants    # each mutated calculator must execute; independent verifier must reject
```

These mutation cases exercise the new M15 generator and checker, not a claim
about all conceivable errors or a substitute for expert review.

## M16 joint-review revision (2026-12-27)

This is the separate M16 control candidate, derived from the delivered M15 source archive after checksumming its original contents. The earlier M15 document is retained verbatim as `M15-technical-manuscript.tex` with its first response as `M15-REVIEW-RESPONSE.md`; `M15-INPUT-SHA256SUMS` is an input receipt, not the current package inventory (those files were renamed and the M16 main manuscript/bibliography updated). The original M14 public package and M15 calculators/checkers are unchanged. The new `paper.tex` is a shorter methodological case-study manuscript, with M16 response sensitivity and a matched truthful-training demonstration.

New files:
- `review16.R`, `verify-review16.R`, `test-review16-mutants.R`: exact nearest/truncation alternatives, joint absolute/relative response restrictions, symmetric majority/minority dispositions, truthful skills/capacity comparison; separate independent verification and executable semantic controls.
- `generated/rounding16.csv`, `firm_rounding16.csv`, `participation16.csv`, `truthful_skills16.csv`, `review16-values.tex`, `majority-frontier16.pdf`: generated data and manuscript bindings.
- `SOURCE-AUDIT.md`, `source-notes/`, `SOURCE-NOTES-SHA256SUMS`: publicly locatable evidence plus candidate and archive-attempt log. Hashes cover author notes, NOT origin web pages.
- `REVIEW-RESPONSE.md` and `RELEASE-READINESS.md`: joint point-by-point adjudication, disclosures, reporting readiness and proposed factual-response request (not sent).

```sh
make verify
make reproduce
make frontier-reproduce frontier-mutants
make review16-reproduce review16-mutants
make paper
shasum -a 256 -c SOURCE-NOTES-SHA256SUMS
```

All calculations are still conditional; no real outcome effect is identified. No source was publicly archived or stakeholder contacted as part of this review revision. The source archive includes the older technical manuscript for detail, not as the candidate paper. The final package inventory is M16-SHA256SUMS; verify it before regeneration (plots may contain nondeterministic metadata).
