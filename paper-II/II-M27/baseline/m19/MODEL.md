# The Market for Kittens II — II-M19
## Full-closure minimax regret with optimistic oracle pruning
Version: 0.19.0-research · 2026-12-28 · Kedi Nekovič (project attribution)

### 1. Scope

II-M19 closes the six remaining minimax-regret cells of the declared
four-period career-entry model. The stage games, reachable-sink closure
(including cyclic sinks), truthful focal strategy space, cash and skill
transitions, rewards, terminal values, persistent hidden world and
ex-ante lottery policy class are unchanged. See the M17 and M18
model specifications under baseline/m17 and baseline/m18.

The M17 full joint support comprises 18,188,070 separately labelled
closure endpoint trajectories and 2,160 finite adjustment worlds
across the three scenarios. The same support applies once for each
cash context in a scenario. Its cardinalities are:

| Scenario | Base/path groups | Closure trajectories | Finite adjustment worlds | Initial restricted panel (joint) |
|---|---:|---:|---:|---:|
| J1 low-heavy B20 | 120 | 132 | 360 | 492 |
| J2 high-heavy B26 | 240 | 17,881,830 | 720 | 1,086 |
| J3 low-heavy B26 | 360 | 306,108 | 1,080 | 1,602 |

There is no exclusion of any source/path/parameter label or no-pure
stage game. M19 independently verifies layer counts and transitions
from manifest-bound inputs; it does not rerun M17's stage-game graph
construction. The other 24 objective cells are inherited unchanged
(19 already closed, five infeasible). All six regret cells are
reopened, with the inherited M18 regret intervals used as incumbents.

### 2. Positive regret and the known-world oracle

For a fixed complete world w, let V*(w) = max over admissible
deterministic truthful policies of expected discounted utility U_w.
This hypothetical oracle knows the *entire* fixed world before the
first action. The robust newcomer does not know w, source identity,
future vacancies or selected endpoints. The oracle is a benchmark, not
an action list supplied to the newcomer.

Given an admissible ex-ante policy lottery pi, define

    R_w(pi) = V*(w) - U_w(pi)
    R(pi)   = max_{w in full joint support} R_w(pi)
    R*      = min_{pi} R(pi).

Both terms in R_w use the **same fixed world**. The quantity
max_w V*(w) minus min_w U_w(pi) is generally only an upper bound,
not the regret separation value. Similarly, choosing a worse endpoint
conditional on the lottery outcome or realised focal history changes
the adversary and is inadmissible in exact evaluation.

Regret is nonnegative because no policy in the robust policy class
can outperform the known-world optimum in that world. It is measured
in constructed discounted utility units, not employment percentage
points, currency or empirical opportunity cost. M19 reports positive
regret intervals in refined.csv; the inherited combined 30-cell report
continues to maximize the negative-regret score, so its regret columns
are [-positive upper, -positive lower].

### 3. Known-world utility state reduction

For a fixed world, the full public history is unnecessary for
known-world utility optimization: time, status, skill, evidence-ready
indicator, cash, ever-distress, recovery-used and probed coordinates
suffice for action availability, future transition probabilities and
rewards. Prior utility is sunk and terminal utility depends only on
terminal state. Bellman induction therefore gives the same optimum
as history-contingent utility pricing at unit weight on that world.

To construct the exact action/transition domain, production builds
an all-events support tree with artificial strictly positive
hire/flag/reject probabilities 1/3 and training probability 1/2.
This is ONLY an enumerator, not an added world or calibration.
It then verifies that every history with the same sufficient state
has identical available action/event, next-state and reward signatures,
and collapses into a finite state DAG. Cash-2 tree has 1/9/41/147/591
histories by layer and 1/7/15/29/51 states; cash-6 tree has
1/9/66/473/3271 histories and 1/7/24/53/78 states.

For fixed trajectory w and state s at t, with all-time discounted
rewards retained in the event-edge values:

    V_5(s,w) = terminal utility(s)
    V_t(s,w) = max_a sum_e p_w(t,e | s,a)
                 [r_t(s,a,e) + V_(t+1)(successor(s,a,e),w)].

Process many world vectors in blocks but maximize independently for
each world. Non-application transition probabilities are unchanged:
training success follows the fixed parameter, work retention follows
skill, recovery follows the declared probability, and other listed
outcomes are deterministic. For applications, use the actual joint
hire/flag/reject row of the selected endpoint. Every actual application
kernel is a complete normalized triple. The state reduction is used
for the **known-world utility oracle only**; the robust lottery is
still priced and replayed on full public histories.

### 4. Optimistic relaxed oracle and the stop sandwich

For each labelled base/path group b, let K_(b,t) be the complete
set of reachable marginal endpoint kernels at period t. Define a
relaxed Bellman upper bound W_t(s,b) by the same recursion, but for
application actions allow the maximization to select any whole
normalized kernel in K_(b,t) at that local state and action. The
selection can change across periods, states and actions, ignoring
the exact layered coupling. Use the fixed group's non-application
probabilities and parameter values.

This relaxation deliberately grants the known-world optimizer more
power than any actual fixed endpoint sequence. By induction on t,
for every feasible complete sequence w in b, W_t(s,b) >= V_t(s,w):
the next-state upper bounds are pointwise, all probabilities
nonnegative, and the actual kernel is one of the maximized choices.
No marginal probabilities are independently maximized outcome by
outcome. No world weights or prefix frequencies enter the relaxation.

