# II-M32 — Robust preference elicitation under heterogeneous costs and imperfect answers

## 1. Inherited model and preference sets

Freeze M31's 36 career contexts, six horizon/tail/duration panels,
truthful public-history strategies, nominal or eight-regime joint
support, 307,188 declared worlds per regime and full-support
ever-distress cap 0.10. M32 does not alter career-world transitions,
cash, feasible career policies, objective scale or benchmark anchors.
A mixed career policy is a lottery over complete deterministic
public-history rules, drawn before the stochastic career history,
after the preference interview.

For full-support feasible pi, g(pi)=(E,J,C,T,U) comprises separate
worst-world minima (terminal employment, ever hired, fraction of
career employment periods, earlier first hire score and discounted
utility). D is a worst-world maximum (ever distress). Other maxima
remain diagnostics. For nonnegative a summing to one, define

    V(a) = max_{pi full-feasible} a·g(pi)
    R(S) = min_{pi full-feasible} max_{a in S} [V(a)-a·g(pi)].

P1 fixes career total a_E+a_J+a_C+a_T=6/7; P2 allows it in [6/7,1].
The remainder is utility weight. The benchmark V is unchanged
irrespective of answers, questions and cost. It is convex (a
supremum of linear functions). Consequently regret with a fixed
career policy is convex in a; its maximum over a finite union of
compact polytopes is the maximum over their combined vertices.
Convexifying a union does not change this maximum: the union is
contained in its convex hull and convexity bounds every convex
combination by the greatest constituent regret. This holds for
each policy, hence also for the minimax regret R.

## 2. Questions and uncertainty about answers

Keep M30/M31's questions and deterministic trees:

- q01: a_E >= a_J (terminal employment vs ever hired);
- q02: a_C >= a_T (career occupancy vs earlier entry);
- q03: career total >= 13/14 (P2 only).

Y and N mean the closed >= and <= restrictions; at equality both
are consistent. A tie is not an error. Ask no more than two distinct
questions along a realized path. The second question can depend on
the reported first answer or be omitted. P1 has nine and P2 has 28
trees, including root STOP. No randomization of questionnaire,
repeated questions, answer probabilities or distribution over
preferences is imposed.

An error is a reported answer inconsistent with a fixed true a.
The adversary can spend up to e errors along the actually realized
transcript, possibly choosing responses in light of a and the tree.
The budgets are E0 (e=0), E1 (e=1), and E2 (e=2). E2 permits every
transcript. This is a **pathwise worst-case allowance, not a probability
of error**. E1 allows even one strategically placed error. These
are deliberate robustness regimes, not empirical descriptions of
how often or why someone answers inconsistently.

For observed leaf l with d_l queried questions, let H_i(a) be the
event that its i-th reported answer is consistent. Define

    P_l^e = { a in P: sum_i 1[not H_i(a)] <= e }.

Each a within this set can produce that leaf, and vice versa,
including when the second question is selected using a wrong first
answer. A path is not a counterfactual truthful path: its question
sequence uses the actual reports. When d_l<=e the entire original
preference set is compatible. With 2 questions and e=1,

    P_l^1 = (P intersect H_1) union (P intersect H_2).

Equivalently it is the union of the three zero-error two-answer
cells at Hamming distance at most one from the report. At ties
these cells overlap, which is intended. All leaves remain feasible.

The two-answer E1 union requires no new preference vertices:
enumerate the combined vertices of the three inherited M31 cells,
then deduplicate. The independent geometry also derives the
single-answer halfspace union and checks their vertices. Four
P1 and four P2 q01/q02 reports contain every original root vertex,
so their convex hull is the original preference polytope; their
regret is exactly the M28/M31 root regret for every feasible policy.
Each of the eight P2 reports involving q03 contains seven of the
eight root vertices (and seven intermediate vertices). Exactly
one original extreme point is excluded. These eight distinct
unions per context are newly priced, using their 14-vertex sets;
redundant vertex rows are harmless.

## 3. Global lower and feasible upper bounds

Root-equivalent unions inherit root lower and upper without a new
solve. For a priced union, reuse the exact M31 frozen 18 anchor
intervals and master-world membership. No new full-world separation.
Let B_L and B_U be benchmark lower and upper at each inherited
vertex. Solve the M30/M31 restricted-master hypograph relaxation:
for each master world w and rule j, x>=0 with sum_j x_j=1,
h_k>=0, s=(0,0,0,0,-20), and t=5-r>=0, impose

    sum_j x_j D_j(w) <= .10
    h_k - sum_j x_j f_k(j,w) <= -s_k
    t - sum_k a_k h_k <= 5-B_L(a)+a·s  for each union vertex a.

Price the global dual across every legal deterministic public-history
rule, with the inherited price safety margin and at most 60 pricing
iterations. Moving from full worlds to master worlds and using lower
anchors relaxes the problem, so max(0,5-U_t) is a regret lower bound.
Each of the three constituent zero-error cells is a subset of the
union; therefore its certified lower is also a lower bound. Take
the maximum of all four lower bounds.

For upper bounds, reuse the M30 full-certified candidate bank (847
candidates across contexts, 845 feasible). Mixtures of these
candidates preserve full-world feasibility because the maximum
distress is convex. Their guaranteed coordinate minima mix
conservatively by concavity of minima of linear world-specific
metrics. For nonnegative lambda summing to one,

    g(sum_k lambda_k pi_k) >= sum_k lambda_k G_k
    D(sum_k lambda_k pi_k) <= sum_k lambda_k D_k <= .10

