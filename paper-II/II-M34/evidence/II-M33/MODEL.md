# II-M33 — Preference elicitation under graded answer uncertainty

## 1. Scope, benchmark and inherited career model

Freeze the M32 career semantics: 36 contexts over six horizon/tail/
duration panels, nominal or eight-regime joint support, 307,188
declared fixed worlds per regime, truthful public-history career
policies and full-support ever-distress cap 0.10. A mixed career
policy draws one complete deterministic public-history rule before
the stochastic career history, after elicitation. No new career
action, empirical calibration, change in cash or preference
distribution is introduced.

Let g(pi)=(E,J,C,T,U) be the separate worst-world minima of terminal
employment, ever hired, fraction of career-employment periods,
earlier first hire score and discounted utility. D is the
worst-world maximum of ever distress. For nonnegative a summing
to one, define

    V(a) = max_{pi full-feasible} a·g(pi)
    R(S) = min_{pi full-feasible} max_{a in S} [V(a)-a·g(pi)].

P1 fixes career total w=a_E+a_J+a_C+a_T=6/7; P2 allows it in
[6/7,1]. Remaining weight 1-w is on U. V is convex as a maximum
of linear forms; the worst regret of a fixed policy on a compact
polytope is attained at a vertex. The benchmark V remains fixed
in all elicitation regimes.

The questionnaire menu is unchanged: q01 E versus J, q02 C
versus T, q03 total career weight at least 13/14 (P2 only).
Nine deterministic P1 trees and 28 P2 trees, each with at most
two distinct questions on a realized path, including STOP. A
follow-up may be omitted or chosen based on the actual first
report. The nested menus are STOP/ONE, STATIC_UP_TO_TWO (including
fixed pairs), ADAPTIVE_UP_TO_TWO. Cost is a nonnegative penalty
on the same preference-score scale, attached to questions actually
asked, not career-state cash.

M33 studies two **separate** uncertainty experiments; parameters
are not comparable as probabilities. We retain the uniform cost
profile k01 and q03-cheapest k05=(1,1.5,.5) from M32. Magnitude
uses all 13 scales; probability uses the predeclared six scales
0,.0001,.001,.002,.004,.008. This is a sensitivity subset rather
than another full seven-profile sweep.

## 2. Bounded magnitude of imprecision

Write career shares b=a_career/w; b_i>=0 and sum b_i=1. The
reported contrasts are

    h1 = b_E-b_J
    h2 = b_C-b_T
    h3 = 14*w-13 (P2 only).

All range in [-1,1] or a subset of it. With delta in [0,1], a
Y report is compatible if h>=-delta; an N report if h<=delta.
The region of ambiguous answers is the closed band [-delta,delta].
Equivalently an additive perturbation of magnitude at most delta
in the normalized contrast could change the sign. We allow any
compatible report on each realized path, including adversarial
selection inside the band, with fixed true a. There is no probability
of noise. Delta=0 recovers the M31 perfect-answer cells; delta=1
makes all preferences compatible with every report. Intermediate
levels .1,.25,.5 are constructed.

For each report intersection, q01/q02 restrict the career-share
simplex, and q03 clips the career-total interval. The constraints
are linear in a because w>0. To generate exact vertices, at each
allowed career-total interval endpoint enumerate vertices of b by
active triples of inequalities besides sum b=1, map a=(w*b,1-w).
For intermediate w and b, convex mixtures of those endpoint
vertices reproduce the whole cell; the result is its convex hull.
The independent reference instead enumerates active constraints
directly in five-dimensional a coordinates. Both construct 828
cell-vertex memberships across the three interior delta values
and 202 distinct directions (18 old, 184 new). There are 26 cells
per interior level per context (10 single-report and 16 paired).

## 3. Implied benchmark and posterior bounds

The 18 M31 benchmark intervals are frozen. For a new a decompose
b into axis extremes and within-pair midpoints at each of the
two adjacent career-total values in {6/7,13/14,1}. For pair (E,J)
the midpoint mass is 2*min(b_E,b_J), with the residual difference
on the corresponding axis; similarly for C,T. Interpolate the
two total-weight endpoints linearly. This convex combination uses
only the 18 old directions, reproduces a and supplies an upper
by convexity of V. The lower is the greatest guaranteed
a·G among the 845 feasible M30 certified candidates, never pooled
across contexts. If this interval is wider than 2e-7, price the
globally relaxed benchmark LP (the inherited M30/31 procedure).

