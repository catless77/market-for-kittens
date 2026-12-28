# II-M16 — Endogenous market adjustment and strategic feedback
2026-12-28 | Constructed methodological study.

## Executive finding

Allowing competitors and employer screening to adapt can make truthful entry easier in some shrinking-market scenarios, rather than uniformly harder. Yet the improvement is conditional on a particular behavioral adjustment rule. When the rule is uncertain and frozen behavior remains possible, most of the employment advantage disappears. A selected frozen-market employment policy can exceed its calibrated-in-model distress cap, and a selected frozen-market mandated-utility policy falls below its required employment floor even though a robust feasible solution exists. Neither is evidence about actual labour markets or a recommendation to fabricate credentials.

## 1. Controlled comparison

Six inherited M15 contexts: three initial vacancy/budget anchors and two cash endowments (2 and 6). Five original vacancy paths and all persistent source/parameter variants are retained; each path/world is replicated for frozen, worker-first, and firm-first protocols. No revision before the first change in J; after the shock one worker and one firm adjustment are possible per period. All frozen and pre-shock application kernels match M15 exactly. The reference verifier confirms 24,192 such kernel rows, and all 30 predecessor objective status/endpoints (six contexts × five objectives).

Each conditional rule pool optimizes over unknown source and demand path at that rule; joint optimization is robust to all three. Every focal strategy is truthful; the abstract background inaccuracy category remains part of the inherited strategic environment. Background adjustment is myopic and excludes the focal from the revision calculation, so this is not a two-sided dynamic equilibrium.

## 2. Employment at a 10% ever-distress cap

Certified lower endpoints, percent terminal target employment; rounding only for readability. Each column separately reoptimizes the policy.

| Anchor / initial cash | Frozen | Worker first | Firm first | Joint unknown rule |
|---|---:|---:|---:|---:|
| J1 / 2 | 0.8829 | 0.8829 | 0.8829 | 0.8829 |
| J2 / 2 | 4.2866 | 4.4193 | 4.4187 | 4.2866 |
| J3 / 2 | 10.4836 | 10.7677 | 10.7677 | 10.4801 |
| J1 / 6 | 0.8829 | 0.8829 | 0.8829 | 0.8829 |
| J2 / 6 | 11.2463 | 13.2184 | 13.2184 | 11.2463 |
| J3 / 6 | 23.8327 | 24.3047 | 24.3047 | 23.8327 |

Largest responsive improvement over frozen: 1.9721 percentage points in high-heavy J2 cash6. At zero distress the same context improves from 11.2463% to 13.2184% under either responsive rule; J3 cash2 and J3 cash6 also improve. The conditional employment result does not require accepting financial distress in these cells. No response rule's optimized employment ceiling is strictly lower than frozen here, but this is a property of the constructed grid, not a theorem.

Joint ambiguity includes frozen; its employment-ten ceiling cannot exceed frozen. Five of six joint ceilings match frozen to 1e-6; k003 is slightly lower (0.003522 percentage points), because the common distress cap binds across all rules. Providing the rule at entry cannot hurt and may allow different optimal policies. In k003, the selected frozen employment-ten mixture's transfer across all rules has 10.07826% ever-distress, not <=10%. It retains 10.4836% minimum employment but is not a feasible witness for the joint problem. Joint reoptimization restores the cap. This demonstrates feasibility sensitivity even when the value change is small.

## 3. Stage adjustment and order dependence

Each responsive protocol has 1,296 activated world-period coordinates (not observed people or probabilities).

| Rule | Worker moves | Firm changes | Locally stationary after the step | Residual profitable deviation |
|---|---:|---:|---:|---:|
| Worker first | 762 | 216 | 603 | 693 |
| Firm first | 747 | 216 | 615 | 681 |

Worker-first leaves the firm optimal conditional on the final rival state, as expected from the order, but many worker deviations remain. Firm-first can leave profitable employer deviations after the rival update (51 firm-only and 84 joint residual rows). The two orders differ in final portfolio or regime at 288 of 1,296 paired active coordinates: 12/216 in J1, 150/432 in J2, 126/648 in J3. The resulting difference in robust employment is small for the declared focal objectives, except for the slight distinction in J2/cash2. Order sensitivity of the market state does not imply large sensitivity of every focal objective. No convergence is proved, and local stationarity cannot be extrapolated to a dynamic Nash or general equilibrium.

## 4. Objective sensitivity and failure of policy transfer

Only k009 (J3/cash6) satisfies the 15% employment floor and 10% distress cap in each rule pool and jointly. Certified max-min utility within that mandate:

| Rule information | Utility |
|---|---:|
| Frozen | 0.2300805 |
| Worker first | 0.2368467 |
| Firm first | 0.2368467 |
| Joint unknown rule | 0.2292113 |

All four selected mandate witnesses guarantee exactly the 15% employment floor with zero distress. The frozen policy transferred literally instead guarantees 14.4042%, a 0.5958 percentage-point floor shortfall. No history is patched and no support weight is altered. Reoptimization recovers feasibility at slightly lower utility. The gains from disclosing the feedback rule are 0.0008692 utility units in this example; conditional responsive gains are larger but not robustly available.

Across 30 source-objective attempts, 25 have a source value and replay exactly; five frozen mandates lack a source value. These tests are on selected frozen optimal mixtures, not all equally optimal policies. Unconstrained utility remains 0.5257931 in all contexts and rule pools (the inherited outside alternative dominates); robust worst regret also remains unchanged within tolerance. This depends on the inherited reward scale and horizon, not a general claim that exiting or ignoring feedback is optimal.

## 5. Qualification and limits

Six contexts × four pools × five objectives = 120 declared cells, of which 100 are certified optimal and 20 mandates are certified infeasible. Independent reconstruction of the background stage bank and normalized reference history trees confirms 8,640 trace rows, 34,560 tagged kernel rows, 55,308 pool history nodes, 100 global primal/dual pricing certificates and 97 distinct deterministic policy witnesses, plus 30 predecessor objective endpoints. All 15 analytic checks and 21 targeted semantic corruption tests pass. See VERIFICATION-RESULTS.txt for actual qualification commands and byte-reproduction result.

These are conditional model results. The background knows model primitives, has no switching costs, makes at most one move per side, is static in skill composition, and is not depleted by successful hires. It responds to current demand and carried state, not realized market outcomes; the focal is not strategically included in the adjustment. Activation only after the first vacancy change is a deliberate identification/control design, not field evidence. There is no probability law for the paths, response rule, or world distribution; no field calibration or causal impact is claimed. The robust results are conditional on six declared contexts, the inherited parameter panel and the specified bounded response classes; other regimes can reverse them.

**Proposed next milestone II-M17 — Equilibrium correspondence and adaptive best-response closure.** Replace the one-pass bounded feedback with explicit stage equilibria and reachable adjustment cycles, with auditable handling of absent pure equilibria and alternative selection. Compare the focal's robust strategy under finite-speed adjustment, stationarity and equilibrium selection. This will isolate whether the M16 result is an artifact of adjustment order or survives more demanding strategic consistency.
