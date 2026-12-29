# The Market for Kittens IV — IV-M11
## Certified institutional compromise frontier

2026-12-29 · Constructed comparative experiment · Exact-rational constrained global bounds

### Executive finding

IV-M10 proved that the employer-profit and joint-welfare objectives cannot simultaneously be within .00001 of their suprema in any of 15 constructed group/cost combinations. But it did not quantify economically useful compromises between the two extremes.

IV-M11 computes the robust epsilon-constraint frontier in both directions. It maximizes joint welfare subject to a required employer surplus and maximizes employer surplus subject to a required welfare target. The continuous pool, quality guarantee and signing transfer domain is unchanged; all schedules, worker rules, two team rates, uncertainty groups and technology primitives remain frozen.

In 14 of 15 constructed combinations, a mutually cooperative feasible contract guaranteeing at least 75% of maximum employer surplus also guarantees at least 95% of maximum modeled joint welfare. At the stricter 90% employer-surplus requirement, eight of 15 still guarantee at least 95% welfare. A compromise is often available despite the proven M10 conflict.

In H3 with convex attribution costs, a 90% employer-surplus requirement permits a contract guaranteeing 96.49% of maximum joint welfare. Requiring 99% welfare still permits at least 84.72% of maximum employer surplus. However, the focused refinement reveals a sharp change: raising the conservative welfare requirement from 99.4% to 99.5% lowers the certified maximum employer surplus by at least .0228729644 (more than 51 percentage points of its unconstrained maximum). The zero-team-reward menu is proved infeasible for the higher welfare target; a positive team rate is available and the selected near-optimal contract uses it.

This is evidence of a steep institutional trade-off over a narrow interval in this constructed model, not an exact-discontinuity theorem, an estimate of actual employer behavior, or a recommendation about an actual monitoring investment.

### 1. Frozen environment and research question

IV-M10 is pinned in the installed repository and embedded in its entirety. The complete frozen 640 payoff-moment rows, worker rules, actual/represented behavior abstraction, world/record scenarios, response qualification, four schedules, team rates {0,.05}, cost-scale uncertainty, reservations, and hypothetical fee curves remain unchanged. See M09/M10 for detailed definitions.

The known domain is still p∈[0,6/5], q0∈[3/4,1], k∈[0,1/5]: continuous relative bonus pool, guaranteed minimum credited-payout weight, and common unconditional signing transfer paid to each worker. The actual delivered q may be ANY value in [q0,1]. Quality here is the weight on the inherited credited payout allocation, not measured accuracy, detection probability, surveillance intensity or truth probability. The hypothetical technology fee C(4q0−3) per eligible discounted pair-slot is piecewise linear at q0=.875. At p=0, quality does not alter payouts and choosing the lowest fee weakly dominates.

The M10 condition is universal over every declared scenario, every delivered q and every weak pure mutual best response among four fixed rules. Each admitted response must be nonharmful and productive, meet the inherited expected-person false-discipline cap, and separately respect worker and firm reservation payoffs. The stronger cooperative screen requires all responses to be mutual cooperation. Absence of a pure response anywhere in the band rejects the guarantee rather than being classified as safe. No mixed equilibrium, unrestricted dynamic rule, or empirical prevalence claim is made.

Define F(c) as the worst-case primary-firm surplus of a feasible contract c, and J(c) as the worst-case joint surplus of the two workers plus the primary firm, each relative to the appropriate scenario-specific reservation accounts. These separate worst-case accounts need not achieve their minima in the same scenario. Joint surplus here is a limited modeled account, not all of society's welfare.

The question is not whether a pure-profit maximizer spontaneously adopts a compromise. It is: how much modeled welfare can an institution guarantee if it requires the employer to retain a specified surplus, and what is the least employer opportunity cost of an externally required welfare target? Any implementation would need a reason, such as a bargaining or institutional constraint, for the parties to select a point away from the unconstrained private objective.

### 2. Two directional epsilon-constraint frontiers

For each group, technology and screen let the feasible contract set be A. Define

    S_F = sup_{c in A} F(c)
    S_J = sup_{c in A} J(c)

and the constrained optimal-value functions

    V_J(b) = sup { J(c) : c in A, F(c) >= b }
    V_F(w) = sup { F(c) : c in A, J(c) >= w }.

The second curve directly provides the maximum remaining firm surplus after requiring a welfare floor, rather than estimating it by subtracting or interpolating a forward curve. This is the epsilon-constraint approach to multiobjective optimization; the related literature treats one objective as an explicit constraint while optimizing the other (Mavrotas 2009). We do not assume the attainable set is convex, nor substitute a weighted average, which could miss unsupported outcomes.

