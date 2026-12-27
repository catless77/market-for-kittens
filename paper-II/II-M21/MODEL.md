# The Market for Kittens II — II-M21
## Scalable multi-objective optimization over large uncertainty sets

Version 0.21.0-research · 2026-12-28 · Kedi Nekovič (project attribution)

### 1. Scope

M21 extends M20's cap-conditional support frontiers to the J2
(high_heavy_J2_B26) contexts k002 and k008, with initial cash 2
and 6. Per context, solve three slices: zero model distress;
distress at most 0.10; and distress at most 0.10 plus a positive
regret limit of the M19 upper minimax-regret value + 0.025.
For J2 that last limit is 0.025000001, a constructed illustrative
limit rather than measured preference. All stage-game parameters,
truthful focal admissible policies, dynamics, fixed-world uncertainty,
information and ex-ante lottery semantics are unchanged.

Each J2 context includes 720 finite adjustment worlds and
17,881,830 closure endpoint trajectories in 240 labelled base/path
groups, of which 366 are represented in the initial restricted
master (1,086 total worlds). Twelve early-path groups alone contain
1,442,897 trajectories apiece. All labels, reachable cyclic sinks,
nonactivated stages and allowed transitions remain in scope.
The M19 30 one-objective cells are inherited; no omitted world is
reclassified as impossible because its group is pruned.

In addition, M21 revisits only three J3 slices from M20 (the ones
with wider employment-floor residuals): cash2 d00, cash2 d10_r025
and cash6 d10_r025. Exact M20 full-world separation is reused at a
tighter continuous support resolution 1e-5, with a 24-query limit.
Original floor targets are preserved exactly. This is separate
from the J2 scalability proof.

### 2. Robust objectives and the J2 oracle identity

For fixed world v and feasible ex-ante policy lottery pi, write

    E(pi) = min_v E_v(pi)
    D(pi) = max_v D_v(pi)
    U(pi) = min_v U_v(pi)
    R(pi) = max_v (O_v - U_v(pi)).

Here O_v is the utility of a hypothetical oracle which knows the
entire fixed world at entry. The focal decision-maker does not.
Let S be the utility of always stopping at entry, 0.525793125.
M19's optimistic whole-kernel rectangular relaxation upper-bounds
O_v by S for all J2 groups, and stopping is feasible in each world.
M21 rebuilds and checks this stop sandwich for both contexts, with
exact DP on the initial finite/panel worlds. Thus, to numerical
tolerance, O_v = S throughout J2 and

    R(pi) = S - U(pi).

A J2 regret cap is equivalently a lower guarantee on utility.
It is not a bound on risk of detection, probability of unemployment
or financial loss. Unlike J3, the known-world oracle has no advantage
over immediate stop in any J2 world.

The scalarized problem remains M20's

    h(w;d,r) = max_{pi: D(pi)<=d, R(pi)<=r}
                    [w E(pi) + (1-w) U(pi)], 0 <= w <= 1.

Distinct worst worlds may determine E and U. The restricted-world
master with global public-history DP column pricing gives a
certified upper support bound (see baseline/m20/MODEL.md).
Correct regret orientation is enforced through each world utility
row; the exact J2 identity avoids enumerating oracle values.

### 3. Certificate-based group interval separator

A feasible deterministic rule is completed on the outer union of
public histories by the inherited fixed truthful fallback where
previously unreachable histories need a decision. For an ex-ante
lottery, terminal path probabilities can be factorized into
non-application factors and one contemporaneous application-event
probability per period. Let p index a pattern of four application
event labels, with zero meaning no corresponding application
factor. For a labelled base/path group g and any valid endpoint
sequence s=(s1,s2,s3,s4), set

    x_p(s) = product_{t with p_t nonzero} H_{g,t}[s_t,p_t].

The H rows are normalized full application kernels (twelve
skill/action/event columns). The policy-specific aggregate
polynomial coefficients are mass m_p, employment e_p, distress
d_p and discounted utility u_p. They contain the lottery masses
and all non-application path probabilities. M18's exact polynomial
replay constructs them. Because every complete path has a valid
normalized transition law and the lottery sums to one,

    sum_p m_p x_p(s) = 1,
    E_v = sum_p e_p x_p(s),
    D_v = sum_p d_p x_p(s),
    U_v = S + sum_p (u_p - S m_p) x_p(s).

