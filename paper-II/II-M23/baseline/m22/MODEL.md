# The Market for Kittens II — II-M22
## Structural sensitivity and strategy stability

Version 0.22.0-research · 2026-12-28 · Kedi Nekovič (project attribution)

### 1. Purpose and scope

M22 examines how conditional robust career-entry decisions vary
with structural assumptions, after M21 closed the previously
designated numerical frontiers. M19's 30 objective cells and
M20–M21's 14 continuous support slices and 182 original floors
remain unchanged. No empirical estimates are introduced.

The focal newcomer's admissible strategies remain truthful,
nonanticipative, four-period policies and ex-ante lotteries.
Background stage-game equilibria, source worlds, job retention,
screening parameters, training-success uncertainty, and
vacancy-path transition relations are inherited unchanged
from manifest-bound M17 inputs. Changed personal parameters
affect the tagged newcomer's resources, rewards and choices;
they do not re-equilibrate the background market.

Every M22 case uses a 10% cap on probability of ever entering
model distress. No new regret ceiling is imposed. Perturbing
payoffs and personal resources changes the known-world oracle
in general, so we neither reuse its old value as a regret
benchmark nor claim newly solved regret frontiers.

### 2. Prespecified 35-case structural design

| Family | Scope | Cases |
|---|---|---:|
| Base liquidity | J1, J2, J3 × cash {2,4,6} | 9 |
| Conditional path support | J1, J2, J3 × cash {2,6} × {mild,flat} | 12 |
| Outside reward | J3 × cash {2,6} × {0,0.36} | 4 |
| Training resource cost | J3 × cash {2,6} × {1,3} | 4 |
| Weaker bridge | J3 × cash {2,6} | 2 |
| Outside × training resource cost | J3 cash2 × {0,0.36} × {1,3} | 4 |
| Total | | 35 |

The base per-period outside reward is 0.18 utility units,
training resource cost is two cash tokens, the bridge net
cash addition one token and its reward 0.12. Weaker bridge is
the joint change to net zero and reward 0.03; it is not a
separate causal decomposition of cash and reward. Training
cost is a cash-resource requirement; its separate reward cost
and success distribution remain unchanged. The range endpoints
were selected as illustrative structural probes (consistent
with prior project context designs), not empirically calibrated.

Path support uses exactly the existing labelled vacancy paths:

| Path | t1 | t2 | t3 | t4 |
|---|---:|---:|---:|---:|
| flat | 0 | 0 | 0 | 0 |
| early | 0 | -1 | -1 | -1 |
| late_deep | 0 | 0 | 0 | -2 |
| middle | 0 | 0 | -1 | -1 |
| pulse | 0 | -1 | 0 | -1 |

Entries are offsets from the scenario's existing base vacancy
count, floored at zero by the inherited model.

The nested path sets are flat-only, mild={flat,middle,pulse},
full={flat,early,late_deep,middle,pulse}. Within each set, every
finite adjustment world and every fixed closure trajectory for
the selected paths is retained. The candidate knows the assumed
world set, not which individual world or future path within it
is actually realized. Restriction changes both admissible
contraction paths and the uncertainty set. It is not a causal
effect of a newly varied vacancy number holding equilibrium
feedback unchanged, nor evidence that a severe path is
impossible. J1/J2/J3 differ in rival composition as well as
vacancy level; cross-J comparisons are not pure contraction
comparisons.

### 3. Objective and materiality

For an admissible policy lottery pi and each fixed world v,

    E(pi) = min_v E_v(pi)
    U(pi) = min_v U_v(pi)
    D(pi) = max_v D_v(pi).

The conditional objective is

    H(lambda) = max_{pi: D(pi)<=0.10} [U(pi) + lambda E(pi)].

M22 evaluates five finite lambda anchors {0,1,3,6,12} and the
pure employment endpoint lambda=Inf, for every case. The finite
queries are solved using the numerically normalized score
w E+(1-w) U, w=lambda/(1+lambda), via the inherited global
history-tree pricing master and M21 polynomial interval separator
(centered at immediate-stop utility, regardless of oracle).
The unused no-regret compatibility argument to the M20 sparse
master is zero; it is not an oracle estimate and never enters
a constraint or exported regret result.

Full-world closure is required to score a feasible policy.
Group bounds certify unexpanded paths; exact group fallback
uses the real layered trajectories if a group cannot be pruned,
then adds any newly violating real-world row. M22 verifies both
the group bounds and attainable separators. Independent reference
replays every J1/J3 trajectory and uses independent group-range
certificates for J2 (exact fallback if needed).
The normalized per-query numerical tolerance is 2e-7.
No new uniform full preference-frontier certificate is claimed
for the perturbed cases: M22 provides exact-to-tolerance anchors
and certified preference threshold intervals.

All initial cash values are >=2, hence immediate stop is
admissible and satisfies D=0, E=0. Its utility is

    S(r) = stop_reward + r * sum_{t=1}^3 discount^t
                                  + terminal_outside * discount^4,

where r is the per-period outside reward. Define

    A(lambda,r) = H(lambda,r) - S(r) >= 0.

