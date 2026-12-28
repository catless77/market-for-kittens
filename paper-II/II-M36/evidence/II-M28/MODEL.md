# II-M28 model specification — global preference-robust career entry

## Scope and inheritance

Same hidden fixed-world public-history model, feasible actions, cash and
transition rules, support, six horizon/tail/duration panels and ever-distress
cap 0.10 as II-M27. There are 30 joint (five cash levels in each panel)
and six nominal (cash 3 only) contexts. Each regime has 307,188 worlds
(1,080 finite and 306,108 enumerated closure scenarios); joint support
has eight regimes, i.e. 2,457,504 fixed worlds. This is exhaustive **over
the declared finite support**, not all possible continuous distributions.
No new behavioural or labour-market parameter is fitted.

A feasible policy is an ex-ante distribution over deterministic, non-fabrication
public-history-contingent policies in the inherited flex menu. The same
policy is used for every hidden world and every preference vector; it
cannot observe either. Write g_E, g_J, g_C, g_T and g_U for the separate
minimum, over model worlds, of the expectation of terminal career
employment, ever hired, fraction of career-occupied periods, normalized
first-hire speed and discounted utility. D is maximum expected
ever-distress probability and must not exceed 0.10. C and T are normalized
to [0,1] and E,J are probabilities; U retains the inherited constructed
utility units. X,R,L remain diagnostic maxima.

Because each minimum can occur in a different world, the weighted sum
of g is not generally the minimum of the *weighted* sum of world
outcomes. The ambiguity set is preference ambiguity over **robust
guarantees**, not a posterior over preferences or worlds. The model
does not permit fabricated credentials or estimate returns to fraud.

## Objective: minimax preference sacrifice

Let a = (a_E,a_J,a_C,a_T,a_U) be nonnegative and sum to 1.
For context c, let F_c denote the complete admissible policy set with
the all-world distress cap. Define

    V_c(a) = max_{pi in F_c} a · g(pi)
    S_c(pi,a) = V_c(a) - a · g(pi)
    R_c(P) = min_{pi in F_c} max_{a in P} S_c(pi,a).

V is an ideal preference-specific benchmark on the *same* constrained,
world-robust feasible set, not a clairvoyant per-world outcome.
S is in normalized weighted-score units, not percentage points of
employment (even when one particular vertex has pure employment weight).
R is nonnegative. It is the price of committing to a single policy
without knowing which preference vector will ultimately evaluate it.

Two nested preference polytopes are predeclared:

* p01: career weights sum to 6/7; a_U = 1/7. Each allocation of the
  career weight across E,J,C,T is admissible. Vertices are o01–o04 of M27.
* p02: career weights sum to any value from 6/7 to 1, with a_U the
  complement. Career/utility exchange ratios lambda range from 6 to
  infinity, including the pure-career boundary. Vertices are o01–o08.

For fixed pi, V(a) is the supremum of linear functions of a and hence
convex; S(pi,a) is convex as well. If a = sum_j theta_j a_j with theta
in the simplex, S(pi,a) <= sum_j theta_j S(pi,a_j) <= max_j S(pi,a_j).
All vertices belong to P, so the maximum equals that vertex maximum.
This is an exact continuum reduction, not a grid approximation. It
also explains why the balanced M27 objective is not an additional
necessary worst-case vertex. The optimal value for p02 cannot be below
that for p01, since p01 is a subset. None of these facts implies that
the optimizing policy is the same. Neither set contains lambda<6;
neither establishes that these weights or utility units describe people.

## LP and certificates

M27's certified lower/upper intervals B_L(a), B_U(a) for the vertices
are frozen with SHA-256 lineage. Do not equate either endpoint to V.
Let x be mixture weights over deterministic policy columns, with
sum x=1 and x>=0. Let q_k>=0 be a lower bound on g_k(pi)-s_k with
s=(0,0,0,0,-20); the inherited utility lower shift and positivity hold
over the declared model. Write K=5, t=K-r. For the restricted-world
master, maximize t>=0:

    sum_j x_j D_j(w) <= 0.10                for each master world w
    q_k - sum_j x_j f_k(j,w) <= -s_k        for all k and master w
    t - sum_k a_k q_k <= K-B_L(a)+a·s       for each vertex a.

