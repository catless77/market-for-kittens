# The Market for Kittens II — II-M21

Executable R research milestone: **Scalable multi-objective
optimization over large uncertainty sets** (0.21.0-research,
2026-12-28).

Read RESEARCH-NOTE.md for findings, MODEL.md for assumptions and
certificate derivation, SOURCES.md for provenance. Use base R and
the frozen prior inputs; no new package installation or network
is required for qualification.

    make baseline
    make test
    make verify
    make mutants
    make reproduce
    make qualify
    make plot

The independent J3 reference explicitly replays all closure
trajectories for the three revised slices. The J2 reference
checks all group bounds and master policy certificates, with
exact fallback only when a group cannot be certified by the
bound. The core test forces a fallback and omitted-path witness.
Qualification can take time depending on the machine.

Output directories:

- expected/: all 16 J2 production and report CSVs, including
  group_bounds.csv (per candidate/group certificate),
  rounds.csv (expanded vs covered-unexpanded trajectory counts),
  separation.csv (attaining real-world witnesses), dual.csv,
  support.csv, rules.csv, intervals.csv, regions.csv,
  endpoints.csv, floor_frontiers.csv.
- refinement/: all 18 J3 refinement/report CSVs, including
  residuals.csv: exact original M20 floor identities, old/new
  support bounds, mixture witnesses and intersected intervals.
- combined/: three CSV summaries, covering the 14 designated
  slices and 182 original floors, with explicit provenance.
  Only the three M20 residual floor intervals are replaced;
  unchanged floor rows retain their prior certificates.
  The revised slices' preference envelopes use the tighter
  J3 refinement where supplied.
- preview/: illustrative J2 frontier graphic, not a numerical
  oracle; rendering can differ across platforms.

All 37 CSV files are compared byte-for-byte in reproduction.
M19's original 30 cells are unchanged. The model is constructed,
not calibrated; focal applications remain truthful. It does
not estimate real hiring probabilities, validate a particular
company's claims, or identify optimal real-world résumé behavior.
