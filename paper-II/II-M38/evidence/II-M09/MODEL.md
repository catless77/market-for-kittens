# II-M09: finite applicant–employer game

## 1. Scope and identification

Let type \(t\in\{L,H\}\) describe fixed productive ability, with publicly known cohort composition but unobserved individual type. Let \(a\in\{O,B,E,I\}\) denote withdrawal, basic truthful claim, enhanced truthful claim (evidence available at assessment), or inaccurate enhanced claim. Here I is a purely abstract policy label; it does not prescribe what to misstate or how to circumvent screening. Candidates know their type. Every candidate has the same normalized zero alternative utility upon withdrawal. There are eight distinct people in the canonical model (5/3 or 3/5). The employer is a representative committed screening market, not a population of separate competing firms. A single regime is selected before the queue is drawn.

The game is simultaneous normal form conditional on the type assignment; the employer knows aggregate type counts, but cannot select different policies by individual type or claim accuracy. A strategy profile specifies what everyone chooses, not an observable state used to tailor individual treatment. Employer deviations hold applicant choices fixed. Neither bargaining, wages, arrival of new cohorts, learning across rounds, nor Bayesian posterior inference is solved. In particular this is a finite pure-strategy equilibrium exercise, not a Bayesian signaling equilibrium in an endogenous information environment.

Contraction is represented by fewer vacancies \(J\in\{1,2,3\}\) at fixed supply. Processing budgets \(K\in\{20,26\}\) vary independently. Conditions are illustrative, not estimated from 2R or any market. M01–M08 study individual actions and uncertainty; M09 isolates a strategic queue mechanism and uses a separate constructed payoff model.

## 2. Observable claims, application congestion, employer choices

Applicants of each type choose category counts \(n_{ta}\), nonnegative integers summing to the type total. O does not participate, costs nothing and has zero tickets. B has one ticket, E and I have two. A ticket is an abstract unit of submissions/queue exposure, not a prescription for duplicating applications to one firm. Each submission consumes one processing token; the full volume is processed for intake even if the hiring cap is met early. The admitted design funds intake even in the maximal-volume profile.

There are four regimes: light and strict evaluation, each with neutral or enhanced-claim-focused intake priority. Candidate-level queue weight
\[
w_a(g)=m_a\,\pi_g^{1(a\in\{E,I\})}.
\]
In particular \(w_E=w_I\), for both types. The employer sees basic/enhanced claims and ticket weights, not true ability or inaccuracy at entry to the queue. An enhanced truthful claim with verifiable evidence and an inaccurate enhanced claim are observationally pooled *at this stage*. Assessment changes conditional outcome probabilities; those are hypothetical and are not a detection algorithm.

For total ticket volume \(T=\sum_{t,a}n_{ta}m_a\), intake charge \(d_0 T\), and evaluation token cost \(d_g\), the maximum number of evaluations is
\[
B_g(n)=\max\{0,\lfloor(K-d_0T)/d_g\rfloor\}.
\]
A candidate is screened at most once. At each step select one remaining candidate's category with probability proportional to \(n_{ta}w_a(g)\). For this category the screen independently produces hire (probability \(p_{ta,g}\)), a flag with rejection (\(f_{ta,g}\)), or ordinary rejection (\(1-p-f\)). These events are disjoint, and the remaining sequence depends on the hire count, not the distinction between ordinary and flagged rejection. Stop at \(J\) hires, \(B_g\) evaluations, or depletion. Conditional retention probability \(r_{ta}\) applies to hires only in the second period. Outcome probabilities are fixed in the profile: there is no mechanically imposed accuracy-related penalty as I becomes more prevalent.

Light evaluation uses 2 tokens and .045 per assessed person; strict uses 3 and .09. Neutral priority multiplier 1, focus 1.7. See config for every category probability and constructed disutility. Distinct screen capacity and evaluation cost parameters are intentional (time and utility/cost units).

## 3. Exact expectation of screening and hiring

Write \(V(n,j,b)=(S_1,\ldots,S_6,H_1,\ldots,H_6)\) for expected incremental screenings and hires in six active categories. There are zero increments when j=0, b=0 or no active candidates. For \(i\) in the remaining active categories let \(q_i=n_iw_i/\sum n_kw_k\). Then
\[
V(n,j,b)=\sum_i q_i\{(e_i,p_i e_i)+p_i V(n-e_i,j-1,b-1)+(1-p_i)V(n-e_i,j,b-1)\}.
\]
Memoization merges identical states within a regime. Inactive candidates are never assessed. \(H_i=p_i S_i\), expected flags \(F_i=f_i S_i\), and retained hires \(R_i=r_iH_i\). Integer caps hold pathwise; expected metrics can be fractional. \(\sum H_i\le J\), \(\sum S_i\le\min(B_g,N_{active})\), and expected token cost does not exceed K.

The independent verification uses a different representation: forward probability mass on counts in hypothetical full assessment prefixes, weighted sampling without replacement; conditional on prefix composition the number of successes has a Poisson-binomial law. For length k smaller than B, multiply the probability of each prefix composition by the probability of fewer than J successes and by the next-category selection probability. Sum across those prefixes to recover S; multiply by conditional pass probabilities to recover H. The verifier checks total prefix and terminal mass. It does not import the Bellman implementation.

