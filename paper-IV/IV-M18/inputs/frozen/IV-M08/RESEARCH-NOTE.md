# The Market for Kittens IV — IV-M08 research note

**The economics of contribution attribution: continuous feasibility, paid capacity and robust cooperation** · 2026-12-29

Status: exact constructed economic model, not an empirical estimate, financial forecast, workplace compensation or disciplinary recommendation. Harm remains an abstract output-loss externality; no new behavioral tactics are modeled.

## 1. Research question and predecessor

IV-M07 isolated uncertainty in contribution-based payout attribution as sufficient to eliminate the tested common cooperative contracts; expense uncertainty alone did not. The finite q grid did not establish a continuous threshold or establish whether a firm could afford to acquire better attribution. We now separate (i) feasibility at a known attribution payout weight; (ii) exact minimum quality for mutual cooperation; (iii) a quality-capacity expense that must fit employer participation; and (iv) a fixed contract robust to continuous uncertainty in the realized attribution weight.

The distinction between the principal's underlying objective and the measured reward proxy is motivated by Baker (1992), *Incentive Contracts and Performance Measurement*, JPE 100(3), 598–614, doi:10.1086/261831, and Holmström and Milgrom (1991), *Multitask Principal–Agent Analyses: Incentive Contracts, Asset Ownership, and Job Design*, JLEO 7(special issue), 24–52, doi:10.1093/jleo/7.special_issue.24. They motivate the economic question, not our hypothetical numerical parameters or a theorem about the results below.

The 640 exact oriented IV-M07 payoff rows are the frozen sufficient moments; IV-M08 adds no transitions, behavioral rules or monitoring primitives. The original four monitoring schedules, truthful single-job comparator, fixed-rule response concept, physical outputs, career and discipline histories conditional on each rule profile, and no-program reservation utilities are unchanged. The earlier full kernel and qualification are preserved via the pinned IV-M07 reference. Every 1,340 individual scenario/rate/cap union and all 8,736 common-response cells in IV-M07 are reproduced exactly at the inherited fixed q values using the new lifted ledger. This is not a new simulation of the 640 career histories; their exact previously qualified moments are reused.

## 2. Continuous domain and exact affine reduction

Let p∈[0,6/5] be the relative payment pool, q∈[0,1] the weight on the idealized contribution-credit payout channel, t one of the five frozen team rates {0,.025,.05,.10,.15}, c the monitor/review expense scale, and k∈[0,.2] the common unconditional utility transfer to each worker. In each fixed profile, expected worker i payout is

    B_i = p[(1-q)R_i+q C_i]+tY/2.

Here R and C are expected raw and contribution-credit unit payout coefficients, both summing to discounted eligible pair exposure D, and Y is actual aggregate eligible pair output. Define lifted coordinate y=pq. Then

    U_i(p,y) = U_i^0 + tY/2 + pR_i + y(C_i-R_i),
    F(p,y;epsilon) = F^0 - (c-1)M - tY - pD - epsilon D,
    J(p,y;epsilon) = J^0 - (c-1)M - epsilon D.

U_i^0 is adjusted worker payoff before pool payments, F^0 adjusted firm payoff before the pool, J^0 original modeled joint payoff, and M aggregate monitoring/review expense. Existing attribution expense remains included in the original accounts; epsilon is an additional quality-capacity fee per discounted eligible pair-slot. These are normalized utility units, not dollars or empirical effects. p and y lie in the triangle 0≤y≤p≤6/5. For p>0, q=y/p; p=0 makes the mixture unidentified (the model handles this separately). No admitted zero-pool cells occur in this grid.

All unilateral payoff comparisons are affine in (p,y); every line where a unilateral difference vanishes partitions the triangle. On each open relative-interior cell (two-dimensional polygon, open segment, singleton), the entire pure response correspondence is constant. Include every weak tie and every boundary cell. Lines that do not cross the interior cannot create new internal faces; their possible boundary vertices are already retained.

