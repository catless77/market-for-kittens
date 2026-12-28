# The Market for Kittens II — II-M18
## Full-closure robust policy row generation and bound tightening
Version: 0.18.0-research · 2026-12-28 · Kedi Nekovič (project attribution as in the repository)

### 1. Scope and inherited evidence

M18 changes the computational treatment of uncertainty, not the structural model.
The full one-way four-period market and truthful focal-entrant decision model,
background count-quotient best responses, reachable terminal strongly connected
components, fixed source/technology/parameter/vacancy-path labels and all public
history constraints are inherited from II-M17. See
`baseline/m17/MODEL.md` and its archived original verification results.
All included M17 inputs match the sealed M17 manifest. Uncertainty means
a set of constructed worlds, **not an estimated probability distribution**.

We retain all 18,188,070 M17 labelled closure trajectories (and 2,160
finite-adjustment worlds) in the definition of the full joint support. The
five graphs without pure equilibria are not excluded. Stage graphs, exact
layered reachability, marginal kernels and the original selector panel were
qualified in M17. M18 verifies those inputs by cryptographic correspondence
and independently expands the J3 layered relation; it does not re-execute
M17's static game graph construction or recompute J1/J2 closure bounds.

The reopened cells are `k003` and `k009` (low-heavy J3, initial cash 2 and
6 tokens), at ever-distress caps 0 and 0.1, and `k009` under the mandate
(terminal target employment at least 0.15 and ever-distress at most 0.1).
Other cells, including all six negative-regret intervals, remain exactly
as qualified in M17. We deliberately exclude regret from the M18 solver:
no new realisation-specific utility-oracle claims are made.

### 2. Full uncertainty set and admissibility

Let a fixed closure world be w=(b,p,s1,s2,s3,s4), where b preserves the
source and all parameter labels, p is one of the five vacancy paths, and
s_t is the selected endpoint of the inherited period-t reach relation
from s_(t-1). Before the first vacancy change the transition is identity;
after it the endpoint is any reachable sink-state, not necessarily a
pure equilibrium. Every endpoint in a cyclic sink component is eligible.
Different stage-game improvement paths with the same endpoint sequence
are not different worlds. The sequence is fixed **before** all focal
actions and outcomes. An adversary may not choose a different endpoint
for different realised focal histories or lottery outcomes.

The J3 support consists of 360 labelled base/path groups (72 per path).
Their exact trajectory counts are 72 flat, 280,026 early, 6,444 late-deep,
7,866 middle and 11,700 pulse, totalling 306,108. Include separately 1,080
finite-speed worlds, so the exact full J3 joint set has 307,188 worlds.
This is support cardinality, not survey frequency or market probability.
The starting restricted master contains all 1,080 finite worlds and
522 distinct closure selector trajectories, for 1,602 worlds.

At each layer, M18 enumerates every permitted predecessor-to-endpoint
pair, independently checks per-endpoint and total prefix multiplicity,
deduplicates no different sequences, and matches all previously selected
panel rows. Each endpoint selects its inherited four focal application
kernel rows (L/H by basic/evidence), with hire/flag/reject probabilities
summing to one. All other focal transition probabilities and discounted
rewards are unchanged. Stage-state IDs are local to the primitive graph;
their meaning is resolved by the fixed base/path/period key.

A policy is a lottery over deterministic public-history contingent
truthful strategies, drawn once ex ante; the lottery weights do not
depend on world. Training, evidence building, ordinary applications,
bridge work, waiting, voluntary exit and the existing job/distress
transitions have the inherited meanings and budgets. No inaccurate
application is a focal action. Policies cannot condition on hidden source,
future path or closure endpoints. A rule missing a history outside its
restricted-master support is completed using the first available action
in the fixed order stop, work, outside, distress, default, wait. This is
a lawful completion, not a claim that the completion is itself optimal.
The observed eight rounds in fact required zero completion nodes.

### 3. Optimization and certificates

For policy lottery pi and world w write
E_w(pi) = probability of employment at the end of period four,
D_w(pi) = probability of ever entering distress, and U_w(pi) =
expected discounted utility (flow rewards plus terminal value).
These are linear in the lottery weights.

For a finite subset S of the full worlds solve

    maximize z
    subject to sum_i lambda_i = 1, lambda_i >= 0
               D_w(lambda) <= dbar, E_w(lambda) >= emin  for all w in S
               z <= E_w(lambda) [employment target]
                  or z <= U_w(lambda) [mandate utility target].

The employment objectives set emin=0; the mandate sets emin=.15 and
dbar=.1. The utility objective is shifted by the inherited constant -20
so its nonnegative auxiliary variable is valid. In each master, exact
public-history dynamic-programming policy pricing and finite LP column
generation are inherited unchanged. A dual vector satisfying signs,
the auxiliary condition and the global pricing bound (pricing over all
admissible deterministic columns, not only generated ones) gives an
upper bound on the master optimum and hence on the full optimum.
The zero oracle vector passed through the generic inherited solver is
a computational placeholder; it does not enter E or U objective
constraints, and no regret diagnostic from it is reported.

