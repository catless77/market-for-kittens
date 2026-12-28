# The Market for Kittens II — II-M05
## Persistent market uncertainty and the financial runway of a newcomer

2026-12-27 | v0.5.0 | computational research note; all inputs constructed.

### 1. Optimal training can be unaffordable

II-M04 demonstrated how genuine skill acquisition can improve a career trajectory. Its unemployment utility objective could prefer waiting under a switching adversary; it did not describe whether the candidate can finance waiting or learning. II-M05 makes hard cash feasibility distinct from preferences.

Matched market pair: prior .5 on stable, .5 on contraction, world fixed but initially unknown, H=6, U0 (initially unemployed, K=0). One token of living expense each period, training expenses two tokens, zero unemployed cash receipts. The following are exact calculated expectations of different adaptive policies:

| Initial tokens | Objective | Initial action | Discounted utility | P(employed at H+1) | P(distress by H+1) |
|---:|---|---|---:|---:|---:|
| 4 | Utility | Wait | -0.56046 | 0.00% | 100.00% |
| 4 | Terminal employment | Wait | -1.03297 | 3.78% | 95.26% |
| 4 | Minimum distress | Wait | -1.02688 | 3.68% | 94.77% |
| 8 | Utility | Evidence search | 0.75844 | 3.58% | 0.00% |
| 8 | Terminal employment | Learn | -0.36878 | 11.74% | 86.37% |
| 8 | Employment minus distress | Wait | 0.72452 | 3.80% | 0.00% |
| 12 | Utility | Learn | 1.11476 | 15.52% | 0.00% |
| 12 | Terminal employment | Learn | 0.25837 | 24.01% | 73.31% |
| 12 | Employment minus distress | Learn | 1.08615 | 15.94% | 0.00% |

These policies are state-contingent, so an initial action is not the full trajectory. Even the employment optimizer may initially wait with four tokens when opportunities differ by period and cash is scarce. A four-token runway cannot pay six obligatory charges absent other receipt; utility maximization in this specific model prefers eventual distress to the costly search lottery. This counterintuitive output is a consequence of the assumed reward, entry probabilities and absorbing distress penalty. It is not a safe or real-world recommendation. The hard-feasibility check is not a model of social support, borrowing, actual benefits or recovery. A stronger utility loss for resource exhaustion or different cash technology could reverse the ranking.

Increasing runway changes the utility-optimal first action from waiting to direct truthful search to learning, without changing candidate skill, market mixture or employer response. That is a conditional controlled intervention in the model. The same abstract quantity of skill investment can be attractive economically but not financeable.

For the 8-token case, the employment maximizer improves terminal employment from 3.58% to 11.74%, but greatly increases modeled distress. Optimizing job attainment alone can be misleading. A restriction on liquidity risk is a separate choice, not a warning appended to the unconstrained optimum.

### 2. Exact posterior updating, without switching the true world

For the matched stable/contraction pair, in periods 1–2 the observation laws coincide; no market learning is possible. At t=3, U1, evidence-search, and planning prior .5 on stable, the frozen M04 conditional event probabilities and updated belief are:

| Observed branch | P(event given stable) | P(event given contraction) | Posterior P(stable) |
|---|---:|---:|---:|
| None | .760000 | .842648 | .474215 |
| Rejected | .058080 | .028592 | .670110 |
| Early exit | .014554 | .010301 | .585556 |
| Retained entry | .167366 | .118459 | .585556 |

This illustrates a selection effect: rejection can increase the probability assigned to the stable world in this model, because a larger number of reachable candidates are actually considered there. A rejection is not the same as no opportunity. The likelihood of the observation conditional on the entire modeled process matters. The example is not an empirically supported inference from real rejections.

### 3. Value of adaptation and information bounds

The adaptive policy does not see which world actually governs the trajectory. The frozen-belief planner does not update and plans using a constant mixture (as if resampling), but its fixed rule is evaluated in the same persistent-world process. Known-world optimizers are a perfect-information upper benchmark, not an available policy under a mixed prior.

Across the 1,404 mixed-prior/weight/set comparisons, adaptive achieved score never falls below the frozen heuristic; the difference is strictly positive above 1e-10 in 116 computational cases. Perfect-information score never falls below adaptive; 666 cases have a positive gap above 1e-10. Many cases have no realized gain: costs, liquidity, identical early likelihoods or unchanged optimal actions prevent information from affecting behavior. These counts are not statistical frequencies.