For each group, one monitoring schedule, t, p, q and signing transfer k must meet the specified constraints across all contexts and expense scales. For every retained pure response:
- at least one pure response per scenario (otherwise unresolved, not infeasible in a larger mixed or dynamic game);
- no actual harm; some productive activity; expected persons ever falsely disciplined per two-person career pair at or below the cap;
- both workers and the primary firm receive at least their no-program reservation utilities.

The cap is an expected person count, not the probability of at least one false finding. A separate cooperation-only projection further requires every retained pure response to be mutual cooperation; productive improvement alone is not treated as cooperation.

The participation bounds are

    max(0, U0-U_A, U0-U_B) ≤ k ≤ min(.2, (F-F0)/2)

across all scenarios and retained responses. Each lower/upper crossing inequality is affine in the lifted plane. Intersect the convex closure with every weak inequality, then require a point in the original relative interior (the centroid of the clipped convex hull is such a witness iff the intersection meets that relative interior). Thus a solution on an excluded boundary is never silently included. Project q=y/p by exact rational vertex ratios; on any positive-p convex intersection extrema of the linear-fractional function are at positive-p vertices, and an endpoint is attained precisely when its equality face meets the original cell's relative interior at positive p. Union all projected intervals, keeping open endpoints, singletons and excluded points. All computations use rational arithmetic; displayed decimal endpoints are approximations, never decision thresholds.

This is exact over continuous p and q for each declared schedule, t and fixed fee; no sampling of q or p, no continuous optimization over team rates, no mixed-strategy equilibria or empirical identification. Conditional workers know their scenario for rule comparisons. The projection allows contract terms to change as q changes and therefore is not a common-contract quality-uncertainty guarantee.

## 3. Hypothetical attribution-capacity purchase

We introduce a discrete capacity catalogue, chosen before evaluating IV-M08 outcomes. A higher quality capacity permits the employer to use any q up to that cap, with a constant additional fee per discounted eligible pair-slot. It does not mechanically ensure a given realized quality. Licenses overlap, and the zero-fee full-capacity case is a counterfactual benchmark rather than a commercial product.

| License | Maximum permitted q | Additional epsilon |
|---|---:|---:|
| free_benchmark | 1 | 0 |
| basic | .75 | 0 |
| enhanced | .90 | .05 |
| complete | 1 | .10 |
| expensive_complete | 1 | .20 |

The model does not assert a real price of information. Cost is proportional to interaction exposure, not a fixed up-front investment or a differentiable cost function of realized q. All quality tiers retain the frozen credit-channel charge. Expense uncertainty c∈{1,1.5} scales only the inherited monitoring and review expense, not the additional license fee. The license fee changes participation and joint payoff, not the physical kernel or worker incentives conditional on fixed p,q,k.

Nine context groups (A5 private nominal/strict; A5 both records with expense uncertainty; six H3 world/record contexts nominal/expense uncertain; three H5 private contexts nominal/expense uncertain; C-only H3 both records/H5 private under expense uncertainty) × four inherited monitoring schedules × five team rates yield 180 response arrangements and 900 license-specific frontier rows. The strict cap is .01 in A5 private strict, otherwise .02. Team rate and license price are finite choices, and expense uncertainty is a finite set.

At q=1 we additionally find the continuous supremum of affordable extra fee epsilon on [0,2] per eligible pair-slot; use all q=1 edge/point response cells and intersect exact affine participation inequalities in (p,epsilon), retaining openness in p. Report censoring at 2 rather than falsely calling it the true supremum. No computed positive headroom is right-censored in this experiment. This headroom is for the productivity-admission screen at q=1 (not a general willingness-to-pay estimate). Fee affordability does not prove that the quality can actually be delivered at that price.