For any completed candidate, evaluate every full world. Let E* be
min_w E_w, D* be max_w D_w and U* be min_w U_w. If the candidate meets
the target constraints, its objective value is a lower bound. For an
employment-only candidate that violates the distress cap, mixing with
the inherited always-stop policy (zero E, zero D) at weight
min(1,dbar/D*) yields a feasible witness of value weight*E*. For a
mandate candidate, only its own feasible full replay improves the
incumbent lower bound; otherwise retain the previous certified witness.
All computations use ordinary floating-point doubles, feasibility
checks and tolerance allowances (not exact rational or interval
arithmetic). Reported numerical closure requires incumbent upper minus
incumbent lower <= 2e-7. The LP pricing gap threshold remains 1e-7.
Row separation uses a 1e-8 violation threshold. The 12-round cap per
objective is predeclared; on exhaustion the valid remaining interval
must be reported, not silently labelled solved.

### 4. Exact finite-trajectory separation without a dense master

Construct the union-of-possible public history tree with the mean
of the endpoint kernels in each base/path/time/category. All kernel
probabilities are nonnegative, so a history supported by any fixed
trajectory appears in that union. The mean is used only for tree
support and non-application local transitions; it does not define a
distribution over the actual latent worlds.

For each terminal path h under a completed deterministic rule, let
a_t(h) denote the category/event of a focal application at t, or zero.
Its probability in a fixed trajectory is

    P_w(h) = c_(b,p)(h) * product_{t:a_t(h)!=0} K_(b,p,t,s_t)[a_t(h)],

where c is the product of non-application transition probabilities.
When an earlier application event has zero mean within this group,
that trajectory's entire history has zero probability; setting an
undefined later local ratio to zero is harmless. Rewards and terminal
features are deterministic at the public history.

Multiply each leaf coefficient by the ex-ante lottery weight and its
employment, distress, utility or mass feature, group leaves with
identical four-period application patterns, then sum products **inside
each valid fixed trajectory**. This produces a vector of exact
finite-support values up to floating-point rounding; no independent
per-period marginal minima, trajectory frequencies or history-adaptive
adversarial choices are used. Assert total terminal probability one
for every trajectory. Compare the computed values of every restricted
closure world with its direct master replay. All 1,080 finite worlds
are already evaluated in the restricted master.

Choose a worst-world witness for each of E, D, U and check its
actual membership in the layered relation. For employment optimization
admit the most adverse E or D if the corresponding restricted target
or cap is violated. For the mandate admit E, D or U when the floor,
cap or target is violated. A separated trajectory adds its exact world
and all of its constraints to the same context's master; masters grow
monotonically and are shared across the context's objective sequence.
Deterministic ordering resolves numerical ties; a continuing round
must admit at least one previously omitted row. Maintain the best
lower witness and minimum certified upper bound over rounds, including
the sealed M17 bounds. Stop when closed numerically or report the
bounded residual at limit. The only observed insertions were adverse
employment rows; no D or U row needed admission.

This is a finite robust constraint generation / exchange procedure
with inherited global policy column pricing. It is related to
column-and-constraint generation, but not a claim to implement a
particular two-stage mixed-integer recourse algorithm.

### 5. Independent qualification

The reference implementation imports only the inherited independent
reference path. It expands all J3 sequences by relational predecessor/
successor joins, validates counts against every marginal layer, builds
the independently normalized reference history graph, and directly
propagates a vector of trajectory masses along selected histories
(no grouped polynomial terms). It checks every base/path extremum,
each master closure row, every separated world and its extremal value,
all finite-world master support replay, dual feasibility and global
reference pricing, row admission, termination and bound nesting.
The 30-cell combined report distinguishes M17 inherited certification
from M18 reoptimization. Tests exercise actual rejected altered output
and a missing inherited transition; full executable rerun verifies
byte-identical output. See VERIFICATION-RESULTS.txt.

### 6. Interpretation boundary

Relative to the constructed model, a candidate's robust value is a
maximin guarantee over the stated joint support. It is not a forecast
of individual employment; neither parameter set, market contraction
path nor reachability selection is empirical. Cash is a model token,
not a currency amount, and utility is in constructed discounted units.
The stage game is not a fully coupled equilibrium of dynamic entrants
and hiring firms. The robustness concept imposes no distribution over
worlds, no estimable equilibrium selection, and no model of changes in
background entrant counts caused by the focal strategy. Real job-search
recommendations require independent evidence on actual search markets,
budgets, training, opportunity costs, verification and outcome risks.