K is a computational offset, not a preference value. A known feasible
stop policy gives regret below K on the declared scale; a bound on
the actual t optimum therefore does not require allowing t<0. The
core tests check this offset and shift in every context using a lower
bound on realized path rewards and the feasible stop policy; reference
master verification also checks every replayed restricted witness
metric against its shift. Nonnegative
metric weights allow the hypograph variables to realize the separate
guarantees. For any feasible original policy the slack representation
with q=g-s and t=K-max_a(B_L-a·g) is feasible whenever t>=0.
The row relaxation admits every all-world feasible policy with nonnegative
t, and lower benchmarks only reduce regret. Hence if U_t is a dual
upper bound on the relaxed global maximum of t, max(0,K-U_t) is a
lower bound on R. For any all-world feasible witness, max(0,max_a(B_U-a·g))
is an upper bound on R. R includes benchmark interval uncertainty.

The restricted LP is solved by row and column generation, starting with
every preference target row, one row from every metric hypograph family,
a cap row and the equality. Starting only at a positive-objective
row would fail to bound t because q enters target rows negatively.
Every omitted violating row is added until the full restricted matrix
satisfies primal and dual residual checks. All metric q dual
constraints must dominate the corresponding weighted preference dual
multipliers and the sum of preference multipliers must be at least one.
The sum-of-mixtures dual multiplier is replaced by a global tree-pricing
bound plus a numerical safety allowance. Independent normalized-history
pricing checks that bound over **all** deterministic admissible policies,
not just previously saved witnesses. Numerical checked-pivot retry is
allowed only after classified inherited dense-simplex errors, with the
same constrained LP and checked primal/dual certificate.

Each context seeds master worlds with its exact M27 master union and
seeds columns with the inherited three price directions plus M27
witness rules. These are accelerators, not policy-space restrictions.
The same graph topology is checked across fixed worlds. The full
forward evaluator replays each priced mixture on every fixed world
and records per-regime extrema for all nine metrics, including D.
If necessary, add the worst missing violator for each cap/guarantee,
in the fixed E,J,C,T,D,U order, and repeat (at most 30 rounds).
Continue until the incumbent upper minus lower <=2e-7; cap
admission uses the inherited 1e-8 tolerance. A bound-only limit is
explicit and never re-labelled closed. Rounding tolerances are
numerical, not statistical confidence levels.

Independent verification uses M27's separately constructed normalized
reference history tree, forward propagation and universal risk proof.
It reconstructs M28 rows, objective, dual target and hypograph
constraints from exact preference vertices; verifies worst-world
extrema with independent full-world replay; reconstructs world admission,
running intervals and witness identities. Frozen M27 benchmark validity
is inherited, not re-qualified from scratch in M28.

## Comparisons

For p01 the finite comparator contains five M27 lambda=6 witnesses,
including the balanced policy; p02 uses all nine M27 witnesses. Given an
interval [l_i,u_i] on each candidate's sacrifice, the minimum among those
candidates is in [min l_i,min u_i]. The improvement of globally
minimized sacrifice over that finite set is in
[max(0,min l_i-R_U),max(0,min u_i-R_L)].
The same formula applies to the single balanced witness. This is a
score-unit reduction in worst-preference sacrifice, not an employment
increase. Comparator pools differ across sets; compare only within
the same preference family. Both M28 witness policies are independently
cross-evaluated in both families using their full-support metric guarantees.
Preference expansion premium R(p02)-R(p01) is bounded by the difference
of the certified intervals and the known nonnegativity property.

No identified realistic preference distribution, individual advice,
social-welfare optimum, market equilibrium with endogenous entry or
screening, or proof about the named platform is supplied.
