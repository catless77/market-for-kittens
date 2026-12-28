# The Market for Kittens II — II-M31

**Adaptive Preference Elicitation and Information Acquisition Costs**
(v0.31.0-research, 2026-12-28).

Self-contained base-R continuation of M30. Optimize deterministic
zero-, one- and two-question preference trees with a uniform
per-question cost. All 36 contexts, two continuous preference sets,
18 vertices, 16 two-answer intersections per context, and all 37
admissible question trees across the two sets. Bounds distinguish
material benefit, no material benefit, and unresolved comparisons.

Read MODEL.md, RESEARCH-NOTE.md, SOURCES.md and VERIFICATION-RESULTS.txt.

Run from this directory (base R, Bash, make, shasum; no extra R packages):

    make baseline
    make test
    make verify
    make mutants
    make reproduce
    make plot

Or `make qualify` for all computational gates. A full production run
uses six parallel panel shards, reuses M30's certified full-world
witnesses and prices 648 new master LPs; there are no new full-world
policy-mixture replays. The reference verifier independently replays
the frozen master union, checks global pricing and inherited witness
correspondence, and verifies all decision tables. It does NOT repeat
M30's full-world reference exercise. To repeat that earlier exercise,
run the separately qualified M30 package.

Sequential production: `Rscript run.R DEST && Rscript report.R DEST`.
Panel or context solve: `Rscript run.R DEST prefix3 d01`.
Independent shard certificate check: `Rscript verify.R DEST d01 shard`.
Complete reference check: `bash verify-panels.sh expected`.

## Output map

- design, preference_design, vertex_design, question_design, pair_design,
  tree_design, leaf_design, cost_design, budget, coverage, regimes,
  master, tree: declared designs and membership.
- policy_catalog, policy_rules, solves, solve_support, dual: deterministic
  rules and globally priced master LP certificates.
- anchors: inherited and new preference benchmarks, source bounds.
- pair_posteriors: certified mixed-policy regret intervals, conservative
  hull payoffs and selected upper-source label. The metric columns E
  through L describe the **hull** witness's conservative coordinates,
  even where the selected upper source is a parent.
- hull_support, hull_dual: conservative candidate-mixture support and
  checked finite-hull dual (absent for explicit pair fallback).
- witness_support: selected conservative upper witness (candidate IDs
  in frozen M30 candidate_catalog/candidate_support).
- leaf_bounds, tree_values, menu_values: realized-depth cost and worst
  answer aggregation; upper-bound-minimizing candidate tree, not
  automatically a uniquely identified optimal tree.
- gains, thresholds, frontier, summary: certified gain intervals,
  material-cost cutoffs, continuous piecewise-affine envelopes and
  cross-context classifications. Costs are normalized score units,
  not monetary amounts or marginal employment probabilities.
- preview: diagnostic plot.

All intervals are numerical/model-based, not statistical confidence
intervals. No empirical calibration, preference probabilities,
individual career advice or fabricated résumé strategy is introduced.
