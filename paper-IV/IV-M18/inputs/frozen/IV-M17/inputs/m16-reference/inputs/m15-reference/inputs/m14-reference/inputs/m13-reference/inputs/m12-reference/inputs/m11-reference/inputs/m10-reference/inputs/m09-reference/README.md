# The Market for Kittens IV — M09
## Endogenous attribution investment under uncertain delivery

See RESEARCH-NOTE.md for the model, exact results, qualification and limitations.
Requires Python 3 (standard library), Bash, make, shasum. No external packages,
network, stochastic seed, or new dynamic simulations.

    make source-check REPO=/path/to/market-for-kittens
    make -j3 qualify

'qualify' validates the manifest, semantic tests and mutants, independent audit
(including predecessor fixed-contract bands), and byte-exact regeneration of the
five CSVs in a temporary directory. To regenerate intentionally in the payload
(before sealing), run PYTHONDONTWRITEBYTECODE=1 python3 experiment.py.

- inputs/design.json: finite menu of pools, rates and schedules; continuous
  hypothetical investment cost technology; five robust uncertainty groups.
- inputs/m08-reference/: frozen, complete IV-M08 directory, including M07 input
  moments. No change to predecessor rules or outcomes.
- model9.py: interval solver, suffix robustness, participation and exact maximin.
- experiment.py: complete experimental roster and selection generator.
- audit.py: independent raw-moment checker and frozen-band regressions.
- verify.py, test_mutants.py: semantic tests and compiled single-site mutants.
- m09-results/response-cells.csv: exact delivered-quality cell partition and
  complete pure fixed-rule response set per scenario.
- m09-results/investment-regions.csv: one interval per floor cell and technology;
  status, cooperating flag, worst expected false victims, exact feasible
  q0 interval and both objective suprema/attainment sets.
- m09-results/policy-summary.csv: group/schedule/team rate/pool/technology/screen
  summaries (including empty feasible sets).
- m09-results/selection.csv: group/technology/screen/objective global within-menu
  outcome, exact program supremum and fixed-contract witness. The near-witness
  choice is not a maximizing contract.
- m09-results/maximizing-cells.csv: complete set of cells tying at the program
  supremum, with exact admitted and attaining intervals (blank if unattained).

All CSV numeric quantities and interval endpoints are exact rational strings;
use fractions.Fraction. Parentheses are excluded endpoints; square brackets
are included; a blank interval is empty. The q0 interval is a guarantee
floor, not the realized q; the guaranteed realized band is [q0,1].
