# The Market for Kittens IV — IV-M12
## Continuous team rewards and stability of the institutional threshold

2026-12-29 · Constructed comparative experiment · Exact rational continuous-team enclosure

### Executive finding

IV-M11 proved a dramatic employer-surplus cliff in the H3 all-worlds-and-records, uncertain-cost, convex-attribution-fee case. Raising the conservative joint-welfare requirement from 99.4% to 99.5% reduced optimally attainable employer surplus by at least 51 percentage points of the frozen employer optimum. The two permitted team-payment rates were 0 and .05.

IV-M12 makes **only the team rate continuous on [0,.05]** in that focused case. It retains all four schedules, the full continuous pool/quality/signing domain, the twelve uncertainty scenarios, the inherited worker-rule space, all weak pure mutual best responses, false-discipline and participation constraints, and the same attribution fee. We construct actual cooperative contracts and independently certify global upper bounds on the **larger productive screen**. Thus each reported gap applies to both screens without assuming their exact optima coincide.

The old 99.4%–99.5% cliff is greatly reduced: its loss under the continuous menu is bounded between approximately **2.995 and 3.040 percentage points of the frozen M10 employer optimum**. At the higher floor, the continuously selectable rate permits 78.117% of that old employer optimum, versus at most 30.035% with the old two-rate menu. The improvement is at least 48.089 percentage points on the same reference scale.

An economically meaningful threshold nevertheless remains. At 99.48% welfare a zero-team-payment contract is feasible; at 99.49% no productive contract with zero team reward is possible. At 99.5% and 99.9% the model proves exclusion even over the full intervals t∈[0,.002] and t∈[0,.042], respectively. Cooperative witnesses exist with rates slightly above these caps.

We also independently exclude joint welfare at the old M10 certified upper bound .073858668 over the entire expanded team-rate domain. The true new welfare supremum therefore remains enclosed by the old welfare bracket. We do not solve the new unconstrained employer optimum here; all employer percentage comparisons are clearly normalized to the **frozen M10** employer optimum. These are constructed mathematical results, not estimates of actual workplaces.

### 1. Research question, scope and predecessor custody

The relevance of team rewards and relative performance in multi-agent principal–agent theory is established by Holmström (1982); here we ask a narrower question about sensitivity to our own contract menu. IV-M11's proof was valid on its declared menu but did not show that the cliff was structurally unchanged when more payment rates were available.

The installed IV-M11 is the frozen predecessor, at repository HEAD 6b6ec4d5ee4a411ea645ecd32b8304fd1f9d254d at admission. Its complete directory is embedded unchanged, including the M10 and earlier embedded inputs. Source pins and manifests verify II-M27, II-M38, IV-M01 through IV-M11. The source-check also compares the complete installed M11 bytewise against this embedded predecessor.

For the focused case, retain the original:
- H3 group: all three constructed worlds × two record contexts × two review-cost scales, twelve scenarios.
- Four schedules: reviewed, careful_review, precision_review, low_burden.
- Pool p∈[0,6/5], quality guarantee q0∈[3/4,1], signing transfer k∈[0,1/5].
- Actual delivered credited payout weight q∈[q0,1], and variable team reward t∈[0,1/20].
- Convex hypothetical capacity fee, first marginal slope 1/20 and second 3/20 in x=4q0−3, kink at q0=7/8.
- All declared worker rules and their weak pure mutual best responses, universal robust safety and participation, expected-person false-discipline cap 1/50.

The productive screen requires nonempty pure response sets at every delivered quality, only productive nonharmful responses, the error cap and both worker/firm reservation conditions. The stronger cooperative screen further requires every response to be mutual cooperation. Absence of a pure response anywhere is not accepted. The team rate is a payout coefficient on discounted model team output; zero team payment is not zero teamwork, and these rates are not percentages of observed salaries.

The exclusive model change is t∈{0,.05} → [0,.05]. Every old contract remains in the admissible instrument domain and its payoffs and response relations are identical at its old fixed t. All 60 M10 selected benchmark records and all 410 M11 selected frontier records, across their respective groups and technology cases, were independently revalidated from the same raw moments with continuous-rate payoff formulas. This is a witness check, not a fresh replay of all M10/M11 global certificates; those certificates remain frozen in the embedded predecessor.

