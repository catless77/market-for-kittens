# II-M08 research note: information is valuable, but does not replace an outside option

## 1. Design and main findings

M07 treated prior ambiguity, coherent four-world structural uncertainty and one-time distress recovery. M08 preserves that environment, adds a one-time diagnostic that takes a period, a costless version of the same signal at t=0, perfect-information benchmark, and an optional irreversible exit to a constructed outside option. Signal reliability and outside cash flows are hypotheses, not evidence.

17 context/cash cases × two action sets × two stop flags × five information regimes × four ambiguity hulls × five mandates yield 6,800 optimization problems. The following counts are computations on the synthetic grid:

| Information regime | Feasible / 1,360 | Infeasible / 1,360 |
|---|---:|---:|
| None | 756 | 604 |
| Delayed probe with utility fee | 756 | 604 |
| Delayed probe without additional utility fee | 756 | 604 |
| Free initial diagnostic | 756 | 604 |
| Perfect revelation | 762 | 598 |
| Total | 3,786 | 3,014 |

An infeasible result has a certified negative phase-I objective upper bound below the numerical tolerance, for the specified model and information regime.

## 2. Value of information versus value of time

Each comparison uses the same case, action set, stopping availability, prior hull and mandate. Count strict feasible-utility gains only above 1e-7; an infeasibility rescue is separate from objective gain.

| Comparison | Strict gains among jointly feasible pairs | Largest utility gain | Infeasible → feasible |
|---|---:|---:|---:|
| None → delayed probe with fee | 0 | 0 | 0 |
| Fee probe → no-additional-fee probe | 6 | .004564992 | 0 |
| No-additional-fee probe → free initial diagnostic | 260 | .02490047 | 0 |
| Free diagnostic → perfect information | 260 | .03178676 | 6 |
| None → free diagnostic | 264 | .02490047 | 0 |
| None → perfect information | 264 | .05668722 | 6 |

Each row compares 1,360 paired problems. Utility is measured in inherited arbitrary model units, not cash or currency. Different rows' maxima need not occur in the same case. The fee probe nevertheless reduces the minimum common violation in 68 otherwise infeasible comparisons (maximum reduction .004601448 probability units); it does not change feasibility or improve any feasible utility optimum in this design. The no-additional-fee probe sometimes replaces waiting at identical utility and physical cost; its positive use probability does not prove a strictly positive information value.

### A revealing matched-market example

Matched U0, initial cash eight, truthful set, no stop option, point prior over the base pair, balanced mandate.

| Information regime | Robust utility | Worst-case terminal career employment | Worst-case ever distress |
|---|---:|---:|---:|
| None | .484377 | 10% | 8.115% |
| Delayed diagnostic with fee | .484377 | 10% | 8.115% |
| Delayed diagnostic without additional fee | .484377 | 10% | 8.115% |
| Free initial diagnostic | .509277 | 10% | 3.788% |
| Perfect initial information | .541064 | 10% | .975% |

The free initial report improves the feasible objective and reduces risk in this case, whereas the delayed report cannot improve the optimum. This isolates an opportunity cost of the time and budget spent acquiring information. The exact support may still use the no-additional-fee probe in a tied optimum; it is not a recommendation to expend real resources on diagnostics.

A distinct case (matched U0, eight cash, truthful, stop on, structural hull, safe-entry mandate) has robust utility .378400 without new information, .378400 with the fee probe, .382965 with the no-additional-fee probe, .384131 with free initial information, and .390662 with perfect information. The no-additional-fee probe is used at the first period with mixture probability .884059 in one certified optimal support and the remaining initial probability goes to learn; the fee variant instead selects a support mixing wait and learn. All meet the same 5% terminal-career employment and zero ever-distress mandate. The free/paid distinction is sensitive to the constructed .03 utility fee. The optimal supports are not unique and the mixture probabilities are not individual career prescriptions.

## 3. Stopping changes feasibility much more frequently

Across 3,400 matched off-to-on comparisons, adding the known outside option raises a feasible robust utility optimum by more than 1e-7 in 1,396 pairs, and makes 182 formerly infeasible problems feasible. It reduces common violation in 1,064 pairs (including rescued cells). The largest joint-feasible utility gain is 1.857212. Rescues by mandate:

