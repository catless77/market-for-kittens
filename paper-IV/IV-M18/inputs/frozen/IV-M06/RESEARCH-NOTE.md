# The Market for Kittens IV — IV-M06 research note

**Budget design, mutual participation and robust institutional feasibility** · 2026-12-29

Status: exact constructed economic model; not a calibrated forecast, causal estimate, workplace-conduct or disciplinary recommendation. The harmful action remains an abstract output-loss externality.

## 1. Research question and continuity

IV-M05 found that the credited-reviewed contract induces mutual cooperation in all ten constructed contexts at a fixed relative pool of 1.2 utility units per eligible pair-slot. Yet none of its seven schedules passes the firm's no-program opportunity-cost floor. IV-M06 asks whether a different incentive budget can close that participation gap without sacrificing cooperation, and whether such a contract remains admissible under a common institution across several possible environments.

This is motivated by the joint-incentive and performance-measurement problems in Holmström (1982), *Moral Hazard in Teams*, Bell Journal of Economics 13(2), 324–340, and Baker (1992), *Incentive Contracts and Performance Measurement*, Journal of Political Economy 100(3), 598–614, doi:10.1086/261831. These references motivate the distribution-of-surplus and measurement problems, not the numerical parameters or a theorem about the results below.

The inherited credited-reviewed kernel, including truthful résumé, single employment, fixed four interaction rules, employment transitions, false findings, retention and review, is unchanged. Earlier milestones are frozen. M06 evaluates only the credited-reviewed monitoring/discipline schedule, not all seven M05 contracts; the no-program alternative is preserved. No new observations of actual behavior or tactical model of harm are introduced.

## 2. Institution and exact reduction

Let p∈[0,6/5] be the pool of relative compensation per eligible pair-slot, q∈[0,1] the expected weight on the idealized contribution-credit payout channel, t the rate of a team-output reward, and c the multiplier on monitoring plus review **expense**. q is a stylized payout-attribution mixture, not a literal measured accuracy probability, changing monitoring sensitivity, worker observability, or score interpolation inside a nonlinear score-allocation formula. In particular q=0 does not eliminate the cost of the installed credit channel. c modifies costs only; its value does not alter detection hazards or review quality.

For a fixed oriented rule pair, compute the discounted expected eligible slots D, raw-output payout shares R_A,R_B, contributed-output payout shares C_A,C_B and physically realized aggregate eligible-pair output Y. They obey R_A+R_B=C_A+C_B=D. The expected payment to worker i is

    B_i(p,q,t) = p[(1-q)R_i + q C_i] + t Y/2.

Here Y includes realized productive improvements and externalities in the physical score, not hypothetical attributed output. There is no pair bonus outside eligibility. The team component is an equal share of total realized pair output, not a fixed extra pool. All transfers are utility-account adjustments, as in M05; they do not deposit cash tokens, affect eligibility, or alter the frozen state-transition kernel conditional on a fixed rule profile.

The worker utility is original M05 adjusted utility minus its original bonus plus B_i. The primary firm receives original adjusted firm payoff plus the original pair bonus, then less pD, tY and (c-1) times original expected monitoring and review costs. Attribution expense is retained. The transfer terms cancel in net modeled joint welfare including any other inherited firm/provider accounts. Changing the fixed-rule response can change physical output, retention and welfare; changing transfers within a fixed profile cannot itself create surplus.

At p=6/5, q=1, t=0, c=1 this is exactly the M05 credited-reviewed ledger. For 160 oriented profiles, all 271 inherited ledger metrics match the archived published decimals (43,360 comparisons); the four reconstructed utility/firm/joint measures equal the embedded M05 ledger as rational numbers. The asymmetric cooperate/harm profile is independently evaluated with the original M05 evaluator in all ten contexts and matches the entire exact output. All ten pure response sets also match the M05 archive. These are checks on the one extended schedule, not a fresh retest of all 1,120 M05 profiles. The prior sealed M05 qualification log is carried separately.

## 3. Response correspondence and institutional admission

