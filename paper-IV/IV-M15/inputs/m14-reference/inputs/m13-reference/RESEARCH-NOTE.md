# The Market for Kittens IV — IV-M13
## Generalized continuous institutional frontier

2026-12-29 · Constructed comparative experiment · Exact rational bounds

### Executive finding

IV-M12 established that the dramatic cliff in the focused H3 convex example was largely a consequence of restricting the team-payment rate to {0,.05}. The institutional threshold nevertheless survived: positive team reward was necessary at sufficiently high welfare requirements.

IV-M13 generalizes the continuous team-payment menu [0,.05] to **all five inherited uncertainty groups and three hypothetical fee curves**. It recomputes both unconstrained objective benchmarks for every combination and certifies the two directions of the compromise frontier, with explicit lower witnesses in the cooperative screen and complete upper covers on the larger productive screen. It also recomputes the welfare benchmark under the zero-rate counterfactual, matches exactly the old M11 99% welfare floor, and checks whether both objectives can simultaneously retain 99% of their true expanded-menu suprema.

The results are striking:

- **8/15** cases have a certified increase in the unconstrained joint-welfare optimum relative to M10; **0/15** have a demonstrated increase in unconstrained employer surplus. In every case the maximum possible increase in firm surplus over the old optimum is below .000010001 normalized units.
- **13/15** cases support at least 75% of the new firm optimum and at least 95% of the new welfare optimum. At the 90% firm requirement, 8/15 support at least 95% welfare.
- **4/15** cases require a strictly positive team reward to attain the conservative new 99% welfare floor; in the other 11 a zero-rate witness reaches it. This does not imply zero reward optimizes employer surplus at that floor.
- At the **same absolute** old M11 99% welfare floor, H3 linear and steep reveal large gains: the lower bound on the improvement in optimal firm surplus exceeds 46.65 and 59.89 percentage points, respectively, of the old firm benchmark. In the other 13, any such improvement is bounded above by .000014 normalized units.
- **15/15** cases exclude simultaneous retention of 99% of the true expanded-menu firm and welfare suprema, even after continuous rate choice. This conclusion uses explicit simultaneous-threshold certificates with benchmark LOWER bounds, not a comparison of sampled Pareto points.

All 165 optimization decisions close to the original absolute objective tolerance of .00001. The 15 simultaneous-threshold decisions are exact exclusions. There are no residual or wide bounds. This demonstrates that the size of institutional cliffs can be highly sensitive to the instrument menu while objective conflict remains structurally present within this constructed model.

### 1. Scope, frozen predecessor and definitions

Installed IV-M12 is pinned at repository HEAD 45a7c56a068fb9ea25790477f608d8f0b34b5fe0 at admission; its complete directory and all embedded antecedents are included unchanged. The source-check verifies II-M27, II-M38, IV-M01 through IV-M12 full manifests and specific model/result pins, and compares the embedded M12 directory with the installed predecessor. No changed economic primitives are hidden in the generalized model.

The groups are A5_private_strict, A5_both_cost_uncertain, H3_all_cost_uncertain, H5_private_cost_uncertain, and C3_both_cost_uncertain. The three hypothetical attribution-fee curves (linear, convex and steep) and four schedules (reviewed, careful_review, precision_review, low_burden) remain as in M09–M12. The p pool is in [0,6/5], the purchased guaranteed credited payout weight q0 in [3/4,1], the realized quality q anywhere in [q0,1], the common unconditional signing transfer k in [0,1/5], and the team rate t in [0,1/20]. The rates are coefficients on model team output, not measured percentages of actual payroll. The raw M07 640 payoff moments, four fixed worker rules, scenarios, reservation accounts, expected-person false-discipline caps and the credited/raw pool budget are frozen.

F(c) and J(c) are the separate worst-case primary-firm and two-worker-plus-primary-firm surplus margins of contract c relative to the inherited reservation accounts. Their minima can occur in different scenarios. Joint surplus is not all of society's welfare. The productive screen requires a nonempty weak pure mutual best-response set for every delivered q and scenario, and universal nonharmful productive responses, the original error cap, and individual and firm participation. The narrower cooperative screen requires all of these and mutual cooperation in every response.