The continuous high-welfare optimization is **focused on H3 convex**. We do not claim new continuous-team optima across all other cases, lower welfare ranges, or both optimization directions.

### 2. Continuous payoff identity and target normalization

A physical raw profile z carries pre-bonus worker payoffs A_z,B_z, pre-bonus firm payoff F_z, joint value J_z, discounted team output E_z, equally split team reward, eligible discounted slots d_z and raw/credited pool weights. Let c be the inherited scale on review cost, and let u_z and f_z denote the scenario worker and firm reservation accounts.

For worker i=A,B, coefficient notation gives margin before signing

    U_i(p,t,q) = a_i + p [r_i+q(s_i−r_i)] + t E_z/2,

where a_i is pre-bonus payoff less worker reservation, and r_i,s_i are the raw and credited allocations. The signing transfer adds k to each worker. For the primary firm,

    F_z(p,t,q0,k) = b_z − p d_z − t E_z − C(q0)d_z − 2k,

where b_z is pre-bonus firm payoff less scaled incremental review cost and firm reservation. The joint margin is

    J_z(q0) = j_z − C(q0)d_z,

where j_z is the nominal joint value less incremental review cost and all reservation accounts. The team reward and relative bonus pool are internal transfers and cancel exactly from the modeled joint ledger. The credited mixture preserves the pool budget; neither compensation nor the quality fee is silently removed from employer costs.

These quantities are rational. Holding q fixed, every worker margin and every deviation comparison is affine in (p,t). Firm surplus is affine in (p,t,k) for fixed fee. We preserve the complete actual-q support; q0 is the purchased minimum weight, not a realized accuracy estimate or a detection probability.

The inverse frontier at a fixed absolute welfare floor w is

    V_F(w) = sup { F(c) : c passes the chosen robust screen, J(c) ≥ w }.

Here F and J are the separate worst-case scenario/profile margins; their minima need not occur in the same scenario. Joint value covers only the two workers and primary firm under the inherited reservation accounts, not full societal welfare.

M11 established floors w=alpha*U_J from the maximum M10 upper bound across screens; use these exact same absolute floors for matching comparisons. In particular U_J=.073858668. The conservative anchor is L_J≈.073848668455. M12 provides an independent continuous-rate exclusion at U_J (section 5), so a contract meeting alpha*U_J retains at least alpha of the expanded-menu welfare supremum too. The full expanded welfare supremum is in [L_J,U_J], not identified exactly.

For employer comparisons the frozen cooperative M10 bracket is [L_F,U_F]≈[.044759004016,.044769004]. We retain this denominator for comparability; the new unconstrained employer optimum could be higher. A new constrained bracket [l,u] implies an interval [l/U_F,u/L_F] relative to the old unknown optimum. This is not a share of a newly solved employer optimum. For differences of constrained optima, subtract opposite interval endpoints, rather than compare two selected examples.

### 3. Exact continuous-rate proof construction

The solver implements a relaxation over **all** real t∈[0,.05], not a discretized search with unverified interpolation.

**Quality cap.** For any scenario, every admitted realized response is productive, nonharmful, below the error cap and has J_z(q0)≥w. The fee C(q0) is increasing and d_z>0 for all frozen profiles. Each allowed profile therefore supplies a maximum q0 obtained by exact inversion of its welfare allowance; a negative allowance excludes it. The maximum over such profiles is a necessary quality cap for that scenario, and the minimum over scenarios is a necessary cap for the schedule. No permitted profile at zero fee in any scenario excludes that entire schedule. This is a necessary bound, not a response-equilibrium assertion.

