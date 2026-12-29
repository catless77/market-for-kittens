# The Market for Kittens IV — IV-M09
## Endogenous attribution investment under uncertain delivery

2026-12-29 · Constructed comparative experiment · Exact rational qualification

### Executive finding

IV-M08 showed that an attribution institution with a sufficiently high *capacity* could admit cooperation, even with a positive fee. It did not establish that buying capacity guarantees that quality, or that a profit-seeking employer would choose to do so.

IV-M09 makes the **guaranteed delivered credited-payout weight** a continuous employer choice, with explicit incremental costs and robust participation. Over the declared menu, a mutually cooperative, productive, nonharmful contract with strictly positive worst-case firm and joint gains exists in all five constructed uncertainty groups and under all three hypothetical technologies. The employer's and joint-welfare objectives frequently favor different allocations. Their distinction is not merely theoretical: firms often select more expensive attribution and a smaller relative bonus pool, preserving more surplus for themselves; the welfare objective often selects cheaper attribution and a larger bonus or a team reward.

These are restricted model results, not estimates of actual monitoring cost, employee behavior, or a recommendation about which real-world systems to procure.

### 1. Inherited environment and scientific question

The complete IV-M08 predecessor is pinned and embedded unmodified. IV-M08 itself lifts 640 discounted payoff-moment rows from IV-M07's finite dynamic two-worker environments and four fixed worker rules (neutral, improve, cooperate, harm). In M09, workers respond by weak pure mutual best responses among those fixed rules. This is not a dynamically solved Markov-perfect game. All tied pure responses must satisfy the screen; absence of a pure response is unresolved, not evidence of safety. Mixed strategies and additional deviations are not characterized.

The threatened incentives are standard issues in agency theory: Holmström's *Moral Hazard and Observability* (1979) studies the value of imperfect information for contracting; Holmström and Milgrom's *Multitask Principal–Agent Analyses* (1991) emphasizes the allocation of effort across competing tasks; Baker's *Incentive Contracts and Performance Measurement* (1992) explains why proxy measures of the principal's objective can distort incentives. These motivate the distinction between raw performance proxies and credited contributions. None calibrates our numerical technology.

Research question: given a costly attribution technology with uncertain delivery, is a credible quality guarantee privately worthwhile and does its employer-selected level maximize modeled joint gains?

### 2. Technology and decision problem

The employer chooses a schedule s, pool p, team rate t, common signing transfer k, and normalized continuous investment x in [0,1]. It purchases a quality-floor guarantee

    q0 = 3/4 + x/4,   realized q ∈ [q0,1].

Quality throughout is the M08 **payout-mixture weight**, not a classifier's accuracy, probability of detection, or probability that a claim is true. Weight 1 puts the relative bonus entirely on the inherited credited allocation (which is itself imperfect). The floor concerns implementation of this mixture, not a guarantee of correct attribution. At x=0 a baseline floor 3/4 is assumed, not estimated. The upper endpoint 1 at all investment levels deliberately allows uncertain delivery without assigning a probability distribution. In M08 a capacity was an upper bound; M09's quality floor is a new institution.

The incremental fee per discounted eligible pair-slot is

    C(x) = a min(x,1/2) + b max(0,x-1/2).

| Technology | First marginal rate a | Second marginal rate b | Fee at x=1 |
|---|---:|---:|---:|
| linear | .10 | .10 | .10 |
| convex | .05 | .15 | .10 |
| steep | .10 | .40 | .25 |

This is a piecewise-linear convex cost in normalized investment. Fee is charged against each profile's expected discounted eligible pair-slots D; it is not an upfront cash payment or a sunk investment common across different D. It is additional to the frozen monitoring, review and attribution expense already represented in M07/M08. Technologies are separately evaluated counterfactuals, not an empirically available market menu.

For a context and response profile r, write raw payout shares R_i, credited payout shares C_i, team output Y, primary-firm cost scale c, monitor-review expense M, worker prebonus utility U_i^0 and firm prebonus payoff F^0. In inherited units:

    U_i = U_i^0 + tY/2 + p[R_i + q(C_i-R_i)] + k
    F = F^0 - (c-1)M - tY - pD - C(x)D - 2k
    J = J_nominal - (c-1)M - C(x)D

Raw and credited shares each sum to D. Pool and signing transfers cancel in J. The payoff ledger does not model additional external parties or economy-wide welfare.

The five uncertainty groups are inherited from M08: A5 private strict false-discipline cap (.01); A5 both records uncertain monitor-review cost; H3 all worlds and both records uncertain cost (12 scenarios); H5 private records uncertain cost; and C3 both records uncertain cost. Other groups use the inherited .02 expected-person false-discipline cap. All uncertain-cost groups include scales 1 and 1.5. Schedules are reviewed, careful_review, precision_review, low_burden. Pools are the nine round values .30,.35,.40,.45,.50,.55,.60,.65,.70 plus the exact frozen IV-M08 H3 paid-witness pool (~.491338); team rates are 0 and .05. Thus 400 fixed schedule/pool/rate/group families × three technologies = 1,200 program policy families. The pool and team-rate menu is an intentional scope restriction, not a continuous optimization over the entire IV-M08 triangle.