M13 revalidates all 60 M10, 410 M11 and 26 M12 selected actual witness records from the raw physical moments, including all worker and employer margins, false-victim rates and cooperation flags. The older global proofs are frozen rather than re-proved in M13; the new benchmark and directional covers independently enclose the extended continuous model.

### 2. Affine representation and generalized necessary-set enclosure

For each profile z write worker i's pre-signing margin as

    m_i = A_i + B_i*p + C_i*t + D_i*y,    y=p*q.

Here D_i is the credited-minus-raw pool allocation, and C_i is half the discounted team output. The firm margin before signing is

    f_z = b_z - d_z*p - E_z*t - d_z*C(q0),

where b_z is after the scenario reservation and incremental monitoring-cost account, d_z is eligible discounted slots, E_z is team output and C is the inherited piecewise affine fee. Firm margin is f_z−2k. Joint margin is j_z−d_z*C(q0), independent of the team and pool transfer amounts. The exact raw ledger verifies the cancellation of the pool, team reward and signing transfers.

M12 used necessary pure-profile conditions at the mandatory quality endpoints for a high-welfare focus. At lower welfare levels many profiles can pass the physical welfare ceiling. We therefore generalize to a projection of every profile's entire weak pure-response relation. Fix an interval q0∈[l,h]. Any actual guarantee in the interval entails delivered q∈[h,1]. Undercharge the fee by C(l)≤C(q0), an optimistic relaxation for both objectives. For p≥0, the relevant delivered coordinate is y∈[h*p,p]. At p=0, y=0 for all q, so no fictitious extra payout states arise.

For a profile, every unilateral deviation condition is

    A+B*p+C*t+D*y ≥ 0.

A positive D gives an affine lower bound on y, a negative D an affine upper bound, and D=0 a direct affine restriction on (p,t). Include the delivered-band bounds h*p≤y≤p. A y satisfying all inequalities exists iff each lower bound is no larger than each upper bound and all D=0 inequalities hold. This is exact Fourier–Motzkin elimination of y, including weak singleton and tie boundaries. For every profile the result is a closed two-dimensional convex polyhedral set in (p,t).

The derived upper proof intersects the complete continuous (p,t) box with necessary conditions:

1. At each mandatory delivered endpoint h and 1 and for every scenario, at least one permitted weak pure response exists. Include the full deviation relation, optimistic physical joint margin, firm margin and that profile's own worker-deficit/signing-cap inequalities. If multiple profiles can serve, keep the full disjunction of those alternatives. For any own worker deficit d≥0, the firm must retain the target even after subtracting 2d.
2. If a profile can occur ANYWHERE on the mandatory delivered band, it must be nonharmful, productive, below the error cap, and meet the joint threshold using the optimistic fee. For eligible profiles, their pre-signing firm margin must be at least the firm threshold (since k≥0). Impose each condition as an implication from the exact projected pure-response set.
3. For an implication with projected antecedent defined by a conjunction of weak affine inequalities, its complement is a disjunction of STRICT opposite inequalities. Retain the successful firm's weak inequality, or one strict complement. The primary solver clips closed polygon branches and explicitly retains strict inequalities. For a nonempty closed convex polygon the centroid of its vertices satisfies all strict inequalities iff each is positive at some vertex. Discarding a bad tie is not allowed.
4. An empty necessary set excludes every real continuous (p,t,q0,k) contract in that closed quality interval meeting both thresholds. If the set is nonempty it is merely optimistic: the proof need not impose complete coverage of intermediate delivered qualities or all cross-profile common signing deficits. Both omissions can only enlarge the upper set.

The primary implementation eliminates y using rational lower and upper slopes and performs exact polygon clipping. A different independent implementation cross-multiplies the original positive- and negative-y-coefficient inequalities, retains zero-coefficient constraints, uses an oriented sequential boundary walk, and recursively checks mixed-open alternatives with an independently structured implication partition. It imports frozen independent raw and actual-witness routines, but no primary optimizer or geometry. Both use exact rational arithmetic.

