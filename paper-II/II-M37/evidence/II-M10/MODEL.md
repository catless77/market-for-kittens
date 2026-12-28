# II-M10: structural robustness and exact conditional cost frontiers

## 1. Inherited game

M09 specifies a simultaneous finite anonymous applicant–employer game with a centralized weighted screening queue. Public type counts are 5 low/3 high or 3 low/5 high. Individual type and truthfulness are not observed at intake. Each applicant chooses O (withdrawal), B (basic truthful representation), E (enhanced truthful representation with evidence assessable at screening), or I (abstract inaccurate enhanced representation). One representative employer chooses a uniform light/strict and neutral/focused regime; E and I always have equal intake queue weight within the same regime. The vacancy cap J takes 1, 2, 3 with finite processing budgets K=20,26 and fixed cohort size 8. See baseline/m09-MODEL.md for the queue, payoffs, identification limitations and game structure.

We retain all pure profiles (1,120 per cohort) and all four employer regimes; the separate truth-only restriction removes I (210 profiles per cohort) but does not model an enforcement technology or cost. Both scopes are exhaustively investigated. Regime strategy ties are counted separately even if realized outcomes match. No mixed equilibrium, market clearing, Bayesian employer inference, wage bargaining, long-run entry dynamics, or adaptation from M08 is modeled.

## 2. Continuous axis and discrete worlds

### Evidence cost x

Replace original E effort disutility .22 with x in [0,.4], in the same normalized model units as wage=1. B cost .07 and I cost .10 stay fixed. O remains zero. x is net effort/disutility of producing or communicating truthful evidence *holding type and screening probabilities fixed*. A reduction could abstract better documentation tools, recognized training evidence, lower verification friction or a subsidy in utility units. Nothing here establishes a cost of actual skills, implements a subsidy, or estimates how spending money changes skill. In particular x=0 is a strong stress assumption, not a practical promise.

### Inaccuracy-specific retention consequences

For each type, R_E is unchanged, and

\[
R_I(\lambda)=R_E-\lambda(R_E-R_I^{M09}).
\]

R_I for L is .70−.25λ and for H is .91−.19λ. The five **discrete** values are 0, .5, 1, 1.5, 2. λ=0 means equal conditional retention to E, not absence of all costs of inaccuracy. λ=1 reproduces M09. The other primitives including detection/flags, fixed wage, productivity and separation losses remain unchanged. The model requires valid retention probabilities at every tested λ. No interpolation over λ, probability distribution or empirical bounds are asserted.

### Matched structural comparisons

| World | Single change from M09 baseline | Fixed quantities relevant to comparison |
|---|---|---|
| baseline | None | Original M09 primitives |
| neutral_priority | Both neutral and focus multipliers set to 1 | Ticket exposure, intake burden and evaluation technology unchanged |
| equal_exposure | Every active candidate has one base exposure unit; enhanced priority multiplier remains | Submission volume, intake token/cost burden and evaluation technology unchanged |
| equal_intake | All participants consume one intake-workload unit for tokens and monetary intake cost | Original number of submissions and queue weight stay fixed |
| faster_strict | Strict evaluation time 3→2 tokens (same as light) | Strict utility/cost .09, probabilities and other quantities unchanged |
| cheaper_strict | Strict evaluation cost .09→.045 (same as light) | Strict time 3 tokens, probabilities and other quantities unchanged |
| screen_parity | I gets same conditional pass and flag probabilities as E of same type/technology | Queue weight, true/false employer flag losses, separate retention axis and other costs unchanged |

There are two distinct priority controls. Neutral_priority removes only the regime-level enhanced multiplier, not the extra ticket weight. Equal_exposure removes only the base-ticket exposure advantage, leaving the regime-level multiplier. Equal_intake relieves excess submission-processing workload without removing extra exposure; intake cost and token workload both change by construction, so it is not an independent time-versus-money experiment. The faster and cheaper controls then isolate strict assessment time and utility cost, respectively. Screen_parity is a conditional assessment-probability control rather than an assertion that all private or employer consequences are identical. In particular the employer's loss from true and false flags is not equalized.

