# The Market for Kittens II — II-M27

**Multidimensional Career Outcomes and Duration Dependence**
(0.27.0-research, 2026-12-28).

Self-contained base-R research snapshot extending II-M26:
four different career outcomes, one balanced specification,
a matched duration-dependent screening sensitivity, full
fixed-world certificates and finite-candidate preference
trade-offs. No new empirical calibration.

Read RESEARCH-NOTE.md, MODEL.md, SOURCES.md and
VERIFICATION-RESULTS.txt.

Run from this directory (base R, Bash, GNU/BSD make, shasum;
no extra R packages or network access):

    make baseline
    make test
    make verify
    make mutants
    make reproduce
    make plot

Or `make qualify` for the qualification gates except plot.
To generate and independently verify fresh output:

    LC_ALL=C LANG=C Rscript run.R /tmp/kittens-m27-output
    LC_ALL=C LANG=C Rscript report.R /tmp/kittens-m27-output
    LC_ALL=C LANG=C Rscript verify.R /tmp/kittens-m27-output
    LC_ALL=C LANG=C Rscript verify-report.R /tmp/kittens-m27-output

For six independent panel solves in parallel (requires sufficient
RAM), alternatively run `bash run-panels.sh /tmp/kittens-m27-output`.
Both routes preserve fixed design order. For independent
verification in bounded two-panel batches, use
`bash verify-panels.sh /tmp/kittens-m27-output`. Allow substantial
compute time: each joint round evaluates 2,457,504 trajectories.

Outputs:
- design/objective_design/regimes/coverage/tree: 36 contexts;
  9 objectives, fixed support and public topology.
- feasibility/risk_rules/warm_seed: risk proof and exact lineage.
- queries/rounds/master/support/rules/dual/first_actions/
  separation: numerical support certificates and nine full-world
  extrema per regime per round.
- outcomes/career_maxima/liquidity_cutoffs/contrasts:
  four career endpoints, utility and distress; matched horizon,
  tail and duration comparisons with certified numeric intervals.
- cross_objective/candidate_tradeoffs: sacrifice bounds among
  five saved lambda=6 policy witnesses per context.
- prior_correspondence: 48 overlapping M26 terminal-objective
  interval checks; duration_audit: explicit probability shift.
- preview: descriptive chart of modeled outcomes.

The nominal control is cash 3 only; rho=.85 is invented, not
estimated; the duration measure is noncareer occupancy, not
literal unemployment. No action involving fabricated credentials
is newly admitted. The discrete candidate comparison is not
global minimax over all preferences or policies. SHA256SUMS
seals the package.
