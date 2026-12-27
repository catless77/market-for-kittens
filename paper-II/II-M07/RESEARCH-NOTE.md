# II-M07 research note: robust entry is sensitive to economic structure and liquidity

## 1. Design and main findings

M06 solved prior ambiguity over the two fixed market worlds of a single structural model. M07 introduces a second coherent transition model, and a known search-cost sensitivity. It also permits one hypothetical post-distress assistance attempt, while keeping the risk constraint on ever experiencing distress. These choices do not supply empirical evidence about the market.

39 cases (three contexts × thirteen initial cash levels) × two action sets × two recovery regimes × four ambiguity hulls × five mandates yield 3,120 constrained optimization problems. The following counts are computations on the synthetic grid:

| Prior hull | Feasible / 780 | Infeasible / 780 |
|---|---:|---:|
| Point | 424 | 356 |
| Market ambiguity | 420 | 360 |
| Structural ambiguity | 352 | 428 |
| Full four-world ambiguity | 320 | 460 |
| Total | 1,516 | 1,604 |

All globally infeasible cells have a negative phase-I objective upper bound below the numerical tolerance, so they cannot be rescued merely by a larger menu or policy randomization **within this finite model**.

## 2. Runway frontiers

The following table reports the first feasible tested integer cash (0..12 inclusive) for the truthful-only, recovery-off scope. The recovery-on and all-action scopes have identical feasibility statuses in the canonical design. An em dash means none of the tested cash values is feasible; it is not an extrapolation.

| Mandate / context | Point | Market | Structural | Full |
|---|---:|---:|---:|---:|
| Safe entry: matched | 7 | 7 | 8 | 9 |
| Safe entry: expensive | 9 | 9 | 9 | 11 |
| Safe entry: stress | 5 | 5 | 6 | 7 |
| Balanced entry: matched | 8 | 8 | 11 | 12 |
| Balanced entry: expensive | 10 | 10 | — | — |
| Balanced entry: stress | 6 | 6 | 9 | 12 |
| Employment push: matched | 11 | 11 | — | — |
| Employment push: expensive | — | — | — | — |
| Employment push: stress | 8 | 9 | — | — |

Safe entry requires >=5% terminal employment and zero ever-distress; balanced >=10% and <=10%; employment push >=20% and <=50%. Safety-only requires zero ever-distress and no employment floor; first feasible cash is four in all contexts. No adjacent feasibility reversal occurs in this grid. We did not assume monotonicity in the computation.

For matched U0, eight tokens and the balanced mandate, M06 point-prior optimum 0.484377 and interval-prior optimum 0.468534 are reproduced. The structural hull makes the same mandate infeasible: minimum common violation 0.04726534 (4.7265 percentage points). The full four-world hull increases that violation to 0.05121896. At eleven tokens under structural ambiguity, the truthful solution achieves robust utility 0.380665, 10% worst-case terminal employment and zero worst-case ever-distress. These numbers reflect constructed transitions and an artificial token budget, not observed odds or an actual savings recommendation.

## 3. Recovery improves welfare without rewriting the risk criterion

Across 1,560 matched recovery-availability comparisons, the availability of one assistance attempt raises the feasible robust utility by more than 1e-7 in 52 of the 758 feasible pairs (largest gain 0.2797179 utility units). In 32 infeasible pairs the minimum common violation is smaller (largest reduction 0.01811119 probability units). No feasibility status, and therefore no minimum tested runway, changes in this design.

One illustrative case: expensive context, zero initial cash, base market interval, unconstrained truthful policy.

| Recovery option | Worst utility | Worst ever-distress | Worst terminal distress |
|---|---:|---:|---:|
| Off | -1.553267 | 100% | 100% |
| On | -1.273549 | 100% | 35% |

The assistance chance in both base market worlds is .65. At zero initial cash forced initial distress cannot be avoided. Assistance can improve the trajectory and lower the terminal distress probability, but ever-distress remains 100%. This demonstrates why constraining the latter matters. It does not show that recovery always fails to improve feasibility; stronger assistance, different timing, or different objectives could yield different results.

## 4. Important qualification to II-M06: inaccuracy and infeasible targets

Across 1,560 matched all-action versus truthful-only comparisons, feasibility classifications coincide. All 758 pairs with feasible utility optima have equal reported optimal values. However, **eight otherwise infeasible comparisons show a strictly smaller minimum common constraint violation in the all-action model**. They occur in the recovery-on scope at matched U0 cash five or expensive U0 cash six, under point or market ambiguity. The largest reduction is 0.001357223 probability units (about 0.136 percentage points). For the matched cash-five point-prior employment-push mandate, minimum violations are 0.1549027 (all) versus 0.1562599 (truthful); neither target is remotely satisfied.

Two of the 1,111 generated columns have reachable inaccurate-search actions; these occur in the phase-I support for the eight comparisons. No phase-II support calls for such a column. This is a genuine modeled counterexample to the stronger proposition that inaccuracy cannot improve *any* constrained decision criterion: the best infeasible compromise differs. It is not a counterexample to the narrower finding that truthful-only policies attain all feasible optima in the tested scenarios. Nor does it establish that recovery causes such behavior in reality or that fraud is ever an advisable response. The instructor-defined model is not a calibration of employer processes or individual circumstances.

M07 therefore replaces a blanket dominance intuition with two separable conditional findings: equal optimal feasible utility, but a limited advantage under a phase-I minimum-violation criterion. This reinforces the need to identify the actual target and distinguish auxiliary solver objectives from genuine preferences.

## 5. Independent qualification and next step

The oracle uses unmerged history trees totaling 555,615 nodes, distinct from production's merged reference-belief graph. It verifies all 732 event rows, 39 graphs, 1,111 columns, 30,186 rules, 3,120 solutions, 4,636 phase certificates and 240 runway summaries; 60 matched M06 global solution rows agree under the original conditions. The largest phase certificate gap is 6.574727e-8. There are 1,228 core checks (predominantly event group probability/hex checks, plus cash and recovery accounting, mask negative control and analytical four-world LP examples), 30 diagnostic-specific output mutations, and fresh byte-for-byte reproduction of nine canonical CSVs. This is not a full production-source mutation campaign or formal exact-arithmetic proof.

**II-M08 proposal: Information, exploration, and adaptive stopping.** Distinguish the value of exogenous market information from experiments that consume candidate time/cash; calculate the robust value of obtaining a credible signal before entry, bounded by full information, and compare the option to delay entry versus immediate search under alternative costs. Preserve the structural ambiguity and ever-distress criterion. In parallel, introduce externally documented parameter-range elicitation as a separate evidence track, not a way to retroactively calibrate the current synthetic results.
