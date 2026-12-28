# The Market for Kittens II — II-M24
## Strategy-class dominance and robust action frontiers

Version 0.24.0-research · 2026-12-28 · Kedi Nekovič (project attribution)

### 1. Scope and estimands

M23 compared selected optimal witness policies under hidden transition
uncertainty. A witness can lose in some worlds even if it is minimax
optimal. M24 changes the question: compare the optimum achievable by
every policy in a designated first-action class, with unrestricted
truthful adaptive recourse after that action.

The frame is precisely M23's constructed J3 market
(low_heavy_J3_B26), cash 2 and 6, four periods, all five inherited
vacancy paths and 10% cap on probability of ever entering model
distress. Personal parameters and background feedback are unchanged.
There are two supports: nominal r000 only, and the hidden joint set
of eight persistent stress regimes. The stress factors are the
finite M23 Cartesian design (hire x {1,.65}, retention x {1,.8},
training success x {1,.6}); lost hire probability flows to ordinary
rejection. Each regime has 307,188 fixed worlds (1,080 finite
protocol and 306,108 closure trajectories), joint 2,457,504.
There is no empirical calibration or probability distribution over
worlds, no re-equilibration of the rival market, and no new known-world
regret oracle.

From the initial low-skill, portfolio-not-ready, unemployed state
with no public signal, there are exactly six admissible root actions:

| Class | Forced root action |
|---|---|
| basic | Apply using truthful basic signal |
| train | Undertake skill training |
| build | Build genuine evidence/portfolio |
| bridge | Temporary alternative work, preserving career entry option |
| wait | Wait, consuming one cash token |
| stop | Exit career search to the absorbing outside option |

For each class a lottery can randomize among deterministic history
rules **within that same root class**. All later actions respond to
observed outcomes and remaining resources as in M23. No knowledge
of the latent world or shock label is permitted. Evidence applications
require prior portfolio readiness, so they are not an initial action.
The focal applicant remains truthful; the classes do not include
fabrication. The class design is exhaustive of the initial action
set in this constructed model, not of real career options.

The 24 class/support/liquidity cases use four prespecified preference
anchors lambda = {0,3,6,Inf}, corresponding to normalized weights
w = {0,3/4,6/7,1}. There are 96 designated queries, including
explicitly infeasible and analytically solved cells.

### 2. Feasibility preceding optimisation

A class is not assigned a low objective simply because no policy
in it can satisfy the distress cap. Define

    d_a = min over pi in class a of max_v D_v(pi).

Here D_v is the probability of ever entering model distress
through the terminal state (not simply terminal unemployment).
All application and possible stochastic non-application branches
have positive probability in every fixed J3 world of the tested
support, with deterministic branches otherwise. Thus the public
history tree is universal across the finite support. Its action
availability depends on public histories and state, not the
latent transition probabilities. M24 checks equality of possible
history paths against each regime's outer tree, and consumes the
M23 positive-probability bank.

For any root class, the minimum binary ever-distressed terminal
indicator over its entire class subtree lower-bounds d_a. A
specific feasible history rule whose worst terminal indicator
is d supplies an upper bound d. Production constructs such a
rule by -D pricing in an actual seed world, then checks the
worst terminal indicator by traversing all of its reachable
histories. Both bounds coincide at 0 or 1 for every designated
case. The independent normalized-tree implementation verifies
the entire root subtree and witness path set; it also checks
probability normalization and actual witness D in all master rows.
Because the universal support tree and strictly positive events
are checked, this is a pathwise feasibility proof for every
fixed world, not a random sample or fitted risk estimate.

Training consumes two initial tokens. Cash 2 therefore leaves
zero following either training success or failure. The next
period in unemployed status has only the default action,
which enters distress. Recovery cannot erase the ever-distressed
indicator. Forced training first has d_train=1 in both supports
for cash 2, and is infeasible under .10. All other classes have
d_a=0. Cash 6 makes training first feasible as well. This does
not say training later in a policy is infeasible: a bridge-first
rule may finance subsequent training.

Stop is absorbing, has exactly one continuation path, and
E=D=0, U=S=.525793125. Its four anchors per support/liquidity
context are solved analytically and independently replayed.
No other class is assigned an analytic optimum.

### 3. Class-constrained support functions

For each admissible class a and support V define guaranteed
terminal employment E(pi)=min_v E_v(pi), discounted utility
U(pi)=min_v U_v(pi), and distress D(pi)=max_v D_v(pi). Thus

    H_a(w) = max_{pi in class a, D(pi)<=.10}
                   [w E(pi) + (1-w) U(pi)],  0<=w<=1.

For finite lambda=w/(1-w), the unscaled objective is
U+lambda E; w=1 is employment-only. The separate minima E and U
may be attained in different worlds. Do not equate this with
min_v of a combined payoff. Utility is in constructed units,
not currency. The root class restricts **every** deterministic
column of the ex-ante lottery, not merely the modal root action.

For a fixed class, H_a is the supremum of affine feasible
guarantee lines in w and is convex. Infeasible classes have no
value function and are represented by NA plus an explicit proof
status; no finite pseudo-optimum is substituted.

### 4. Numerical qualification and custody of actual worlds

M24 reads manifest-bound M23 sources and 289-entry prior
manifest, including the exact prior active master sets.
For each cash/support context, the initial restricted master is
the ordered deduplicated union of M23's actual materialized
world IDs in that same context. Every row is materialized again
from the original background reach relation and fixed shock
transform. This is a warm set, not a new random sample or prior.
Newly admitted worlds may be shared across subsequent classes
and queries within the same cash/support context; no cross-context
adverse row is silently substituted.

