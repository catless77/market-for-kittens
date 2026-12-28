# The Market for Kittens II — II-M20
## Cross-objective robust policy trade-offs and decision regions

Version 0.20.0-research · 2026-12-28 · Kedi Nekovič (project attribution)

### 1. Scope and preserved contract

M20 asks what happens when the decision-maker cares about both sustained
employment and discounted utility, while limiting distress and possibly
regret. It retains the four-period truthful focal strategy space,
hidden fixed world, cash and skill dynamics, full joint support and
ex-ante lottery over nonanticipative policies from M17–M19. The
manifest-bound M19 30-cell result is not replaced or reopened.
No empirical parameter, stage game, application type or world is added.

For each of the two J1 cash contexts (k001, k007), compute one slice
with distress ceiling 0.10. For each of the two J3 cash contexts
(k003, k009), compute three slices: zero distress, distress at most
0.10, and distress at most 0.10 with a positive regret cap equal to
the M19 certified upper minimax-regret value plus 0.025 constructed
discounted utility units. This allowance is illustrative, not inferred
from the market or a newcomer's preferences. J2's 17,881,830 closure
trajectories per cash context remain in the inherited M19 analysis;
no new J2 cross-objective numerical frontier is claimed here.

Each J1 context has all 132 closure trajectories and 360 finite worlds;
each J3 context has all 306,108 closure trajectories and 1,080 finite
worlds. Restricted masters start with the M17 panel and prior M18
adverse rows for that context. Admissions carry forward across queries
and slices within that context; they do not carry across cash contexts.

### 2. Four objectives on the same admissible policy class

For world v, let E_v(pi) be sustained employment probability,
D_v(pi) probability of ever entering distress, U_v(pi) expected
discounted utility and O_v the M19 known-world utility oracle.

    E(pi) = min_v E_v(pi)
    D(pi) = max_v D_v(pi)
    U(pi) = min_v U_v(pi)
    R(pi) = max_v (O_v - U_v(pi)).

The same v is used inside each regret difference. Each world is fixed
before the ex-ante lottery draw and realised history. The worst worlds
for employment, distress, utility and regret need not coincide.
U is in constructed discounted utility units, not money; E and D are
probabilities. The inherited utility function already includes its own
reward costs, so the scalarization is an explicit additional preference
over employment, not an empirically estimated welfare function.

For a fixed slice (distress ceiling d, optional positive regret cap r),
let F(d,r) consist of all admissible lotteries satisfying D <= d and
R <= r. With normalized preference w in [0,1], solve

    h(w;d,r) = max_{pi in F(d,r)} [w E(pi) + (1-w) U(pi)].

This adds separate full-world lower guarantees, not a minimum of the
weighted world-specific sum. The latter is a different optimization.
For w < 1 an equivalent objective is U + lambda E with
lambda = w/(1-w), in utility units per unit employment probability;
lambda/100 is the weight per percentage point of employment.

### 3. Global master pricing and separation

The restricted-world master is an LP over ex-ante lottery masses
and (when weighted positively) auxiliary minima e and u. It uses
one row per retained world for each relevant metric: D_v <= d,
-U_v <= r - O_v (if r finite), e <= E_v, u <= U_v.
The utility auxiliary is shifted by the inherited safe lower bound.
The lottery masses sum to one; nonnegative row multipliers and
auxiliary-column pricing feasibility are checked. The inherited
history-contingent dynamic policy pricing algorithm supplies a
global dual value, not just pricing over sampled policies.
Dual row residuals and globally priced columns are conservatively
adjusted with numerical margins.

Enlarging the adversarial set only shrinks feasible policies and
weakens the guaranteed objective. Thus the priced restricted
problem gives a full-world upper bound. Each candidate lottery is
replayed on all same fixed closure trajectories and all finite
worlds; full-world E,D,U,R determine its feasible lower score.
The M19 oracle is exact by state DP or optimistic stop sandwich
in production. The separate reference checks all known-world
oracles by state DP, including every trajectory in J1 and J3.