For each scenario and announced (p,q,t,c), enumerate all 16 oriented combinations of the frozen four rules. A pure fixed-rule response is a pair where neither worker gains by unilaterally switching to another of the four rules. Retain all weak best-response ties. This is not a dynamic subgame-perfect or mixed-strategy equilibrium result. Within a fixed profile, worker and firm payoffs are affine in p, and all pure-response breakpoints are therefore found by exact pairwise unilateral utility-difference roots. Each open interval and every singleton root (including endpoints) is examined; no numerical tolerance or discretization of p is used.

Admission requires for every pure response in every declared scenario:

1. There is at least one pure response per scenario (otherwise unresolved, not infeasible in the larger strategic game).
2. No actual harm slots; at least one realized productive improvement or cooperation slot in expectation.
3. Expected number of people ever wrongly disciplined per two-person career pair is at most the specified cap (not a probability that anyone is wrongly disciplined).
4. Both workers and the aggregate primary firm receive at least their no-program reservation payoffs. The outside option uses the same scenario's career institutions and disables the interaction program.

The employer can make a single common nonnegative unconditional signing utility transfer k to each worker, 0≤k≤1/5, costing 2k to the primary firm. It is not a loan, job-contingent reward, or modeled liquidity instrument. Because it is constant across fixed strategies it does not change best responses. One k must satisfy all scenarios and all retained responses:

    k >= U0 - U_A(p), U0 - U_B(p), 0
    k <= (F(p)-F0)/2, 1/5.

The maximum lower bound must not exceed the minimum upper bound. Each lower/upper pair gives a weak affine inequality in p. Intersect all inequalities with the current exact response cell, retaining endpoint openness. This proves completeness for the declared one-dimensional budget domain at each tested team rate and finite uncertainty set.

A scenario-specific no-program outside joint payoff equals twice the worker floor plus the firm floor in this truthful single-work comparator; this accounting identity is checked in the independent audit. For admission use both workers' and firm's separate reservation constraints, not joint surplus alone.

To give explicit examples, a representative is the lower endpoint if admitted, otherwise the midpoint of the feasible subinterval, with the smallest common signing transfer. Selection ranks these **representatives only** by worst firm margin, retaining every tie. This is not continuous welfare or employer-payoff maximization. Results report the entire feasible region separately.

## 4. Experiment design

All contexts are inherited constructed A, B and C, H=3 or H=5 with record institutions private_free or shared_record. Five team rates t∈{0, .025, .05, .10, .15}; p continuous as above. The exact feasibility region is computed separately for each rate and group.

| Group | Common scenario set | q | c | Wrongful-discipline cap |
|---|---|---|---|---|
| A5 private nominal | 1 | 1 | 1 | .02 |
| A5 private stricter error cap | 1 | 1 | 1 | .01 |
| A5 both records uncertain | 8 | .75, 1 | 1, 1.5 | .02 |
| H3 all nominal | 6 | 1 | 1 | .02 |
| H3 all uncertain | 36 | .5, .75, 1 | 1, 1.5 | .02 |
| H5 private uncertain | 12 | .75, 1 | 1, 1.5 | .02 |

These are constructed finite uncertainty sets, not confidence intervals, distributions or continuous robustness guarantees. The group label “nominal” refers to the original idealized attribution channel and cost scale, not a real-world estimate. The firm announces a common contract within each group; conditional worker responses are computed with the scenario parameters fixed and known for that calculation. No Bayesian game with workers learning their scenario is modeled.

## 5. Results

### W1. Budget choice resolves the nominal IV-M05 participation conflict

At nominal q=c=1, the zero team-rate feasible interval is approximately **(0.387848, 0.673630]** in A/H5/private, and **(0.344392, 0.689631]** across all six H3 world/record contexts. The lower endpoints are excluded because the complete tied pure response set fails admission there. The upper endpoints are included. These are contiguous unions of exact cells. Decimals are rounded; exact endpoints and closure flags are in budget-regions.csv. At the original pool 1.2 no schedule-specific nominal region includes it.

All 59 admitted cells across both positive groups and all rates have mutual cooperation in every pure response. At the selected representatives, k=0 suffices; no actual transfer is required. This is a feasibility demonstration for simultaneous gains, not a universal quantitative recommendation.

