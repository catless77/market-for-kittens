# The Market for Kittens II — II-M11
## Dynamic career entry under persistent strategic market uncertainty

Executable, **constructed** finite-horizon case study. Not empirical estimates, individual advice, or evidence about any named company. Extends M10's strategic equilibria into an individual decision problem; does not claim a new dynamic equilibrium.

Run from this directory with base R (no package installation):
 
    make qualify
    make plot

The qualification consists of frozen baseline custody checks, core assertions, independent full-table verification, semantic corruption tests, and an isolated byte-identical reproduction. `Rscript run.R results` writes a fresh output directory; `Rscript verify.R results` independently verifies the full grid. `Rscript run.R scratch config high_heavy_J2_B26:5` is a single-case debugging run (not accepted by the full-grid verifier). No network needed. Edit CSVs in a separate config directory for exploration (the independent verifier checks the same supplied configuration; canonical tests intentionally pin the delivered fixture). The horizon is fixed at four; arbitrary parameters outside the designed domain may fail validation or numerical certification.

- [MODEL.md](MODEL.md): mathematical model, primitives, objectives, algorithms and limits.
- [RESEARCH-NOTE.md](RESEARCH-NOTE.md): decision-relevant results and nonclaims.
- [SOURCES.md](SOURCES.md): input custody and methodological references.
- `baseline/`: verbatim M08 simplex and M10 selected materials, source manifests; no dependence on sibling directories.
- `R/`: producer; `tests/reference-*.R` and `tests/audit.R`: independent queue/history/primal/dual reconstruction.
- `expected/`: seventeen canonical CSV files. See MODEL for schemas.
- `preview/II-M11-dynamic.png`: canonical plot.

The focal entrant may wait, search truthfully, build evidence, improve skill, acquire a signal, stop if an outside option is available, or recover from financial distress. Rivals' M10 choices include inaccurate applications where those equilibria admit them. No focal inaccurate action is made available: the model asks how truthful entrants can react, not how to fabricate claims.

No probabilities over the candidate environments are assumed. All reported findings are conditional on the specified finite set and dynamic assumptions, not statistical confidence statements. A certificate qualifies the solved model, not the truth of its parameters.
