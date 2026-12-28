# The Market for Kittens II — II-M32

**Robust Preference Elicitation under Heterogeneous Costs and Imperfect Answers**
(v0.32.0-research, 2026-12-28).

Self-contained base-R continuation of M31. The career model and preference
sets are unchanged. Evaluate the original deterministic two-question
menus under seven relative cost profiles, 13 cost scales and three
answer-error budgets (zero, at most one, or at most two inconsistent
answers per realized transcript). Cost and errors are constructed
sensitivity parameters, not calibrated rates.

Read MODEL.md, RESEARCH-NOTE.md, SOURCES.md and VERIFICATION-RESULTS.txt.

Run from this directory (base R, Bash, make, shasum; no extra R packages):

    make baseline
    make test
    make verify
    make mutants
    make reproduce
    make plot

Or `make qualify` for all computational gates. A full production run
uses six parallel panel shards, 288 new globally priced LPs and 288
identities of convex hulls; no new full-world policy-mixture replays.
The independent verifier reconstructs master graphs, replays the
master union and checks global pricing and inherited candidate-bound
correspondence. It does not repeat the expensive M30 full-world
verification. Complete reporting checks cover every context, error
budget, cost profile and tree, plus continuous material gain regions.

Sequential: `Rscript run.R DEST && Rscript report.R DEST`.
Panel/single context: `Rscript run.R DEST prefix3 d01`.
Independent shard: `Rscript verify.R DEST d01 shard`,
then `Rscript report.R DEST` and `Rscript verify-report.R DEST d01 shard`.
Complete reference check: `bash verify-panels.sh expected`.

## Output map

- design, preference_design, vertex_design, question_design, pair_design,
  tree_design, leaf_design, budget, coverage, regimes, master, tree:
  inherited design and graph membership, with actual question labels on leaves.
- error_design, profile_design, cost_design: new error and cost axes.
- union_design: every compatible truthful two-answer cell and its
  vertices for a reported two-answer transcript under E1.
- union_spec: root-equivalence or priced-union classification.
- anchors: inherited frozen M31 benchmark intervals.
- policy_catalog, policy_rules, solves, solve_support, dual:
  globally priced relaxed master LP certificates for nontrivial unions.
- union_posteriors: E1 two-answer posterior intervals; constituent lower
  bound, master lower, conservative hull upper, root upper, selected source.
- hull_support, hull_dual, witness_support: feasible source candidate
  mixtures and finite-hull duals, or root witness (candidate IDs bind
  to baseline/m30/expected/candidate_catalog and candidate_support).
- leaf_bounds, tree_values, menu_values: exact cost accounting and
  interval-valued menu optimization under each error allowance.
- gains: any-query, second-query, adaptation gain intervals.
- continuous_regions: each candidate tree's certified/possible strict
  material-improvement interval along each cost ray in [0,.05]. The
  union of rows of the corresponding type is the material region of
  the menu; absent rows mean empty intervals, and endpoints are open
  unless explicitly included. Not a complete menu value surface.
- ambiguity_penalty: increase in optimized menu regret due to raising
  the error allowance at fixed costs; nonnegative interval bounds.
- summary: counts of certified, ruled-out, unresolved material gains.
- preview: diagnostic plot.

All intervals are numerical/model-based, not statistical confidence
intervals. No empirical calibration, preference-answer probabilities,
individual career advice or fabricated résumé strategies introduced.