The original master-world union and all previous reachable
deterministic rules are warm-started by exact identity, using the
M30 hypograph master with shift (0,0,0,0,-20) and t=5-r. Each
master LP uses the actual cap and global pricing over legal
deterministic public-history rules. The anchor upper is the min of
the convex upper and priced payoff upper minus 5. All global
prices use the inherited safety margin. If an indicated price
hits a diagnosed numerical pivot issue, retry the same problem,
reversing preference rows for a multi-row problem. If the retry
also fails, retain the valid convex anchor upper or nested
posterior lower with NUMERIC_BOUND and a recorded diagnosis. No
uncertified solver objective is treated as a bound.

For cells, lower-anchor references and the master subset relax the
full-world problem. A priced payoff upper U_t gives regret lower
max(0,5-U_t). Also delta is nested: each cell contains the
identical report cell from the preceding smaller band, including
the M31 precise cell at delta=0. Its lower is valid for the enlarged
cell. Take their maximum. For upper, reuse the M30 full-certified
candidate bank. Coordinate minima of a policy mixture are concave;
distress maxima are convex. Mixing candidates with nonnegative
weights summing to one yields full-feasible policies and
conservative score vector sum lambda_k*G_k. Optimize the finite
conservative hull against upper anchors as in M31, with checked
LP or explicitly bounded pair-witness fallback. A root witness
can ignore all reports; a one-answer ancestor at the current
delta can ignore the second. Take the smallest valid upper and
retain its actual candidate support. If the inherited nested lower
and feasible upper already close at 2e-7, no price is necessary.
Otherwise price; on diagnosed unresolved numerical failure retain
the nested lower only. Closure tolerance is numerical, not a
claim that the underlying empirical model is known.

For tree tau with realized leaf l and cost c_l, posterior P_l(delta),

    W_tau(delta) = max_l [R(P_l(delta))+c_l].

The global minimax regret of each tree is bounded by taking
maximum over leaf lower and upper endpoints, then the menu
minima. Endpoint delta=1 inherits the root interval and path
cost; STOP trivially dominates among nonnegative costs.

## 4. Bounded-probability arbitrary transcript contamination

This is a different estimand: **robust expected conditional
preference regret**, rather than worst regret on an enlarged
posterior. Conditional on a fixed true a, an unknown transcript
distribution allocates at least 1-epsilon mass to an exact truthful
transcript (ties can go either way) and up to epsilon mass to an
arbitrary admissible transcript of that same tree. No independence
between answers, preference prior, estimated error probability or
unconditional population distribution. Epsilon bounds the chance
of *transcript corruption*, not the chance of an individual
incorrect answer. An arbitrary transcript may include two wrong
reports. Study epsilon=0,.025,.05,.1,.25,.5,1. M32 E1 is instead
an adversarial allowance of one error with no probability cap; it
is not an intermediate value of epsilon.

Fix a complete deterministic tree and a full-feasible career
policy pi_l at each reported terminal leaf. For any preference a,
the loss at l is

    r_l(a)=V(a)-a·g(pi_l)+c_l.

This loss uses the conditional career policy's separate
full-world minima. Expected *conditional losses* are averaged
over transcript uncertainty; we do not claim this is the regret
of a joint stochastic career-policy mixture with the world
selected before the transcript. For a true-report leaf l that
is compatible with a, and arbitrary corrupted leaf k, the
worst expectation at error cap epsilon is

    (1-epsilon) r_l(a) + epsilon r_k(a).

Maximize over all l compatible with a and all k, including k=l.
The inclusion of k=l allows the adversary to spend no corruption
budget. For fixed leaf policies, this expression is convex in a,
so maximize at vertices of the exact truthful cell P_l. This
gives finitely many worst-case rows (truth leaf, corrupted leaf,
preference vertex). The true optimum minimizes over all
full-feasible leaf policies jointly, then the optimal menu
minimizes over its trees. This couples leaf decisions; independently
solving noisy posteriors would not solve this expected-loss model.

### Global analytic lower bounds (all feasible leaf policies)

