# II-M01 model specification

## 1. Decision problem

Take one hypothetical newcomer, a mutually exclusive choice among P (passive truthful search), V (active truthful search plus verifiable skill investment), and F (an inaccurate employer-facing claim, modelled only as an abstract strategy class). These are packages rather than isolated treatments. Payoff statements are conditional scenario comparisons, not causal estimates. The action set omits outside-sector work, delayed entry, and many legitimate search strategies; it is not the full feasible career choice set.

A world is a joint specification of the conditional transition probabilities for **every** action. W1 and W2 are constructed regimes; they are not observed labour-market types or estimated probabilities of enforcement. The screenshot's F rows represent the *same* action under the two worlds. For the other actions the input probabilities are explicitly stipulated unchanged. The comparison does not imply screening is irrelevant to truthful candidates; their conditional rejection can include ordinary or erroneous rejection.

Specify common person-level endpoints: H0, deadline for a designated opportunity/start, and H1 > H0, sustained employment evaluation. Actual lengths are deliberately unspecified in M01. A later empirical protocol must fix dates, population, eligible entrant, decision timing, job start and retained employment criteria, and competing events before estimation.

For selected action a and world w:

- p(a,w) = P(designated preliminary opportunity by H0).
- q(a,w) = P(rejection | designated opportunity).
- r(a,w) = P(sustained employment at H1 | started).
- Conditional on the opportunity, not rejected means started by H0 in this version. All other opportunities, unaccepted offers, multiple applications, delays, censoring, subsequent re-entry and alternative jobs are suppressed.

This is a sequential funnel with four mutually exclusive and exhaustive terminal categories. No independence assumption among actual stages is needed; the product follows by conditional probability. Conditional probabilities on zero-probability branches can be assigned arbitrarily without affecting the terminal distribution.

| Terminal class | Probability |
|---|---|
| No opportunity | 1 - p |
| Rejected | p q |
| Started but not sustained | p (1 - q)(1 - r) |
| Sustained | p (1 - q) r |

Their sum is (1-p) + p[q+(1-q)((1-r)+r)] = 1. Start probability is p(1-q) and sustained probability S is p(1-q)r. Each probability lies in [0,1]. For fixed other arguments S is nondecreasing in p and r and nonincreasing in q. This monotonicity is not a causal statement about independently manipulable rates; q and r may be related through selection in real markets.

## 2. Utility

Give each terminal class a normalized branch payoff v = (v0, vR, vE, vS). The deterministic ex-ante fixed cost C >= 0 and terminal human-capital/other benefit K >= 0 are valued separately. K is assumed realized irrespective of the recorded terminal branch, C incurred ex ante. Avoid double counting either in branch payoffs.

    U(a,w) = (1-p)v0 + pq vR + p(1-q)(1-r)vE + p(1-q)r vS - C + K.

Units are dimensionless normalized utility, not rubles or wages. In the employment-only objective v = (0,0,0,1), C = K = 0, so U = S. The second fixture is deliberately arbitrary and signed: costs, skill benefit, early-exit value and branch-specific losses are assumed, not evidence. A negative rejection or early-exit payoff in F is a hypothetical composite branch valuation, not proof that all rejection or exits are detection or sanctions. The expectation is linear in specified utility values, not a demonstration of any person's risk preferences. A real welfare objective may require horizon, discounting, conditional earnings, duration, opportunity cost, variation in preferences, outside option, post-hire experience, and well-defined nonmonetary losses. M01 does not estimate any of these.

## 3. Decision rules

For an action and world, compute the conditional best value max_b U(b,w); regret D(a,w) = max_b U(b,w) - U(a,w) is nonnegative. Preserve all exact ties up to numerical tolerance. In these **two stipulated worlds only**:

- Maximin selects argmax_a min_w U(a,w).
- Minimax regret selects argmin_a max_w D(a,w).

Neither rule is intrinsically preferred; only an assumed ambiguity set and a selected decision criterion give a result. The package does not sample a distribution of worlds, assign equal probability, interpret a grid count as evidence, or act as a recommendation calculator for actual applicants.

### Affine boundary

For two actions A and B let d1 = U(A,W1)-U(B,W1), d0 = U(A,W2)-U(B,W2). An illustrative weight omega in [0,1] gives difference d0 + omega(d1-d0). If d1 != d0, a tie has omega = -d0/(d1-d0) only if in [0,1]. If d1 = d0, either there is a tie at every weight (both zero) or no tie; endpoint ties are included. Output NA for no unique root, with status ALL_TIE, NO_TIE, BOUNDARY_TIE, or INTERIOR_TIE distinguishing cases. W1 weights are not assigned or estimated and any crossing is conditional arithmetic, not prevalence or an optimal strategy share.

## 4. Labour contraction: what this stage can and cannot do

Define a common opportunity multiplier m in [0,1]. Replace each p(a,w) with m p(a,w), hold every q,r,branch payoff,C,K fixed. This is simply a thought experiment about uniform loss of preliminary opportunities. The stress is *not* a matching function, demand estimate, observed shrinkage, or model of capacity. Existing results for full scale correspond to m = 1. Because S_m = m S, for every m > 0 the ordering of the S values is unchanged; at m = 0 all actions have S = 0. Costs and human-capital benefits do not scale away. More generally:

    U_m = U_0 + m(U_1 - U_0),

where U_0 = v0-C+K. Thus a pairwise difference is affine and the same exact root analysis applies. Expected CSVs include the continuous tie roots plus five display points; no inference is drawn from frequencies of grid outcomes. The stress cannot by itself create congestion-induced shifts in employment-only relative attractiveness: that requires relative opportunity probabilities, endogenous screening/selection, or additional objectives.

Factorial sensitivity holds F's p fixed and enumerates its two q levels crossed with its two r levels. It checks which joint and separately changed conditional probabilities would yield each outcome. It is not a structural causal experiment: changing screening in a real market could change composition and retention. In the canonical input the V comparator is stipulated identical in both worlds and F's p is identical; the generator rejects violations of those matched-comparison premises rather than calling an unmatched result causal.

## 5. Identification and next milestones

All six rows of p,q,r and all payoff constants are **assumed**. No 2R share, survey response, employer encounter share, job-start count, or mentoring figure from Paper I enters any numeric input. Observable application-level callback shares cannot by themselves estimate these person-level funnel rates. A proper observational design needs aligned person-level cohorts, unique opportunity and screening denominators, actual starts, common horizon, loss to follow-up, employment quality, expenditures and separately adjudicated accuracy. For causal strategy comparisons, an appropriate design or defensible identifying assumptions are required; the model does not resolve selection. Ethical research designs should avoid inducing applicants to submit inaccurate claims to real employers.

II-M02: introduce candidate-type masses, finite vacancies/capacity, opportunity allocation subject to a conservation bound, matching quality and explicit no-refill/refill assumptions. Demonstrate displacement versus realized increased hiring with aligned strata, including limiting cases and a baseline that reduces to M01 when capacity does not bind. II-M03: employer beliefs and signals; II-M04: dynamic state and learning; II-M05: defensible uncertainty sets and decision criteria; II-M06: equilibria and welfare. Do not silently promote M01's example parameters into any subsequent model's field calibration.
