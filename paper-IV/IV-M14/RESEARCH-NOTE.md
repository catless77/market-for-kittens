# The Market for Kittens IV — IV-M14
## Robust delivery of team rewards under attribution uncertainty

2026-12-29 · Constructed comparative experiment · Exact rational bounds

### Executive finding

IV-M13 generalized the team-reward menu from discrete choices to a continuous rate and certified the resulting institutional frontier over five inherited uncertainty groups and three hypothetical fee curves. IV-M14 asks a different question: **does that frontier survive when the nominal reward is not delivered exactly?**

It does survive in the sense that all 195 focused optimization decisions have constructive cooperative witnesses and independently replayable upper bounds within 0.00001. But the new robust feasible sets are strictly less valuable: at every tested positive radius, both unconstrained objective benchmarks and the employer optimum at the identical absolute IV-M13 99% welfare floor decline in all 15 group–technology combinations. Thirty-one of the 165 selected IV-M13 witnesses cease to guarantee cooperation even at the smallest tested error, although re-optimized contracts are available. At the main radius, the employer surplus loss is materially larger in relative terms than the joint welfare loss. This is a result in the constructed economy, not a population estimate or a conclusion about real employers.

### 1. Scope and counterfactual

Frozen IV-M13 was installed at repository HEAD f6073dc1083d912a35015bb114f4d9fb76d83588 at admission. Its complete directory is embedded without alteration. The installed predecessor manifests, including II-M27, II-M38 and IV-M01 through IV-M13, and the complete embedded IV-M13 directory are checked independently by the source gate.

Keep the five IV-M13 uncertainty groups, all four review schedules, the linear/convex/steep fee curves, the raw physical payoff moments, the reservation accounts, the worker and firm participation conditions, the false-victim caps, and the same productive and cooperative screen definitions. No workers' strategy rules, baseline empirical inputs, cost scales or fee curves are recalibrated.

A contract selects pool p ∈ [0,6/5], nominal team coefficient s ∈ [0,1/20], minimum attribution quality q0 ∈ [3/4,1], a common signing transfer k ∈ [0,1/5] to each worker, and a review schedule. The delivered attribution quality remains in [q0,1]. Nature additionally selects a delivered team coefficient r in

    Rδ(s) = [max(0,s−δ), min(1/20,s+δ)].

The uncertainty set is the Cartesian product of these two closed intervals; the fee remains C(q0), as in IV-M13. The stress radii are 1/1000, 1/400 and 1/200, i.e. 2%, 5%, and 10% of the full allowed nominal coefficient span. The main radius is 1/400. These are hypothetical absolute error radii — not percentages of individual salary or estimated payroll error rates. They are symmetric before clipping; at nominal zero, positive delivery error remains possible. An exact contractual off switch and correlated errors are different models, not analyzed here.

Let F and J be separate worst-case discounted primary-firm and two-worker-plus-primary-firm reservation-relative surplus. Their minima can occur at different scenarios or realized uncertainty values. A larger uncertainty set cannot improve either feasible optimum under the same floor. The nominal delivery point is always included. Thus, for each fixed matched floor, its robust feasible set is nested in the pointwise one; strict comparisons nevertheless require disjoint certified numerical intervals.

The productive screen allows any weak pure response provided the full safety, productivity and participation conditions hold and at least one weak pure response exists at every realization. The cooperative screen further requires the mutually cooperative profile to be the only weak pure response everywhere. Weak ties are not broken in favor of the designer.

### 2. Continuous exact enclosure

For each frozen profile, worker utility before signing has the inherited affine form

    m_i = A_i + B_i*p + C_i*r + D_i*y,    y=p*q.

The firm margin before signing is

    f_z = b_z − d_z*p − E_z*r − d_z*C(q0),

where d_z denotes fee-incidence slots and E_z ≥ 0 is discounted team output. Firm margin is f_z−2k. Payments cancel in the corresponding joint ledger, although changing incentives, constraints and the selected policy can change optimal joint welfare.

Partition the nominal rate into three closed pieces [0,δ], [δ,1/20−δ], and [1/20−δ,1/20]. On each piece the delivered lower/upper boundaries are affine in s. Their overlaps at the two joins ensure exact closed coverage. For a quality cell [l,h], every q0 in that cell must deliver all qualities in [h,1]. Use the optimistic fee C(l) and mandatory rectangle in (y,r):

    h*p ≤ y ≤ p,
    r_low(s) ≤ r ≤ r_high(s).

For each unilateral deviation system A+B*p+C*r+D*y ≥ 0, first eliminate y by pairing each lower bound with each upper bound (keeping D=0 inequalities); then eliminate r, retaining the two affine rate boundaries. Both operations preserve existence of a weak pure profile on the closed mandatory rectangle. The result is a polygon in (p,s).