Whenever a remaining objective gap exceeds 2e-7, separation
adds a previously omitted worst closure environment violating a
relevant row by more than 1e-8. Full separation also verifies
attained extreme rows for inactive metrics, whether or not added.
A query ends at numerical closure or the 12-round cap. If there is
no certified feasible witness, production fails closed instead of
fabricating a lower bound. All actual M20 queries close numerically.

### 4. Continuous preference certificates

For every fixed feasible lottery p, L_p(w)=U(p)+w(E(p)-U(p))
is affine. The pointwise maximum h(w) is convex. If the certified
upper bounds at adjacent sampled weights a,b are H_a,H_b, then

    h(w) <= H_a + (H_b-H_a)(w-a)/(b-a),  a <= w <= b.
    h(w) >= max(L_{p_a}(w), L_{p_b}(w)).

The difference between chord and two-line lower envelope is
piecewise affine, attaining its maximum at an endpoint or the
intersection of the two witness lines (if interior). The
algorithm starts at w=0 and w=1 and queries the largest-gap
interval at its gap maximizer (midpoint if required to make
progress). It stops at a uniform normalized score gap at most
2e-4 or 14 queries per slice. The whole unit interval is covered,
not merely a finite grid. This is a numerical certificate
conditional on the inherited model, not an exact rational proof.

The report's regions.csv uses the best line among *all* feasible
sampled witnesses. Their positive-width best-witness intervals
partition [0,1], retaining a representative for duplicate
coordinates. The same slice gap bound applies to each such
region. It is not a proof of uniqueness or exact switching
weights, a vertex enumeration, or a full four-dimensional
Pareto frontier. Pure employment maximizers can be degenerate
and can have lower utility than another near-equal E witness.

### 5. Employment floors

For each slice, solve the two-objective epsilon-constraint question

    V(f) = max U(pi) subject to pi in F(d,r), E(pi) >= f.

The report constructs feasible ex-ante mixtures of the certified
witness lotteries. E and U are concave in the lottery; D and R
are convex. If a mixture's weighted E lower bound meets f,
its weighted U is a feasible lower bound for V(f), and the
weighted D and R upper bounds continue to meet the ceilings.
We enumerate single witnesses and two-witness mixture
intersections with the floor.

For every evaluated w < 1, a supporting upper certificate implies

    V(f) <= (H_w - w f)/(1-w).

The smallest such bound is used. A floor strictly above the
certified maximum E upper bound (plus comparison tolerance)
is infeasible. A floor between feasible lower and upper
E extrema could remain unresolved. The fixed floor utility
gap need not equal the normalized scalarization gap: division
by 1-w may amplify it. We explicitly label BOUNDED when the
floor utility interval exceeds 2e-4, rather than silently
claiming closure.

The 13 floors per slice are 0, 0.005, 0.01, 0.025, 0.05, 0.075,
0.10, 0.15, 0.20 and 25%, 50%, 75%, 90% of a feasible maximum
employment witness. There are 104 floor rows total. Relative
floors refer to that certified lower endpoint, not an assumed
exact value.

### 6. Numeric qualification and interpretation

Production and independent reference use floating-point DP and
LP with named tolerances. The reference constructs the endpoint
trajectory relation by joins, reconstructs all full-world
policy outcomes, audits the known-world oracles, recomputes
global dual pricing, checks row admissions and the adaptive
weight sequence, and derives interval bounds separately.
The report checker independently validates feasible mixtures,
supporting bounds and known M19 endpoints and mandate.
The inherited stage graph itself is manifest-bound, not
reconstructed anew in M20.

The result is a family of conditional choices, not a ranking
of real newcomers or a recommendation to fabricate credentials.
Focal policies remain truthful. No actual market probability,
newcomer welfare weight, regret cap, or preference switching
threshold is identified by the evidence.
