# II-M06 research note: the value of robust feasibility

## From II-M05 to II-M06

The earlier module solved a menu of adaptive scalarized policies and fixed benchmarks. A missing feasible menu policy did not establish infeasibility. II-M06 retains those exact comparator metrics, but optimizes over the attainable randomized finite-horizon control space under persistent initial-prior ambiguity. This is a more informative hypothesis-generating model, not an empirical finding.

Eight constructed scenario cells, two action sets, three prior intervals, and five mandates create 240 decision problems; each is solved over two spaces (480 LP problems, each including a feasibility phase). Summary:

| Prior interval | Menu hull feasible / 80 | Global feasible / 80 | Global infeasible / 80 |
|---|---:|---:|---:|
| [.50,.50] | 52 | 54 | 26 |
| [.25,.75] | 50 | 52 | 28 |
| [0,1] | 46 | 48 | 32 |
| Total | 148 | 154 | 86 |

The discrete menu has feasible witnesses in 148 cases, the convex hull of that menu also in 148, and the full attainable randomized space in 154. Six cases (three distinct scenario/prior/mandate cells, repeated for each action set) change from menu-hull infeasible to global feasible. 86 are globally infeasible within the constructed model. The number of feasible cells is computational, not a population frequency. Feasibility declines as the ambiguity interval widens. Among cells feasible in all three comparator scopes, the largest gain from permitting mixtures of the old menu is 0.1948141 in model utility, and the largest additional gain from full policy-space search is 0.0001919662; these are not percentage effects. They occur in different scenario cells.

## 1. Balanced entry: the difference between no witness and infeasibility

Matched stable/contraction pair, four periods, U0, eight cash tokens. Mandate: terminal employment >=10%, liquidity distress <=10%. Both action sets give the same outcomes.

| Actual initial left-prior range | Discrete menu | Old menu hull | Global constrained utility | Worst employment | Worst distress |
|---|---|---|---:|---:|---:|
| [.50,.50] | No policy | Infeasible | 0.484377 | 10.000% | 8.115% |
| [.25,.75] | No policy | Infeasible | 0.468534 | 10.000% | 9.410% |
| [0,1] | No policy | Infeasible | Infeasible | — | — |

Point-prior unconstrained optimum is 0.575525 (model utility), which is not the constrained optimum. Two attainable deterministic contingent policies g0006 and g0007 (both begin with learn, both truthful) give different terminal employment–distress tradeoffs. The robust interior optimum puts 0.2690333 on g0006 and 0.7309667 on g0007. The respective (L,R) employment vectors are (0.127582,0.114100) and (0.093729,0.093517); their distress vectors are (0.339421,0.353245) and (0,0). Neither column alone meets both mandate conditions. The mixture satisfies both in the specified prior interval. It is not a recommendation to randomize personal decisions with those exact weights.

At full ignorance the best common violation is 0.0006199576 (0.062 percentage points), with phase-1 dual upper bound for negative slack -0.0006199566. Even a very small gap matters when the constraints are hard. It cannot be closed by expanding the menu or randomizing policies within the fixed model. It can change if any of the scenario assumptions, constraints or action availability change. A second recovered cell is six periods, U0, twelve tokens, full prior range, employment-push mandate (global robust utility 0.4759066). 

## 2. What the model says about inaccurate résumés

Across all 120 paired global problems (eight cells × three intervals × five mandates), the unrestricted and truthful-only scopes have identical feasibility status and equal optimal values to tolerance where feasible; minimum common violation also agrees to tolerance for infeasible cases. All 146 discovered deterministic global columns (73 per action set) have no reachable inaccurate_search decision, despite its availability in the unrestricted graph. This demonstrates that *within these synthetic transition, reward, cash and information assumptions* an optimal truthful policy is available for every feasible canonical mandate. It does not assert that every optimizer is truthful or that fabrication is universally privately unprofitable. M06 neither models the degree of fabrication nor supplies practical advice for evading checks. Real-world ethical, reputational, employment and institutional consequences remain relevant and unestimated.

## 3. Qualification and next steps

The separate staged oracle reconstructs eight reachable graphs and validates global columns from actual fixed-world edge propagation. It checks all 782 phase certificates (including distinct scalar pricing over all admissible graph actions or menu rows), 480 solution statuses, and the 240 comparator rows. Largest numerical gap across phase certificates: 9.866314e-9 model objective units. 101 toy and boundary checks include vertex enumeration against the small LP solver; 23 local output-level mutants trigger their intended diagnostics. Nine regenerated tables match expected byte-for-byte in the tested R environment. This is not a formal proof in exact arithmetic, not a full production mutation campaign, and not independent replay of original M05 policies. Raw solver iteration/pivot breadcrumbs are not independent evidence.

**II-M07 proposal: structural robustness and value of liquidity recovery.** Keep the robust control framework, extend the uncertainty set beyond prior odds to explicit coherent transition/reward bundles, and add an honest emergency/recovery action (time and resource cost) rather than absorbing distress by assumption. Compare the minimum additional runway needed for each modeled mandate and whether feasible truthful strategies survive alternative training efficacy, search friction and continuation-value specifications. Clearly separate prior ambiguity from uncertainty in the economic model itself. Seek external evidence for defensible ranges but do not infer a real labour-market diagnosis from a hypothetical frontier.