The two screens are evaluated at identical floors. M10 already certifies exact rational intervals [L_F,U_F], [L_J,U_J] of width at most .00001 for each screen's true suprema. For an employer retention fraction alpha, use

    b(alpha) = alpha * max(U_F_productive, U_F_cooperative)

and the analogous formula for a welfare fraction. Since the unknown true supremum is at most its certified upper bound, a feasible witness meeting this conservative floor certainly retains the declared fraction of the true screen-specific optimum. This could be slightly more stringent than alpha times the true supremum. We never normalize a lower-bound witness as though it were the true maximum.

In each direction also include a shared feasible endpoint ("anchor"), defined as the smaller of the two M10 objective lower bounds. A 100%-of-true-optimum constraint is not claimed feasible. The highest anchor is within .00001 of each screen's M10 optimum in this experiment; the tiny potential tail beyond the anchor is not mapped. Every ratio floor used is below the anchor.

The original base roster for each of the 15 group/technology combinations:
- Employer floors: 0%, 25%, 50%, 75%, 90%, 95%, 99%, and anchor.
- Welfare floors: 0%, 90%, 95%, 99%, and anchor.

After the first complete descriptive pass showed a large difference between the H3-convex 99% welfare point and its welfare anchor, we explicitly added a focused exploratory refinement there: 99.1%, 99.2%, 99.3%, 99.4%, 99.5%, 99.6%, 99.7%, 99.8%, 99.9%, 99.95%. This follow-up was not part of the original roster or an independent empirical hypothesis test; it is a deterministic deeper examination of one constructed case. It adds ten constrained decisions per screen.

For every knot the algorithm produces an actual rational feasible contract with objective L(b), and a globally certified upper bound U(b), with an absolute normalized objective gap at most .00001. Only at those knots do we assert this precision. For adjacent thresholds b_i < b_{i+1}, monotonicity of the constraint sets yields a certified band for every intermediate threshold:

    L(b_{i+1}) <= V(b) <= U(b_i),  b in [b_i,b_{i+1}].

There are 350 such bands across the directions and screens, plus an uncovered terminal tail no wider than the corresponding M10 gap. The interval width between knots is not uniformly .00001 (the widest is about .05514 normalized units); no smooth interpolation is a theorem. The computed near-optimal witnesses are not necessarily exact Pareto-efficient points. The certified value functions are a robust bracketing of the trade-off frontier, not an exact continuous Pareto set.

### 3. Certification and optimization method

M11 regenerates all 5,488 frozen M10 vertical response cells and compares every cell record against the installed predecessor's sealed CSV. The independent audit reconstructs the raw ledger and weak best-response geometry from all 640 frozen moments, then verifies complete vertical coverage, every pure-response inclusion/exclusion, fee kink, singleton ties and universal delivered-quality suffix. There are 2,284 productive suffix roots of which 1,674 are all-cooperation before participation, as in M10.

Within a relative-interior M10 floor cell in coordinates (p,y0) with y0=pq0, robust worker participation requires the minimum nonnegative transfer k_min, the maximum of affine deficit lines. Increasing k cannot help either optimized objective or the other objective's constraint: it reduces F and leaves J unchanged. Thus using k_min with k_min≤.2 is without loss for this frontier. The fee C depends on the ratio y0/p, not y0 alone.

For a closed subpolygon, let r=max p, and ell=min(y0/p), h=max(y0/p) at positive-p vertices. The exact M10 affine fee envelopes use

    q_L = ell + (y0−ell*p)/r <= y0/p
    q_U = h + (y0−h*p)/r >= y0/p.

Within a fee segment, C is affine and nondecreasing. Substitution of q_L gives an optimistic (undercharged) fee and thus simultaneous upper relaxations for both firm and joint surplus. The nonnegative slot incidence D is verified directly; actual witness evaluation uses the true fee. At p=0 use the cheapest guarantee as in M10.

When optimizing J at fixed F floor b, an objective threshold T is included as J>=T together with F>=b, every worker-transfer cap inequality and firm participation. When optimizing F at fixed J floor w, the inequalities become F>=T and J>=w. Every profile in the robust suffix must satisfy the relevant constraints; all worker deficits enter firm net surplus through 2*k_min. With the optimistic fee, the intersection is a finite collection of rational affine inequalities. A nonempty intersection lying entirely on an excluded boundary of the original response-floor cell does not certify feasibility. Exact half-plane clipping and relative-interior membership decide this.

