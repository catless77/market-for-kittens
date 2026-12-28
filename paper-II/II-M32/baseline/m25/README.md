# The Market for Kittens II — milestone II-M25

**Liquidity Thresholds and Adaptive Strategy-Frontier Refinement**
(0.25.0-research, 2026-12-28).

Self-contained R research snapshot extending II-M24. Five initial
cash levels, nominal/joint fixed-world supports, six forced pure
first actions and unrestricted flexible root. Certified risk floors,
adaptive preference-support optimization, continuous ranking intervals,
material participation brackets and finite-grid liquidity cutoffs.

Start with RESEARCH-NOTE.md, then MODEL.md for assumptions and
certificate derivations. Read SOURCES.md for provenance. All
outcomes are constructed finite-model sensitivity results, not
empirically estimated career probabilities. No fabrication model
or practical deception guidance is supplied.

## Run

Requires base R, Bash, make and shasum; no R packages. Run from this directory:

    make baseline
    make test
    make verify
    make mutants
    make reproduce
    make plot

Or `make qualify` for all qualification gates except plot.
To produce a fresh result without overwriting expected:

    LC_ALL=C LANG=C Rscript run.R /tmp/kittens-m25-output
    LC_ALL=C LANG=C Rscript report.R /tmp/kittens-m25-output
    LC_ALL=C LANG=C Rscript verify.R /tmp/kittens-m25-output
    LC_ALL=C LANG=C Rscript verify-report.R /tmp/kittens-m25-output

Fresh solves and full independent replay enumerate all fixed worlds
per query/round, so allow several minutes. No network access needed.
The separate reference code does not invoke the production solver
or report functions. See VERIFICATION-RESULTS.txt for actual results.

## Key output tables

- design, regimes, coverage, feasibility, risk_rules: exact domain and
  pathwise safety proof.
- warm_seed, queries, rounds, master, support, rules, dual,
  first_actions, separation: new query/round certificates and replay.
- base_frontiers, frontiers: inherited/new/analytic witnesses and
  certified bounds, origin and query identity.
- adaptive, refinement: each adaptive decision and before/after
  certificate widths; budget/target status.
- class_thresholds, liquidity_summary, liquidity_states,
  liquidity_cutoffs: material advantage and employment outcomes;
  cutoffs refer only to tested cash 2–6.
- best_pure, dominance_intervals, ranking_intervals, ranking_summary:
  anchor eligibility, open continuous preference intervals, and
  lengths of normalized preference regions.

The preview shows the constructed liquidity and frontier results.
SHA256SUMS binds the complete snapshot; the installer does not
write to the Git index or commit anything.
