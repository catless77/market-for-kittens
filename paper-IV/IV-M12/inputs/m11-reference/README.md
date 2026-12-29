# The Market for Kittens IV — M11
## Certified institutional compromise frontier

Read RESEARCH-NOTE.md for the model, proof and interpretation.
Requires Python 3 (standard library), Bash, make, shasum. No external
packages, network, stochastic seed, or new dynamic simulations.

    make source-check REPO=/path/to/market-for-kittens
    make -j3 qualify

Qualification checks the sealed manifest, semantic tests and mutants,
independent raw-moment/cell/leaf/witness audit including replay of ALL 60
M10 benchmark proof covers, and six byte-exact result CSVs freshly regenerated
in a temporary directory. To intentionally regenerate in a working copy
before sealing, run PYTHONDONTWRITEBYTECODE=1 python3 experiment.py.

- inputs/design.json: common ratio floors (using max frozen M10 upper bounds),
  feasible anchors (using min M10 lower bounds), explicit exploratory focus,
  restricted-team cases, exact gap and fail-honest proof limits.
- inputs/m10-reference/: complete frozen M10 model, sources and results;
  640 raw moments inherited unchanged. M11 regenerates and compares every
  M10 response cell, then uses the frozen continuous contract domain.
- model11.py: constrained objective optimizer using M10 certified geometry
  and fee envelopes.
- experiment.py: complete frontier and restricted-team proof rosters.
- audit11.py: independent raw-moment verifier, importing only the frozen M10
  independently implemented audit, not a primary optimizer.
- verify.py, test_mutants.py: behavioral tests and compiled mutants.
- claims.py: exact aggregate and directional claims tied to CSV results.
- m11-results/frontier.csv: 410 screen-specific constrained optimal-value
  bounds and actual feasible contracts; direction firm_floor maximizes J,
  welfare_floor maximizes F. Field level is a fraction of the common upper bound,
  or 'anchor' = common feasible lower bound. Field floor_share_guaranteed is at
  least the ratio of each true screen-specific optimum. Actual objective
  shares have lower/upper bounds. Fields objective_loss_* bound the optimal
  proportional sacrifice relative to the unconstrained optimum.
- m11-results/frontier-bands.csv: certified monotone brackets for every
  point between consecutive floor knots. Width is NOT uniformly 1e-5.
- m11-results/proof-summary.csv and proof-leaves.csv: actual proof scopes
  and complete exact root/path cover. A productive proof can certify the
  cooperative subset when an independently checked cooperative witness
  closes the gap. A level may have a separate cooperative proof if needed.
- m11-results/team-restriction-summary.csv and team-restriction-proof.csv:
  detailed zero-team-menu simultaneous-threshold checks, including actual
  common witnesses or complete exclusion.

All quantitative values and interval/line coordinates are rational strings.
Parse with fractions.Fraction; long exact witness fractions are normal.
The proof bounds constrained suprema, not attainment or a unique exact
Pareto-efficient contract. No interpolation or exact-discontinuity claim is
made between floor knots. Attribution q remains a payout-mixture weight, not
measurement accuracy. Cost curves are hypothetical.
