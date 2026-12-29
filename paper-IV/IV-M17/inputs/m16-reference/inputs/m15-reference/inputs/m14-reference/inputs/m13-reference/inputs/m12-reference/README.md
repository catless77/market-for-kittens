# The Market for Kittens IV — IV-M12
## Continuous team rewards and stability of the institutional threshold

Focus: H3 all worlds and records with uncertain costs, convex hypothetical
attribution fee, continuous team reward t in [0,1/20]. Other IV-M11
primitives remain frozen. Read RESEARCH-NOTE.md for methods and results.

Requirements: Python 3 (standard library), Bash, make, shasum. No network
access, external Python dependencies or stochastic generation required.

    make source-check REPO=/path/to/market-for-kittens
    make -j3 qualify

- inputs/m11-reference/: complete frozen M11 directory, including predecessor
  inputs, raw M07 moment ledger, M10/M11 proof and witness records.
- inputs/design.json: scope, absolute precision, original high-welfare
  thresholds, intermediate fixed rates and proof depth. The nine dense
  exploratory levels and counterfactual interval roster are explicit in
  experiment.py and independently checked in audit12.py.
- model12.py: exact outer relaxation on closed q0 intervals in (pool,team rate),
  mandatory and disjunctive necessary pure-response conditions, actual
  cooperative witness evaluator.
- experiment.py: complete roster, exact quality covers and data regeneration.
- audit12.py: independent raw-ledger reconstruction, direct weak pure
  quality interval analysis, separate clipping and recursion on all covers,
  exact floor provenance, old and new actual witnesses, derived output checks.
- verify12.py and test_mutants.py: targeted tests and compiled semantic mutants.
- test_certificates.py: six certificate/result semantic tamper cases (no manifest check).
- claims.py: exact research-note claim checks.
- m12-results/frontier.csv: 36 menu/floor decisions, productive upper and actual
  cooperative lower bounds; EXCLUDED means no productive contract at that
  welfare floor with nonnegative firm margin. Exclusions have no witness.
- m12-results/quality-cover.csv: complete exact interval/schedule cover; each
  EXCLUDED leaf has an exact firm threshold; NO_WELFARE_CAP excludes the
  schedule entirely by the physical welfare ceiling.
- m12-results/frontier-bands.csv: monotonic enclosures between 21 continuous
  high-welfare knots (not a uniform 1e-5 enclosure between knots).
- m12-results/comparison.csv: 12 matched M11 floors and old/new bounds on the
  frozen employer reference scale, with exact opportunity-gain brackets.

Run experiment.py in a writable working copy only for intentional regeneration.
All qualification targets reproduce into scratch or operate read-only. Source
checks validate the complete frozen predecessor chain. No earlier milestone
is overwritten by installation.
