# The Market for Kittens IV — IV-M10
## Joint continuous employer contracting under costly attribution guarantees

2026-12-29 · Constructed comparative experiment · Certified global objective bounds

### Executive finding

IV-M09 optimizes attribution investment continuously, but its relative bonus pool comes from ten predeclared values. IV-M10 removes that restriction and allows the entire inherited IV-M08 pool interval [0,1.2], jointly with the investment guarantee and common signing transfer. All other primitives are frozen. The result is a certified global optimization over the continuous contract variables, conditional on the still-discrete schedule and team-rate choices, and the still-restricted pure fixed-rule response model.

All 60 global program comparisons have a positive feasible objective and an independently certified absolute supremum gap at most .00001. In 50 comparisons the new feasible witness strictly beats the exact IV-M09 finite-menu supremum, not merely its near-optimal witness. Crucially, employer-profit and joint-welfare objectives are not simply associated with different example contracts: **in all 15 group/technology combinations no admissible contract can lie within .00001 of both respective suprema simultaneously**. This follows from a separate exact infeasibility certificate covering every productive response-floor region, not from numerical comparisons of selected representatives.

These are comparative results in a hypothetical, robust, two-worker model. They neither estimate real prices or employee behavior nor recommend purchasing an actual monitoring technology.

### 1. Inherited environment and scope of relaxation

The installed predecessor is frozen IV-M09. Its complete directory is embedded and compared byte-for-byte; all earlier pinned manifests are validated. The 640 raw moment rows, world and institution scenarios, four fixed worker rules, schedule parameters, team rates {0,.05}, cost-scale uncertainty, worker and firm reservation payoffs, and three hypothetical fee curves remain unchanged. The five uncertainty groups are A5 private strict false-victim cap, A5 both records uncertain cost, H3 all worlds and records uncertain cost (12 scenarios), H5 private uncertain cost, and C3 both records uncertain cost. See M09 for the exact definitions.

Only the pool support changes: from M09's ten-point menu to p∈[0,6/5] from M08. The employer also chooses realized-quality floor q0∈[3/4,1], with realized credited-payout weight q anywhere in [q0,1], and common signing transfer k∈[0,1/5]. The continuous investment index is x=4q0−3∈[0,1]. Fee per expected discounted eligible pair-slot:

    C(x) = a min(x,1/2) + b max(0,x-1/2)

| Hypothetical cost technology | a | b | Fee at x=1 |
|---|---:|---:|---:|
| linear | .10 | .10 | .10 |
| convex | .05 | .15 | .10 |
| steep | .10 | .40 | .25 |

This is a payout-mixture guarantee, not a measured probability of correct attribution, surveillance or detection. Credit itself remains imperfect in the inherited model.

The worker utility and firm/joint surplus ledgers are identical to M09. With y=pq, y0=pq0, raw/credited share coefficients R_i and C_i, team reward t, output Y, cost scale c and monitor/review expense M, eligible pair slots D, and inherited prebonus quantities:

    U_i(p,y) = U_i^0 + tY/2 + pR_i + y(C_i-R_i) + k
    F(p,q0) = F^0 - (c-1)M - tY - pD - C(4q0-3)D - 2k
    J(q0)   = J_nominal - (c-1)M - C(4q0-3)D

Participation and objective margins subtract the relevant context-specific reservation accounts. The joint account is two workers plus the primary firm; it is not economy-wide welfare. The worst-case individual, firm, and joint margins can occur in different scenarios/responses, and therefore their separate worst-case values need not add.

The robust program must pass for every scenario, every realized q∈[q0,1], and every weak pure mutual best response among the four fixed rules: no actual harm, productive profile, inherited expected-person false-discipline cap, both workers individually weakly above reservation, and firm weakly above reservation. The stricter cooperative screen requires universal mutual cooperation in addition. Absence of a pure response at any delivered quality is unresolved and rejects that program; no mixed-equilibrium assertion is made.

Employers maximize their worst-case firm margin; the planner maximizes worst-case joint margin subject to exactly the same participation and screening constraints. The normalized outside option is zero, not an independently solved no-program equilibrium. The robustness concept shares the standard requirement that inequalities hold for all realizations in a declared uncertainty support, as in Ben-Tal and Nemirovski (1998, 1999); neither their theory nor agency theory calibrates this experiment.

### 2. Why the optimization is not an ordinary linear program

The best-response inequalities remain affine in (p,y). But the technological fee depends on q0=y0/p when p>0, not on y0. Treating the fee as linear in y0, or simply optimizing a two-dimensional grid, would solve a different problem or provide an unjustified maximum.

