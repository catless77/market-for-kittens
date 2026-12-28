# II-M31 — Adaptive preference elicitation and information acquisition costs

## 1. Inherited estimand and feasible policies

Fix the M30 public-history policy space, 36 contexts over six horizon /
tail / duration panels, nominal or eight-regime joint support, 307,188
declared fixed worlds per regime, and the full-support ever-distress
cap 0.10. All admitted career rules are truthful. A mixed rule is
selected once before its stochastic career history; the preference
questions precede selection. No market transition, strategy, wealth
constraint or preference distribution is added.

Let g(pi) = (E,J,C,T,U) denote separate full-world minima of terminal
employment, ever hired, fraction of periods in career employment,
early first-hire score and discounted model utility. Separate worlds
can attain the different minima. The ever-distress metric D uses a
full-world maximum; X,R,L remain diagnostic maxima.

For nonnegative a summing to one,

    V(a) = max_{pi full-feasible} a·g(pi)
    R(P) = min_{pi full-feasible} max_{a in P} [V(a)-a·g(pi)].

P1 fixes a_E+a_J+a_C+a_T = 6/7; P2 permits this career total in
[6/7,1]. The remaining weight is on U. These are normative sets rather
than measurements. V is convex as a supremum of linear functions of
a. Hence the maximal regret on any compact convex cell is attained
at a vertex, with no sampling of preferences.

## 2. Two-question geometry and model

The predeclared M30 questions are:

- q01: a_E >= a_J (terminal employment vs ever hired);
- q02: a_C >= a_T (career occupancy vs earlier entry);
- q03: career total >= 13/14 (P2 only).

Y and N are closed >= and <= halfspaces; either answer is consistent
at equality, so the adversary may choose either. Both remain possible
on every specified path. P1 has one unordered pair of questions and
four answer cells; P2 has three pairs and twelve cells. Paired q01
and q02 restrictions operate on disjoint coordinate pairs. Paired q03
and q01/q02 select one end of the career-weight interval and replace
the other endpoint by 13/14. For the latter intersections only two
additional vertices beyond M30 are needed: m09=(13,13,0,0,2)/28,
m10=(0,0,13,13,2)/28. They are midpoints of m01/m03 and m02/m04
respectively. Each P1 two-answer cell has four vertices, each P2
cell eight. The 112 membership rows are independently generated
using the rational extreme rays of the clipped orthants.

A deterministic question tree can stop at the root, ask one allowed
question, then stop or ask any distinct allowed question separately
on each answer branch. It must stop by depth two. The P1 menu has
1+2*2^2=9 trees and P2 has 1+3*3^2=28. Order-distinct fixed pairs
are retained (they can tie). A second question is not paid on a branch
where it is not asked. The adversary chooses any consistent answer
path and fixed preference; there is no probability of answers, no
strategic reporting, no answer noise and no randomization over
question trees. Terminal career policies may be mixed as before.

Write d_l for the number of questions asked on leaf l, P_l for its
posterior preference cell, and c >= 0 for uniform acquisition cost
in the same score units. Then

    W_tau(c) = max_{l in tau} [R(P_l) + d_l c].
    A_m(c)   = min_{tau in menu m} W_tau(c).

Cost is a preference-score penalty, NOT subtracted from cash or
employment outcomes. It is not expected cost or always the maximum
tree depth multiplied by c: the worst regret and deepest leaf can
occur on different paths. Menus are nested: STOP/ONE (ONE_OR_STOP),
that plus FIXED_TWO (STATIC_UP_TO_TWO), that plus answer-dependent
ADAPTIVE (ADAPTIVE_UP_TO_TWO). Zero-question is always available.

The net value of asking = R(P)-A_adaptive(c); the incremental value
of second questions = A_one(c)-A_adaptive(c); the value of adaptation
= A_static(c)-A_adaptive(c). These inequalities are nonnegative by
menu inclusion. All are gains against an optimized menu, not gains
against an arbitrarily chosen question.

## 3. Bound construction and upper witnesses

Exactly the M30 master-world union and all M30 master policies are
warm-started by exact reachable-rule identity. Original 16 anchor
intervals per context are frozen. For a new a, price the global
relaxed LP with zero reference (objective payoff 5+a·g). The anchor
upper is the lesser of the globally priced upper less 5 and the
mean of the two inherited parent upper bounds by convexity. Lower
is the best eligible M30 full-certified candidate's score.

For a two-answer cell, let B_L(a) and B_U(a) be anchor lower / upper
bounds. A row-generated master LP with lower benchmark anchors
relaxes the full-support problem. It is the M30 hypograph LP: for
master worlds w, deterministic rules j, nonnegative mixture x
summing to one, nonnegative shifted coordinate minima h,
s=(0,0,0,0,-20), and t=5-r >= 0, enforce

    sum_j x_j D_j(w) <= 0.10
    h_k - sum_j x_j f_k(j,w) <= -s_k
    t - sum_k a_k h_k <= 5-B_L(a)+a·s    for every cell vertex a.

