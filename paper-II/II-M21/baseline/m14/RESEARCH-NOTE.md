# II-M14 research note — career-entry decision frontiers

## Summary

The question is not simply “which strategy is optimal?” in an incompletely known market. It is “what jointly attainable guarantees does the newcomer require, and what are the costs of insisting on them?” II-M14 replaces M13's single 15% employment / 10% ever-distress mandate with certified decision boundaries and a small set of four-objective efficient witnesses. Results are conditional on inherited constructed inputs, not evidence about a real market or provider.

## 1. Verifiable evidence shifts the feasible set; risk tolerance does not rescue the tested targets

All 30 observable joint-hidden contexts and all four menus are tested. With zero probability of ever-financial-distress in every admitted world, the number of contexts that meet an employment floor is:

| Menu | 5% | 15% | 25% |
|---|---:|---:|---:|
| Basic truthful applications | 30 | 10 | 0 |
| Plus truthful verifiable evidence | 30 | 20 | 5 |
| Full, including genuine training | 30 | 20 | 7 |
| Full, no outside exit | 30 | 20 | 7 |

The same table holds at every tested cap, including cap=1 (no effective risk restriction). Since feasibility is nested in the cap, the identity of feasible contexts for these targets is also unchanged. This **does not** mean risk tolerance has no value: among 30 hidden full-menu contexts, relaxing the cap from 0 to 1 strictly raises the employment ceiling in 15. The maximum certified gain is 1.66995 percentage points (j010, j012 and j029, to numerical precision). In j010 (high-heavy J2 B26, cash4, training cost3, outside reward0), zero-distress employment ceiling is 8.1863%; without the cap it rises to 9.8562%. One unconstrained employment-maximizing witness has 85.0797% worst-world ever-distress, utility -0.47785, versus zero distress and utility 0.08458 for the selected cap-0 witness. These are selected witnesses, not a proof all employment-optimal policies require that much distress.

At every tested cap (six × 30 comparisons), the evidence menu strictly raises the employment ceiling over basic in 30/30 contexts. Full over evidence strictly raises it in 12/30. Allowing outside exit does not materially raise the maximum employment guarantee relative to full_no_exit in any of 180 paired cap/context comparisons. This is about maximizing employment, not utility: a fallback can make utility much higher. Menus are nested options; the results do not assert every worker must invest in evidence/training, nor identify actual intervention effects.

The full-menu ceiling at zero distress ranges from 6.3045% to 40.7869% across contexts. At cap1 from 7.4146% to 40.7869%. Half of the contexts improve, but none crosses one of the tested positive targets when risk appetite increases. There are 2,604 feasible and 1,140 certified infeasible pool/cap/floor decisions (includes the 36 conditioned pools); no boundary-unresolved decisions. These counts describe the finite design, not empirical frequencies.

## 2. Continuous employment–distress bounds

The upper support from each cap's dual is valid for every allowed cap; lower bounds come from feasible lotteries between actual-distress witnesses. This quantifies uncertainty about the optimum *between* tested caps without asserting that all interpolated upper values are attainable. In the 201-point mesh per pool (31,356 rows), largest envelope gap is 0.006305221 (0.630522 percentage points), at j027/conditioned p06, cap0.62. Across the hidden joint pools, max mesh gap is 0.0008255953 (0.082560 percentage points). These are maxima on the reporting mesh, not exact global gap maxima over continuous caps. See supporting_lines.csv for formulas that apply everywhere in [0,1].

For example, the central cash4 low-heavy J3 B26 context j027 has full-menu zero-distress employment ceiling 15.7074%; at 10% distress cap 15.9083%; unconstrained 17.1938%. Positive probability of entering employment remains limited even at high distress tolerance. This is a joint lower bound over worlds, not an actual placement probability for a real applicant.

## 3. The employment mandate has an opportunity cost

For central high-heavy J2 B26 context j030, cash6, cost2, outside reward0.18, full menu, zero distress, the selected optimal utility and regret witnesses coincide in their guaranteed metrics at the tested feasible floors:

| Minimum employment | Maximum guaranteed utility | Minimum worst regret |
|---|---:|---:|
| 0% | 0.525793 | 0 |
| 5% | 0.381085 | 0.144708 |
| 15% | 0.091670 | 0.434123 |
| 25% | infeasible | infeasible |

The unconstrained-on-employment utility-optimal witness takes the outside option and reaches zero terminal employment in the model's target labour market. The employment ceiling at cap0 is 20.0212%, but maximizing it gives utility -0.06269 and worst regret 0.58848 for the reported employment-optimal witness. Different objective functions select different strategies. The 15% target is a preference/requirement, not a recommendation; insisting on it has observable opportunity cost in the constructed units. This also explains why optimizing utility alone can yield exit rather than persistence in a contracting market.