The algorithm improves an incumbent only through a true rational witness satisfying the fixed floor, both participation accounts, the signing cap, the correct actual fee and the appropriate suffix screen. Optimistic intersections suggest candidates; a conservative fee envelope can supply additional feasible points; neither envelope passes a witness without actual fee evaluation. If required, a closed node is bisected by p or y0/p midpoint, whose two children cover it. Each terminal BOUND leaf certifies that under the optimistic fee no point in that actual cell can simultaneously reach the fixed floor and a target at most the then incumbent plus .00001. Targets are rounded DOWN to a rational 10^-9 threshold grid solely to compress proof rows; the fixed floor, all predicates and actual objective values remain exact. A depth/node limit would produce a labeled conservative residual bound rather than a false proof.

A productive-screen upper bound is also an upper bound on the smaller cooperative domain. If an independently validated cooperative witness closes that same gap, the one productive proof qualifies both screens. Otherwise a separate cooperative proof is required. In this experiment every productive upper cover was sufficient, and both selected screen witnesses are all-cooperation. This does not establish exact equality of the two constrained suprema or identical feasible sets.

The independent checker replays every frozen M10 benchmark proof (all 60, including their 23,880 leaves), directly verifies all M10 witnesses, and replays every new proof root and leaf. It forms the new dual-threshold inequalities from raw-profile ledgers and uses the frozen independent sequential exact clipping implementation, without importing either primary optimizer. A cached exclusion is reused only for the identical root/node/technology and an independently proved pair of weakly easier inequalities; the harder pair's feasible relaxation is then a subset. This implication is independently tested, including failure upon reversal.

A constrained supremum interval [l,u], relative to an unconstrained benchmark [L,U] with L>0, gives

    max(0, 1−u/L) <= minimal proportional objective loss <= max(0, 1−l/U).

For the actual selected witness, the corresponding objective share is bounded by its objective value divided by U and by the smaller of one and its objective value divided by L. These are different concepts: guaranteed actual retention vs the certified opportunity cost of the optimally constrained value. Both are recorded. The M10 upper bound is also a valid (independent frozen) upper bound on the constrained set, and can sharpen the new proof's bound.

### 4. General comparative results

| Quantity | Observed |
|---|---:|
| Group/technology combinations | 15 |
| Base and focused distinct constrained decisions | 205 |
| Screen-specific constrained optimal-value comparisons | 410 |
| Gap-qualified comparisons | 410 |
| Maximum absolute gap (exactly below .00001) | approx .00000999999644 |
| Monotone continuum bands | 350 |
| Productive proof roots / nodes / leaves | 94,596 / 95,812 / 95,204 |
| Residual leaves | 0 |
| Team-restriction proof leaves | 1,105 |
| Selected witnesses with all-mutual-cooperation | 410 |

All selected witnesses strictly exceed both individual-worker and firm reservation levels, use zero signing transfer and select low_burden. Zero common signing is an outcome of selection, not an imposed constraint. These schedule labels bundle multiple primitives; no isolated causal effect of monitoring intensity is established. Selected team rate is 0 for 340 screen-specific rows and .05 for 70. Zero team reward does not mean lack of teamwork; mutual cooperation remains required.

At the three employer-surplus floor levels illustrated here, the table counts among 15 group/technology combinations with the stronger cooperative screen. The reported joint-welfare shares are feasible-witness lower bounds relative to the certified M10 upper bound, not rates of real-world workers or causal effects.

| Required employer surplus share | Minimum guaranteed joint share | Maximum guaranteed joint share | Cases with joint share ≥95% |
|---:|---:|---:|---:|
| 75% | 94.09% | 99.99% | 14/15 |
| 90% | 89.60% | 99.56% | 8/15 |
| 95% | 87.60% | 99.01% | 6/15 |

The inverse frontier exposes variation in the opportunity cost of insisting on nearly maximal modeled welfare. At the 99% welfare requirement, the smallest selected guaranteed firm-surplus share is 22.55% in H3 linear cost, while the largest is 97.30% in C3 steep cost. The independently bounded minimal proportional employer sacrifice in these two cases lies respectively in [77.427%,77.454%] and [2.672%,2.703%], rounded display. Neither a uniform win-win claim nor a uniform large sacrifice is supported. In 14 of 15 cases at the 75% firm floor, however, institutions can guarantee at least 95% welfare and at least 75% firm retention (the remaining case still guarantees 94.09% welfare).

