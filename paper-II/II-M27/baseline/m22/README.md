# The Market for Kittens II — II-M22

Executable R research milestone: **Structural sensitivity and
strategy stability** (0.22.0-research, 2026-12-28).

Read RESEARCH-NOTE.md for findings, MODEL.md for assumptions and
certificate derivations, SOURCES.md for provenance. Use base R
and the frozen prior inputs; no new package installation or
network is required for qualification.

    make baseline
    make test
    make verify
    make mutants
    make reproduce
    make qualify
    make plot

The independent J1/J3 reference replays every closure trajectory
for every candidate; for J2 it checks the full group certificates
and exact fallback if required. The scope is intentionally
larger than M21, so complete qualification can take time.

The 22 expected CSVs include:

- design.csv, contexts.csv, coverage.csv: declared 35-case design,
  stop utility, exact full support counts.
- rounds.csv, support.csv, rules.csv, dual.csv, first_actions.csv,
  group_bounds.csv, separation.csv, queries.csv: weighted-score
  master certificates, fixed-world separation and actual policies.
- endpoints.csv, advantages.csv: independently optimized employment
  and utility endpoints, finite-preference score and material
  advantage relative to immediate stop.
- preference_thresholds.csv: raw continuous material preference
  threshold brackets from the six anchors.
- threshold_order.csv, tightened_thresholds.csv: inherited M20/M21
  support augmentation and provably valid nested path/outside
  order propagation. Ten brackets <=0.05 wide; 25 wider finite.
- contrasts.csv, support_contrasts.csv, threshold_contrasts.csv:
  matched reoptimized case comparisons, including both raw and
  tightened preference bounds.
- outside_thresholds.csv: monotonic Lipschitz bounds on the
  continuous outside-reward threshold, in [0,0.36] or censored.
- interactions.csv, stability.csv: four-corner interaction bounds
  and counts across the declared cases, not empirical frequencies.

All 22 frozen output CSVs are compared byte-for-byte in
reproduction. preview/II-M22-sensitivity.png is a visualization
of these certificates and discrete probes, not a numeric oracle.
Image rendering may differ across platforms.

M21's prior designated design is preserved, not re-solved under
the new assumptions. M22 deliberately omits regret constraints
under altered inputs, does not calibrate market parameters, and
does not enumerate a continuous full preference frontier for
all perturbations. Focal applications remain truthful.