For constructive lower bounds we use the cooperative profile (the sole mutually cooperative pair in this frozen rule space). At a rational q0, impose its exact endpoint conditions, the actual fee and the full common signing constraints; exclude every other pure profile's exact projected occurrence. Candidate selection and fixed-quality threshold bisection propose rational (p,t). Independently of those proposal conditions, the actual contract is checked by computing every profile's closed weak response interval in delivered q, requiring the union to cover [q0,1] in each scenario, and checking every response (including ties), exact real fee, both worker margins, firm margin, joint margin, error cap, and cooperation. k is the smallest admissible nonnegative transfer. This is a true cooperative witness, not a relaxed candidate.

Quality root caps follow from the physical welfare ceiling: each scenario needs at least one allowed profile whose pre-fee welfare supports the threshold at some q0. Inverting each exact piecewise fee and taking the maximum over eligible profiles then the minimum over scenarios gives a necessary cap. If none exists even at minimum fee the schedule is excluded. Closed binary quality subdivisions exhaust each remaining root. The upper target is down-rounded on a 10^-9 grid at incumbent+10^-5. A leaf exclusion proves an upper threshold; the gap is the largest upper threshold or incumbent minus the actual incumbent. Any depth/node-limited branch would require an independently checked wider bound and an explicit gap label. A diagnostic run with 300 nodes showed a loose C3 convex firm benchmark. Increasing the deterministic node limit to 4096 closed the flat-objective case (250 leaves, rather than accepting the provisional upper). All final leaves close; no exploratory diagnostic is treated as a result.

### 3. Experiment roster and normalization

For each of 15 combinations:
- Unconstrained benchmark: maximize F with J≥0, and maximize J with F≥0 (two decisions).
- Maximize J at firm retention ratios 75%, 90%, 95%, 99% of the NEW certified firm upper (four).
- Maximize F at welfare retention ratios 90%, 95%, 99% of the NEW certified welfare upper (three).
- Maximize F at the identical absolute old IV-M11 99% welfare floor (one).
- Maximize welfare under t=0 (one), for the institutional counterfactual.

Thus the roster is 11 actual optimization decisions per combination, 165 total. Each lower is an exact cooperative contract; each upper covers the larger productive screen. Hence both screen-specific values lie in the same reported bracket, not necessarily equal. The zero-rate benchmark upper is restricted to that exact line, not merely a sampled rate. A separate simultaneous-99% exclusion is qualified for each combination.

For the expanded menu, write S_F∈[L_F,U_F] and S_J∈[L_J,U_J] for each screen's true suprema. A retention floor alpha*U_F is conservative: any witness meeting it retains at least alpha of the unknown true F maximum. The guaranteed witness share of the other objective is L_constrained/U_other. This is the epsilon-constraint approach (Mavrotas 2009), not a weighted-sum assumption or linear interpolation. Since the new benchmarks can differ from old M10 values, the general relative tables are on the NEW benchmark scale. To identify a menu effect without moving a goalpost, a separate matched-old99 comparison preserves the exact M11 absolute floor and uses the old benchmark in relative comparisons.

For adjacent ordered knots, monotonicity of the constraint sets gives an enclosure [L(higher floor),U(lower floor)] for every intermediate floor. There are 105 independent derived bands; the largest width is about .02582404 normalized objective units. The ≤.00001 precision is at the evaluated knots, not throughout the interval. We chose the high-retention roster above rather than repeating every old intermediate ratio; the 100%-of-true-optimum tail is not mapped here and the earlier dense H3 convex refinement remains in frozen M12.

### 4. Benchmark and compromise comparisons

The projected continuous domain changes the welfare maximum in 8 cases with exact strictly positive lower bound on the improvement versus the frozen M10 upper. The maximum possible firm-benchmark gain over the old optimum across all cases is .0000100003202 normalized units, below .000010001; none is demonstrated positive. This is a precision-limited conclusion, not exact equality of firm optima.

The table reports each certified lower bound on welfare gain in normalized units (rounded display), plus the interval for the zero-rate welfare supremum as a fraction of the expanded-menu welfare supremum. The latter is [L_zero/U_J,min(1,U_zero/L_J)].