### 5. H3 all worlds and records with uncertain cost, convex attribution fee

This group contains twelve scenarios, with two cost scales and all six inherited world/record contexts. The actual feasible contracts below maintain mutual cooperation throughout their entire realized-quality supports.

The 90% employer-floor contract improves sharply on the M10 firm-objective representative (which guaranteed about 83.32% of maximum welfare), and the reverse direction permits a credible alternative at 99% welfare. All numbers are rounded displays of exact CSVs; objective-value gaps are certified separately.

| Constraint | Guaranteed firm share | Guaranteed joint share | Pool p | q0 | Team rate t |
|---|---:|---:|---:|---:|---:|
| Employer anchor | 99.978% | 83.319% | .344607 | .99999997 | 0 |
| ≥95% firm | 95.002% | 92.172% | .402087 | .928541 | 0 |
| ≥90% firm | 90.003% | 96.493% | .437681 | .893673 | 0 |
| ≥75% firm | 80.379% | 99.481% | .480400 | .858666 | 0 |
| ≥95% welfare | 91.964% | 95.003% | .424712 | .905695 | 0 |
| ≥99% welfare | 84.724% | 99.001% | .465324 | .870287 | 0 |
| Welfare anchor | 25.905% | 99.986% | .437698 | .846423 | .05 |

At ≥90% firm, the actual net firm margin is .040293444, joint margin .071268155 and individual-worker worst margin .015487356; fee≈.03620381. For ≥99% welfare, firm margin .037929915, joint margin .073120744, worker margin .017595414; fee≈.02405731. The latter's minimal employer sacrifice relative to the true unconstrained firm maximum is independently bounded between 15.2351% and 15.2764%. These are valuations conditional on the specified welfare target, not a reason to think a pure-profit-maximizer would choose it without an implementation mechanism.

#### Focused upper-welfare refinement

The next table presents the inverse frontier case study. The final column is the selected team payment rate, not a cooperation indicator (all witnesses cooperate).

| Required welfare share | Guaranteed firm share | Team rate |
|---:|---:|---:|
| 99.0% | 84.724% | 0 |
| 99.1% | 83.851% | 0 |
| 99.2% | 82.951% | 0 |
| 99.3% | 82.049% | 0 |
| 99.4% | 81.119% | 0 |
| 99.5% | 30.005% | .05 |
| 99.6% | 29.184% | .05 |
| 99.7% | 28.355% | .05 |
| 99.8% | 27.512% | .05 |
| 99.9% | 26.650% | .05 |
| 99.95% | 26.226% | .05 |

Crucially, the sharp change is not merely a comparison of selected examples. Let L_994 be the certified lower bound on maximum firm surplus at the .994 welfare floor and U_995 the certified upper at the .995 welfare floor. The exact proof certifies

    V_F(.994 * U_J_common) >= L_994
    V_F(.995 * U_J_common) <= U_995

    L_994 - U_995 > .02287
    L_994 / U_F - U_995 / L_F > .51.

The exact realized welfare floors differ by .000073858668 in normalized units. The lower bound on the drop in the optimally attainable employer surplus equals approximately .0228729644, and the bound on the drop as a fraction of the unknown true employer optimum is approximately .5108436402. At 99.4% welfare at least 81.119% of maximum firm surplus is achievable. At 99.5%, at most 30.035% is possible (using the upper bound divided by the M10 lower bound, rounded UP); the returned feasible contract guarantees 30.005%.

This proves a very steep change within that 0.1 percentage-point interval of the conservative desired retention fractions. It neither locates a unique transition point nor establishes mathematical discontinuity. The brackets between knots are explicitly retained rather than linearly interpolated. The change could depend on the discrete team-rate menu, other fixed primitives, or response-stratum transitions.

### 6. Institutional menu counterfactual: isolate zero team reward

To test the role of the two allowed rates inside the H3 convex example, hold everything else—including all four schedules, continuous p,q0,k and uncertainty—in the permissive productive screen fixed, but restrict t=0. Reuse the exact simultaneous-threshold proof over all 276 productive roots in that sub-menu; a common witness is checked by its actual fee, full response band and direct independent ledgers. Every root is accounted for.

