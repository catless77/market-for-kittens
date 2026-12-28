# II-M11 — Dynamic finite-horizon career model

## 1. Strategic environment construction

For each of the 12 M10 markets (N=8), take all unrestricted pure equilibria at evidence utility cost x=0.22, retention-gap scale λ in {0,1,2}, and world in {baseline, equal_intake, faster_strict}. Closed equilibrium intervals containing x are eligible. Cross-check the M10 sampled count; replay hires, retained hires, flags, truthful flags, inaccurate hires, screening slots, applications and intake using the frozen M09 queue under M10 amendments. The 108 slices have 95 admitted and 13 with no pure equilibrium. Exclusion is explicit, not evidence that these 13 markets cannot occur. Mixed/dynamic equilibria are not supplied.

For every occupied low-type category in each eligible profile, remove one tagged applicant (not weighted by count). Keep the seven rivals and employer screening regime fixed. Deduplicate only on exact rival counts, queue weight, pass/flag probabilities, intake and evaluation time; not on numerical closeness or probability. The 244 origins yield 88 distinct conditional environments (2–14 per market). Retention-gap λ affects which profiles are admitted, not truthful retention directly. This construction removes source action choice as a constraint on the tagged entrant; the original action may be inactive or inaccurate, but the focal's subsequent actions are truthful.

For skill i∈{L,H}, application j∈{basic,evidence}, reinsert a focal entrant into that cell, recompute intake, remaining screening slots and M09 finite random weighted queue with seven fixed rivals. The entrant's probabilities are aggregate cell expected hires divided by cell size, aggregate cell expected flags divided by cell size, and the remaining probability of unflagged rejection. Conditional retention is .70 (L), .91 (H) under both truthful actions. Hire and flag are disjoint. The 352 kernels obey probability mass and resource caps. Search draws are conditional on persistent, unobserved environment w and current public state; the rivals and screening regime do not re-optimize over time. This is a fixed-rival tagged-person counterfactual, not a population-wide deviation or a new equilibrium.

## 2. State, transitions and utility

Initial low skill, not evidence-ready, unemployed, integer cash b≥0. Four discrete periods, discount δ=.85. History is all observable actions/events, including flags, hires, separations, recovery and diagnostic results. No history is merged; policy can use perfect recall. State comprises employment status U/E/O/X (unemployed/employed/outside/distress), skill L/H, evidence-ready indicator, cash, ever-distressed indicator, recovery-used and paid-probe-used indicators. Every action takes one period. Cash tokens and utility are different synthetic units.

| State/action | Cash change | Current utility / next state |
|---|---:|---|
| U wait | −1 | .05, stay U |
| U train (L only) | −2 | −.15; probability .65 upgrades to H permanently, otherwise stay L |
| U build (not ready) | −1 | −.08; evidence-ready permanently |
| U basic search | −1 | .05−.07; hire→E, reject→U; flagged reject incurs extra .45 |
| U evidence search (ready only) | −2 | .05−.22; same event structure using different queue kernel |
| U paid diagnostic (one shot) | −1 | .05−.03, stay U, observe low/high |
| U stop (if available) | −1 | .08, transition to absorbing outside O |
| U default (cash=0, forced) | 0 | −.55, X; ever-distress becomes 1 |
| E work | +1 | 1; separation probability 1−r_i gives additional loss .18 and next U |
| O outside | +1 | .18; O |
| X distress | 0 | −.22; X |
| X recover (one shot) | +2 if grant | −.15; .45 grant→U, .55 failure→X; ever-distress persists |

All voluntary U actions require cash sufficient for cost. Cash zero at terminal is not distress unless X has already been entered; default occurs only at the next actionable period. A hired entrant earns wage starting next period. Skill and evidence persist on separation, distress and recovery. No borrowing or additional grants. The terminal utility at time 4 is 1.15 for E plus .18 for H and .06 for ready (skill/evidence credit only in U/E); O=.10, X=−.30. U low/no-evidence terminal value=0. Discount instantaneous utility at δ^(t−1) and terminal value at δ^4. All values are illustrative design choices, not estimates.

Metrics by w: U expected discounted utility, E terminal employment in target career, D ever entered distress by terminal, X terminal distress, O terminal outside option, H terminal high skill, V terminal evidence-ready, P used paid probe, R used recovery attempt. First-action probabilities are reported. D differs from X because recovery can occur. Status O is not counted as employment in the modeled target career.

Menus: basic (wait/basic/stop plus state-specific forced/work/outside/recovery actions); evidence (adds build/evidence); full (adds training); full_no_exit (full with stop disabled). No menu permits inaccurate focal applications. The latter is a matched removal of the guaranteed outside option, not an intervention that also changes the external market.

## 3. Persistent uncertainty and information

All worlds in the market's bank are possible; no frequency/prior is estimated. Initial state is public. Modes: none; probe (optional paid diagnostic); free (same binary diagnostic at root without cash/time cost); probe_relative; free_relative. Signal high with probability .8 above threshold, .2 otherwise. Level threshold .20 on low-type basic hire probability is intentionally retained as original negative control; observed bank range .02803–.17471 leaves all environments below it. Relative threshold is midpoint between market-specific smallest and largest such probability, constructed after observing the level control's degeneracy. Relative signal therefore distinguishes at least two groups per market, but not individual environments. Conditional signal accuracy is assumed, not estimated. The free signal can be ignored; the optional paid probe consumes resources and can be skipped. For a known-world oracle, the signal provides no new world information and a paid signal can be replaced by wait with lower disutility.

