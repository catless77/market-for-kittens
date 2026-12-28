# The Market for Kittens II — II-M26
## Horizon and recovery sensitivity

Version 0.26.0-research · 2026-12-28 · Kedi Nekovič (project attribution)

### 1. Question and bounded design

M25's liquidity and participation frontiers are conditional on a
four-period terminal criterion. M26 asks whether those decisions
survive a shorter horizon, one additional period of persistent
contraction, or an explicitly constructed return of market
opportunity. Separately, it removes the personal distress-recovery
action to isolate the value of that option at matched coordinates.

Keep the constructed J3 low-heavy contraction market
(low_heavy_J3_B26), cash 2–6 tokens, outside reward .18, training
cost 2 tokens, bridge net +1, bridge reward .12, discount .85,
and distress probability cap .10. Tokens and periods are abstract
model units, not months or observed amounts of money. Initial
skill is low and evidence portfolio not ready. The focal applicant
is truthful; no fabrication action is included. Other personal
and market parameters are inherited from M25.

There are five predeclared panels:

| Panel | Horizon | Market sequence | Personal recovery |
|---|---:|---|---|
| prefix3 | 3 | Original periods 1–3 | Enabled |
| base4 | 4 | Original periods 1–4 | Enabled (M25) |
| hold5 | 5 | Original 1–4, then repeat period 4 | Enabled |
| rebound5 | 5 | Original 1–4, then reuse period 1 | Enabled |
| hold5_no_recovery | 5 | Same as hold5 | Disabled at all periods |

For the first four panels, all five tested cash levels and both
nominal and hidden joint support are included, 40 cases. The
matched personal-recovery removal comparison is bounded to cash
2,3,4 in both supports, another six cases. Thus 46 flexible
contexts, including 10 inherited M25 cases and 36 new solves.
There is no six-period or indefinite-horizon claim. The five
periods are not a forecast of recovery timing.

For every original fixed trajectory i and regime r, let
p_i(t) be the conditional hire/flag/reject kernel for the
applicant's skill and truthful action. Projection to t<=3
and the two deterministic fifth-period extensions are

    hold: p_i(5) = p_i(4);
    return: p_i(5) = p_i(1).

The copied kernel is from the **same fixed trajectory**, not
another trajectory, not another draw and not an independent time
factor. The corresponding demand label is copied as metadata.
The regime (hire, retention, training multipliers) remains fixed
and hidden throughout. Rival feedback and competition are not
re-equilibrated at period five. The reset is an artificial
market-opportunity scenario, not uniformly favorable on every
individual world or a prediction of labor-market recovery.
The tail audit counts matched original worlds with higher,
lower or identical hire kernels, separately by skill/action.
These are cardinalities, not probabilities.

Each support uses exactly the 307,188 original fixed trajectory
IDs per regime (1,080 finite protocol + 306,108 closure).
Joint includes eight regimes, 2,457,504 fixed worlds.
Prefix projections may have duplicate observable probability
vectors; original IDs are retained and extrema are unaffected.
No new closure paths, empirical observations or probability
weights are introduced. A world is fixed over the whole policy.

Personal recovery is a different object from market reset:
the existing one-use action recover while in distress offers a
grant with probability .45, adds 2 tokens on success, incurs
loss .15, and returns to unemployment on success. It does not
erase the ever-distressed indicator. Removing that action leaves
all other transitions, payoffs and initial conditions unchanged.
This isolates an action-set inclusion, not a causal policy
intervention. Other cash restoration via bridge remains available.

### 2. Objectives and time alignment

For each lottery pi over deterministic public-history rules,
let E_v be career employment at the panel's terminal date,
D_v probability of **ever entering distress**, and U_v
discounted flow plus terminal utility. As in M25, define

    E(pi)=min_v E_v(pi), U(pi)=min_v U_v(pi),
    D(pi)=max_v D_v(pi).
    V(w)=sup_{pi: D(pi)<=.10} [ w E(pi)+(1-w) U(pi) ].

The latent fixed trajectory and regime are not observed. E
and U minima can occur in different worlds. Preference
weight w=lambda/(1+lambda), finite lambda>=0; w=1 is
employment-only. No regret cap or new known-world oracle.

The absorbing outside-option utility depends on H:

    S_H = stop_reward
        + sum_{t=1}^{H-1} outside_reward * discount^t
        + terminal_outside * discount^H.

Thus S_3=.4244625, S_4=.525793125, S_5=.61192415625
(using exact inherited decimals). For finite lambda define
material participation by

    (1+lambda)V(w) - S_H > .001.

Comparisons across horizons use unscaled advantage over
the **own-horizon outside option**, not raw discounted utility
or a common terminal benchmark. Employment-only compares
different terminal dates: more time for hiring and separation
can both change terminal employment, so there is no general
monotonic-horizon claim. A higher terminal employment maximum
does not by itself establish participation.

At every feasible anchor report the selected policy's
worst terminal distress X=max_v P(status_H=X) and worst
ever-recovery-use R=max_v P(recover used). Both are witness
diagnostics, not new optimized objectives, and X,R<=D for
this model. M25 inherited anchor rows lack those diagnostics;
mark them NA instead of reconstructing missing witnesses.
No recovery-use estimate for actual people is supplied.

### 3. Optimization and independent certificates