Let R_L(P_l) be the perfect-cell lower from M30/M31, R_L(P) root
lower, cmax=max_l c_l, cmin=min_l c_l. For any fixed policies:
choose an arbitrary corrupted leaf k of maximum cost. The
expected score (1-e)g(pi_l)+e*g(pi_k) is no greater
coordinatewise than g((1-e)pi_l+e*pi_k) by concavity. The
mixture remains full-feasible. Its maximum regret on P_l cannot
be less than R(P_l). Thus a first global lower is

    L_cell=max_l [R_L(P_l)+(1-e)c_l+e*cmax].

For the same corrupted leaf k, every a in P permits a truthful
path. Truthful regret excluding cost is nonnegative, so a second
global lower is

    L_root=e*(R_L(P)+cmax)+(1-e)*cmin.

Their maximum bounds the true robust expected regret from below.
At e=0 use the exact inherited perfect-tree interval. At e=1
the optimum is root regret plus cmax for every tree (the
adversary can force any leaf; root policy at every leaf attains
the result); STOP incurs zero cost. STOP itself always has root
regret. No claim is made that the analytic lower is tight at an
intermediate probability.

### Feasible guarded upper witnesses

For each tree bind three complete career-policy families, each
with one full-feasible policy at each terminal report:
PERFECT (M31 selected perfect posterior witness), ONE_ERROR (M32
selected one-error posterior witness; root for one answer), ROOT
(the same M28 root witness at every leaf). Resolve candidate IDs
from M30 immutable full-world bank, and their actual mixture
support from M31/M32. At a vertex a in exact truth cell use B_U(a)
and guaranteed score coordinates to upper bound all transcript
losses. Include the realized cost on both paths in the two
weighted terms.

Optimize a common guard mixture theta in [0,1] across all leaves
on each of three line segments: PERFECT→ROOT, ONE_ERROR→ROOT,
PERFECT→ONE_ERROR. For fixed epsilon/cost, each worst-case row is an
affine loss in theta, so the objective is their convex max. The
checked search locates the active slope switch; independently
verify the values and the subgradient optimality condition on
each segment (active slopes straddle zero in the interior or
point outward at a feasible endpoint). Output the three theta/
upper values, selected segment, and actual worst truth/corrupt
path and anchor. The smallest certified feasible upper is a
valid upper for the unrestricted coupled optimum. This is the
best of the three checked guard segments, **not** a claim of
optimality over all leaf-specific mixtures or policies. At
epsilon=0 use the independently qualified M31 bound; at
epsilon=1 or STOP use root policy plus maximum path cost.
Unlike a fresh probabilistic calibration, the approach gives
valid bounds without new full-world replays. It may leave
substantial gaps because the analytic lower and restricted
upper are intentionally conservative.

## 5. Reporting and interpretation

Take lower and upper minima over each nested question menu.
Selection is by least upper, and uniqueness only if that upper
plus numerical material margin 1e-6 is strictly below every
competing lower. Any-question gain compares to STOP, second
question gain compares to best of up to one, and adaptive gain
compares to best static up to two. Use opposing endpoints and
clip gains below zero by menu inclusion. Positive >1e-6 lower
certifies material gain; upper <=1e-6 rules it out; otherwise
unresolved. Monotonicity of the **true** net gain follows from
nested uncertainty sets: larger delta or epsilon weakly increases
optimized regret while STOP is unchanged. For each declared
cost, the largest tested parameter with certified material gain
and smallest tested parameter ruling it out bracket its
disappearance. These are grid-derived bounds, not exact
continuous cutoffs or probability estimates. In particular,
if no material benefit is certified at an intermediate epsilon,
it may remain possible; not observing a positive lower is
not proof that information has no value.

Neither experiment evaluates fabricated credentials, observed
labor-market outcomes, actual measurement errors, preferences,
true elicitation costs or generalization to unseen menus. The
bounded-probability experiment optimizes restricted coherent
guards on the upper side and universal analytic bounds on the
lower side. Conclusions are constructed sensitivity results.

### Numerical interpretation of exported supports

The inherited restricted-master solver admits positive support vectors
whose raw total differs from one by less than 1e-8. Independent checking
interprets these as normalized probabilities: the raw total must meet
that inherited criterion, then the normalized support is used for the
existing primal, metric, cap, dual and global pricing checks. This
preserves the independent certificate checks; it does not change the
dual optimization or cure an unpriced numerical residual.