**Outer relaxation on a closed interval.** Split each nonempty remaining q0 interval [3/4,q_max] into closed binary subintervals [l,h]. Any contract whose guarantee lies there must support actual delivered qualities h and 1, whether or not h is the guarantee, because q0≤h≤1. Undercharge the fee using C(l)≤C(q0). At each scenario and required endpoint:
- Discard profiles failing the fixed flags, error cap, or optimistic joint-welfare threshold.
- If exactly one profile remains, it must be a weak pure mutual best response at both required endpoints. Include every unilateral deviation inequality from the complete four-rule game.
- Otherwise there must be at least one such profile at each endpoint. Keep a finite disjunction of its deviation inequalities, firm threshold and own signing feasibility. No branch is dropped merely because it is not the cooperative profile.
- For all forced profiles and endpoints collect the affine individual-worker deficits and zero. Actual k must be at least every such line and at most 1/5. For every forced firm margin include the target inequality with twice **each** deficit deducted. For each optional branch include its own endpoint deficits and the same mandatory deficits. This optimistic elimination is necessary for a common signing transfer; omitting cross-optional deficits only enlarges the relaxation.

All inequalities after undercharging are affine in (p,t), on the rectangle [0,6/5]×[0,.05] or the exact restricted rate interval/line. Rational polygon clipping and finite disjunction search prove emptiness at the desired firm threshold. If the relaxation is empty there can be no actual robust productive contract attaining that threshold anywhere in the closed quality interval. Boundary ties and degenerate points/lines are retained. The bound intentionally need not exclude additional unsafe equilibria or check interior-quality coverage; those omissions can only enlarge the outer set. We never accept an outer-relaxed feasible point as an actual solution.

**Actual lower witness.** At a rational q0, impose the cooperative profiles' endpoint best-response conditions and actual fee, find promising rational (p,t) candidates with exact affine clipping, and evaluate them using independently determined full fixed-(p,t) quality intervals of weak best responses. For each of the 16 profiles/scenario, an affine inequality in delivered q gives a closed interval, possibly empty or a singleton. The union must cover every q∈[q0,1]; every response must pass the stronger cooperative condition, and all worker, firm and welfare margins must pass. Signing is the smallest nonnegative transfer meeting individual reservation constraints. The true fee is charged. Thus lower witnesses remain valid on the smaller cooperative domain.

**Proof and gap.** At each root or split node, the target is down-rounded to the rational 10^-9 threshold grid at incumbent+10^-5. A leaf exclusion proves an upper bound; both children share their midpoint and cover the entire parent. All schedules are accounted for. The largest leaf threshold and actual witness objective bound the global productive supremum, and the same upper applies to the cooperative subset. A depth-limited residual would be explicitly recorded and bounded conservatively; the qualified experiment has no residual. No exact attainment or equality of screens is inferred.

The independent verifier implements the payoff ledger from raw moments, quality inversion, exact closed interval responses, polygon clipping by a different sequential boundary walk, and disjunction expansion by a recursive search. It imports no primary optimizer or geometry. For each exact leaf it proves that the necessary system is empty, checks the complete binary interval cover and roster, and validates every actual witness. The mathematical argument concerns the optimistic relaxation's necessity; independent replay concerns its executable correspondence.

### 4. Primary result: the two-rate cliff is mostly a menu effect

The cooperative lower witnesses and productive upper bounds below normalize to the frozen cooperative M10 employer maximum. All shown values are rounded; exact rational records are in comparison.csv. The level is the conservative required welfare ratio against U_J.

| Welfare requirement | M11 employer retention lower bound | M12 employer retention lower bound | M12 selected team rate |
|---:|---:|---:|---:|
| 99.0% | 84.724% | 84.731% | ≈0 |
| 99.3% | 82.049% | 82.055% | ≈0 |
| 99.4% | 81.119% | 81.134% | ≈0 |
| 99.5% | 30.005% | 78.117% | .00207370 |
| 99.6% | 29.184% | 66.590% | .01264368 |
| 99.7% | 28.355% | 55.496% | .02282229 |
| 99.8% | 27.512% | 44.812% | .03263087 |
| 99.9% | 26.650% | 34.515% | .04208922 |
| 99.95% | 26.226% | 29.505% | .04669288 |
| Anchor | 25.905% | 25.908% | .04999894 |

Rates listed near zero are small positive numerical search choices (exact rationals), not assertions that zero is the exact optimizer. They have actual feasible witness status and a quantified objective gap. Every selected M12 witness uses low_burden, zero signing and strictly positive individual-worker, firm and joint worst margins. No isolated causal effect of the schedule label or real monitoring effort is inferred.