M26 preserves the 4-period history tree exactly (core test
compares paths, conditional likelihoods, transitions and
all prior metric columns). Extend the first-application timing
partition with apply5, so a first application in period five
is not mislabeled never_apply. All prior metric offsets remain
unchanged. The full admissible public-history domain is generated
for each H, with personal-recovery action omitted only when
specified. No memoryless policy restriction or observed world
label is introduced.

Risk feasibility: in every new flex context and focused pure
class check a universal reachable tree, the minimum binary
ever-distressed terminal indicator, and a concrete rule whose
maximal reachable leaf indicator equals that minimum. Every
application, training, retention and available recovery event
has positive probability in every relevant fixed world (or
is a deterministic action). Thus the positive public-history
domain does not depend on world identity. The independent
normalized-history tree reconstructs this and certifies the
risk witness and root restriction. The core also exercises
a nonoptimal recovery rule, verifies recover is reachable with
ever-distress retained, verifies disabled action removal, and
checks the cash-2 training trap independently of chosen
optimal policies.

The restricted master starts from the ordered union of actual
admitted M24 and M25 master IDs for the matching support,
re-materialized at the designated horizon/tail. New worst
violating E,D,U worlds admitted within each context only.
The master LP dual plus exact pricing over all allowed
deterministic full-history rules give a valid upper bound.
An admissible candidate replayed over every original fixed
world gives a lower bound if its maximum D satisfies .10.
The numerical support gap target is 2e-7, with round cap 30.
No random sampling in separation.

For efficiency, production extracts a grouped polynomial from
a universal topology generated by two actual seed worlds.
For each reached history, application events contribute symbolic
(skill,action,event,t) factors; nonapplication probabilities
are evaluated explicitly for every inherited base/path group:
the same group's regime-shocked training, skill-dependent
retention, and personal recovery probability. Every actual
trajectory's application factors, including the copied fifth
factor, are evaluated inside that trajectory. Sum all terminal
terms for mass, E,D,U,X,R. This is equivalent to fixed-world
replay, not replacing trajectories by averaged kernels.
At every round, all materialized master metrics are compared
against full separation.

Independent verifier does not import production graph, solver
or polynomial evaluation. It builds a normalized-history tree
with independent local event enumeration and source-period
mapping; it verifies each saved policy, all master metrics,
all dual rows and global pricing. It propagates vectors of
actual fixed-world mass through reached histories, evaluating
all five metrics directly (no grouping of monomials). It
checks actual extrema, extremizer identities by value, world
admission, numeric interval and termination.

### 4. Preference and first-action sensitivity

Four anchors w={0,.75,6/7,1} (lambda={0,3,6,Inf}).
New 36 contexts: 144 anchor queries. For each new flex
context compute continuous material-threshold bracket using
M25's witness lines, support upper chords, Lipschitz bound
from employment-only upper, and all current supports.
If finite bracket exceeds .10 in lambda, query its midpoint
at most twice. Record complete before/after bounds, stopping
status and maximum continuous normalized envelope gap. This
is a bounded threshold-refinement experiment, not M25's
full adaptive width-closure protocol. No .003 frontier-width
criterion and no complete continuous pure-class ranking claim.
Reuse all corresponding M25 flex supports and already-certified
threshold brackets for base4: no new optimization or artificial
M25 witness diagnostics.

For action-level conclusions, predeclare two matched boundary
situations motivated by M25: cash 3 nominal at lambda 3
and cash 4 joint at lambda 6. In prefix3, hold5 and rebound5,
solve the entirety of each of six pure first-action classes
(basic, train, build, bridge, wait, stop) at the designated
preference; permit arbitrary truthful continuation and lotteries
within the class. Stop is analytical; for base4 directly
reuse the matching M25 best-pure/class comparison. Report
eligible pure roots (not excluded by 1e-6 normalized margin),
bound on flex-minus-best-pure, and whether a strict mixing
advantage is certified. This is a targeted comparison, not
a global ranking for every context/preference.

For all four anchors and matched cash/support report interval
contrasts: H4−H3; hold5−H4; rebound5−H4; rebound5−hold5;
recovery-enabled−disabled at hold5. The latter is nested; clip
its lower bound to nonnegative by set inclusion. Other contrasts
are not nested. Finite preferences compare unscaled advantage;
employment-only compares terminal E. Classify strict positive
or negative at 1e-6 in the appropriate comparison metric,
within-margin if entire interval lies inside ±1e-6, unresolved
otherwise. The first tested material liquidity level is a
finite-grid summary, not a monotone or continuous cutoff proof.

### 5. Scope and reproducibility

Model remains finite, four original trajectory periods and one
explicit extrapolated terminal period. No duration-dependent
employer screening on elapsed unemployment is added, no
endogenous market recovery or entry equilibrium is solved,
and no external effect sizes are imported. A return to initial
kernels may reduce some matched hire probabilities despite
higher robust outcomes in this experiment. Distress recovery
removal results are conditional on the matched action/payoff
design and risk cap. Terminal employment is not cumulative
hiring or an employment-duration survival curve.

See verification results for actual numerical closure, full
independent reference replay, independent report/contrast check,
semantic mutants and fresh reproducibility. Numerical arithmetic
is not formal exact-real proof or empirical confidence bounds.