These seven discrete worlds are one-factor matched perturbations, **not all combinations** of interventions. They form 35 conditions per market after crossing with λ, 420 unrestricted market/structural cells and 840 scope-blocks. No frequency weights. Interventions are modeled as cost-free primitive changes; no implementation cost, entry response or communication of detection rules is evaluated. No claim that all such interventions are feasible.

## 3. Fixed queue and affine payoffs

For any given profile, regime, and world, weighted sampling without replacement stops at the vacancy cap or available evaluations. Submissions T and intake workload A may differ: evaluate at most

\[
B_g=\max(0,\lfloor(K-d_0 A)/d_g\rfloor).
\]

Intake cost is c_0 A. Baseline A=T. Only equal_intake changes A for a given profile. The queue calculation depends on structural primitives, but **not** on x or λ. Expected category screenings S, hires H, flags F follow the M09 recursion and H=pS, F=fS. A queue cache is keyed by its actual weights and pass probabilities, not by arbitrary world labels. At λ, conditional retained hires are H_i R_i(λ).

M09 worker and employer hire values and real costs are retained. For a profile n and regime g at fixed λ, each occupied applicant category has affine payoff

\[
u_i(x)=u_i(0)-x\,1_{i\,\text{is E}}.
\]

An absent active category has undefined current payoff. The withdrawal payoff is zero. Evaluate a unilateral move using the payoff of the destination category in the actual neighboring profile (not a hypothetical payoff at the original profile). Aggregate worker payoff and total welfare are

\[
U_A(x)=U_A(0)-n_E x,\qquad
W(x)=U_F+U_A(x)=W(0)-n_E x.
\]

Employer payoff is independent of x, because the cost is applicant effort disutility, not an employer transfer; λ and the structural world can change it. The independent oracle computes resource welfare directly as productive output less all real costs, cancelling wage transfers.

## 4. Exact pure-equilibrium intervals

For every occupied type/action i and allowed different action j of the same type, evaluate the edge to n'=n−e_i+e_j. Gain equals