where G_k are inherited conservative full-world extrema. Optimize
max_a [B_U(a)-a·sum_k lambda_k G_k] in direct regret coordinates
using the checked finite-hull LP from M31. This is a feasible upper
witness on the union, even if the full optimum is unknown. If the
finite hull encounters a diagnosed numerical failure the inherited
pair-witness fallback is available (none needed in this experiment).
Since the union is inside the root set, ignoring all answers and
using the inherited root witness is another upper. Select the lower
of these two uppers; witness_support identifies the selected mixture.
For root-equivalent unions no hull solve is needed.

Numerical closure means width <= 2e-7; global pricing closure refers
to the master LP rather than the full interval. Inherited full-world
extrema are not independently replayed across every full world in
M32; check their master correspondence and use M30's qualified
full-support bounds. All new priced and root-equivalent unions are
independently checked. E0 leaves reuse M31; E1 one-answer leaves and
all E2 leaves inherit root intervals. All terminal policies remain
subject to the original distress cap.

## 4. Heterogeneous cost and robust menu optimization

Use the M31 uniform cost grid c in [0,.032] plus six profiles
permuting (0.5,1,1.5) on (q01,q02,q03). The seventh profile uses
(1,1,1). The three-question mean multiplier is 1. In P1 q03 is
unavailable, so the two usable costs need not have mean c. No
question is added or removed by a cost profile. Costs c*m_q are
nonnegative normalized preference regret penalties, not money or
career-state cash. At leaf l, let s_l=sum of the multipliers of
questions actually asked, including any question answered incorrectly.

    W_tau^e(c) = max_{l in tau} [R(P_l^e)+c*s_l]
    A_m^e(c) = min_{tau in menu m} W_tau^e(c).

The equality W uses independent full-feasible career-policy choice
at each terminal report, exactly as in M31. No world history has
yet occurred when the interview finishes. Distress is constrained
on each terminal policy, not averaged across reports. Error budget
and the worst preference are chosen jointly, not independently
at each question; posterior compatibility encodes that coupling.

Use the same nested menus as M31: STOP/ONE, STATIC_UP_TO_TWO
(includes fixed pairs), ADAPTIVE_UP_TO_TWO (includes trees with
answer-dependent stopping or different second questions).
For each tree, replace leaf regrets with lower/upper endpoints
separately, maximize, then minimize over menus. Menu upper
minimizer need not be uniquely optimal; certify uniqueness only
if its upper plus 1e-6 is strictly below every competing lower.
One-question cost is paid once, fixed pair twice at their respective
prices, adaptive path cost depends on the realized second question.
Adding cost after maximizing regret or charging the most expensive
path to every outcome is not correct.

Gain intervals are the comparator lower minus adaptive upper,
and comparator upper minus adaptive lower, clipped at zero
by menu inclusion. The three comparators are STOP, up to one,
and static up to two, respectively. A material improvement
is > 1e-6. A lower above this margin certifies gain; an upper
at most the margin rules it out; otherwise unresolved. Increases
in the error allowance cannot decrease true optimized regret,
because every compatible preference set is nested. Thus the
ambiguity passage E0 to E1, or E1 to E2, has a nonnegative penalty,
bounded using opposing menu endpoints.

## 5. Continuous material-improvement regions

Unlike the uniform M31 model, a candidate with two relatively
inexpensive questions can compete with one expensive question;
an incremental gain need not be monotone along a cost ray.
The model reports the entire certified/possible strict-gain set
on c in [0,.05] for each predetermined profile, not merely a grid.

Each comparator tree in the three comparisons is STOP, ONE, or
FIXED_TWO. Every comparator has the same cost on all its leaves,
so its bound is affine: b_j+c*s_j, where b_j is the appropriate
zero-cost max over comparator leaves. For candidate tree tau
to improve on the best comparator by more than epsilon=1e-6,
it must beat *every* comparator and every candidate leaf must
satisfy

    (s_l - s_j)*c < b_j - r_l - epsilon.

For certified regions use leaf upper r_l and comparator lower b_j;
for possible regions use leaf lower and comparator upper.
Intersect all these strict half-line inequalities and [0,.05].
Equal slopes require a strictly positive right side; negative
slopes induce lower cutoffs; positive slopes induce upper cutoffs.
Each candidate produces one possibly empty interval. Since the
menu can select any candidate, union the intervals over candidate
trees. The union of CERTIFIED rows is guaranteed material gain;
outside the union of POSSIBLE rows it is ruled out; their
difference is unresolved. POSSIBLE means not ruled out by the reported
bounds; it is not a claim that a compatible parameterization attains
the gain. The endpoints at 0 and .05 are included
only if the strict inequality still holds there. Floating-point
comparison tolerances are limited to numerical checking; the
material margin remains fixed. For STOP/ONE and second/adaptive
comparisons, exclude candidates in the comparator menu because
an already-admitted tree cannot improve that menu.

The reference uses all affine crossings, interior test points and
endpoint checks rather than the production half-line intersection
algorithm. Grid classifications must also agree exactly with
interval membership. M31's entire perfect-answer uniform grid
must reproduce, not just an aggregate summary. The E2 control
must afford no material gain: all posterior sets equal P and
STOP costs zero.

## 6. Scope and residuals

The model is robust to a **possible** inconsistency, not to an
estimated error rate. A rare stochastic mistake is not equivalent
to giving an adversary one unqualified error. No error distribution,
misreport mechanism, bounded magnitude of preference perturbation
or repeated error-correction interview is modeled. The underlying
career model, candidate bank, menus and preference sets are
constructed and uncalibrated. Results cannot establish actual
labour-market outcomes, optimal behavior for a particular person,
prevalence or gains from misrepresentation. Counts across costs,
profiles and contexts are design counts, not independent samples
or probability estimates.