Always-stop is a feasible deterministic policy for all six initial
cash contexts, with constant utility

    S = r_stop + sum_{t=2..4} delta^(t-1) r_outside
        + delta^4 terminal_outside
      = 0.525793125.

For any world V*(w) >= S. If W_1(root,b) <= S to numerical tolerance,
then all oracles in that group are sandwiched at S, without explicitly
enumerating individual endpoint sequences. Thus the same always-stop
policy attains zero regret within that group. Finite-adjustment worlds
are evaluated separately with the actual fixed-world DP. If every
closure group and every finite world is sandwiched at S, nonnegativity
of regret is a global lower bound zero and stop is a global feasible
upper witness. A 1e-9 numerical margin is added to the reported upper
endpoint. This is an analytical coverage argument for the whole
declared finite set, not a sampling claim.

In M19 both J1 and J2 contexts at both cash levels satisfy this bound.
The proof covers 17,881,830 J2 labelled closure sequences in each
context without materializing them. If these input parameters were
changed so the J1/J2 relaxation failed, this specialized milestone
would fail closed rather than claim the unimplemented general J2
exact separation. J3 has an explicit exact enumeration route.

### 5. Exact J3 minimax regret

For each of 360 J3 base/path groups, enumerate the actual reachable
successor relation one layer at a time (not combinations of
independent marginal states); preserve label identity and verify
prefix counts before and after each layer. The full J3 support is
306,108 closure sequences plus 1,080 finite worlds. Compute the
known-world oracle by the state DP for every trajectory of a group
whose optimistic value exceeds S+1e-12; otherwise use the
numerically sandwiched value S. The independent reference subsequently
computes all 306,108 J3 oracles directly in each context, including
the ones production pruned, and checks them against the group
certificates and panel values.

Start a restricted master with all 1,602 M17 joint panel worlds.
Solve the inherited exact history-policy column generation and global
pricing certificate for the negative-regret objective. Specifically
maximize z <= U_w(pi) - V*(w) for all master worlds w. Negating the
certified master upper value yields a full-joint lower bound on R*.
Negating the master primal gives its restricted optimum regret value,
not necessarily a feasible full-joint value.

Complete off-master histories with the M18 fixed truthful rule
(first available among stop, work, outside, distress, default, wait).
Compute U_w(pi) for every fixed J3 endpoint sequence using the M18
grouped application-pattern probability polynomial, with all
terminal mass checks and direct master closure replay correspondence.
Compute max_w(V*(w)-U_w(pi)) over all closure and all finite worlds
with the same w in both terms. It is a full feasible upper witness
with an additional 1e-9 floating-point numerical margin. If an omitted
world violates the restricted regret target by more than 1e-8, add the
entire labelled world with its oracle and exact kernels to the
restricted master and reoptimize. No row may be invented from
independent marginal extrema. Track the best inherited or newly
certified lower and upper. Close at gap <= 2e-7 or report residual
after at most 12 rounds. No omitted adverse row was needed in either
J3 context in the observed run, and completion was unnecessary.
Row-generation logic is retained but its M19 admission branch was not
taken; M18 had previously exercised real row additions.

### 6. Numerical and independent qualification

The production and independent oracle algorithms differ: production
compresses an artificial-support tree into a state DAG and prices
its fixed and optimistic transition probabilities; the reference
uses explicit numeric-state events, recursive memoization and
independently propagates path probabilities. All four J1/J2
optimistic upper certificates are independently checked for every
labelled base/path group. The reference relational weighted joins
validate every layered predecessor/endpoint count without materializing
J2's millions of sequences. J3 additionally undergoes explicit
relational path expansion and independent blockwise exact DP on
ALL sequences, not only the non-pruned groups. Normalized reference
history trees independently replay the selected robust lotteries,
certify global dual pricing, verify actual separating world
membership and regret, and check conversion of bounds to the full
30-cell report. The finite/panel oracles are all independently replayed.

The LP pricing tolerance is inherited (1e-7), closure tolerance 2e-7,
and arithmetic ordinary floating-point doubles, not exact rational
or outward-rounded interval arithmetic. The added 1e-9 witness
margin is a numerical cushion, not a formal interval-arithmetic
rounding proof. The six successful closures are conditional
numerical certificates under the stated model.

### 7. Interpretation

A zero-regret always-stop outcome means the declared reward and
opportunity structure makes immediate exit a known-world utility
optimum even for an oracle in every admissible world. It is not a
claim that actual newcomers should abandon job search. Larger regret
at cash6/J3 does not show greater liquidity causes worse welfare:
the world-specific optimal benchmark changes with the feasible set.
Regret, employment, utility and distress objectives are different.

No new empirical evidence, parameter calibration, equilibrium
selection probability, longer-term outcomes, market feedback,
background depletion, factual response by a named firm, or claim
about prevalence or profitability of résumé fabrication is supplied.
All focal applications are truthful. The 25 numerical optima and five
infeasible mandates exhaust the declared six-context/five-objective
panel, not all labour markets, parameterizations or objectives.