For a uniform contract, require for every scenario, every realized q in [q0,1], and every weak pure response: no harm, productive profile, false-victim expectation no greater than the group's cap, both workers individually weakly above their reservation utility, and the firm weakly above its reservation payoff. For a separate stricter screen require mutual cooperation in every response. One common transfer k ∈ [0,.2] applies to both workers and all contexts. It may not be state-contingent or depend on realized quality.

Maximize the worst-case firm margin over the reservation payoff (employer) or the worst-case joint margin relative to the sum of reservation payoffs (joint-welfare objective). These are maximin criteria over a common support, not expected utilities across uncertain worlds. The outside option has normalized value 0; this is a comparison to reservation values, not a separately solved no-program equilibrium. Maxima and unattained suprema are distinguished. A positive unattained supremum is accompanied by a feasible witness achieving at least 99% of that objective, not labeled optimal. If the joint objective admits multiple signing transfers, the witness uses the minimum feasible common k.

### 3. Exact continuous solution

For fixed p and t, each worker's payoff is affine in realized q. For each of the 16 rule pairs, all unilateral weak best-response inequalities therefore intersect the quality interval in a closed interval or an empty set. Their endpoints, .75, .875, and 1 partition the quality axis into singleton breakpoints and open intervals. The response set is constant within each open cell. We retain all ties and no-pure-response cells.

For a floor q0 lying in cell I, every realized quality lies in I at or above q0, or in one of the later cells. A robust screen must pass in all such cells, independently of fee. For each worker and response, its largest participation deficit over an intersected cell is at one of its endpoints (use limiting endpoints of open cells for weak participation). In the current open cell, the lower endpoint is variable q0; all later endpoint deficits are constant. Consequently k_min(q0) is a maximum of affine functions including zero. The upper bound k_max(q0) is the minimum of .2 and half the firm surplus before signing, across all possible responses. Every fee is affine in each segment and every profile's slot count D is constant. Feasible q0 intervals are obtained by intersecting all linear inequalities k_min <= k_max with the appropriate open or closed floor cell.

The robust employer objective at minimum transfer is a pointwise minimum of affine functions (firm margin before signing minus twice each worker-deficit line). The robust joint objective is another pointwise minimum of affine functions. Their maxima over the closure of a nonempty admitted interval are found at endpoints or intersections. To decide attainment, intersect the original interval, preserving its openness, with all objective lines at or above the computed supremum. This also produces the entire attaining set. A positive optimum need not exist because including an exact response tie can change the admissible set. The solver compares suprema across all cells and finite-menu policies, retaining every tying cell.

This algorithm is exact for the declared constructed model: no quality grid, interpolation of responses, tolerance-based best responses or stochastic sampling.

### 4. Experimental evidence

The experiment generated 3,280 delivered-quality response cells and 9,840 technology-specific floor cells. Of the latter, 1,211 are admitted for productivity; 1,128 of these admit mutual cooperation throughout their entire realized quality band. There are 428 of 1,200 policy families with a nonempty productive admissible set; 428 have a nonempty mutual-cooperation admissible set as well (not necessarily identical intervals). The other floor cells fail participation (4,117), the productivity screen (3,555), absence of a pure response somewhere in the band (744), or the false-discipline cap (213). These are precedence-coded rejection counts across distinct cells, not population frequencies or cell lengths. No floor cells in this particular domain received the harm precedence code; this does not exclude other harmful strategies or earlier M04–M08 harm counterexamples.

All 60 global program comparisons (5 groups × 3 technologies × 2 screens × 2 objectives) have positive suprema. All selected witnesses strictly exceed both the firm and worker reservations and satisfy the false-discipline constraint. All select low_burden within the declared roster, but schedule primitives change jointly; do not identify a causal effect of reducing monitoring. All selected witnesses use zero signing transfer; this is an outcome of selection, not an imposed constraint. The best program supremum for productivity equals that for mutual cooperation for each group/technology/objective. There remain 83 productive-admitted but not universally cooperative floor cells, so the two screens are not identical.

Forty-eight of the 60 comparisons have unattained positive suprema; the other 12 have an exact maximum. The productive/cooperative screen duplicates some economic decisions: there are 24 unattained and 6 attained cases among the 30 cooperation-screen comparisons. In 13 of 15 cooperative group/technology comparisons the employer and joint-welfare witnesses choose different pools. The near-witnesses can be reproduced exactly; they are not claims of a unique optimum.

#### Robust H3 example: six world/record contexts × two cost scales

All values below are rounded display of exact CSVs. The fee is per eligible discounted pair-slot. Gains are conservative minima over the same uncertainty set, not additive across different worst-case contexts.