For every frozen scenario, require:
1. At all four corners of the mandatory delivered rectangle, at least one eligible weak pure profile, its worker deficits bounded by K, its optimistic firm margin covering twice its worst own deficit, and its optimistic joint margin satisfying the floor.
2. Any profile feasible anywhere throughout the rectangle must be productive, nonharmful, below the false-victim cap, and above the joint floor. Its optimistic firm pre-signing margin at r_low must meet the firm floor. This latter requirement is necessary because E_z is nonnegative, so the firm margin anywhere else is never larger.
3. For each projected weak antecedent, keep the strict complement: a violated projected inequality, not merely a weak equality. For productive upper bounds, the optional common signing and complete pure coverage between corners are relaxed. Nonempty optimistic sets are not contracts; an empty set excludes all actual contracts in that cell.

A certified quality root cap is obtained by inverting the inherited positive piecewise fee against welfare and physical flags in every scenario. The algorithm bisects quality cells until each can be excluded at an objective threshold no more than 0.00001 above the incumbent, or records a wider bound with explicit status. Each decision covers all four schedules and all three rate pieces. The aggregate upper is the maximum of threshold leaves and the lower witness. A root with no possible physical welfare is certified separately. An exclusion at a positive target is not an exclusion of feasibility itself.

For lower bounds, at the exact proposed q0 and exact fee, require CC at all four actual corners; affine inequalities imply CC is weak pure throughout the rectangle. Every alternate weak pure profile is tested against that entire closed rectangle, including interior points, edges and singletons. Signing is the maximum of zero and the worst worker deficit, subject to k ≤ 1/5 and every actual firm participation constraint. The minimum firm value checks both actual rate endpoints. Fix k rather than reoptimizing it for the old-witness survival experiment.

The two screens' true optima are bracketed by the same conservative interval: a cooperative lower witness is admitted by both, and the larger productive screen is bounded above. This does not imply the two optima are identical to arbitrary precision.

The independent verifier starts from the original frozen physical moments rather than using the primary optimizer's projection or witness evaluator. It constructs raw coefficients in a different coordinate order, uses positive cross-multiplication to eliminate both uncertainty coordinates, sequential convex clipping, and separate strict-disjunction recursion. It verifies all actual margins, quality joins, nominal piece identities, threshold provenance and global upper aggregation.

### 3. Experiment roster

For each of 15 group–technology combinations, at each of three positive radii:
- maximize firm surplus F with J ≥ 0;
- maximize joint surplus J with F ≥ 0;
- maximize F at exactly the absolute IV-M13 99% welfare-retention floor, **not** 99% of the diminished robust benchmark.

At main radius 1/400 additionally maximize J at 75% and 90% of the robust firm upper benchmark and maximize F at 95% and 99% of the robust welfare upper benchmark. Hence 15×(3×3+4)=195 decision rows. An upper-based retention floor guarantees at least that fraction of either true optimum for any admitted witness. No finding for a relative floor is conflated with a matched absolute-floor comparison.

The earlier selected witnesses are revalidated at δ=0, including their original payments and all margins, then held fixed at each stress radius (165×3=495 positive-radius tests). Old-witness survival does not reoptimize p,s,q0,k or the schedule.

The simultaneous-99% challenge at the main radius uses 0.99×the LOWER bound of each robust unconstrained benchmark. Those thresholds are necessary for attaining 99% of the unknown true optima; exclusion of the joint feasible set at the weaker thresholds establishes the stronger true-optimum conflict. There is no assumption that a nonexcluded set would itself be feasible.

For matched losses, [L0,U0] encloses the old optimum and [Lδ,Uδ] encloses the robust optimum. The nonnegative loss is enclosed by [max(0,L0−Uδ), U0−Lδ], by nesting. Exact positive lower loss is the strict-loss witness; rounded display is never used for admission.

<!-- BEGIN COMPUTED RESULTS -->

### 4. Quantitative findings

**195/195** optimization decisions have certified gaps at most 0.00001; 0 are exact exclusions and 0 have residual bounds. Total quality-cover leaves: 7,949; wide-bound leaves: 0.

| Radius (absolute coefficient) | Old fixed witnesses still cooperative and feasible | Strict firm benchmark loss | Strict welfare benchmark loss | Strict loss at same pointwise 99% welfare floor |
|---:|---:|---:|---:|---:|
| 0 | 165/165 | — | — | — |
| 0.0010 | 134/165 | 15/15 | 15/15 | 15/15 |
| 0.0025 | 134/165 | 15/15 | 15/15 | 15/15 |
| 0.0050 | 134/165 | 15/15 | 15/15 | 15/15 |

The strict loss count requires the robust upper to lie below the pointwise lower. Fixed-witness failures are failures of the cooperative screen, not proof that no productive equilibrium survives.

At the main radius 0.0025, the following table shows absolute loss brackets (normalized discounted surplus units). Each is computed from identical objective and floor; values are rounded for display.

