# The Market for Kittens II — II-M24

Executable base-R research milestone: **Strategy-class dominance and
robust action frontiers** (0.24.0-research, 2026-12-28).

Read MODEL.md (definitions, class constraints, certificates),
RESEARCH-NOTE.md (findings), and SOURCES.md (provenance). The package
uses the manifest-bound M23 baseline subset and inherited configuration.
No packages or network access are required during qualification.

    make baseline
    make test
    make verify
    make mutants
    make reproduce
    make qualify
    make plot

The independent optimiser verifier expands every actual closure
trajectory from raw relations, verifies global class-restricted dual
pricing and exact world replay, validates risk path certificates and
the analytic outside option. A separate independent report verifier
validates all affine-root crossings, all ordered pair intervals, and
open-cell rankings. Clean reproduction compares all 21 CSV tables
byte-for-byte; the PNG is descriptive, not a numerical oracle.

Expected output:
- design, regimes, coverage, warm_seed: first-action design, fixed
  stress and world coverage, actual inherited seed IDs.
- feasibility, risk_rules: exact pathwise class risk floor and witness.
- queries, rounds, master, support, rules, dual, first_actions,
  separation: class-optimal certificates and actual world admissions.
- frontiers: four anchor supports for each feasible class and flex.
- best_pure, class_gaps: pure class vs flexible value and exclusion.
- envelope_gaps: maximum upper-chord/lower-witness width per segment.
- dominance_intervals, ranking_intervals: all certified pairwise
  superiority intervals and continuous open-cell rankings, with
  unresolved regions preserved.
- class_thresholds: continuous material-exit-threshold brackets,
  including infeasible and never-material statuses.

M24 covers only the constructed J3 four-period model, two liquidity
levels and nominal or hidden finite joint stresses. Focal applications
are truthful. A class is restricted only at the first action;
recourse thereafter is unrestricted. A dominated pure class may still
appear within a better flexible lottery. No prevalence/causal claim,
new empirical data, regret ceilings or globally closed continuous
class frontiers.
