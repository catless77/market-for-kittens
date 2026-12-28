# II-M30 — Preference elicitation and the value of information

## Estimand and inherited world model

Fix the M27/M28 public-history tree, six horizon/tail/duration panels,
36 contexts, nominal or eight-regime joint support, 307,188 declared
fixed worlds per regime, and the full-support ever-distress cap 0.10.
No new empirical evidence, market, strategy, or behavioral transition
is introduced. No fabricated credentials are admissible. A mixed policy
draws a complete deterministic public-history rule once, before the
stochastic career history unfolds. The answer to a preference question
is received before choosing that rule mixture.

Write g(pi)=(E,J,C,T,U) for the separate worst-world minima of terminal
employment, ever hired, fraction of career periods, earlier first hire
score, and discounted model utility. The worst world may differ across
coordinates. The risk constraint uses the maximum of D (ever distress).
X,R,L remain diagnostic maxima. Nonnegative preference a sums to 1:
P1 has total career weight 6/7 and P2 has total career weight in [6/7,1],
with the remaining weight on utility. These are normative sets, not
estimated preferences.

    V(a) = max_{pi feasible mixed} a·g(pi)
    S(pi,P) = max_{a in P} [V(a)-a·g(pi)]
    R(P) = min_{pi feasible mixed} S(pi,P).

M28 provides the root [L,U] for R(P). V is convex as the pointwise
maximum of linear functions of a; thus the maximum sacrifice on any
compact convex polytope occurs at a vertex. There is no need to sample
preference points. Importantly, V stays the same mixed full-support
benchmark after the answer, even for the finite pure comparator.

## One exact binary preference question

For P1 and P2 consider q01: a_E >= a_J and q02: a_C >= a_T.
For P2 only consider q03: total career weight >= 13/14. For each q
define the Y and N cells by the closed >= and <= halfspaces respectively.
At equality either announcement is consistent. For a strict negative
answer, taking its closed hull yields the same worst-case supremum
by continuity; there is no need for a tie probability.

At fixed career weight the original simplex vertices are the four
career-coordinate axes. q01 replaces the excluded axis vertex by
the E/J edge midpoint and retains unaffected vertices; q02 analogously
uses C/T. For P2 both career-scale endpoint simplexes are sliced for
q01/q02. q03 slices the four vertical edges at career weight 13/14.
This yields eight additional vertices m01–m08; 4 P1 cells and 6
P2 cells per context (360 posterior problems). Both answers remain
possible under the set, not probabilistic events. Queries are
predeclared hypotheses, not optimized over all possible questions.

For question q the guarantee is

    W(q,P)=max(R(P intersect Y),R(P intersect N))
    I(q,P)=R(P)-W(q,P) >= 0.

The inequality follows by ignoring the answer and using the root policy.
Perfect knowledge would permit V(a) and give zero sacrifice, so R(P)
is the maximum possible value on this score scale. Neither I nor R
is a percentage-point employment gain, money, or expected utility of
information under a preference distribution. No preference prevalence,
answer noise, question cost, privacy cost, strategic answer,
multi-question adaptivity, or market feedback is assumed. A guaranteed
gain can be compared only with cost measured on this same score scale.

## Certificates

The original eight anchors per context inherit exact certified M27
intervals. Each new anchor a has an upper bound from unrestricted
global dual pricing on the exact frozen M28/M29 master-world union,
using a single row with reference zero (payoff t=5+a·g). Another upper
bound is the mean of the two inherited parent upper bounds by convexity.
Take the minimum. The lower bound is the best full-support feasible
candidate score among prior and anchor-stage candidates. All eight
new intervals are frozen before solving posterior problems.

For any cell use its vertex lower anchors B_L and the same master
worlds to form M28's relaxed LP. With q_k>=0,
s=(0,0,0,0,-20), mixture x_j>=0 summing to one, and t=5-r>=0:

    sum_j x_j D_j(w) <= 0.10                for each master world w
    q_k - sum_j x_j f_k(j,w) <= -s_k         for k,w
    t - sum_k a_k q_k <= 5-B_L(a)+a·s        for each cell vertex a.

A checked row-generated optimum and globally priced dual (all legal
public-history rules, empty mask) certify a payoff upper bound U_t;
max(0,5-U_t) is a global mixed-policy regret lower bound. It is valid
even upon bounded price termination because the sum-of-mixtures dual
multiplier is replaced by the global pricing value plus safety margin.
Moving from full worlds to master worlds, and replacing true anchors
with lower anchors, is a relaxation. The shift and offset cannot exclude
a policy: inherited path utility is at least -20 and all V upper bounds
plus 20/7 are below 5 (checked).

Upper regret comes from full-world feasible mixture candidates using
B_U, or the pre-existing M28 root witness and root upper bound if
tighter (ignore answer). Candidate identity is exact reachable-rule
identity plus mixture probabilities, not approximate payoff equality.
Every source binding is retained. The candidate bank starts from M27
and M28 full mixture witnesses and M29's full-feasible pure replays.
Each of 288 anchor and 360 posterior solves uses at most 60 pricing
iterations and at most one new full replay. Reuse an identical known
mixture rather than replay it. Final posterior upper bounds use all
prior, anchor and posterior candidates in that context. This is a
bounded inner/outer computation; no new world admission or proof of
global point closure is presumed. Closed numeric means gap <= 2e-7.
Material differences use 1e-6. All new full replays enumerate the full
fixed support, per-regime extrema and mass checks. Independent reference
replay and normalized-belief global pricing check the certificates.

## Interval arithmetic

If root R in [L,U], the two answer-specific regrets in [l_y,u_y] and
[l_n,u_n], set l=max(l_y,l_n), u=max(u_y,u_n) <= U. Then

    W in [l,u]
    I in [max(0,L-u), max(0,U-l)].

For positive L, fraction of perfect-information value recovered lies
in [max(0,L-u)/U, min(1,max(0,U-l)/L)]. Across a menu, best-question W
is bounded by [min_q l_q,min_q u_q]. Select the lowest upper bound;
other questions remain eligible when their lower bound is at most that
upper bound plus 1e-6. Unique ranking requires the selected upper
bound plus 1e-6 below every other lower bound. Positive material value
requires lower gain above 1e-6. A zero lower bound alone is inconclusive.

A separate **finite deterministic comparator** minimizes lower and
upper anchor regret over only the M29's full-feasible evaluated pure
candidate set (not M29's global deterministic branch tree, and not
its narrower per-query constituent comparator). It can also ignore
the answer. It is an exact finite-set interval, not a bound below
the global deterministic optimum; no new M29 branch or 37 bounded
results are resolved here. Mixed and finite pure results must not
be conflated. No global deterministic value-of-information assertion
is made.

## Research interpretation

The guaranteed value of a question depends on which preferences
bind the robust objective. A question may have a useful particular
answer while its worst answer retains all the original difficulty.
Zero worst-answer value does not imply preferences are irrelevant,
nor that a question has no expected value under some distribution.
Market state information, changes to risk tolerance, search cost,
and real applicant data are distinct empirical questions.