| Group | Fee | Welfare gain lower bound | Zero-rate welfare share interval | Zero rate sufficient at conservative new 99% welfare? |
|---|---|---:|---:|---|
| A5 private strict | linear | .000412257 | 98.807–98.820% | No |
| A5 private strict | convex | 0 | 99.392–99.404% | Yes |
| A5 private strict | steep | .000412257 | 98.807–98.820% | No |
| A5 both uncertain | linear | .001181253 | 99.141–99.155% | Yes |
| A5 both uncertain | convex | .000661898 | 99.526–99.540% | Yes |
| A5 both uncertain | steep | .001181253 | 99.141–99.155% | Yes |
| H3 all uncertain | linear | 0 | 98.933–98.961% | No |
| H3 all uncertain | convex | 0 | 99.481–99.508% | Yes |
| H3 all uncertain | steep | 0 | 98.933–98.961% | No |
| H5 private uncertain | linear | .001125247 | 99.153–99.168% | Yes |
| H5 private uncertain | convex | .000128012 | 99.532–99.546% | Yes |
| H5 private uncertain | steep | .001125247 | 99.153–99.168% | Yes |
| C3 both uncertain | linear | 0 | 99.007–99.029% | Yes |
| C3 both uncertain | convex | 0 | 99.513–99.535% | Yes |
| C3 both uncertain | steep | 0 | 99.007–99.029% | Yes |

Zero in the gain column is a nonnegative certified lower bound from nested-menu inclusion, not a proof of no improvement. The largest certified absolute welfare gain is approximately .001181253 in A5 both uncertain, linear and steep; that is above .85% of the old upper. These are small improvements in the unconstrained welfare endpoint, whereas the constrained compromise gains can be much larger.

| Required new firm surplus fraction | Minimum guaranteed new joint share | Maximum guaranteed new joint share | Cases with joint share ≥95% |
|---:|---:|---:|---:|
| 75% | 93.283% | 99.693% | 13/15 |
| 90% | 88.837% | 99.524% | 8/15 |
| 95% | 86.852% | 99.040% | 6/15 |
| 99% | 83.559% | 98.322% | 5/15 |

At the new 99% welfare floor, the guaranteed firm share ranges from approximately 44.644% (A5 strict linear) to 97.297% (C3 steep). The denominator is the expanded-menu firm maximum, not M10. M11's 14/15 figure at the 75%-firm requirement used its old welfare benchmark; the new 13/15 count is therefore not a deterioration theorem.

Every selected actual witness has strictly positive worker, firm and joint worst margins, zero signing transfer and schedule low_burden. These are outcomes of optimization, not imposed constraints; no isolated causal effect of the schedule name is inferred.

### 5. Matched counterfactual: genuine improvements at old 99% welfare

Changing both the model and relative benchmark can obscure instrument effects. At the exact old M11 99% welfare floors the certified results are:

| Focus case | Old feasible employer share | New feasible employer share | Certified minimum gain (percentage points of old firm maximum) |
|---|---:|---:|---:|
| H3 linear | 22.546% | 69.225% | >46.65 |
| H3 steep | 28.942% | 88.862% | >59.89 |
| Other 13 combinations | — | — | No proven positive gain; upper on each ≤.000014 normalized units |

The proof compares new lower against old upper, not just two witness points. For H3 linear, the certified absolute gain is about .0208878 margin units; steep is about .0208873. In both, the old M11 productive and cooperative brackets agree to the recorded precision, while the new upper is on the productive domain and lower cooperative.

The H3 convex dramatic cliff was qualified at 99.4–99.5% in M12, not at the matched 99% floor; this is consistent with M13's small matched difference for H3 convex. For linear and steep, a meaningful improvement is already present at 99%. The restricted-menu artefact is thus not confined to the original convex case, but its location and size vary by fee and uncertainty context.

### 6. Structural conflict and positive team reward necessity

For any group and fee, the new full-menu true joint supremum is at least L_J and at most U_J; the zero-rate true supremum is at most U_zero. If U_zero < .99 U_J, no zero-rate contract can meet that conservative target. In exactly four cases this inequality is certified: A5 private strict linear and steep, H3 all uncertain linear and steep. In all four even U_zero < .99 L_J, so the positive-rate necessity survives using the unknown true 99% benchmark, not merely an inflated upper reference. For the other eleven, L_zero≥.99 U_J, so an actual zero-rate witness suffices for the welfare target with employer/worker participation. It might yield less employer surplus than another positive-rate contract; this study does not infer a rate recommendation for an actual workplace.