## 4. Decision objective and certificates

Each deterministic history-contingent policy π yields vector v(π) of nine conditional expected metrics across W environments. Arbitrary ex-ante mixtures over these policies are feasible (private randomization independent of w). Full perfect recall means fixed mixtures span attainable outcomes of randomized strategies. No prior weights are used for reporting. Let μ be a distribution on deterministic policies, v_w(μ)=Σ μ_π v_w(π).

- Maximin: maximize min_w U_w(μ).
- Career mandate: maximize min_w U_w(μ) subject to E_w≥.15 and D_w≤.10 for every w. Phase 1 minimizes common nonnegative slack s with E_w≥.15−s and D_w≤.10+s; positive certified slack gives infeasibility, not an optimal policy for the original mandate. Phase 2 exists only when the mandate is feasible.
- Minimax regret: minimize max_w (U*_w−U_w(μ)), where U*_w is optimal expected utility with w known at outset, using full or full_no_exit as appropriate. No mandate in oracle or regret objective. Report lower/upper for **negative** regret so larger is better; comparisons between outside menus do not compare regret against different oracle benchmarks. Menus basic/evidence have no separate regret solution.

Finite horizon and finite actions/observations imply finitely many deterministic policies, though their number is enormous. Producer recursively builds an unmerged observation/action tree with raw products of conditional per-world event likelihoods. For any signed linear functional of v, exact full-tree backward recursion chooses the best permitted action at every history; conditional immediate rewards and terminal metrics are weighted by raw likelihood for each w. This works with negative weights and without a Bayesian prior. At a free-signal root sum the two branch optima, with their likelihoods. The price is the global maximum of the linear objective over *all* deterministic policies, not just generated columns.

Use frozen M08 base-R simplex on restricted master with columns v(π), nonnegative μ, sum μ=1 and one auxiliary variable. Represent maximin/negative regret as value minus a fixed shift −20 to keep auxiliary nonnegative. For feasibility use objective −s. Obtain primal policy mixture, dual multipliers (inequality rows nonnegative; simplex equality multiplier unrestricted), and price against all allowed policies. Correct the equality multiplier upward when necessary to dominate global price, yielding valid dual bound. Iterate until primal-dual gap ≤1e−7 (absolute, up to verifier tolerances). Stop on noncertification; do not silently return approximate optimum. A positive phase-1 slack needs a strictly negative upper certificate for −s as well. Every reported result is finite-model numerical certification, not symbolic exact arithmetic.

Independent verifier does NOT source producer files. It rebuilds queue using frozen forward-prefix implementation, creates normalized conditional transition trees with distinct state encoding, independently replays each support policy from rules, recomputes value vectors and first-action probabilities, reconstructs all constraints and dual domains, globally prices each dual objective with independent backward recursion, and checks all tables and derived comparisons. It trusts M10 equilibrium admission intervals as frozen inputs (not an independent solution of every strategic game); checks slice counts against M10 samples and reconstructs source queue outcomes. Hashes bind delivered bytes, not empirical observations.

## 5. Design and output schema

51 cases: each market at cash {0,2,4,6}; high_heavy_J2_B26 additionally {1,3,5}. Runway denotes **first tested** feasible cash; only that targeted case has exhaustive integer grid 0..6. No monotonicity extrapolation. Twelve menu-mode pools per case (basic/evidence only none; full and full_no_exit across five information modes); 34 objective solutions per case.

| CSV | Content |
|---|---|
| slices | 108 source conditions, equilibrium counts, exclusion |
| origins | 244 source profile/regime/tag links |
| worlds | 88 environments, representative source, rivals, origin count |
| kernels | tagged queue probabilities and screening inputs |
| diagnostics | basic hire rate, thresholds, two signal probabilities |
| cases | scenario and initial cash |
| oracle | known-world optimum for both matched full menus |
| graphs | history counts per case/information |
| solutions | status, slack, objective bounds, worst/best terminal metrics |
| policy_metrics | objective witness conditional metrics by environment |
| certificates | phase lower/upper/gap/auxiliary/global price, iteration metadata |
| dual | phase dual row ID, RHS and multiplier |
| support | used policy column IDs and mixture weights by phase |
| columns | deterministic policy metrics and first actions by environment |
| rules | reachable rule histories and actions, node_cash distinct from initial cash |
| comparison | nested menu, signal, and outside-option gains and slack reductions |
| runway | tested grid, feasible points, first tested feasible, exhaustive-grid flag |

The files use stable case/menu/mode/objective/phase/column/environment identifiers as appropriate. Infeasible objective value and original-mandate witness are NA/absent, with a retained feasibility-phase certificate and policy mixture. Do not interpret that feasibility witness as satisfying the mandate. Witnesses may not be unique; use value gaps and feasibility for conclusions, not support counts as population prevalence.