A lower and upper advantage bound follow by multiplying the
normalized score certificates by 1+lambda and subtracting S.
They are intersected with the known nonnegative lower bound
(and upper nonnegativity because stop is feasible).
The constructed materiality threshold is delta=0.001 utility
units, not money, probability, or an estimated welfare boundary.
If the advantage lower bound is >delta, immediate stop is
materially inferior to a feasible policy (MATERIAL_CONTINUATION);
if the upper bound is <=delta, stop is within tolerance of
optimality (EXIT_WITHIN_TOL); otherwise UNRESOLVED. This does
not identify a unique action or prove exactly optimal exit.
Continuation may be bridge work with zero career employment,
rather than job applications.

### 4. Continuous material preference threshold

For a fixed structural context, define

    lambda* = inf { lambda >= 0 : A(lambda,r) > delta }.

A is convex, nondecreasing and globally Lipschitz in lambda:
it is the supremum of affine feasible-policy guarantee lines
with nonnegative slopes E(pi) <= certified Emax_upper. That
is distinct from a pointwise world-specific weighted minimum.
If the upper advantage certificate at lambda_i is U_i<=delta,
then the threshold is at least

    lambda_i + (delta - U_i) / Emax_upper.

Convexity also gives an upper chord between any two evaluated
finite preference weights. Where such a chord stays at or
below delta, the threshold cannot be smaller than its rightmost
point. For a feasible witnessed lottery with E>0, its affine
score gives the threshold upper bound

    max(0, (delta + S - U(pi)) / E(pi)).

If a witness already has U(pi)-S>delta the threshold is zero.
The best of these bounds over the recorded witnesses and anchors
forms preference_thresholds.csv. The employment-only witness can
supply an upper bound beyond the last finite anchor. Bounds
refer to the infimum of material advantage, not the exact
first-action switch, and not a unique policy.

M22 augments the six identical baseline cash2/cash6 contexts
with 38 earlier certified no-regret d10 support queries from
M20 (J1/J3) and M21 (J2). They are checked against the prior
context coordinates and manifests. The old support certificates
can tighten the threshold without re-optimizing already solved
weights. Raw and augmented bounds remain visible separately.

A policy feasible over a larger nested path set restricts to
one feasible over the narrower set, with weakly better minima
and no worse distress. At any preference, the narrower set's
optimal advantage therefore cannot be lower. Consequently

    lambda*(flat) <= lambda*(mild) <= lambda*(full).

For identical non-reward inputs, raising outside reward weakly
raises the required employment weight, as shown below. These
certified order edges permit interval propagation: if x<=y,
the lower bound of y is at least the lower bound of x and the
upper bound of x at most the upper bound of y. No other ordering
(e.g. liquidity or training) is assumed. The independent
verifier computes transitive closure and checks every result.

### 5. Outside-reward sensitivity on a continuous interval

For fixed lambda and policy, holding the action set, transitions,
other rewards and distress cap fixed, each world's relative
utility score has slope in outside reward

    discounted outside occupancy - B,  B=sum_{t=1}^3 discount^t
                                           = 2.186625.

The maximum outside occupancy is reached by immediate stop,
so this slope is in [-B,0] in every world. The minimum over
fixed worlds and maximum over feasible nonanticipative policies
preserve the common nonincreasing and Lipschitz properties.
Thus A(lambda,r) is nonincreasing and B-Lipschitz in r even
though the optimal policy and worst world can change. Employment
and distress guarantees are unaffected by r for each policy.
The feasible policy class is also unaffected; consequently
maximum E is exactly invariant to outside reward in this
constructed model. This invariance does not apply to a real
market in which outside opportunities change participation.

For each J3 cash2/cash6 finite lambda anchor, determine a bracket
on the boundary between A>delta and A<=delta over r in [0,0.36].
Given lower advantage L_i>delta at r_i, Lipschitz monotonicity
certifies material advantage for r below

    r_i + (L_i - delta)/B.

Given upper advantage U_i<=delta at r_i, certify exit within
tolerance for r above

    r_i - (delta - U_i)/B.

Clipping to the design interval gives an interval for the
threshold (or right censoring if no within-domain upper
boundary is certified). If the endpoint at r=0 is already
within tolerance, it is so throughout; if the upper domain
endpoint is materially positive, it is so throughout.
The result is a continuous bound, not linear interpolation
of the objective across the three anchors.

### 6. Comparisons, interaction and interpretation

Case contrasts use full-path, same-scenario/cash base as
reference; base cash4 and cash6 use base cash2 for liquidity
contrast. Endpoint and optimal score differences are interval
differences (lower minus other upper, upper minus other lower).
They compare separately reoptimized policies, not the effect of
a parameter on one unchanged policy. The four outside/training
corners in J3 cash2 give the interaction
A(high,high)-A(high,low)-A(low,high)+A(low,low) with certified
interval arithmetic at each finite preference anchor. A bound
containing zero is not proof of no interaction for all inputs.

All sensitivity classifications are conditional on fixed
constructed cases, not a probability distribution over cases.
The prior empirical identification limitations are unchanged.
The focal strategy class still excludes fabricated experience;
no implication concerning the benefits of actual misrepresentation
follows from these conditional computations.