For each free/complete license, choose a fixed p at the midpoint of the widest admitted q=1 pool interval with k=0 (or its admitted singleton), among the exact closed/open unions. Fix p and k=0. Intersect every response cell with that vertical line and participation inequalities. Project all admissible q, find the component ending at 1, and separately project the mutual-cooperation-only subset at the same fixed p. Its lower endpoint is an exact continuous robustness-band infimum for **that** contract, not the best possible band over all p,k. Workers may change response as realized q changes; the firm cannot change p,k or license.

## 4. Results

### W1. A continuous cooperation frontier

At t=0 and zero-additional-fee benchmark, the exact mutual-cooperation projection for the six H3 world/record contexts is a single interval from the stated excluded infimum to 1 inclusive, both with nominal and uncertain monitor/review expense:

| Monitoring schedule | H3 all, cost uncertain: cooperation q infimum | H5 all private, cost uncertain: cooperation q infimum |
|---|---:|---:|
| reviewed | .858688 (open) | .854807 (open) |
| careful_review | .858665 (open) | .854665 (open) |
| precision_review | .858654 (open) | .866366 (open) |
| low_burden | .858666 (open) | .854675 (open) |

In A5 private nominal, the reviewed infimum is about .826815 and **attained**; the alternatives similarly have closed infima near .827. In A5 private strict, reviewed admits no contract even at q=1; each alternative admits mutual cooperation at t=0. Decreasing the false-discipline cap is a separate constraint from attribution.

The roughly .859 H3 value is a payout-channel mixture parameter in this constructed setup, not an assertion that real-world employers need “86% accurate attribution.” The closeness of these four H3 thresholds is an observed bounded result, not a theorem that monitoring never affects cooperation thresholds.

### W2. Productivity and cooperation are not interchangeable

Across all 180 response arrangements, the basic capacity license (q≤.75, no extra fee) has 14 productivity-admitted frontier rows, all C-only, but **zero cooperation-admitted rows**. This clarifies why C could still pass the degraded attribution test in IV-M07: its productive response need not be mutual cooperation. In H3 nominal at t=0, for reviewed, productivity admission begins around .815122 (closed), while mutual cooperation begins just above .858688. The continuous results cannot be interpreted by treating all productive cells as cooperative.

In total, the experiment has 65,660 relative-interior response cells, 10,154 admitted license-specific subcells, of which 9,264 have mutual cooperation in every retained pure response, and 900 license-specific frontier rows, 350 with nonempty mutual-cooperation regions. Counts include repeated conditional designs and are not probabilities, sample sizes or external estimates.

### W3. Measurement capacity can be affordable, but participation limits its price

At q=1, t=0, H3 under uncertain monitoring/review expense, exact additional fee supremum (rounded):

| Schedule | Affordable fee supremum per discounted eligible pair-slot |
|---|---:|
| reviewed | .246239 |
| careful_review | .245939 |
| precision_review | .188795 |
| low_burden | .393463 |

All four of these endpoints are excluded. Compare exact rational values in quality-fee-headroom.csv. A fee below the supremum can be afforded under the screen by some p,k at q=1; the supremum itself is not admitted for these rows.

The enhanced capacity (.9, .05) permits mutual cooperation for H3 all uncertain cost at t=0 in all four schedules. A5 both-record expense uncertainty and H5 private expense uncertainty reject the enhanced capacity for precision_review, but the complete license (1, .10) is admitted with sufficiently high q. The more expensive complete license (1, .20) is **not** admitted for the reviewed, careful_review or precision_review schedule in A5 both-record or H5 private cost-uncertain group at t=0; low_burden still admits a region. This is a hypothetical price/participation contrast, not global payment optimization.

### W4. A single paid contract actually survives continuous attribution uncertainty

This is stronger than separate admission at each q. For the six H3 world/record contexts, two monitor/review expense scales {1,1.5}, low_burden schedule, complete license with fee .1, t=0, **one fixed pool and zero signing transfer** work at every q∈[.9,1]. All pure responses on that closed quality band are mutual cooperation, without actual harm, and pass the false-victim cap and separate worker/firm participation bounds.