| Test on the restricted t=0 menu | Result | Interpretation |
|---|---|---|
| 99% welfare floor, nonnegative firm margin | Common witness | Seven proof leaves contain independently verified cooperative witnesses |
| 99% welfare floor, firm ≥ full-menu constrained lower bound minus .00001 (down-rounded) | Common witness | One independently verified cooperative witness; zero team rate can be near the full-menu compromise |
| 99.5% welfare floor, nonnegative firm margin | Exact exclusion | No productive contract in the zero-team menu meets both thresholds |
| 99.9% welfare floor, nonnegative firm margin | Exact exclusion | No productive contract in the zero-team menu meets both thresholds |

No residual occurred among 1,105 restricted proof leaves. The 99.5% and 99.9% exclusions on the larger productive screen also exclude the cooperative subset. A cooperative full-menu witness with t=.05 meets each floor, so within this **two-rate menu** the positive rate is necessary for those targets. This establishes that restricting the available institutional instrument matters. It does not show that the specific rate .05 is necessary when intermediate rates are allowed, or that introducing actual team bonuses causes the same effects in real workplaces.

### 7. Verification and reproducibility

- Full installed predecessor manifests for II-M27, II-M38, IV-M01 through IV-M10, plus the complete embedded frozen M10 directory compared bytewise.
- Independently replayed all 60 M10 benchmark objective covers (23,880 terminal proof leaves) on the audited raw ledger, including actual benchmarks and upper bounds. M11 ratio guarantees do not depend on unverified numerical maxima.
- 95,204 new exact constrained proof leaves across 94,596 roots. All 205 productive upper proofs qualify both screens through separately verified cooperative witnesses; no omitted root, orphan or missing subtree. Explicit residual count zero.
- Independent 1,161,537 topology/ledger/leaf/witness/frontier assertions; 78,996 exact new relaxed clipping checks and 16,208 independently validated monotone proof subset implications.
- Independent actual-witness test on all 410 rows, including the fixed other-objective floor, individual worker participation, real fee, normalized guaranteed shares and loss bounds. All 350 continuum bands independently checked against adjacent knots.
- Independent replay of four restricted-menu tests (1,105 leaves), exactly seven and one cooperative common witnesses for the two 99% checks and complete exclusion at the two higher requirements.
- 45 new targeted semantic assertions; 28 compiled single-site semantic mutants rejected, including reversed objectives, altered floor ratio bases, invalid incumbent seeds, incorrect band directions, weakened thresholds, omitted auditor constraints, false residual bounds and reversed monotone proof implications.
- Six exact result CSVs, complete fresh byte-exact generation, sealed SHA256SUMS inventory, and independent claim assertions tying aggregate results to the research note.

### 8. Limits and proposed IV-M12

M11 adds a quantitatively bounded institutional compromise frontier within the frozen environment. It does not make the worker rule space exhaustive, estimate the costs or actual attribution quality, solve a full dynamic or mixed-strategy equilibrium, characterize the economy-wide welfare objective, or infer causal effects from real labor markets. The cost and quality support are modeled inputs. It does not optimize the team rate continuously, assert exact attainment of any supremum, or give a uniformly fine global enclosure between retention knots. The focused case is explicitly exploratory.

**IV-M12 proposal: endogenous team reward and stability of the institutional threshold.** The above sharp change may arise from the inherited discrete team-reward menu {0,.05}. Introduce intermediate team-rate choices and then qualify the continuous team-rate range (or a rigorous upper/lower enclosure of that relaxation). Test whether the 99.4%–99.5% welfare cliff survives, narrows or disappears, preserving all M10/M11 feasible witnesses and all frozen cost/response assumptions. This would identify whether the apparent institutional tension is structurally durable or induced by an overly coarse contractual instrument menu.

### References

- Mavrotas, G. (2009). Effective implementation of the ε-constraint method in Multi-Objective Mathematical Programming problems. Applied Mathematics and Computation, 213(2), 455–465. https://doi.org/10.1016/j.amc.2009.03.037
- Ben-Tal, A. & Nemirovski, A. (1998). Robust Convex Optimization. Mathematics of Operations Research, 23(4), 769–805. https://doi.org/10.1287/moor.23.4.769
- Holmström, B. (1979). Moral Hazard and Observability. Bell Journal of Economics, 10(1), 74–91.
- Holmström, B. & Milgrom, P. (1991). Multitask Principal–Agent Analyses: Incentive Contracts, Asset Ownership, and Job Design. Journal of Law, Economics, & Organization, 7 (special issue), 24–52.
- Baker, G. P. (1992). Incentive Contracts and Performance Measurement. Journal of Political Economy, 100(3), 598–614.
