# The Market for Kittens II — II-M33

**Preference Elicitation under Graded Answer Uncertainty**
(v0.33.0-research, 2026-12-28).

Self-contained base-R continuation of M32. The career model and preference
sets remain unchanged. Two separate sensitivity experiments distinguish
bounded *magnitude* of preference-answer imprecision from a bounded
*probability* of arbitrary transcript corruption. M32's pathwise one-error
allowance is a separate benchmark, not a probability estimate.

Read MODEL.md, RESEARCH-NOTE.md, SOURCES.md and VERIFICATION-RESULTS.txt.

Run from this directory (base R, Bash, make, shasum; no extra R packages):

    make baseline
    make test
    make verify
    make mutants
    make reproduce
    make plot

Or `make qualify` for all computational gates. Production reuses M32's
fixed master world union and M30's full-support feasible witness bank;
new pricing is bounded to the declared imprecision anchors and cells.
No new full-world policy-mixture replays. The independent verifier
reconstructs the master and checks every price/witness certificate;
for corruption it checks the global analytic lower and the three
one-dimensional feasible guard families. It does NOT certify a global
coupled probabilistic optimum when the reported interval is open.

Sequential: `Rscript run.R DEST && Rscript report.R DEST`.
Panel/single context: `Rscript run.R DEST prefix3 d01`.
Independent shard: `Rscript verify.R DEST d01 shard`,
then `Rscript report.R DEST` and `Rscript verify-report.R DEST d01 shard`.
Complete reference check: `bash verify-panels.sh expected`.

## Output map

- design, preference_design, question_design, tree_design, leaf_design,
  budget, coverage, regimes, master, tree: inherited specification.
- imprecision_design, probability_design, cost_design,
  probability_cost_design: separate sensitivity axes.
- vertex_design, cell_design, anchor_decomposition: exact-cell geometry,
  source identity and convex decompositions of new anchors.
- anchors: inherited and new benchmark intervals, including convex-only,
  priced or explicitly numerical-bound source.
- policy_catalog, policy_rules, solves, solve_support, dual: globally
  priced relaxed master LP certificates for new anchors and cells.
- imprecision_posteriors, hull_support, hull_dual, witness_support:
  nested imprecision posterior bounds and conservative feasible witnesses.
- imprecision_leaf_bounds, imprecision_tree_values: costed regret bounds
  for deterministic reports within the declared imprecision band.
- probability_tree_values: robust expected regret lower and upper
  bounds; the two analytic lower components, feasible guard edge
  coefficients, regret envelope values, selected edge and worst row.
  Guard edge numbers 1,2,3 connect PERFECT→ROOT, ONE_ERROR→ROOT,
  PERFECT→ONE_ERROR respectively; theta is mass of the second family.
  Endpoint/STOP rows have no guard coefficients.
- menu_values, gains, summary: separate model comparisons, numerical
  materiality classes and selected upper-bound-minimizing trees.
- net_uncertainty_brackets: grid-derived monotone uncertainty boundaries
  for net gain (not exact continuous cutoffs).
- preview: diagnostic plots.

All probabilities and imprecision bands are constructed sensitivity
parameters, not empirical estimates; score units are not money or
employment probabilities. The M32 pathwise error budget and the two
M33 regimes must not be interpreted interchangeably.
