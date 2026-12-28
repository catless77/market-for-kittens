# The Market for Kittens II — II-M28

**Global Preference-Robust Career Entry Strategies**
(0.28.0-research, 2026-12-28).

Self-contained base-R continuation of II-M27. It optimizes minimax
preference sacrifice globally across the complete admissible policy
space for two nested continua of career/utility preference weights,
rather than choosing among a handful of saved policies.

Read RESEARCH-NOTE.md, MODEL.md, SOURCES.md and VERIFICATION-RESULTS.txt.

Run from this directory (base R, Bash, GNU/BSD make, shasum;
no extra R packages or network access):

    make baseline
    make test
    make verify
    make mutants
    make reproduce
    make plot

Or `make qualify` for all gates except plotting. For fresh outputs:

    LC_ALL=C LANG=C bash run-panels.sh /tmp/kittens-m28-output
    LC_ALL=C LANG=C Rscript report.R /tmp/kittens-m28-output
    LC_ALL=C LANG=C bash verify-panels.sh /tmp/kittens-m28-output

A sequential solve is also supported by `Rscript run.R DEST`.
Parallel solving requires sufficient memory. Independent verification
in bounded two-panel batches is available. Each joint round replays
2,457,504 fixed worlds; this can take appreciable time.

Outputs:

- design, preference_design, anchors, regimes, coverage, tree:
  36 contexts, 2 preferences, 288 frozen exact-vertex benchmark intervals,
  fixed support and public topology.
- feasibility, risk_rules, warm_seed: risk proof and exact lineage.
- queries, rounds, master, support, rules, dual, first_actions, separation:
  72 global minimax problems, priced dual certificates and full-world
  feasible witness replay.
- vertex_sacrifice, finite_candidates, outcomes: per-vertex score
  losses, finite M27 policy comparators, globally minimized sacrifice
  intervals and certified gains.
- cross_preference, preference_expansion: each witness evaluated in
  each family; incremental sacrifice from greater preference uncertainty.
- preview: descriptive chart (not observations or confidence intervals).

Scope: constructed preference weights and duration factors; finite
declared fixed-world support; no new observations; no inference on
actual optimal individual behaviour, deception or platform practices.
SHA256SUMS seals the package.