| Selected representative | A5 private nominal | H3 all nominal (worst scenario/response) |
|---|---:|---:|
| Team rate | 0 | 0 |
| Pool p | .401021 | .349172 |
| Common signing transfer per worker | 0 | 0 |
| Worst worker gain over reservation | +.019043 | +.005416 |
| Worst primary-firm gain over reservation | +.080027 | +.051708 |
| Worst joint gain over reservation | +.118112 | +.062539 |
| Expected persons ever falsely disciplined, worst | .016256 | .007170 |
| All retained responses mutual cooperation | yes | yes |

Numbers are modeled dimensionless utility accounts; not currency, percentage returns or actual pay.

### W2. Equal team-output rewards shift, but do not necessarily enlarge, the feasible range

| Team-output reward rate | A5 private nominal pool interval | H3 all nominal pool interval |
|---:|---:|---:|
| 0 | (.387848,.673630] | (.344392,.689631] |
| .025 | (.364577,.565754] | (.323728,.587133] |
| .05 | (.341306,.457879] | (.303065,.484634] |
| .10 | none | (.261738,.279637] |
| .15 | none | none |

Every displayed nonempty union is contiguous with the left endpoint open and right endpoint closed; exact rational values are authoritative. More team pay reduces the necessary relative reward at these rates but consumes firm surplus, so the region can shrink or vanish. The two chosen representatives happen to have no team component. This does not identify a globally optimal payment schedule or rule out more useful team rewards in other designs.

### W3. Nominal feasibility does not imply robust feasibility

| Group | Arrangement cells (all rates) | Admitted cells |
|---|---:|---:|
| A5 private nominal | 75 | 17 |
| A5 private stricter error cap | 75 | 0 |
| A5 both records uncertain | 267 | 0 |
| H3 all nominal | 135 | 42 |
| H3 all uncertain | 377 | 0 |
| H5 private uncertain | 275 | 0 |
| Total | 1204 | 59 |

In A/H5/private the stricter .01 false-victim cap rejects every cell that reaches the error screen. In the combined uncertainty sets, some cells fail the productivity screen, some have no pure fixed-rule response, and remaining cells can fail participation. The screen reports the first applicable failure reason; it does not estimate marginal causal effects of measurement error versus cost shocks or record sharing. No single contract in those tested common domains passes the specified screens. This is bounded infeasibility (with unresolved no-pure cells distinguished), not a claim that robust cooperative institutions are impossible. A different monitoring schedule, signal distribution, team rate, participation contract or strategic response concept might succeed.

## 6. Verification and reproducibility

Run make source-check REPO=/path/to/market-for-kittens to verify pins and complete predecessor manifests; run make qualify for the sealed payload's integrity, 27 compiled semantic mutant rejections, fresh 188 semantic assertions, full independent audit and byte-identical six-CSV regeneration. The independent audit reconstructs all rational roots, pure correspondences, maximal participation subintervals, summary counts, representative selection and seven selected response ledgers directly from the exported payoff moments, without importing model.py or regions.py. It executes 36,344 assertions. The prior M05 full qualification is separately archived; the current stage independently checks the exact reduction described above.

The CSVs are:
- IV-M05-credit-reduction.csv — archived decimal and exact nominal ledger reduction.
- payoff-moments.csv — 160 oriented rational profile moments and reservation accounts.
- budget-regions.csv — 1,204 exact response cells, statuses, maximal feasible subintervals, witness and complete correspondence.
- region-summary.csv — 30 group/rate counts and bounds.
- selection.csv — one no-feasibility row or every tied best representative per group (six rows in this experiment).
- selected-response-witnesses.csv — seven individual scenario/response payoff witnesses.

## 7. Next stage candidate

IV-M07 should decompose the robust failures through separately varying attribution, record institutions and monitoring expenditure before adding a huge new game. An important extension is to allow a bounded catalogue of review and signal-quality schedules, quantify error-versus-participation tradeoffs, and distinguish a common feasible institution from context-contingent menus where the context is genuinely observable. It should retain the M06 nominal feasibility witness and robust non-admission result, not claim that more intense monitoring automatically makes cooperation preferable.