One informative sensitivity case, the stress bundle (stable versus distrust), H=4, U1, cash=8, prior .5, weight vector (wU=1,wE=8,wX=0), gives:
- frozen actual score: 2.844257;
- Bayesian adaptive score: 2.854172;
- perfect-information upper score: 2.886754.

The gain versus this fixed-belief heuristic is .009916 in the specified weighted objective units; it is not a percentage or an empirical valuation, and the heuristic is not proven optimal among nonlearning policies. The perfect-information gap is .032582. Comparing different weight scales directly is not meaningful.

### 4. Three-objective policy menu and explicit safety requirements

The model computes nondominated policies over utility, terminal employment and distress from the specified deterministic policy menu. For the matched pair H=6,U0, prior .5, truthful menu, the four eligibility mandates yield:

| Runway | Safety only | Safe entry (employment >=5%, distress=0) | Balanced (>=10%, <=10%) | Employment push (>=20%, <=50%) |
|---:|---|---|---|---|
| 4 | No menu policy | No menu policy | No menu policy | No menu policy |
| 8 | Utility 0.75844 | No menu policy | No menu policy | No menu policy |
| 12 | Utility 1.11476 | Utility 1.11476 | Utility 1.11476 | Utility 0.59724 |

At twelve tokens, the last mandate selects a tested policy yielding 22.63% terminal employment and 45.74% distress. The safety-only, safe-entry and balanced mandates select the same policy with 15.52% terminal employment and no modeled distress. At eight tokens, no tested safe-entry policy reaches the 5% threshold. This does not constitute a proof that a different state-dependent policy or randomized policy cannot meet it. Mandates use prior-mixture probabilities, not guarantees over all prior values or worlds. Across the 720 restricted-menu comparisons, 430 have a witness and 290 do not.

The full nondominated menu preserves equivalent aliases; it is not the complete attainable Pareto set. Sparse scalarization cannot in general capture unsupported points. Feasible witnesses are direct model outputs even though the constrained global optimizer has not been solved.

### 5. Does financial pressure create a benefit from résumé inaccuracy?

In the canonical evaluated grids (three pair-horizon contexts, five priors, three runways, two initial states, thirteen weight vectors), all 1,170 matched adaptive unrestricted/truthful objective scores coincide. No unrestricted optimizer uses the inaccurate action, including in its later state-dependent decisions with positive probability. The 702 mixed-prior comparisons in action_sets.csv record this and the all-prior counterparts are in evaluation.csv. This is a result of the specified M03/M04 admission, wage, cost and skill processes and new constructed resource/discrepancy assumptions. It is not an estimate of whether any real candidate would benefit, nor a proof that inaccurate claims are universally dominated. A simple executable noncanonical toy control demonstrates strictly improved value when an alternative unrestricted action is artificially given greater terminal payoff; the optimizer does not suppress it by rule. We do not optimize the extent or mechanics of misrepresentation.

### 6. Next research step

II-M06 should develop **persistent prior ambiguity and constrained policy optimization**. The first useful extension is to evaluate policy rules across credible prior intervals with a fixed hidden world, comparing worst-case utility, worst-case probability of employment and distress, not allowing nature to arbitrarily switch each period. A globally constrained small-horizon policy frontier (including ex-ante policy mixtures and unsupported deterministic points) would clarify which mandates are genuinely infeasible and how much additional runway or skill investment changes the feasible set. Add uncertainty in training efficacy and search costs, emergency/recovery options and longer-horizon continuation value, with external evidence used only for documented, defensible parameter ranges. No game-theoretic equilibrium or empirical diagnosis is implied by today's results.

### Qualification

The independent reference anchors nine config tables and the inherited M04 terminal/utility controls, reconstructs all 400 M04 rows and 610 observed-event rows, builds explicit reachable layered graphs, and uses independent bottom-up Bellman matrix evaluation. The production implementation uses recursive memoization over exact double belief keys. Across 24 canonical graphs the two implementations check the same 146,623 nonterminal nodes and 1,489,624 nonzero observation edges. The exhaustive toy probe game compares all four contingent guess rules plus no-probe actions; it verifies a true adaptive score .70 versus frozen .50 with analytical known-world value 1 for the underlying game. Cash/default/penalty timing, impossible observations, equal likelihood, terminal cash and feasible-set controls also have executable tests. The full reference verifies 265,742 cells across all nine tables; 30 diagnostic-specific output mutations are rejected. Fresh production execution reproduces independently checked canonical CSVs byte-for-byte in the tested R environment. These are mathematical/software qualification checks, not observations or coverage claims for every source mutant.