\[
b_{ij}+s_{ij}x=u_j(n',0)-u_i(n,0)+x(1_{i\in E}-1_{j\in E}).
\]

Here s is −1, 0, or +1. A pure applicant best-response profile requires all gains ≤ε=1e−9. Each negative-slope inequality yields a lower bound x≥b−ε; each positive-slope inequality gives an upper bound x≤ε−b; a zero-slope gain >ε disqualifies the profile for every x. Other constraints contribute no restriction. Intersect all bounds with [0,.4]. Firm regret is max over competing g of U_F(n,g')−U_F(n,g); if >ε, the profile/regime is disqualified over the entire interval. This is a joint equilibrium only within the restricted or unrestricted pure-strategy space, not a sufficient condition for dynamic stability or actual equilibrium selection.

A profile/regime has at most one closed cost interval; an empty intersection is omitted, with completeness established by exhaustively checking all candidates. Equilibria.csv includes the count profile, interval, underlying market outcomes, payoff intercepts and firm regret. Its explicit cost axis allows evaluation at any x in-domain without solving a new queue. It is not a sampled approximation. No inference about untested λ/world combinations follows.

## 5. Centralized planner intervals

For all profiles and regimes in a scope, evaluate W_i(0)−n_E,i x. Each planner-optimal pair requires W_j(x)−W_i(x)≤ε for all feasible j. Compress competitors with identical slopes by taking the maximum intercept; retain and test **every** original profile, including ties. Intersect their affine inequalities. The slopes are integers in [−8,0] in the canonical model. Planner choices need not be incentive compatible; outputs are upper benchmarks within the assumed discrete game. At samples, planner_welfare is the maximum over its active contenders, not the lowest near-tied payoff. The exact direct benchmark is independently checked. No monetary interpretation or policy feasibility is claimed.

## 6. Numeric boundary precision, classification and robust region

The interval intersections are computed in floating arithmetic using ε=1e−9, treating differences of coincident algebraic bounds within 1e−13 as roundoff. Admitted interval endpoints are snapped to 1e−10 cost units, clamped to the domain (quantization displacement at most 5e−11). A boundary may differ by one last reported tick between the two independent queue algorithms; the verifier requires all interval identities and endpoints to agree within one tick plus negligible arithmetic roundoff, and separately checks all direct report-point classifications. Planner line slopes up to 8 mean snapping can matter at the payoff tolerance scale; the published partition is explicitly a numerical representation, not an exact rational-arithmetic proof about a sub-tick neighborhood. No economically meaningful threshold accuracy beyond the constructed assumptions should be inferred.

For every block, form the ordered union of all published equilibrium and planner endpoints and the domain endpoints. Alternating point/open cells exhaust the cost axis. At a point x, a closed interval is active when lo≤x≤hi. At an open cell (a,b), the interval covers it iff lo≤a and hi≥b. There is no model distinction inside a cell for equilibrium membership. Numerical tiny cells are retained, not silently deleted. Segment counts include tied employer strategies. Classifications refer to equilibrium membership:
- no pure: count=0 (no welfare extrema; use NA in sample outputs);
- truthful-only: at least one pure equilibrium and zero with I>0;
- inaccurate-only: at least one pure equilibrium and all have I>0;
- coexistence: both zero-I and positive-I equilibria.

For each market, robust.csv partitions the cost domain using the endpoint union of unrestricted equilibria over all 35 conditions. The counts truthful_conditions and inaccurate_conditions are existential within each condition; those can overlap. Truthful_only_conditions demands existence and excludes inaccurate equilibria. No_pure_conditions is separate. A cost is **robustly truthful-only over the tested conditions** when truthful_only_conditions=35. This means every tested condition has at least one pure equilibrium and all its pure equilibria are truthful. It does not say all truthful action choices are equilibria, or any particular equilibrium is reached.

Frontiers.csv reports the initial connected truthful-only region from the lower domain endpoint, including whether the upper endpoint qualifies, and total open-cell length. A first failure does not prove monotonicity; reentry is possible. The open lengths are deterministic cost-axis lengths, not probabilities or shares of plausible worlds. The common initial region across the 12 markets is the intersection of those market prefixes.

## 7. Point summaries and comparisons

At .0, .10, .22, .40, report counts, ranges of equilibrium hires, retained hires, inaccurate counts, normalized applicant/firm/welfare and planner gap. These samples are for presentation, not interval construction. NA denotes absence of a pure equilibrium, not zero welfare. For the planner, report count of all and truthful maximizers.

Contrasts.csv pairs each changed world with baseline at the same market, λ, scope and sample cost, then counts market pairs by change. "Inaccurate possible removed" includes cases where a positive-I equilibrium is replaced by no pure equilibrium. It is not automatically improvement or truthful-only success. "All equilibrium welfare better" applies only when both sides have pure equilibria and the alternative minimum exceeds baseline maximum plus ε; "worse" is the reverse condition. No equilibrium selection is assumed. Planner comparisons are separate from equilibria and do not price the intervention.

The baseline correspondence gate joins M09 equilibrium/planner records by exact scenario/scope/profile/regime at x=.22, λ=1, baseline world, comparing common outcomes and sample summary fields against the frozen results. The independent verifier does not call production: uses M09 forward-prefix queue, derives payoffs at x=0 and x=1 with resource accounting, verifies integral affine slopes, intersects roots using separately generated count/edge universe, directly evaluates every unilateral edge at the four reporting costs, and independently sweeps the admitted published interval endpoints for classification/robustness. Outputs alone are not empirical evidence.

## 8. Limitations

This is a finite comparative-statics exercise using publicly known type composition, one employer and fixed supply, wage, outside option, capacities and constructed technologies. It neither models incomplete private beliefs beyond unobserved type/claim at screening nor estimates actual labour-market conditions. The structural world set omits simultaneous multiple interventions, continuous retention uncertainty, endogenous entry/wages, information acquisition, enforcement costs and dynamic skill formation. No market calibration, priors, adoption probabilities or empirical confidence intervals. The main conditional result motivates examining cost-effective, truthful evidence and employer processing improvements; it does not prescribe fabrication or claim any real-world policy guarantees an equilibrium.
