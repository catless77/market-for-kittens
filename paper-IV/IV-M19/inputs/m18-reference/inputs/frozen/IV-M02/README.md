# The Market for Kittens IV — IV-M02
**Dynamic representation, discovery, reputation and career recovery** · 2026-12-28 · v0.2.0-research

IV-M02 inherits the frozen II-M27 truthful engine used in II-M38 and IV-M01's
exact first experiment. It extends the public-history model to repeat searches,
ordinary separation/re-entry, genuine skill/evidence, bridge work, outside work,
distress/recovery, dated discovery and explicitly shared reputation records.

- MODEL.md: timing, state, primitives, event kernels, institutions, fixed policies and claims.
- RESEARCH-NOTE.md: matched results, interpretation, limits and M03 admission.
- SOURCES.md: frozen source identity, literature and empirical non-identification.
- model.py: exact fractions; public controller sees observable state and feasible actions only.
- verify.py: replay of ten frozen II policy-world cases (588 histories), exact M01 reduction (39 cases), event witnesses, exact path/aggregate checks.
- capture-II.R: read-only replay of selected archived II-M27 deterministic columns with the unmodified original graph. Does not optimize.
- inputs/ii-reference/: original-R capture of selected rule/context/world and every reached history; no claim of full-world replay.
- inputs/m01-reference/: exact copies of frozen M01 model and constructed worlds.
- inputs/constructed-extension.json: declared IV additions (all synthetic).
- m02-results/: all comparisons and reduction receipts.
- verification/: fresh execution receipts.

Run with Python 3 (standard library), bash, make and SHA-256 utilities:

    make qualify

This regenerates the outputs from a temporary copy and compares all five CSVs
byte-for-byte. The optional source replay additionally needs base R and the
actual repository, verifies original manifests and invokes the frozen R graph:

    make source-check REPO=/path/to/market-for-kittens
    make source-replay REPO=/path/to/market-for-kittens

The input captures are sufficient for standalone replay. The original R code
and all selected source manifests are pinned at installation; no numerical
change is made to Paper II or IV-M01. Nothing is optimized at this milestone.
