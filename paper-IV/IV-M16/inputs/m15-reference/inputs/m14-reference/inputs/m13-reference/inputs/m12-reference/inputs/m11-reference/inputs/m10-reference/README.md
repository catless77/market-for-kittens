# The Market for Kittens IV — M10
## Joint continuous pool and attribution investment

Read RESEARCH-NOTE.md for the model, proof and interpretation.
Requires Python 3 (standard library), Bash, make, shasum; no external packages,
network, stochastic seed, or new dynamic simulations.

    make source-check REPO=/path/to/market-for-kittens
    make -j3 qualify

The qualification checks the manifest, semantic tests and mutants, independent
raw-moment and full proof-cover audit (including M09 witness regressions), and
six byte-exact result CSVs freshly regenerated in a temporary directory.
To intentionally regenerate the data in a working copy before sealing, run
PYTHONDONTWRITEBYTECODE=1 python3 experiment.py.

- inputs/design.json: continuous pool domain [0,6/5], target absolute global
  objective gap 1/100000, fail-honest maximum proof depth and node budget.
- inputs/m09-reference/: complete frozen M09, including inherited M08/M07
  raw moments; all groups, team rates, schedules and technologies unchanged.
- model10.py: exact pure-region vertical arrangement, continuous suffix robust
  screening, fee envelopes, rational feasible witnesses and bound proof trees.
- experiment.py: complete roster, six CSVs, simultaneous near-optimality proof.
- audit.py: independent raw-moment/cell/leaf/witness checker, imports no solver.
- verify.py and test_mutants.py: behavioral tests, compiled semantic mutants.
- claims.py: research-note aggregate and directional claims tied to CSVs.
- m10-results/response-cells.csv: full exact vertical partition, weak pure
  responses, suffix screen, and cooperation across all later quality cells.
- m10-results/proof-leaves.csv: leaf paths per objective root, exact upper
  threshold or residual bound. Empty path is the root. 0/1 is the lower/upper
  split side, chosen deterministically by model10.split.
- m10-results/selection.csv: exact feasible contract, objective lower and
  certified upper bounds, M09 exact supremum and witness comparison.
- m10-results/proof-summary.csv: global decision proof coverage and counts.
- m10-results/conflict-summary.csv and conflict-proof.csv: dual-threshold
  exclusion, covering every productive suffix root (also covers cooperative).

All quantitative values and interval/line coordinates are rational strings.
Parse them with fractions.Fraction; long exact witness fractions are normal.
The proof bounds the supremum, not its attainment; near-optimal witnesses
are not necessarily maximizers. Attribution q remains a payout-mixture weight,
not a measured accuracy rate. The cost technologies are hypothetical.