## 4. Payoffs in common normalized units

The two-period present value of a hire to the applicant is \(v^A_i=w+\delta[r_iw-(1-r_i)\ell_A]\); to the employer it is \(v^F_i=y_t-w+\delta[r_i(y_t-w)-(1-r_i)\ell_F]\). Single wage w=1, discount .85, productivity 1.15/2.45, separation losses .18/.30. All are synthetic. Initial effort cost \(c_a\) 0/.07/.22/.10; no transition from low to high type via effort, so enhanced evidence affects screening but not underlying productivity. I costs less because this is an explicitly chosen stress hypothesis, not a measured cost difference. False flags on truthful claims and true flags on inaccurate claims both cost applicant \(\ell_C=.45\); employer flag costs .24 and .06 respectively. Monetary transfer interpretation is internal to the constructed common scale, not a claim about interpersonal welfare weights.

Per candidate in an occupied active category,
\[
u_i=(H_i v^A_i-F_i\ell_C)/n_i-c_a.
\]
Absent active categories have undefined current payoff (NA); O has zero, even when absent. A unilateral move is evaluated at the actual neighboring count profile, not by using the payoff of a presently absent type-action.

Aggregate applicant payoff \(U_A=\sum_i n_i u_i\). Firm payoff
\[
U_F=\sum_i(H_i v^F_i-F_i\ell^F_i)-c_0T-c_g\sum_i S_i.
\]
Here \(c_0=.018\). Total constructed welfare \(W=U_A+U_F\). Wage transfers cancel. The independent resource computation instead starts with productivity times current and retained hires, subtracting real effort, intake, assessment, flags and discounted separation costs. There are no external subsidies, dynamic reputation, or differential wage schedules. Welfare is a constructed aggregate and not an observed social-loss estimate.

## 5. Equilibrium and accounting

For each type with n_t people there are \({n_t+3\choose3}\) weak compositions, so the two populations each have 1,120 unrestricted profiles. The truth-only restriction removes I (\({n_t+2\choose2}\) per type, 210 profiles for each population); all other primitives remain fixed. This restriction is a thought experiment, not a realistic enforcing institution; enforcement cost is not modeled.

For each occupied category and each other allowed action of the same type, evaluate the edge \(n'=n-e_i+e_j\). Candidate gain is \(u_j(n',g)-u_i(n,g)\). Maximum positive gain (clamped at zero) is applicant regret. Employer regret is \(\max_{g'}U_F(n,g')-U_F(n,g)\), clamped at zero. Pure equilibrium iff both regrets are at most 1e-9. All count profiles and all regimes are enumerated, so this covers labeled pure decisions by within-category exchangeability. A player may be indifferent among strategies; ties are included. No claim is made about mixed Nash, correlated equilibrium, stability, selection or convergence. A no-pure cell reports the minimum of maximum regret across all allowed pure strategy profiles, not an approximate mixed policy.

The planner chooses globally maximal W within the same discrete profile/regime space, maintaining feasibility of the queue. It need not respect private incentives; gaps are distances to a centralized benchmark, not implementable welfare gains. The fixed-regime table holds the employer regime constant and finds applicant-only pure equilibria; these need not be joint equilibria. At joint equilibria all feasible applicant and employer unilateral deviations are exported, not just a single best one.

For every directed applicant category edge, record private gain \(\Delta u\), other applicants' aggregate change \(\Delta U_A-\Delta u\), employer change \(\Delta U_F\), and \(\Delta W\). They sum consistently. A profitable edge has gain >1e-9; harmful edge has change <−1e-9 in the indicated metric. Counts summarize discrete *directed category/profile deviations*: not people, observed behavior, probabilities or frequency-weighted estimates. Worst externality witnesses are selected by smallest welfare change among profitable welfare-harming edges (ties immaterial), restricted to destination I for the inaccurate subset. Count-share denominators are active participants or enhanced claimants as indicated; undefined shares are NA.

## 6. Controlled paths and limitations

Credibility path starts with everyone E, switching k low-type candidates from E to I, holding both type composition and all weights/tickets fixed. The enhanced accuracy share falls, while enhanced high-skill share is fixed. Screening/retention/payoffs change because category outcome parameters and effort change. Along this path the employer may change screening best response (conditional on the exogenously assigned candidate profile). It is not necessarily a pure equilibrium or a causal estimate.

Volume path starts from everyone B and moves k low-type candidates to E; the application volume and claim strength both increase. This is a joint truthful strategy change, **not an isolated causal ticket-volume effect**. It exposes the tradeoff between more individual queue weight and less shared processing capacity. The paths list every employer action and identify ties; they do not choose a dynamics or predict an adoption curve.

Canonical values are chosen to expose competition, pooling, screening cost, effort cost and retention mechanisms. An equilibrium with many inaccurate claims in these particular scenarios says nothing about market prevalence. Changing the constructed costs or probabilities may reverse rankings. M09 does not identify which regime or equilibrium describes any actual employer, platform, occupation, or market. The model is not a strategy recommendation: accurate descriptions, skills development and verifiable evidence remain distinct from employer-facing falsehoods. Future work should vary primitives jointly, bound the mechanism under structured uncertainty, introduce endogenous sourcing/entry and screening offers, and only then connect to dynamic M08 career trajectories.
