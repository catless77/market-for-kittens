# The market for IT career mentoring — M14 research manuscript

**Version:** 0.14.0 (2026-12-27). Anonymous working authorship.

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