| Cost | Objective | p | t | Guaranteed q0 | Fee | Worst worker | Worst firm | Worst joint |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| linear | firm | .350 | 0 | .995935 | .098374 | .008801 | .044184 | .061786 |
| linear | joint | .450 | .05 | .852568 | .041027 | .032064 | .006405 | .070533 |
| convex | firm | .350 | 0 | .994734 | .096841 | .008801 | .044418 | .062020 |
| convex | joint | .450 | .05 | .858861 | .021772 | .032064 | .009342 | .073469 |
| steep | firm | .450 | 0 | .883601 | .063761 | .016427 | .034212 | .067065 |
| steep | joint | .450 | .05 | .852568 | .041027 | .032064 | .006405 | .070533 |

Every row here is an admissible near-supremum contract, not an attained maximum. All have k=0, low_burden, universal mutual cooperation, and worst expected false-victim count .00320114249. Under convex cost, employer supremum is .04464149 (rounded), joint supremum .07383846 (rounded); the former is approached at a quality floor just above .992295, the latter just above .846758. The exact lower endpoints exclude the corresponding tie. The employer witness has a higher guarantee and higher fee while the joint-welfare witness rewards workers more. Comparing these feasible witnesses, joint gain is roughly .01145 larger at the latter; firm gain is roughly .03508 lower. This is a distributional and allocative conflict between private and collective objectives within the model, not an assertion that the larger or smaller guarantee is uniformly preferable in reality.

Under the convex technology, the normalized investment of the employer witness is about .979 and the welfare witness .435. Steeper costs shift the employer witness to a much lower guarantee (about .884) and larger pool .45; the joint witness remains around .853. This demonstrates that credible quality acquisition and contractual reward are substitutes in some constructed comparisons, not a structural theorem for arbitrary parameters.

The C3 steep-cost employer case has an attained maximum (cooperation-screen supremum .062831 approx, actual q0 .866882 approx), illustrating that the nonattainment findings are data-dependent rather than forced by the algorithm.

Frozen M08 regression: the exact H3 low_burden pool .491337843, k=0, t=0, purchased fee .10 and q∈[.9,1] remains valid. Recompute the four exact margins (worker, firm, joint, expected false victims) from the raw moments and the full continuous response partition; they equal the four frozen rational certificates. This is an independent regression, not an assertion that M09 technology purchases that band at the M08 fee.

### 5. Verification

- Complete installed manifests for frozen II-M27, II-M38, IV-M01 through IV-M08; complete embedded IV-M08 directory compared bytewise.
- Standalone exact checker reads the raw frozen 640 moment rows, derives payoffs and weak response intervals without importing M08/M09 solver modules, independently enumerates every suffix, solves participation inequalities, constructs a slope-ordered lower envelope, checks the complete maximizing-cell roster, and directly validates the selected feasible witnesses.
- Exact regression of the four frozen M08 paid-cooperation margins. Exact fixed-p q-union, lower endpoint, inclusion and upper endpoint regression for all 418 nonblank M08 productivity/cooperation fixed-contract band rows, over quality [0,1] at their frozen p, k and fee. The 302 empty rows have no predecessor-selected positive p and are inventoried but not globally re-solved in continuous p.
- 40 targeted semantic assertions. 22 compiled single-site semantic mutants rejected by assertion failures, including omitted ties, missing no-pure cases, incorrect suffix robustness, sign/fee errors, and false attainment.
- Five generated CSVs reproduced byte-for-byte; source and results are sealed in SHA256SUMS.

### 6. Limitations and next milestone

The costs and baseline guarantee are hypothetical and uncalibrated. No causal inference or external validity is asserted. The credited payout weight is not measurement accuracy. The quality support is rectangular over scenarios and excludes q<.75 by assumption. Restricting the p and t menu means no claim of global optimality over unrestricted compensation schedules or investment technologies. Maximin preferences are an institutional robustness criterion rather than a description of actual employer risk preferences. The fixed-rule pure response space is not exhaustive; mixed equilibria, reputation dynamics beyond the inherited fixed rules, alternative interaction structures, and strategic employer learning remain open. No conclusions about actual individuals, legal obligations or prevalence of deception follow.

**IV-M10 proposal:** remove the finite p-menu restriction and solve a joint continuous employer decision over (p,q0,k) for the same cost technology, using the inherited 2D exact response arrangement and robust vertical bands, or introduce independently justified bounded uncertainty in technology delivery. First isolate the continuous-p gap so any changed conclusion can be attributed to that relaxation. Preserve the frozen M09 witnesses as lower bounds, alongside independent boundary and attainment audits.

### References

- Holmström, B. (1979). Moral Hazard and Observability. *Bell Journal of Economics*, 10(1), 74–91. https://ideas.repec.org/a/rje/bellje/v10y1979ispringp74-91.html
- Holmström, B. & Milgrom, P. (1991). Multitask Principal–Agent Analyses: Incentive Contracts, Asset Ownership, and Job Design. *Journal of Law, Economics, & Organization*, 7 (special issue), 24–52. https://web.stanford.edu/~milgrom/publishedarticles/Multitask%20Principal%20Agent.pdf
- Baker, G. P. (1992). Incentive Contracts and Performance Measurement. *Journal of Political Economy*, 100(3), 598–614. https://doi.org/10.1086/261831