M10 therefore produces rigorous finite rational lower and upper bounds on the **continuous global supremum**. The design target is an absolute gap of 1/100000 in inherited normalized payoff units. Numerical rounding is for display only. All mathematical predicates, polygon vertices, fee envelopes, threshold tests, witness utilities and proof comparisons use exact fractions. A positive gap is not a proof of attainment, and M10 makes no exact-maximizer or unique-optimum claim.

### 3. Exact response-floor partition

1. Clip the wedge 0≤p≤1.2, .75p≤y≤p by each of a profile's unilateral deviation inequalities; its weak pure response region is a closed convex polygon, segment, point, or empty.
2. Collect p coordinates of all vertices and crossings of active nonvertical response polygon edges. Include p=0, p=1.2, and the technology kink line y=.875p. This vertical decomposition partitions p into singleton lines and open intervals. Across each slab, all active response boundary lines have fixed order; at a singleton p, explicitly include every vertical boundary endpoint.
3. Within each p stratum alternate singleton y slices and open slices between ordered boundaries. A cell is the relative interior of its rational closure polygon (triangle, trapezoid, segment or point). Weak response sets are constant on these relative interiors. Cost-scale duplicates share the same worker response geometry but not firm payoffs.
4. For a floor (p,y0) within a given cell, the delivered vertical band reaches every later slice in that p stratum, including all singleton ties. A bad/no-pure-response slice anywhere in this suffix rejects the guarantee. The robust response set and its firm/joint ledgers therefore remain fixed throughout that floor cell.

The origin requires separate handling: p=0 means realized q cannot affect workers' payout or response; the lowest fee at q0=.75 weakly dominates all other q0 choices at p=0 for both objectives and participation. One origin cell with this choice suffices to bound the entire p=0 decision line.

For each response occurring in the suffix, the worker participation deficit is affine in (p,y). On the current suffix slice its limiting range starts at the variable floor y0 and ends at the cell's affine upper boundary. On every subsequent slice both boundary values are affine in p. Weak participation over an open slice is equivalent to weak participation at the limiting endpoints for the corresponding response, whether or not that response is available at the endpoints. Hence the minimum feasible common signing transfer is

    k_min(p,y0) = max(0, every affine worker deficit).

The true firm surplus with k_min is the minimum over every profile's surplus before signing minus twice k_min. All transfers cancel in the joint account. The same k_min suffices for the planner; increasing k never improves its objective or feasibility. The constraints and objectives use the full robust suffix, not selected favorable responses or nominal q alone.

### 4. Certified continuous global optimization

On any nonempty closed subpolygon of a floor cell let r=max p, and define ell=min(y0/p), h=max(y0/p) over positive-p vertices. Linear-fractional q0 on a convex polygon is a p-weighted average of these vertex ratios (an origin vertex contributes zero weight). For p>0, ell≤q0≤h and:

    q_L(p,y0) = ell + (y0-ell*p)/r ≤ q0
    q_U(p,y0) = h + (y0-h*p)/r ≥ q0.

These affine bounds are exact at p=r. The cost is affine and nondecreasing on the cell's fee segment, so substituting q_L gives a lower fee and an **optimistic** bound on both the firm and joint margin; substituting q_U gives a conservative fee for finding witnesses. Nonnegative discounted slot incidence D is checked from raw moments. Neither bound is used as the true fee of an accepted witness.

Using the optimistic fee, the requirement that a given firm or joint objective reaches threshold T, together with k_min≤.2 and firm participation, becomes a finite intersection of rational half-planes in (p,y0): enforce every worker deficit against the cap, and every firm surplus against twice each deficit, and every relevant objective line against T. For a firm threshold T>0, the latter already imposes firm participation. For the joint objective it must be imposed separately. A nonempty relaxed polygon is insufficient if it lies entirely on an excluded boundary of the original relative-interior cell. Exact clipping and relative-interior membership decide this condition.

If no relative-interior point of the optimistic polygon reaches T, the true objective supremum on that subregion is at most T. If it does, attempt exact rational witnesses, always using actual C(x), and then split the closed subpolygon by a midpoint p line or midpoint ratio line y0=q_mid p; these two closed children cover the parent. Shared boundaries are harmless because the cover is conservative. Recurse until the threshold exclusion is proved. Downward rounding of thresholds to a rational 10^-9 grid preserves the requested gap and reduces certificate size; no objective value or feasibility decision is rounded.

