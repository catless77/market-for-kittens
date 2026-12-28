# The Market for Kittens II — II-M23
## Joint transition uncertainty and strategy dominance

Version 0.23.0-research · 2026-12-28 · Kedi Nekovič (project attribution)

### 1. Question and limits

M22 changed known structural coordinates and conditional vacancy-path
sets, leaving the underlying transition law fixed within each inherited
world. M23 instead asks what happens when the tagged truthful newcomer
does not know whether hiring, retention and training transitions are
simultaneously worse than assumed. It distinguishes a policy optimised
under known transition stress, a policy optimised under hidden joint
stress, and a policy transferred without reoptimisation.

The exact scope is J3 (low_heavy_J3_B26), cash 2 and 6, four periods,
the full five-path support, the original M17 background adjustment
relations, and the M22 baseline personal coordinates (per-period outside
reward .18, training cost two cash tokens, bridge net +1 cash token and
reward .12). Probability of ever entering model distress is capped at .10.
There is no regret ceiling: the altered known-world oracle has not been
recomputed. All focal actions remain truthful. Nothing here determines
the prevalence or returns of real résumé fabrication.

### 2. Finite, persistent shock construction

Let z=(s,r,t) be three dimensionless multipliers. The eight combinations
are the Cartesian product

    s in {1, .65}, r in {1, .80}, t in {1, .60}.

Identifiers rABC label the three binary adverse indicators in this order;
r000 is nominal, r111 is the all-adverse corner. For every original
conditional application triple (hire h, flag f, reject q), every skill,
action, period and underlying fixed world, and original retention
probability rho and training success alpha,

    h_z = s h
    f_z = f
    q_z = q + (1-s)h
    rho_z = r rho
    alpha_z = t alpha.

These are selected stress multipliers, not estimated magnitudes or
confidence limits. The screening shock means an additional conditional
conversion barrier for the tagged applicant; the lost hire mass flows
to ordinary rejection, not flags. It is not a new screening technology
or a re-equilibrated firm model. The inherited pass-scale heterogeneity
and other original uncertainty remain. Actual hire, flag and reject
probabilities remain positive in this fixed J3 domain; training and
retention remain strictly between zero and one. Focal rewards, resource
costs, outside opportunities, recovery, rival behaviour and vacancy paths
are unchanged. After the shock transformation no new feedback or vacancy
constraint is assumed. The construction is valid as a tagged-agent
sensitivity experiment, not a population-wide market intervention.

The shock is fixed once, jointly with the latent background world and
future path; the candidate does not see its label. Observed outcomes
(training success/failure, application outcome, retention or separation,
and resource changes) enter the actual history. The optimiser may use
these observations but cannot condition actions on z itself. Ex-ante
lottery over deterministic history rules is allowed, as in M22.

Three supports are evaluated separately for each cash level:

- nominal: only r000 (latent original market remains unknown);
- corner: only r111 (latent original market remains unknown);
- joint: all eight regimes, hidden, without probability weights.

No rectangular replacement or independently changing stress per period
is allowed. No assertion is made for multipliers between the eight
design points or for other shocks. The set is not a prior distribution,
and the corner need not be worst for an arbitrary policy or metric.

### 3. Exact world set and objective

Each regime contains 1,080 non-closure finite protocol worlds and 306,108
valid closure trajectories (307,188 total, 360 groups). The 522 inherited
closure panel rows are members of the full closure set, not added
duplicates. Closure trajectories are constructed by iterating the
original reachable-state relation from the permitted predecessor at each
of four layers. The independent reference uses relational joins and
verifies prefix multiplicities. Every joint case therefore contains
2,457,504 fixed worlds. Context-specific data are not interpreted as
independent real-world observations.

For a policy lottery pi let E_v be probability of terminal career
employment, D_v probability of ever entering model distress, and U_v
expected discounted model utility in fixed world v. For a support V:

    E_V(pi) = min over v of E_v(pi)
    D_V(pi) = max over v of D_v(pi)
    U_V(pi) = min over v of U_v(pi)

For finite employment preference lambda, maximize

    H_V(lambda) = max_{pi: D_V(pi)<=.10} [U_V(pi) + lambda E_V(pi)].

At lambda=Inf maximize E_V alone, still subject to the distress cap.
For numerical optimisation use the normalized score
w E_V + (1-w) U_V, with w=lambda/(1+lambda), w=1 at Inf.
Minima may occur at different worlds. This is not
min_v [w E_v+(1-w)U_v], which is reported separately for transfers.
The cap concerns model distress, not probability of unemployment or
real-life hardship. Utility is in constructed units, not wages.

Prespecified anchors are lambda={3,6,Inf}, for six contexts (18 queries).
The same nominal anchors are solved anew and matched against M22
s007/s009, independently of the earlier large master. Previous
M19–M22 outputs are frozen; the tighter M22 comparable nominal preference
thresholds remain the authoritative earlier bounds.

