# The Market for Kittens II — II-M20

Executable R research milestone: **Cross-objective robust policy
trade-offs and decision regions** (0.20.0-research, 2026-12-28).

Start with RESEARCH-NOTE.md for the findings and caveats, MODEL.md
for the mathematics, and SOURCES.md for inherited provenance.
Use base R and the frozen prior milestones (no network or new
package installation required; see inherited model dependencies).

    make baseline
    make test
    make verify
    make mutants
    make reproduce
    make qualify
    make plot

The independent verifier enumerates all closure sequences in
J1/J3; qualification may take time depending on the machine.
The 17 expected CSVs are frozen and reproduction compares all
of them byte-for-byte. The preview PNG is illustrative, not a
numeric oracle; image rendering can differ across platforms.

Key outputs (expected/):

- design.csv, coverage.csv, oracle_groups.csv, warm_rows.csv:
  slice definition, exact support coverage, omniscient oracle
  checks and inherited adverse master rows.
- rounds.csv, support.csv, rules.csv, dual.csv, first_actions.csv,
  group_extrema.csv, separation.csv: robust master certificates,
  feasible policies, full trajectory extrema and row admissions.
- queries.csv, intervals.csv, slices.csv: adaptive preference
  queries and continuous supported-score certificate intervals.
- regions.csv: best observed witness regions, not unique exact
  optimal policy switches.
- floor_frontiers.csv: fixed employment floor bounds and
  infeasibility decisions, including three wider BOUNDED intervals.
- endpoints.csv: separately optimized E and U endpoints.

The M19 30-cell result is inherited unchanged. New conditional
frontiers cover eight slices of J1/J3, not J2 or the full
four-dimensional Pareto frontier. All parameters and outcomes
are constructed; the model does not estimate actual labour
market probabilities or justify deception.