M09's exact feasible selected contracts seed incumbent lower bounds. A feasible witness improves the incumbent if its actual objective exceeds it. Each terminal proof leaf records a threshold at most the then incumbent plus .00001. Since incumbents never decrease, the largest leaf threshold is at most the final incumbent plus .00001. The predecessor exact supremum must also lie under the leaf-cover bound. If a node budget or precision limit prevented exclusion, its residual would be recorded with a weaker safe upper bound and the decision would not be called qualified unless the global gap still met the design target. **No residual leaves occurred here.** Completeness is certified independently for every passing root and binary partition; a local numerical optimizer is never used as evidence.

### 5. Results

| Account | Observation |
|---|---:|
| Exact floor/response cells across 40 schedule/rate/group families | 5,488 |
| Productive suffix screen passes (before participation) | 2,284 |
| Of these, all-mutual-cooperation suffix passes | 1,674 |
| Nonproductive response somewhere in suffix, precedence-coded | 2,352 |
| No pure response somewhere in suffix, precedence-coded | 778 |
| False-victim cap violation, precedence-coded | 74 |
| Global decision comparisons (5 groups × 3 costs × 2 screens × 2 objectives) | 60 |
| Global comparisons certified gap ≤ .00001 | 60 |
| Feasible M10 witness strictly exceeds exact M09 menu supremum | 50 |
| Of strict improvements, firm / joint comparisons | 30 / 20 |
| Search roots / nodes / proof leaves | 23,748 / 24,012 / 23,880 |
| Residual leaves | 0 |

Counts of screen-passing floor cells are *not* feasible participation-region counts or population frequencies. All selected witnesses strictly exceed both individual-worker and firm reservation values, use zero common signing transfer, select low_burden, and have all-mutual-cooperation. This does not mean every feasible contract is cooperative or that zero signing transfers are always necessary. Neither schedule labels nor a construct's bundled parameters identify a causal effect of monitoring intensity. Productive and cooperative comparisons have identical selected objective lower bounds; their global optima are each separately bounded, not proven exactly equal.

The continuous pool relaxation strictly improves every employer-objective comparison (15 distinct group/technology cases, duplicated across screens). Joint-welfare improvement is strictly established in ten of 15 distinct cases. For the five other cases it is not established by the returned witness versus the exact M09 supremum; the larger feasible set cannot have a lower supremum.

#### H3 all-world/all-record, uncertain cost, convex fee

The following two actual admissible, certified near-optimal contracts both preserve mutual cooperation over all 12 scenarios and their entire respective delivered-quality supports. Values in the table are rounded; exact fractions are in selection.csv.

| Contract and margin | Employer objective | Joint-welfare objective |
|---|---:|---:|
| Pool p | .344606602 | .437697940 |
| Team rate t | 0 | .05 |
| Guaranteed floor q0 | .999999971 | .846423345 |
| Incremental fee / eligible discounted pair-slot | .099999982 | .019284669 |
| Minimum individual worker margin | .008389469 | .031125602 |
| Minimum firm margin | .044759004 | .011597465 |
| Minimum joint margin | .061537941 | .073848668 |
| Worst expected false-victim persons | .003201142 | .003201142 |
| Common signing transfer per worker | 0 | 0 |

Certified objective intervals (rounded to nine decimals for display; exact lower and upper rational endpoints are in the CSV):

- Employer: [.044759004, .044769004].
- Joint welfare: [.073848668, .073858668].

The employer witness purchases almost complete guaranteed attribution with a much smaller relative prize, while the welfare witness tolerates a weaker guarantee and supplies a team-based reward. Comparing these feasible witnesses, joint gain is roughly .01231 greater at the planner contract, while employer gain is roughly .03316 lower. An exact common maximizing contract is not established, nor is the exact optimal q0 known; even a displayed value near 1 does not prove that q0=1 is optimal or attained.

For the H3 steep-fee scenario, the employer witness's q0 shifts to approximately .875, p≈.459475, and fee≈.05, while the welfare witness remains around q0=.846 and t=.05. As in M09, quality expenditure and prize allocation act as substitutes in this constructed comparison. This is not a general comparative-static theorem.

### 6. Stronger result: no jointly near-optimal contract

Comparing two witnesses alone cannot exclude a third contract that is near-optimal for both objectives. M10 tests this explicitly.

Let L_F and L_J be the smaller of the independently verified productive/cooperative feasible objective lower bounds for the group and technology. For each of the 15 combinations use thresholds

    T_F = floor_1e-9(L_F - .00001)
    T_J = floor_1e-9(L_J - .00001).

