# II-M10 — structural robustness of the strategic market

## 1. An important change in the research question

M09 found pure equilibria containing inaccurate enhanced claims in eleven of twelve markets to the exclusion of fully truthful pure equilibria, at one constructed parameter point. It also found that all planner maximizers at that point were truthful. M10 retains that correspondence, but deliberately asks what survives when those assumptions change.

The continuous axis is the net cost x of truthful evidence, not the amount of fabrication. A separate five-point scale λ changes the incremental retention disadvantage of inaccurate claims. Seven matched processing and screening designs test M09 mechanisms. We preserve the complete pure-equilibrium set rather than a selected equilibrium, and distinguish coexistence from absence of a pure equilibrium.

## 2. Main conditional result: a common truthful-only region

At x=0, **all 420** unrestricted structural market cells have pure equilibria and every pure equilibrium in every cell is truthful. More importantly, this does not hold only at the zero-cost corner. Exact one-dimensional interval intersections show a common initial connected region across all twelve markets and 35 tested conditions per market, approximately

\[
0 \le x < 0.088498011
\]

in normalized constructed utility units (upper boundary excluded under the published numerical convention). The safe rounded model statement is x≤.0884; the first failure is at the low-heavy J=3, K=20 cell. The remaining market-specific frontiers:

| Cohort | Budget | J=1 | J=2 | J=3 |
|---|---:|---:|---:|---:|
| Low-heavy | 20 | .096323 | .092675 | **.088498** |
| Low-heavy | 26 | .100000 | .092307 | .088720 |
| High-heavy | 20 | .096528 | .092999 | .089361 |
| High-heavy | 26 | .100000 | .092902 | .089438 |

Values rounded for display; each reported prefix endpoint is excluded. The two displayed .100000 values are actually .099999999 because of the ε tolerance. At each cost below its frontier, every tested condition in that market has at least one pure equilibrium and none has inaccurate claims. Frontiers and the full interval partitions, including thin coexistence cells and no-pure regions, are executable outputs. These are deterministic conditional thresholds, not currency, empirical effect sizes, or probabilities.

This is *not* an assertion that truthful evidence is costless in real life; lowering x changes only the net disutility of verifiable evidence and holds productive ability fixed. The original M09 value x=.22 is deliberately outside this robust initial region. The tested set is finite for screening and retention; untested combinations or values can reverse the result.

An unexpected comparative-static pattern: for each matched cohort and processing budget, the robust initial truthful-only region in this grid extends further at **one** vacancy than at three. That is a constructed counterexample to the claim that tighter markets must mechanically make fabrication privately optimal. It does not establish a general monotone theorem about contraction, and x is not observed for actual newcomers.

## 3. Direct sample check across all structural market cells

| Cost x | Truthful-only | Coexistence | Inaccurate-only | No pure |
|---:|---:|---:|---:|---:|
| 0.00 | 420 | 0 | 0 | 0 |
| 0.10 | 362 | 15 | 38 | 5 |
| 0.22 | 35 | 127 | 234 | 24 |
| 0.40 | 20 | 227 | 172 | 1 |

Every row sums to 420. The counts are numbers of constructed market×world×retention cells, not population frequencies. At x=.22, 361 have at least one pure equilibrium with inaccurate claims (127+234). The number with a truthful pure equilibrium is 162 (35+127). At x=.40, there are more coexistence cells even while fewer are truthful-only: equilibrium existence is not generally monotonic in cost. Reporting just the equilibrium selected by a solver would hide this phenomenon. The 24 no-pure cells at .22 say nothing about mixed equilibria.

At .22, as λ increases from 0 to 2, truthful-only counts across 84 cells per λ are 0, 0, 3, 4, 28. Coexistence remains possible. Greater assumed retention losses can change payoffs, but the tested interventions do not establish that consequences alone always solve the coordination problem.

## 4. Matched processing and verification comparisons

At the original effort cost .22, for each changed design compare identical 60 market/retention pairs (12 markets × 5 λ). Changes are relative to the baseline of the same pair.

| Intervention | Truthful-only cells added | Lost | Inaccurate possible removed | No-pure cells added | Resolved |
|---|---:|---:|---:|---:|---:|
| Neutral priority | 1 | 0 | 0 | 0 | 1 |
| Equal exposure | 1 | 0 | 0 | 0 | 1 |
| Equal intake workload | 9 | 0 | 19 | 11 | 1 |
| Faster strict assessment | 4 | 0 | 13 | 10 | 1 |
| Cheaper strict assessment | 0 | 0 | 0 | 0 | 0 |
| Assessment parity | 0 | 1 | 1 | 1 | 1 |

Equal intake and faster strict assessment are stronger levers than merely lowering strict utility cost in this comparison. But **some removals of inaccurate pure equilibria are replaced by no pure equilibrium**, not truthful-only markets. Assessment parity additionally introduces inaccurate equilibria in two cells that previously lacked them. Different strategies may have identical outcomes at a particular profile; all regime ties are retained, and this table counts cells, not regime/profile records.

This suggests a research direction, not an implementation prescription: processing capacity and reliable assessment deserve separate analysis from assessment price and claim visibility. Improvements are assumed free to implement here. No claim about the costs, legal consequences or feasible policies of particular employers.

## 5. M09's planner result does not survive in general

At the original M09 point, all planner optima remain truthful. Across the new stress set, that property changes:

| x | Cells with all planner optima truthful | Cells with no truthful planner optimum |
|---:|---:|---:|
| 0 | 420 | 0 |
| .10 | 410 | 10 |
| .22 | 398 | 22 |
| .40 | 384 | 36 |

There are no mixed truthful/inaccurate planner ties at these four samples. The .22 reversal occurs at λ=0 (no assumed incremental retention disadvantage), including baseline queue with low-heavy J=2 K=20. In that concrete cell, the planner selects an inaccurate-claim participant (welfare 7.836713) while the model's best truthful-only planner welfare is 7.830232; the difference is about .00648 units. It is a small, constructed counterexample to a universal claim, not a substantive recommendation for fabrication. The unrestricted decentralized equilibrium in the same cell has all eight choosing I, welfare 3.063495. Relaxing retention assumptions changes planner choices and simultaneously leaves a large coordination gap.

The central planner maximizes an incomplete model of common-unit costs and production; there is no separate integrity constraint, legal/social institution, reputational tail risk, or value for truth outside the listed primitives. Therefore a planner selecting an inaccurate action does not make it socially or ethically desirable outside those assumptions.

## 6. Implication for newcomers and continuation

We can now distinguish several questions:

1. Can an inaccurate action have private short-term advantages? Yes, in constructed regimes.
2. Is an equilibrium containing such actions unavoidable across structurally different settings? No, and M10 demonstrates a common truthful-only region.
3. Is every truthful-only equilibrium efficient? No. A truthful market can still be congested and have selection or coordination losses.
4. Is truthful representation empirically optimal for a named real worker? This remains unidentifiable without credible constraints on costs, screening, retention, incomes and alternatives.

The most promising next milestone is **II-M11 — Dynamic Entry Policy under Strategic Market Uncertainty**. Combine the strategic environments of M09–M10 with M08's finite-horizon liquidity, learning and stopping structure. Give a newcomer the choice of truthful evidence, skill acquisition, search intensity, outside opportunities, reorientation and waiting. Treat market regime and equilibrium selection as uncertain, test conservative and regret-based policies, and report when truthful investment remains privately beneficial. Do not equate illustrative normalized costs with real training expenditures.