### 4. Sparse fixed-world separation and certificate

The master starts with two genuine flat/frozen worlds per included
regime. All conditional event probabilities used here are strictly
positive whenever the action admits that event. Thus even a two-row
master has the full public history tree, and pricing considers every
truthful feasible history rule, not just rules imported from M22.
Mixed-stress retention is a world-specific vector in graph23. Baseline
graph construction, state transitions and payoff equations are unchanged.
The core test compares nominal graph likelihoods bit-for-bit with
graph16 and checks mixed-world retention at the same observed history.

The M20 sparse support master provides an upper certificate from dual
multipliers and global history-tree pricing over the current subset.
For each candidate lottery the full exact separator computes E,D,U across
every fixed world in every regime of the specified support. A complete
history's probability is a product of application-event probabilities
and other transition probabilities. Production uses the inherited
application-event polynomial with exact non-application coefficients,
then evaluates it in bounded blocks against the full fixed-world
bank. No interval pruning is needed for this J3 scope; each candidate
receives full replay. Eval23 rejects missing history completion and
checks mass normalization. Any material active violation admits a
genuine extremizing world (maximum violation per metric) into the master.
Repeated worlds are not added. The exact full-world candidate objective
is a feasible lower certificate only if D<=.10+1e-8. The upper is the
best certified restricted-master upper, the lower is the best feasible
witness; their difference must be <=2e-7 to close numerically. A 30-round
limit retains an explicit bounded status instead of claiming closure.
No oracle values are required; zero is merely the inactive compatibility
argument to the inherited master.

The independent implementation re-expands the background relation,
constructs a normalized history tree from raw transformed kernels,
advances forward masses over all fixed worlds, checks separator extrema
and the actual extremizer membership, and recomputes global pricing
from the declared dual (no M23 production sources imported). This is
numerical qualification at stated tolerances, not exact rational proof.

### 5. Policy transfer and dominance

For each cash/preference combination, three *witness policies* (nominal,
corner, joint) are transferred unchanged to every regime. They are
history rules plus their original lottery weights. No reoptimisation,
shock label or source-world information is supplied to the policy.
Regime-specific guarantees are computed by exact replay. Their union
guarantee uses min E, max D and min U across all eight regimes; it is not
the average of regime results or optimum values. A policy violating .10
anywhere is infeasible on the union even if its score looks good.
For a feasible transfer, subtract its normalized guarantee from the
joint optimum interval to bound its opportunity shortfall. Infeasible
transfers have no such shortfall reported.

Paired comparisons align identical fixed underlying world and shock.
For A versus B define signed improvements

    Delta_E(v)=E_v(A)-E_v(B),
    Delta_D(v)=D_v(B)-D_v(A),
    Delta_U(v)=U_v(A)-U_v(B),
    Delta_W(v)=w Delta_E(v)+(1-w)Delta_U(v).

The exact range of each difference is computed over each regime and
then over the joint union. At tolerance 1e-9, witness A pointwise Pareto
dominates witness B if all three differences are weakly nonnegative in
every world and at least one is strictly positive in some world
(and conversely for B). Equivalence is equality of these metrics to
tolerance, not equality of policy code or uniqueness. A weighted rank
reversal means both positive and negative Delta_W occur in the union.
A larger minimax value is not a pointwise dominance claim. The
comparisons cover the nominated witnesses, not every possible
deterministic policy or strategy class.

Because V_corner and V_nominal are subsets of V_joint,

    H_joint <= min(H_corner,H_nominal).

The computed conditional-to-joint optimum gap is a change in robust
value under support expansion, not an expected value of perfect
information: no probabilities over shocks and no shock-revealed
oracle over all eight regimes are specified. The all-adverse point's
conditional optimum is a valid upper bound on the joint optimum.
It happens to be tight at the six anchors in the design.

### 6. Material continuation frontier

Immediate stop has E=D=0, utility S=.525793125, independently
of every transition stress. Continuing includes bridge work,
not necessarily immediate application. Let delta=.001 in model
utility units. The material preference threshold is

    lambda* = inf { lambda>=0 : H_V(lambda)-S > delta }.

Like M22, H_V is a supremum of affine feasible guarantee lines with
slope E in [0,Emax]. It is convex, nondecreasing and Emax-Lipschitz.
For a finite query i with upper advantage A_i^U<=delta, certify a
lower threshold bound lambda_i+(delta-A_i^U)/Emax_upper (also >=0).
Any feasible witnessed policy with positive employment guarantee E
gives an upper bound (delta+S-U)/E, or 0 if its utility already exceeds
S+delta. This is an infimum bracket, not a unique action switch.
M23 uses just three anchors for changed supports and leaves the
resulting wider brackets explicit. No full continuous frontier,
continuous shock-box bound or new regret estimate is claimed.