A contract within .00001 of both true respective suprema (under either screen) must meet BOTH of these thresholds, since each supremum is at least its corresponding L. Test their simultaneous feasibility on every productive suffix root, applying the optimistic fee envelope, all worker-cap constraints, every net firm constraint ≥T_F and every joint constraint ≥T_J. An absence of a relative-interior solution to this outer relaxation certifies exclusion for the entire root. Cover all roots (or recursively subdivide if needed). The same proof covers the narrower cooperative screen.

For H3 convex, the exact pair of thresholds is .044749004 and .073838668. The proof excludes their simultaneous satisfaction over the full continuous pool/guarantee/signing domain and all eight schedule/team-rate alternatives. No single admissible contract can be within .00001 of both the employer and joint-welfare optima in this example.

**Across all 15 combinations**, the independently replayed proof covers 6,852 productive roots/leaves and excludes simultaneous near-optimality. There were zero unresolved leaves and zero common witnesses. This is the core new scientific result of M10: in the modeled contract environment, the privately optimal institutional choice and the collective-welfare optimum conflict even after eliminating the arbitrary finite bonus-pool menu. This does not imply actual employers necessarily choose profit over workers' interests or that a conflict exists in every conceivable labor market.

### 7. Verification and reproducibility

- Full installed predecessor manifests for II-M27, II-M38, IV-M01 through IV-M09; complete embedded M09 directory compared bytewise.
- Standalone checker imports no M08/M09/M10 solver. Derives raw payoff coefficients and unilateral weak best-response inequalities from all 640 frozen moments, independently proves every cell's response inclusion/exclusion and complete vertical coverage, including p endpoints and fee kink; explicitly enumerates all suffixes.
- Independent sequential rational polygon clipping with full raw constraint lists (no solver dominance pruning) verifies exact optimistic-threshold exclusion for each leaf. Checks full binary cover, no omitted root or orphan leaves, proof-summary identities and valid global bounds. A separate exact fixed-p interval reconstruction verifies every M09 and M10 selected witness, minimal common signing transfer, all response ties, objective and false-cap margins. The predecessor exact menu suprema are carried into and checked against the proof.
- Independent proof of all 15 simultaneous-threshold exclusions, including every passing productive root.
- 371,582 independent exact topology/ledger/leaf/witness assertions, 60 targeted semantic assertions, 24 compiled single-site semantic mutants rejected behaviorally, including missing response strata, incorrect fee incidence, excluded response boundaries and auditor acceptance of a false/missing proof.
- Six exact result CSVs, with complete fresh byte-exact generation and SHA256SUMS sealed inventory. Research-note claim checks bind aggregate counts and H3 directions to sealed CSVs.

### 8. Limitations and next milestone

M10 certifies continuous suprema only within an explicitly bounded model. It does NOT prove exact attainment, characterize the full Pareto set, optimize team rates continuously, calibrate the fee/quality support, or introduce general mixed or dynamic strategic equilibria. The p=0 dominance relies on nonnegative per-slot fees and unchanged responses; the baseline guarantee .75 is assumed. The objective gap is absolute, in normalized model units, not statistical error. High-stakes decisions in reality require empirical evidence and institution-specific analysis. The modeled joint account is not a complete measure of society's welfare.

**IV-M11 proposal: participation-constrained institutional compromise.** Trace the certified robust trade-off frontier between employer surplus and joint surplus with an explicit minimum employer margin (or share of the employer optimum); identify attainable contracts that preserve cooperation and quantify the opportunity cost of shifting toward collective welfare. Preserve M09 and M10 as frozen benchmarks. This should clarify which institutional interventions can align incentives rather than merely demonstrate divergence.

### References

- Holmström, B. (1979). Moral Hazard and Observability. *Bell Journal of Economics*, 10(1), 74–91.
- Holmström, B. & Milgrom, P. (1991). Multitask Principal–Agent Analyses: Incentive Contracts, Asset Ownership, and Job Design. *Journal of Law, Economics, & Organization*, 7 (special issue), 24–52.
- Baker, G. P. (1992). Incentive Contracts and Performance Measurement. *Journal of Political Economy*, 100(3), 598–614. https://doi.org/10.1086/261831
- Ben-Tal, A. & Nemirovski, A. (1998). Robust Convex Optimization. *Mathematics of Operations Research*, 23(4), 769–805. https://doi.org/10.1287/moor.23.4.769
- Ben-Tal, A. & Nemirovski, A. (1999). Robust Solutions of Uncertain Linear Programs. *Operations Research Letters*, 25(1), 1–13. https://www.sciencedirect.com/science/article/abs/pii/S0167637799000164