At 99.5%, the actual M12 contract has p≈.478628849, t≈.002073702, q0≈.858201898 and k=0. Its exact worst joint margin is .07348937466; the firm margin is about .03497226185, the worker margin .01925855641, and maximum expected false-victim count .00320114249. All weak pure responses across the twelve scenarios and the entire delivered-quality support cooperate.

The old 99.5% constrained employer optimum is bounded above by 30.035% of the frozen employer reference (rounded upward). The new constrained optimum is in approximately [78.117%,78.157%] on the same scale. In fact,

    (new_L995 − old_U995) / old_U_F > .4808.

That is a certified improvement of more than 48.08 percentage points in optimal achievable employer surplus, not just a comparison with an old selected example.

For the original cliff, let new_L994,new_U994 and new_L995,new_U995 be the independent interval endpoints. The exact bounds are

    .001340648984... ≤ V_F(w994) − V_F(w995) ≤ .001360647152...
    .02994591937... ≤ [V_F(w994) − V_F(w995)]/S_F^old ≤ .03039940636...

The old two-rate lower bound on the same normalized difference is more than .51 (approximately .51091073 using the common frozen reference). The old cliff of over 51 percentage points thus becomes a loss between 2.99 and 3.04 percentage points when rate choice is continuous. This is strong evidence that the cliff's magnitude was primarily caused by restricting the institutional instrument menu. It is not a mathematical theorem that the exact continuous frontier is differentiable or continuous everywhere.

### 5. Does higher achievable welfare invalidate the M11 ratios?

Not at the resolution needed here. M12 independently proves that **no** productive contract anywhere in the continuous team menu attains the M10 common welfare upper bound U_J=.073858668 with nonnegative firm margin. The four schedules' full intervals are accounted for (three physical-welfare exclusions and one relaxed exclusion).

Because the old anchor remains feasible, the expanded-menu joint-welfare supremum stays in

    [.073848668455..., .073858668].

The uncertainty width is less than .00001. A supremum can equal an unattained upper endpoint; no exact maximal point is claimed. This verifies that the conservative ratio floors are still valid for the expanded welfare optimum. It does not show the old and new welfare suprema are exactly equal.

We did **not** solve the unconstrained maximum employer surplus under the continuous menu, so employer reference ratios are kept explicitly on the prior benchmark.

### 6. The underlying team-reward threshold remains

Five intermediate fixed rates {.001,.0025,.005,.01,.025} were independently evaluated at the 99.5% welfare floor and at the more stringent 99.9% floor. These were selected to show differences between coarse menus, not to represent an empirically estimated rate distribution.

| Fixed rate | 99.5% welfare constrained firm result | 99.9% welfare |
|---:|---:|---:|
| .001 | Excluded | Excluded |
| .0025 | .034780686 | Excluded |
| .005 | .033657183 | Excluded |
| .01 | .031410178 | Excluded |
| .025 | .024669162 | Excluded |
| Continuous [0,.05] | .034972262 | .015451832 |

Non-excluded numbers are actual cooperative lower margins; their matching productive upper gaps are ≤.00001. Thus even a modestly enriched menu recovers much of the loss, but a fixed coarse grid is not a global continuous solution.

Nine extra exploratory points between 99.4% and 99.5% were qualified at increments of 0.01 percentage points. At 99.48% welfare, a **zero** team reward produces a certified near-optimal positive firm margin of .035988466. At 99.49%, zero-team-rate contracts are exactly excluded on the larger productive screen, whereas a continuous-rate cooperative witness with t≈.000994307 achieves a firm margin of .035499397. This qualifies a narrow interval in which the zero-rate feasibility limit lies; no unique exact breakpoint is asserted.

More strongly, the following are exact full-interval exclusion proofs, not grid samples:

| Welfare floor | Restricted team-rate interval | Verdict | Feasible full-menu witness |
|---:|---:|---|---:|
| 99.5% | [0,.002] | Excluded | t≈.002073702 |
| 99.9% | [0,.042] | Excluded | t≈.042089224 |