| Mandate | Rescues |
|---|---:|
| Safety only | 120 |
| Safe entry | 50 |
| Balanced entry | 10 |
| Employment push | 2 |
| Unconstrained | 0 |
| Total | 182 |

The availability of a known deterministic outside option is a strong modeling assumption and materially drives these gains. A large number of rescues simply means avoiding distress, not entering the target occupation.

For matched U0, one cash token, truthful, structural hull, no information, unconstrained:

| Control set | Robust utility | Target-career terminal employment | Ever distress | Outside exit |
|---|---:|---:|---:|---:|
| Stop not available | -1.194337 | 0% | 100% | 0% |
| Stop available | .662875 | 0% | 0% | 100% |

The model changes what can be achieved by permitting exit, not by making the seeker employed in the target occupation. With an outside option that was unavailable or precarious, this result could change.

## 4. Can information replace financial runway?

For the exhaustive matched U0 grid (0..12, both sets, both stop scopes, all hulls/mandates), none-to-perfect information does **not** change any first feasible tested cash. It improves some constrained utilities, but not the bounded minimum runway in that context. Stop availability does change 60 matched runway summaries: safety-only needs four tokens without stopping and one token with it; safe entry at the point and market prior hulls first qualifies at seven without stopping and six with it. These changes apply across the five information modes and both action sets. In the structural hull, matched safe entry remains at eight while balanced remains at eleven.

For the stress U1 sparse grid, perfect information rescues six cells (three distinct scenario-control cells, duplicated across action sets): the cash-six point-prior employment-push mandate with stop on, and cash-eight structural balanced mandate with stop off or on. Because the stress cash grid is sparse, no interpolation or exact minimum over missing values follows.

These results distinguish value of information from value of liquidity and availability of an alternative career path. None of the counts is an observed population frequency.

## 5. What changed about résumé inaccuracy?

Across 3,400 unrestricted-versus-truthful comparisons, the feasibility classifications coincide. All 1,893 jointly feasible pairs have equal reported optimal utility. Sixty otherwise infeasible comparisons have a strictly smaller minimum common constraint violation with the unrestricted actions (largest reduction .001869916 probability units, about .187 percentage points). These results extend the M07 qualification: the auxiliary closest-infeasible compromise may differ, but the modeled feasible career optimum need not rely on inaccuracy.

There are 21 generated columns with reachable inaccurate-search actions; some occur in 97 phase-I support records, but no phase-II support calls for such a column. Phase I is a feasibility or violation-minimization problem, not an actual preference for falsification. No general empirical or ethical conclusion about private incentives follows. The model still does not determine the real-world costs or benefits of dishonesty.

## 6. Independent qualification and next step

The oracle uses unmerged history trees totaling 4,158,436 nodes, independent of production's reference-belief deduplication. It independently checks 4 signal rows, 68 graphs, 3,525 columns, 175,548 decision rules, 6,800 solutions, 10,586 phase certificates, 800 runway summaries and 11,560 pairwise comparisons; 680 overlapping M07 solution rows agree under the original conditions. The largest numerical phase certificate gap is 9.178079e-8. 284 core checks include a two-period analytically solvable information toy: delayed information increases value when the first period cannot be used for entry, a utility fee reduces that advantage, and an uninformative report cannot improve a signal-only decision. 33 targeted output mutations exercise signal, rule and certificate diagnostics. Ten regenerated tables match expected byte-for-byte in the tested R environment. This is not a full production-source mutation campaign or formal exact-arithmetic proof.

**II-M09 proposal: Endogenous Congestion, Screening, and Strategic Feedback.** The individual-control model now includes information, liquidity, structural uncertainty and exit. The next important gap is collective interaction: vacancies, endogenous competition, employer screening, and how aggregate strategic behavior changes the return to candidate effort and honest signals. A bounded equilibrium model should distinguish private payoff from social welfare and connect back to Paper I's identification limits. Maintain a distinct empirical evidence track to elicit defensible parameter ranges, rather than treating the canonical synthetic assumptions as estimates.