The exact pool is 2754390950371063796467758379/5605900272771866390030000000 (approximately .491337843). The independent certificate intersects every crossed relative-interior response cell with fixed p and q≥.9, retains every pure response and checks linear worker/firm margins over each clipped closure (valid lower bounds even with excluded endpoints). It proves exact coverage of [.9,1]. The conservative bounds are:

| Account | Worst-case value |
|---|---:|
| Individual worker gain over outside option | +.019579218 |
| Aggregate primary firm gain over outside option, net of license | +.022379502 |
| Joint modeled gain | +.061537939 |
| Expected persons ever falsely disciplined, worst | .003201142 |
| Common signing transfer per worker | 0 |

Exact fractions are logged in verification/IV-M08-claims.log. The same chosen fixed-p contract's cooperative band actually extends just above .858666 up to 1 (open lower endpoint). The [.9,1] band is a conservative closed interior subset with strict positive gains. The complete-license reviewed fixed contract in H3 costs uncertain instead has a cooperative band just above .912434 up to 1. For A5 both-record expense uncertain and H5 private expense uncertain, the selected low-burden complete-license fixed pools also admit all-mutual-cooperation on [.9,1] (their bands begin near .881213 and .881742, respectively); the strict gain certificate above is for H3 only.

The result restores **bounded robust cooperation** under a high-quality continuous attribution band and positive license fee. It does not overturn M07's non-admission under its wider uncertainty sets including q=.75 or .5, nor does it mean the license itself can guarantee q≥.9. The low-burden schedule changes several primitives together; there is no isolated causal effect of reducing monitoring intensity.

## 5. Verification and reproducibility

- 640 exact frozen moment rows; no new career simulation. Full installed predecessor manifests and copied IV-M07 sources, inputs, all result CSVs and manifest checked.
- 48,018 fixed-q regression assertions reproduce 1,340 individual IV-M07 regions/reason counts and 8,736 shared response/admission cells, with payoff witnesses.
- 333,069 independent exact geometric assertions. The independent audit reconstructs intersections of all distinct response lines and triangle boundaries, adjacency and half-edge faces, Euler relation and exact triangle area. It independently reconstructs candidate feasible polygons by boundary intersections and direct checks (not the solver's iterative clipping), compares complete response sets, open/closed q projections, margins, fee headroom and fixed bands.
- 45,667 independent cooperation-only assertions over the separate projections and bands.
- 35 new semantic assertions and 21 compiled semantic mutants rejected behaviorally.
- Independent research-claim certificate including strict positive gains over the continuous closed quality band.
- Seven exact rational CSVs, full fresh generation with byte-for-byte comparison in qualification; the independent audit of sealed CSVs is bound by byte equality to regenerated files.

Artifacts: response-cells.csv (65,660 cells); admitted-regions.csv (10,154 license-specific polygons, quality projection, exact p/q/k witness and margins); attribution-frontier.csv (900 productivity frontiers); cooperation-frontier.csv (900 all-cooperation frontiers); quality-fee-headroom.csv (180 q=1 fee limits); fixed-contract-bands.csv (360 productivity bands); cooperation-bands.csv (360 corresponding mutual-cooperation bands). Raw cell and polygon coordinates and rational fractions may be long; parse with fractions.Fraction. A zero width is not used to infer no admission.

## 6. Next milestone

IV-M09 should introduce an explicit continuous attribution investment-cost technology and uncertain delivered quality (rather than a purchased capacity cap alone). It can test whether a mechanism can credibly deliver q≥q0 at a cost that respects the above robust fee constraints, including endogenous employer selection and participation. A separate research direction is richer worker strategic transitions, which should not invalidate the frozen IV-M08 exact witnesses without an explicitly identified change to the model.