Use the inherited M30 globally priced dual, with a price safety
margin, to bound t from above over every legal public-history rule.
The bound max(0,5-U_t) is a global mixed-policy regret lower.
Fixed master membership is frozen; no full-world separation is
attempted at M31. The utility offset remains valid (inherited lower
path utility -20; all anchor uppers plus 20/7 below 5).

For upper bounds, the source bank contains 847 evaluated M30
candidate mixtures, 845 feasible under the inherited full-world
distress cap (across 36 contexts, never pool across contexts).
For each candidate k its certified vector G_k consists of lower
bounds on the coordinate minima and upper bounds on maxima. For
any nonnegative mixture lambda over candidates summing to one,

    g(sum_k lambda_k pi_k) >= sum_k lambda_k G_k     coordinatewise
    D(sum_k lambda_k pi_k) <= sum_k lambda_k D_k <= cap.

Indeed minima of linear world-specific metrics are concave and maxima
convex. Thus nested policy mixture is just an admissible flat mixture,
and max_a (B_U(a)-a·sum_k lambda_k G_k) is a valid regret upper.
Optimize this conservative hull in direct regret coordinates.
For 575/576 cells the checked primal-dual finite-hull LP succeeds;
one degeneracy (d21 p02:q01:N:q02:Y) uses an independently audited
pairwise line-intersection search over candidate mixtures, including
pure candidates. This is a feasible upper witness, not a proof of
global finite-hull optimality. All reported hull metric coordinates
are conservative bounds, NOT new exact full-world replay extrema.
The selected upper bound is the minimum of the hull witness and the
two ancestor one-answer uppers (one may always ignore the other
answer). Use witness_support.csv to identify the selected source;
hull_support.csv always identifies the hull mixture.

Global pricing and the witness arithmetic establish valid intervals
even if the full benchmark or posterior is bounded. A phase marked
CLOSED refers to pricing on the relaxed master. CLOSED_NUMERIC on
an anchor or posterior refers to its final interval width <= 2e-7.
These are different criteria. Small numerical tolerances are inherited;
the reference checks the complete master and source-rule correspondence.
The full-world certification of source extrema is inherited from M30,
not re-executed on every candidate.

## 4. Decision bounds, frontiers and thresholds

If L_l <= R(P_l) <= U_l, then monotonicity of max/min gives

    max_l (L_l+d_l c) <= W_tau(c) <= max_l (U_l+d_l c)
    min_tau max_l(L_l+d_l c) <= A_m(c) <= min_tau max_l(U_l+d_l c).

Lower- and upper-minimizing trees may differ. The reported selected
tree minimizes the upper bound; it is certified unique only where
its upper plus 1e-6 is strictly below every competing lower. Gain
intervals use opposing endpoints, clipped below at zero. A material
gain is certified when lower > 1e-6; ruled out when upper <= 1e-6;
otherwise unresolved. Numerical bound closure alone does not imply
a nonzero gain.

Compute all 13 declared costs from zero to .032. Also compute entire
lower and upper menu-value frontiers on [0,.05]. A max over leaves
is a max over affine lines with slopes 0,1,2. Min over finite trees
therefore changes active lines only at intersections of such lines.
The implementation evaluates all breakpoints and coalesces adjacent
segments on the same active lines; continuous bounds are independent
of the grid. The separate reference checks all line intersections,
segment endpoints and midpoints. Active lines/trees need not be unique
at a breakpoint. This is the exact frontier of the numerical bounds,
not necessarily exact frontier of true full-support regret.

To find the material first-question cutoff, ask whether any non-STOP
tree has W_tau(c) < R(P)-epsilon. Each leaf gives
c < (R(P)-epsilon-R(P_l))/d_l. Take the positive part of the minimum
over leaves, then maximum across trees. For additional questions,
compare each depth-two tree with both the root and best one-question
tree. Let R1 = min over one-question trees of their worst leaf regret
at zero cost. For a depth-one leaf require R(P_l) < R1-epsilon;
for depth-two leaves require c < R1-epsilon-R(P_l). Combine with
the stop constraints. These formulas yield a single cutoff for each
comparison, with lower from pessimistic candidate and optimistic
comparator endpoints and upper from the reverse. If c is strictly
below the lower cutoff (positive), a material gain is guaranteed;
if c >= upper cutoff a material gain is ruled out. A cutoff of zero
means there is no positive interval certified/possible respectively.
Adaptation versus the static menu need not have monotone gain;
use the explicit continuous bounds.

## 5. Limits

Fixed truthful strategy set, risk cap, support, objective scale and
question menu; no inference about the real labour market, preferences,
decision-makers' actual elicitation costs or résumé fabrication.
No assumption of a distribution over contexts or answers. Counts
are design-cell counts; do not treat them as prevalence or statistical
significance. No generalized optimal questionnaire, heterogeneous or
state-dependent costs, noisy answers or endogenous market feedback.
No new full-support replays; some new anchor/posterior intervals are
wider than M30. The cost trade-off is an illustrative decision theory
result, not a monetary willingness-to-pay estimate.