To establish true joint objective conflict, we do NOT use the more restrictive .99 U_F and .99 U_J simultaneously and then infer impossibility at the true suprema. Instead, test the WEAKER absolute requirements

    F(c) ≥ .99 L_F,  J(c) ≥ .99 L_J.

Any contract retaining .99 of both true optima of either screen would necessarily meet those weaker thresholds. The separate complete quality-cover verifier excludes that relaxed simultaneous requirement on the productive domain for **all 15 cases**, using 68 leaves across all schedules. Thus no admissible contract in either screen achieves 99% of both true full-menu suprema. The new compromise frontier retains trade-offs even though the severe cliff from a coarse menu can be substantially reduced.

### 7. Qualification

| Criterion | Qualified result |
|---|---:|
| Group–fee combinations | 15 |
| Unconstrained full-menu benchmarks | 30 |
| New ratio-floor frontier decisions (both directions) | 105 |
| Matched-old floor decisions | 15 |
| Zero-team welfare benchmarks | 15 |
| Total optimized decisions, gap-certified | 165/165 |
| Additional simultaneous-threshold exclusions | 15/15 |
| Optimization and conflict exact cover leaves | 3,918 + 68 |
| Wider/residual leaves | 0 |
| Maximum absolute optimization gap | ≤.00001 |
| Monotone continuum bands | 105 |
| Old selected contracts independently revalidated | 496 |
| Independent main audit assertions | 63,420 |
| Independent derived-field checks | 930 |
| Independent conflict audit assertions | 14,189 |
| Targeted semantic assertions | 44 |
| Compiled semantic mutants rejected | 23 |
| Proof/result tamper cases rejected | 7 |
| Result CSV files | 6 |

The main and conflict proof replay verify every schedule cap, exact quality root and both child halves, no orphan/duplicate leaves, direction and threshold provenance, strict feasibility, full rate menu, and upper aggregation. The pure response projection and interval checking do not use floating-point tolerances. The scientific claim script recomputes aggregate gains, compromise counts, necessity classification, bounded benchmark changes and exact conflict roster. All six result CSVs are deterministically reproducible with Python standard library only; the manifest binds source and results.

### 8. Limits and proposed IV-M14

The strongest conclusion is conditional: these constructed labor-market environments admit sizable institutional compromises, and some of the opportunity costs seen under a coarse administrative menu are avoidable. The exact 99% incompatibility in all fifteen cases is within the specified rule space, uncertainty sets, fee functions and reservation accounts, not an empirical law. The model still uses weak pure mutual response in a fixed four-rule space, fixed schedules and a hypothetical credited allocation mechanism, not a full mixed/dynamic equilibrium or field-calibrated data. The equality of true productive and cooperative optima, exact attainment, exact Pareto curves and global continuity/differentiability are not asserted. The upper proof's optimistic omissions are explicitly one-sided; actual witness checks enforce the stronger universal conditions.

**IV-M14 proposal: robust institutional design under uncertainty about incentive implementation.** M13 treats the chosen rate t as exactly delivered while attribution weight has a delivered interval. Introduce a bounded deviation/tolerance in the actual delivered team reward, distinguish negotiated contract from realized compensation, and investigate whether the compromise contracts and narrow team thresholds survive implementation uncertainty. The objective is to identify stable institutional regions, not to infer practical rates from the constructed numbers. Preserve all M10–M13 pointwise benchmarks and witnesses for comparison, and qualify any new guarantees jointly over all allowed realized quality and rate values.

### References

- Mavrotas, G. (2009). Effective implementation of the ε-constraint method in Multi-Objective Mathematical Programming problems. Applied Mathematics and Computation 213(2), 455–465. DOI: 10.1016/j.amc.2009.03.037.
- Holmström, B. (1982). Moral Hazard in Teams. Bell Journal of Economics 13(2), 324–340.
- The Market for Kittens IV, M07–M12, frozen embedded moment ledger, robust attribution model, certificate and focused continuous-rate study.