| Group | Fee | Firm max loss [L,U] | Welfare max loss [L,U] | Firm loss, fixed pointwise welfare floor [L,U] |
|---|---|---:|---:|---:|
| A5_private_strict | linear | 0.003201–0.003222 | 0.000261–0.000282 | 0.006413–0.006434 |
| A5_private_strict | convex | 0.003201–0.003222 | 0.000043–0.000064 | 0.003201–0.003222 |
| A5_private_strict | steep | 0.003201–0.003222 | 0.000261–0.000282 | 0.006413–0.006434 |
| A5_both_cost_uncertain | linear | 0.003199–0.003220 | 0.000235–0.000256 | 0.003199–0.003220 |
| A5_both_cost_uncertain | convex | 0.003199–0.003220 | 0.000116–0.000137 | 0.003199–0.003220 |
| A5_both_cost_uncertain | steep | 0.003199–0.003220 | 0.000235–0.000256 | 0.003199–0.003220 |
| H3_all_cost_uncertain | linear | 0.001553–0.001574 | 0.000035–0.000056 | 0.003117–0.003138 |
| H3_all_cost_uncertain | convex | 0.001553–0.001574 | 0.000017–0.000038 | 0.001553–0.001574 |
| H3_all_cost_uncertain | steep | 0.001553–0.001574 | 0.000035–0.000056 | 0.003116–0.003137 |
| H5_private_cost_uncertain | linear | 0.003201–0.003222 | 0.000183–0.000204 | 0.003201–0.003222 |
| H5_private_cost_uncertain | convex | 0.003201–0.003222 | 0.000086–0.000107 | 0.003201–0.003222 |
| H5_private_cost_uncertain | steep | 0.003201–0.003222 | 0.000183–0.000204 | 0.003201–0.003222 |
| C3_both_cost_uncertain | linear | 0.001811–0.001832 | 0.000045–0.000066 | 0.001811–0.001832 |
| C3_both_cost_uncertain | convex | 0.001811–0.001832 | 0.000022–0.000043 | 0.001811–0.001832 |
| C3_both_cost_uncertain | steep | 0.001811–0.001832 | 0.000045–0.000066 | 0.001811–0.001832 |

- Firm benchmark loss across cases spans an enclosing relative range of 2.552%–6.720% of the corresponding pointwise optimum.
- Joint welfare benchmark loss across cases spans an enclosing relative range of 0.023%–0.183% of the corresponding pointwise optimum.
- 13/15 cases constructively retain 75% of the robust firm optimum AND at least 95% of the robust welfare optimum. These are sufficient witnesses, not exclusions for the remaining cases.
- 8/15 cases constructively retain 90% of the robust firm optimum AND at least 95% of the robust welfare optimum. These are sufficient witnesses, not exclusions for the remaining cases.
- 15/15 simultaneous true-99%-of-both robust optimum challenges are certified exclusions (192 cover leaves); remaining challenges, if any, are unresolved.

<!-- END COMPUTED RESULTS -->

### 5. Interpretation and limits

The robustness price does not mean that cooperation becomes impossible or that deception becomes profitable. It indicates that exploiting an exact delivery threshold can produce fragile institutional contracts; the designer has to leave slack for a lower delivered reward in incentives and a higher delivered reward in the firm's worst-case account. The loss of joint welfare is relatively small in the constructed economy. The team payment is a transfer within the joint account; the adverse effect comes through feasible incentives, participation and choice of other costly instruments, not direct subtraction of the team payment from joint welfare.

The 31 old-contract failures at each positive radius are classified by the first deterministic failing check; they lose universal CC validity. The other 134 pass the complete cooperative screen. The count is of selected contract records, not independent contexts or a frequency estimate. The stability of that count across the three radii is specific to this witness bank. Neither it nor the benchmark losses establishes a causal effect in an empirical labour market.

This is a finite constructed economy, fixed rule library, pure-profile equilibrium screen, no new employer learning dynamics, no mixed strategy completeness, no empirical identification, no probabilistic distribution for implementation error. The model also treats employer fee commitment as exact and assumes all combinations of quality and team-rate error are possible. A different correlation structure, a hard off switch, endogenous audit precision, or a dynamic error process can change the results. The findings cannot be used to predict deception frequencies.

The next natural experiment is to distinguish a hard zero-reward switch from imperfect positive-rate delivery and make precision an explicit costly institutional choice. This separates simple transfer leakage at nominal zero from robustness slack and permits a design frontier over the costs and benefits of improving implementation fidelity.

### 6. Reproduction and methodological context

The executable evidence consists of the exact six CSVs, source pins, original IV-M13 embedded directory, exact primary solver, separate raw-ledger verifier, 66 semantic assertions, 25 compiled semantic mutants, certificate tamper probes, computed-note correspondence and fresh regeneration. The installer refuses overwriting a different destination, verifies the complete frozen chain, and performs qualification before copying. It never stages, commits or publishes.

The methodological link to robust optimization is the use of deterministic uncertainty sets rather than an assumed probability distribution: Ben-Tal, A. and Nemirovski, A. (1998), “Robust Convex Optimization,” Mathematics of Operations Research 23(4), 769–805, DOI: 10.1287/moor.23.4.769. IV-M14 itself is a disjunctive game-level exact geometric enclosure; the convex optimization reference does not prove the economic conclusions or replace independent executable verification.