Hence every feasible productive contract at these floors has a team rate strictly above the corresponding excluded cap. Cooperative witnesses establish constructive sufficiency at nearby rates. No monotonicity of feasibility with respect to the rate is assumed; the exclusion covers all rates in the specified intervals.

The true institutional lesson is therefore not that team incentives are immaterial. Rather, continuous choice greatly reduces the employer opportunity cost of crossing the zero-team-reward feasibility limit, but obtaining ever higher welfare still calls for meaningful changes in this modeled incentive instrument.

### 7. Exact coverage and qualification

| Measure | Result |
|---|---:|
| Continuous frontier knots (including anchor and 9 focused refinements) | 21 |
| Matched M11 frontier knots | 12 |
| Fixed/restricted menu and welfare-upper decisions | 15 |
| Total decisions | 36 |
| Gap-qualified with actual rational cooperative witnesses | 26 |
| Exact exclusions | 10 |
| Exact quality-cover leaves | 378 |
| Residual leaves | 0 |
| Maximum absolute firm gap | ≤.00001 |
| Monotone continuum bands between adjacent full-menu knots | 20 |
| Independently revalidated M10/M11 witness records | 470 |
| Independent assertions | 25,247 |
| Independent clipping operations | 1,435 |
| Targeted semantic assertions | 50 |
| Compiled single-site semantic mutants rejected | 26 |
| Certificate/data tamper cases rejected | 6 |
| Fresh exact result CSVs | 4 |

For any consecutive continuous floors w_i<w_{i+1}, exact monotonicity gives

    L(w_{i+1}) ≤ V_F(w) ≤ U(w_i),  w∈[w_i,w_{i+1}].

The widest band across the focused entire high-welfare range is about .00517044 normalized firm units. The ten dense bands across 99.4%–99.5% have maximum width below .00054. The 10^-5 precision applies to the knots, not every interior floor. The full continuous team-rate domain is covered for each optimized knot; interpolation is not used to provide a proof.

The qualification includes predecessor checksum verification, exact independent proof replay, witness revalidation, semantic tests of payoff/fee signs, weak singleton boundaries, available quality endpoints, mandatory versus disjunctive profiles, team-rate restrictions and actual feasibility, plus tamper rejection of missing proof branches, inflated thresholds, shifted quality partitions, altered actual contracts and false derived shares. All four CSVs regenerate byte-for-byte in an isolated temporary directory using only Python's standard library.

### 8. Scientific limits and proposed IV-M13

This is not evidence that team payments measured in actual labor markets must be near any particular modeled rate. Costs, credited-payout weights, workforce situations, strategy primitives, uncertainty sets and time horizons remain constructed. We retain only the inherited four fixed worker rules and weak pure mutual responses; no full dynamic or mixed-strategy equilibrium, deception prevalence, or empirical causal effect is established. We optimize only the H3-convex high-welfare inverse frontier here. The exact finite-knot bounds and monotonic bands do not establish an exact continuous Pareto set, a differentiability theorem, or the absence of all smaller discontinuities.

**IV-M13 proposal: generalized continuous institutional frontier.** Extend the team-rate relaxation across all five groups and three hypothetical fee curves, establish new unconstrained employer and welfare benchmark brackets and both constrained objective directions, and examine whether the smaller but still real threshold effects generalize. Lower welfare floors may admit several productive profiles simultaneously; an exact disjunctive response geometry or certified richer outer enclosure will be required for those cases. Preserve the M10/M11/M12 witnesses; treat M12's focused refinement as a hypothesis-generating case rather than a cross-case finding.

### References

- Holmström, B. (1982). Moral Hazard in Teams. Bell Journal of Economics, 13(2), 324–340. https://econpapers.repec.org/article/rjebellje/v_3a13_3ay_3a1982_3ai_3aautumn_3ap_3a324-340.htm
- Mavrotas, G. (2009). Effective implementation of the ε-constraint method in Multi-Objective Mathematical Programming problems. Applied Mathematics and Computation, 213(2), 455–465. https://doi.org/10.1016/j.amc.2009.03.037
- The Market for Kittens IV, M07–M11: frozen physical moments, response/payoff model, robust attribution technology, continuous-pool bounds and two-rate compromise frontier as embedded in this release.
