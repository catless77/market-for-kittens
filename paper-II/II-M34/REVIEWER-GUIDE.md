# II-M34 review guide

## Question and disposition

Does a finite model of imperfect information, shrinking opportunity and
persistent market uncertainty support useful conditional career-entry decisions
without pretending to identify actual hiring rates or the returns to fabricated
credentials? Please distinguish mathematical validity, numerical correspondence,
economic interpretation, empirical identification, and advice.

The three layers have different choice sets. The static M01 exercise includes
an abstract inaccurate-signal package; M09–M10 model a strategic background;
the late dynamic optimization is a tagged truthful-worker problem conditional
on a fixed background support. Do not infer a comparison of dynamic fraudulent
versus truthful focal policies from the latter. No empirical calibration is
identified or claimed.

## Claim/evidence ledger

All paths below are relative to evidence/ in the packet, with the original
directory structure preserved. An original repository path starts with
paper-II/ instead. The selected SHA-256 manifest and each original manifest
allow a reviewer to establish exact-byte correspondence.

| Manuscript item | Source(s) | Report gate / qualification scope |
|---|---|---|
| Table 1, funnel and criterion reversal | II-M01/expected/{funnel,decision_summary,utility}.csv | Product and decision classifications; constructed assumptions only |
| Table 2, strategic background | II-M10/expected/{samples,frontiers}.csv; II-M09/config/*.csv | 1,680 scope-all rows, four matched cost rows of 420 settings, initial threshold; not estimated prevalence |
| Table 3, cash and reward ledger | II-M27/baseline/m11/config/{dynamics,slices}.csv, II-M27/MODEL.md, II-M09/config/{retention,payoff,actions}.csv | Manually reconciled specification, not a newly estimated model |
| Persistent-world support and tail | II-M16–M27 MODEL.md and RESEARCH-NOTE.md; II-M27/config/{parameters,contexts,paths}.csv; II-M27/expected/design.csv | Source support, eight joint shock regimes, 36 actual late contexts; no world probabilities |
| Section 4, Proposition 1 | Manuscript definitions (common graph, fixed worlds, nonnegative weights) | Analytical nesting/convexity; not across arbitrary unmatched contexts |
| Table 4 | II-M22/expected/endpoints.csv | Nine matched baseline full-path nominal queries |
| Table 5, Figure 1 | II-M25/expected/liquidity_summary.csv | Ten endpoint and threshold intervals; five matched pairs (ten rows), all generated from evidence |
| Section 5 transfer, train, and mixed-root witness | II-M23/expected/transfer.csv; II-M25/expected/{feasibility,best_pure}.csv | Cap violation, training feasibility, positive lower mixing-gap counterexample |
| Table 6 | II-M27/expected/outcomes.csv | Five matched objectives within a 324-query qualified source panel |
| Table 7 | II-M26/expected/liquidity_cutoffs.csv; II-M27/expected/liquidity_cutoffs.csv | First tested material cash thresholds, not continuous cutoffs |
| Table 8; duration contrasts | II-M27/expected/{career_maxima,contrasts}.csv | Separate optimized endpoints, 48 pure-career negative contrasts; 94 negative of 108 total |
| Section 6 recovery | II-M26/expected/recovery_comparison.csv | 24 paired anchors, no certified material removal effect |
| Section 7, Proposition 2 | Manuscript convex benchmark proof; II-M28/MODEL.md | Exact vertex reduction within the declared weight polytope |
| Table 9 | II-M28/expected/outcomes.csv, II-M29/expected/outcomes.csv | 72 mixed closed, 72 deterministic restrictions strictly costly; 35 closed, 37 bounded; comparator sets differ |
| Table 10 | II-M30/expected/questions.csv | 180 single-question rows, five aggregates |
| Section 8 exact/cost/pathwise error | II-M31/expected/{gains,thresholds}.csv; II-M32/expected/{gains,union_posteriors}.csv; II-M30/expected/{best_question,best_summary,anchors,posteriors}.csv | Opposing-endpoint gain formula, exact/E0 overlap, classifications; no new solver replay |
| Tables 11–12, Figure 2 | II-M33/expected/{gains,summary,design,net_uncertainty_brackets}.csv | 15,408 raw rows and all 428 M33 summary groups checked; imprecision and probability cap have different estimands |
| Table 13 and residuals | Milestone VERIFICATION-RESULTS.txt; II-M33/expected/{anchors,imprecision_posteriors,solves}.csv | Historical predecessor qualifications, 2,007 open anchors, 1,521 open posteriors, 7,956 emitted closed LP solves; residual retained |

P1/P2 displayed in the manuscript correspond to p01/p02 in the original CSVs.
The letter E is terminal target-career employment; J is ever hired; C is
normalized occupied time; T is normalized speed; U is discounted utility;
D is ever distress. Market design J1/J2/J3 is unrelated to outcome J.
Zero gain classes mean **no material gain at the stated numerical margin**,
not exact equality unless separately proved. Open means unresolved.

## What to inspect independently

1. **Economic assumptions:** Is the step from strategic background to a
   tagged price-taking worker justified as an illustrative abstraction?
   Does the finite path set represent contraction transparently? Is the
   outside option too favorable? Is the reward ledger defensible?
2. **Identifiability:** Find any statement that might be interpreted as
   measured rather than assumed, including percentages, token cutoffs and
   the frequency of positive contexts. Distinguish skill/evidence from
   materially inaccurate claims throughout.
3. **Mathematics:** Check the common fixed-world policy and distress constraint;
   separate coordinate minima from a minimum of weighted sums; check the
   vertex proof, reference benchmark, nested-menu lower/upper subtraction,
   transcript-contamination lower bounds and restricted feasible upper family.
4. **Computational evidence:** Rerun make qualify. The report-layer semantic
   mutants target specific invariants, not every possible defect. Choose a
   manageable predecessor case and rerun its original verifier or solver as
   specified in its original README and Makefile, at the frozen HEAD.
   In particular inspect II-M23–M27 full-support pricing/replay, II-M29
   deterministic branch bounds, II-M32 union geometry, and II-M33 residuals.
   The 36,000 raw gain rows are reclassified, not re-solved by II-M34.
5. **Communication:** Identify overstated conclusions, hidden preference
   assumptions, insufficient definitions, alternative comparators,
   implementability limitations, unhelpful terminology and unsupported novelty.
6. **Evidence needed:** Which obtainable field evidence would resolve a
   decision uncertainty? Specify identification assumptions, population, unit,
   outcome, comparator, selection and measurement, not generic calls for data.

## Open items before any public release

- Author identity/attribution, affiliations, funding and competing interests;
  approval of the AI-assistance disclosure; independent human review.
- Decide whether the methodological paper is ready for public critique.
  No assertion that it has been refereed or accepted.
- Distinguish the paper's standalone constructed data from the companion paper's
  unaudited external-source or stakeholder issues.
- Preserve the full M33 interval residuals; do not make a follow-up experiment
  mandatory merely to narrow a bound irrelevant to a claim.
- If a material correctness issue is discovered, revise as II-M35 with a
  structured response, exact changed claims, regression checks and disposition.