The M23 tree and full fixed-world separator are unchanged.
The price operator and replay enforce an explicit root mask
for the designated class and leave all later actions unrestricted.
The M20 sparse master dual with this globally class-restricted
price gives an upper bound over the full support. Full-vector
evaluation of every actual fixed world gives the candidate's E,D,U.
Feasible witnesses (D<=.10+1e-8) give lower bounds. A violated
active row admits an actual extremizer of that metric. The
best upper and feasible lower across rounds form the interval.
Numerical closure requires a normalized gap <=2e-7; no-result
or round-limit status is not equated with convergence.
No regret ceiling or old oracle is reused.

The separate reference expands the same raw closure relation
by relational joins, computes normalized histories from independently
transformed kernels, checks exact fixed-world masses and
extremizers, replays class rules, validates global class pricing
against the dual and verifies the master set/admission order.
The root mask is independently defined in reference pricing and
replay. Positive-kernel path equivalence is checked in both
production and reference. This is numerical qualification with
explicit tolerances, not exact rational certification.

### 5. Best pure class versus flexible root lottery

Let H_pure(w)=max_a H_a(w), maximized over feasible pure root
classes. Let H_flex be the value with root unrestricted, where
the ex-ante lottery may assign mass to different root actions.
Then H_flex >= H_pure. Equality need not hold: both the
worst-world constraints and minima can make mixing root actions
advantageous. A strict gap H_flex-H_pure cannot be explained
away by choosing a better continuation after a deterministic
initial action, because H_a already allows optimal recourse.

The M23 flexible certificates are reused for lambda=3,6,Inf
on the identical support and cash coordinates. At lambda=0,
immediate stop is a feasible witness with utility S, and the
manifest-bound M22 nominal pure-utility upper bounds the
joint-support utility as well, by support inclusion. These
matching certificates are preserved without re-solving them.
No flexibility advantage is claimed from juxtaposing unrelated
objectives or supports.

Given intervals [L_a,U_a] and [L_f,U_f], the pure-class optimum
is bounded by [max_a L_a,max_a U_a]. The flexibility gap is
bounded by [max(0,L_f-max_a U_a),max(0,U_f-max_a L_a)].
Individual class gaps to the best pure and flexible optimum are
similarly bounded. At a finite preference anchor a class is
excluded as strictly suboptimal among pure roots if its upper
is below another class's lower by more than 1e-6 normalized score.
This is a numerical separation margin, not a welfare materiality
parameter. Classes not excluded may still be suboptimal.
A lower guaranteed objective for an entire *pure* class does not
prove that this root cannot appear in an optimal cross-class lottery.

### 6. Certified comparisons over continuous preferences

For each feasible class (and flex), the lower certificate
over every w is the maximum of the four feasible witness lines

    L_a(w) = max_j [(1-w) U_aj + w E_aj].

The chord between adjacent certified anchor uppers gives a
valid convexity upper

    U_a(w) = (1-t) upper_aj + t upper_a,j+1,
    t=(w-w_j)/(w_j+1-w_j).

The maximum envelope width per segment is calculated exactly
to floating-point tolerance by inspecting its endpoints and
every crossing of witness lines. A large width is retained,
not described as a closed continuous frontier.

For every ordered pair of feasible pure classes, and flex
against each pure class, identify the open intervals where
L_A(w) > U_B(w) + 1e-6. On each anchor segment, a linear witness
minus a linear chord has an analytic crossing; union its
strict-positive intervals over all four witnesses. Hence each
reported open interval certifies superiority of the optimized
class A to the optimized class B for all weights in its interior.
The independent verifier splits at every affine root and tests
each cell, proving both correspondence and completeness of
these certificate-derived intervals. Completeness here is of
the bound-based comparison algorithm, not of actual optimal
class rankings where the intervals do not separate.

Partition the weight domain at every hierarchy of comparison
boundaries and anchors. On each open cell, record pure classes
not excluded by any other pure class, any strictly superior pure
class, and whether flex strictly beats all pure classes. These
are open-cell rankings. Breakpoint values are not automatically
included in neighbouring claims; the four anchors are separately
qualified. Finite interval width in w is not a probability or
share of preference types. No preference distribution is used.
The nonlinear map lambda=w/(1-w) also means width in w is not
width in lambda. No pointwise worldwise Pareto dominance claim
is made: this is robust-objective separation over entire classes.

### 7. Continuous participation thresholds relative to immediate exit

For finite lambda, let A_a(lambda)=H_a(w)*(1+lambda)-S.
A feasible class is materially preferable to immediate exit iff
A_a(lambda)>.001 constructed utility units. Because the unscaled
H_a is convex, nondecreasing and Lipschitz with slope bounded by
the class employment endpoint upper Emax, finite-anchor upper
bounds and their chords give lower bounds on the infimum
material-preference threshold. Specifically if upper A_i<=.001,
then lambda_i+(.001-upper A_i)/Emax is a lower bound (Emax>0);
chord crossings between finite anchors also give lower bounds.
Any feasible witness with E>0 yields an upper bound
(.001+S-U)/E, or 0 if its utility already exceeds S+.001.
Stop can never beat itself; its threshold is Inf. An infeasible
class has no threshold. Raw four-anchor flex brackets are kept;
M22/M23's earlier tighter comparable bounds remain separate.

These are threshold brackets, not unique first-action switches.
The altered parameter regimes are finite, and the computations
do not establish calibrated preference, screening, retention,
training effects or the desirability of résumé inaccuracies.