## 4. Worst-case utility and regret can conflict even with the same mandate

Use a common full-menu fully known-world oracle across every menu so that regret comparisons account for action restrictions. In 720 matched utility/regret solution pairs (all targeted menu/group/cap/floor cells), 213 exhibit both utility sacrifice and regret reduction greater than 1e-6 from switching to the regret-optimal witness; in the joint-hidden full-menu subset this is 87 of 261 pairs. Pairs share contexts and caps, not independent samples. This is evidence of trade-offs within the model and selected optima, not a statement that all possible optimal witnesses must differ.

For j009 (high-heavy J2 B26, cash4, cost1, outside reward0), cap0, employment floor0:

| Strategy selected by | Guaranteed utility | Worst regret | Guaranteed terminal employment | Ever-distress |
|---|---:|---:|---:|---:|
| Maximin utility | 0.229956 | 0.205465 | 0% | 0% |
| Minimax regret | 0.194896 | 0.035060 | 2.7576% | 0% |

A sacrifice of 0.035060 utility units lowers worst regret by 0.170405 units. This is the largest regret reduction in the tested matched set. The regret-optimal policy need not maximize employment, and utility values depend on model-specific terminal rewards. At j028, largest utility sacrifice in the joint-hidden full menu is 0.097136 units (same repeated cap conditions, floor0), reducing regret by 0.083240. Neither objective is universally the “correct” preference.

The 30 balanced witnesses maximize a strictly positive weighted sum of four guarantees on their own feasible slices. Independent global pricing certificates have gaps between approximately 1.263e-9 and 1.384e-9 in weighted-score units; corresponding coordinate improvements under exact no-worsening in the other three coordinates are bounded by gap/weight, conditional on numerical tolerances. The arbitrary positive weights do not rank workers or establish interpersonal welfare. They demonstrate that it is possible to qualify a selected efficient witness rather than merely label the output of one scalar optimizer “Pareto efficient.”

## 5. Disclosure revisited

Six central contexts only, full menu; exact disclosure of the transition parameter pair partitions the joint set, leaving strategic uncertainty. Across 36 employment ceiling comparisons (6 contexts × 6 caps), no strict gain at 1e-6 and no mandate rescue. Among 72 tested utility cells, 51 are jointly feasible and have no material gain; 21 cannot compare values because at least one regime is infeasible. Regret has 51 matched feasible cells: 9 strict gains, 42 no material gains, 21 not comparable. All 9 strict gains occur in one context j028 (low-heavy J3 B26, cash6), floors 0/0.05/0.15 and caps 0/0.1/0.25. Largest certified lower regret reduction is 0.0126042. Do not interpret 9 cells as 9 independently informative labour markets. Infeasibility status cannot be rescued by making parameters known if a conditioned group itself misses the target. No balanced-score disclosure aggregation, as that decomposition is invalid.

## 6. Interpretation and limits

The most useful decision output is not “maximize chance of getting hired at any cost,” but the set of attainable guarantees, conditioned on an explicitly stated opportunity cost and distress tolerance. There is a constructed benefit to building verifiable evidence and to genuine training when it expands the option set. Within this finite bank, a larger allowed distress probability can buy some employment probability, but may be too weak to reach a meaningful target. Utility and regret optimize different robust criteria. None licenses résumé fabrication; the focal action set remains truthful, and the paper has no field-calibrated probability, screening-effect estimate, or actual optimal individual recommendation.

Horizon remains four periods; market environment, rival composition and transition parameters remain persistent during those periods. Neither actual time-varying contraction nor employer adaptation is yet represented. Initial cash>=4 means a zero-distress wait policy is feasible even absent an outside option; this is a model feature, not an empirical claim that unemployment is risk-free. Ever-distress does not capture every form of indebtedness, reputational, mental-health or long-run career harm. Ex ante randomization and full public history are modeling liberties. No probabilities over ambiguity worlds; adding or deleting an admitted world can change a guarantee. No outcomes beyond horizon other than declared terminal value.

The next research step (II-M15 candidate) is explicit **time-varying labour demand and timing of career entry**, holding persistent training/screen uncertainty while adding bounded contraction paths. Contrast entry now, preparation, delaying entry and switching to the outside option against demand-path uncertainty; distinguish static market anchors from actual sequential contraction. This would test the central question of a shrinking market rather than equating a fixed congested market with a trajectory.