The centered utility coefficients reduce cancellation without any
change to the utility objective. e_p,d_p are nonnegative,
whereas centered utility coefficients may have either sign.

For every group, period and event label, take the marginal
minimum and maximum on that period's entire reachable support.
Products of these limits bound x_p(s) by l_p,h_p for every
**valid fixed trajectory**. Nonnegative employment and distress
coefficients permit

    L_E = sum_p e_p l_p,
    H_D = sum_p d_p h_p,
    L_U = S + sum_p min((u_p-S m_p) l_p, (u_p-S m_p) h_p).

These are interval relaxations, not a new stochastic world or
a rectangular adversary chosen adaptively by an employer.
The coordinate endpoints of the relaxation need not be jointly
attainable; only the indicated inequalities are used.

Begin with E,D,U extrema actually attained on restricted master
rows. A group can be covered without materializing its paths if
L_E is not below the current attained E minimum by more than
1e-10, H_D is not above attained D maximum by more than 1e-10,
and L_U is not below attained U minimum by more than 1e-10.
This tolerance does not justify replacing the certified bound
by the attained point: production aggregates the conservative
group bounds as well as the actual incumbent, clipping only
probability bounds to [0,1]. It checks the resulting separation
bracket is no wider than 1.1e-10. R is bounded above by S-L_U.

If a group cannot be pruned, the program constructs every valid
path through the group's layered transition relation and replays
the exact polynomial in blocks of at most 20,000 trajectories
(the index array is built per group). Bounds become the actual
extrema. Their witnesses are real fixed trajectories, which can
be admitted to the master if they violate an active row by more
than 1e-8 and the weighted score gap has not closed. No artificial
coordinatewise adverse kernel becomes an admitted world.

The layered prefix counts and successor multiplicities are
verified even in pruned groups. Thus coverage is over the full
joint support, not a sample or a deletion of extreme cases.
Independent reference verification uses relational joins to count
all trajectories and audit panel membership, direct public-history
forward replay and independent coefficient generation on normalized
trees, the raw marginal rows, and global dual pricing. It checks
the actual recorded attaining world, allowing tied extrema.
When requested, exact fallback uses group-specific relational
joins and direct forward replay. The real J2 runs did not need
fallback or row admission; a constructed two-path executable test
forces fallback and obtains the actual omitted adverse path.

### 4. Preference and floor certificates

Adaptive preference refinement follows M20. For adjacent weights
a,b, the chord joining certified support upper values upper-bounds
the convex support function h. The maximum of two feasible witness
lines lower-bounds it. Refine the largest interval gap, up to 16
evaluated weights per J2 slice, terminating at 2e-4 uniform
normalized score error. Each individual master query must close
at 2e-7 or report a bounded round-limit result; absence of a full
feasible lower witness fails closed. M21 maintains the same
distress/constraint tolerance as M20.

Floor results maximize U subject to E >= f and cap constraints.
The M20 two-witness mixture lower bound and supporting upper
certificate are used unchanged. For the three M20 residual rows,
new bounds are calculated at the exact original stored floor
and intersected with the inherited certificate; no movement
of a relative floor can spuriously close the residual.
The distinct J3 refinement output supplies more precise
supporting upper bounds. The combined report preserves
all other M20 floor rows unchanged, includes six new J2 slices
and all 78 new floor targets, and replaces the three original
J3 residual intervals by their certified intersections.

This covers the 14 specified cap-conditional slices:
two J1, six J2, six J3. The cap design is illustrative, not
exhaustive; there is no claim of a complete four-dimensional
Pareto surface. Best-witness regions are supported decision
regions, not proofs of exact unique policy transitions.

### 5. Numerical nature and evidence limitations

Certificates are floating-point numerical bounds with the
declared margins and independent verification, not interval
arithmetic with directed rounding or formal rational proofs.
Stage-game reachable-sink graphs are inherited from frozen M17
inputs, not reconstructed in M21. The oracle identity holds
only for the declared model and does not generalize to all J2-like
labour markets.

No actual labour market probability, welfare weight or benefit
of inaccurate applications is measured. Focal applications are
truthful throughout. The research question is now conditional
multi-objective strategy choice, not a factual recommendation
to enter or leave a real occupation.
