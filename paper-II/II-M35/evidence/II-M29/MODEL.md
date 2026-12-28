# II-M29 — Policy implementability and the cost of randomization

## Inherited market and objectives

II-M29 changes the policy implementation constraint, not the market.
The M27 public-history tree, six horizon/tail/duration panels, 36
contexts, nominal and joint supports, liquidity, transition kernels,
and ever-distress probability cap 0.10 are inherited unchanged
through M28. Each regime has 307,188 declared fixed worlds; joint
support has eight regimes (2,457,504 fixed worlds). The model is
finite and constructed, not an estimate of actual behaviour.

Let g(pi) be the separate all-world minima of E (terminal employment),
J (ever hired), C (career occupancy fraction), T (first-hire speed),
and U (discounted modeled utility) for a policy pi. D(pi) is the
maximum all-world ever-distress probability, with D(pi)<=0.10.
X,R,L are diagnostic maxima. Hidden worlds stay fixed throughout
each trajectory. No fabricated credentials are admissible.

Retain both M28 preference polytopes P1 and P2. The preference-specific
mixed-policy optimum V(a) is the M27 anchor, with frozen certified
interval [B_L(a),B_U(a)] at every vertex. P1 has four vertices
(career weight 6/7; remaining 1/7 on U); P2 has eight vertices
(career weight any value in [6/7,1]). M28 proved that for any fixed
policy the maximal sacrifice over the continuum equals its maximum
over these vertices, since V(a)-a·g(pi) is convex in a.

Define S(pi,P)=max_{a in P}[V(a)-a·g(pi)]. The baseline is the global
M28 minimax sacrifice R_mix(P) over ex-ante probability mixtures of
admissible deterministic public-history rules. The deterministic
problem is

    R_det(P) = min_{pi deterministic; D(pi)<=0.10} S(pi,P).

Every deterministic policy is a degenerate mixture, so R_det>=R_mix.
The cost of randomization restriction is C(P)=R_det(P)-R_mix(P).
This definition holds the **mixed** preference-specific anchors fixed.
Changing to deterministic preference-specific anchors would change the
benchmark and confound the cost comparison. This is not a monetary
cost, percentage-point employment difference, or empirical welfare
effect. A deterministic policy is a rule of observed history, not a
fixed action sequence; outcomes remain stochastic. A mixed policy
draws a complete deterministic rule once ex ante.

## Certified finite-world relaxation and branch-and-price

For each context use the exact union W_m of M28's master-world
membership (including all admitted worlds). This is a fixed subset
of the declared full support. No new world is invented and no
empirical calibration is made. For any deterministic policy, the
minima of career/utility metrics over W_m are at least their full
support minima, and the maximum distress over W_m is no larger
than the full maximum. Using the lower anchor B_L and replacing the
full support by W_m can therefore only *relax* the minimization.

At a branch node, allow a mixture of only the deterministic policies
compatible with the node's history-action restrictions. Use M28's
hypograph formulation, with q_k>=0, shift s=(0,0,0,0,-20),
mixture weights x>=0 and sum x=1, and maximize t=5-r>=0 subject to

    sum_j x_j D_j(w) <= c_node               for all master worlds w
    q_k - sum_j x_j f_k(j,w) <= -s_k          for all k and master w
    t - sum_k a_k q_k <= 5-B_L(a)+a·s        for all vertices a.

c_node=0.10 if an available compatible seed is master-feasible,
otherwise c_node=1, an explicit further relaxation. A verified
M29 run may report how often it was actually necessary. This latter
case is not a counterexample to the original cap: only full
replayed policies with D<=0.10 can be upper witnesses. Test-core
checks, for every context, a uniform path utility lower bound at
least -20 and max_a(B_U(a)-a·s)<5. Thus the nonnegative payoff
coordinate t does not remove a branch-restricted policy, even when
the stop action is prohibited.

The restricted master is solved by M28's checked row generation.
From its multipliers construct a dual feasible for the metric and
preference auxiliaries; globally price all deterministic history
rules compatible with the node mask. A backwards recursion maximizes
the weighted per-world terminal and discounted period rewards
at every public history, disallowing only the node's prohibited
actions. Unrestricted histories have the entire original action menu.
The sum-of-mixtures dual multiplier is replaced by the global
pricing value plus a numerical safety allowance. If the LP payoff
dual upper bound is U_t, then

    L_node = max(L_parent, L_mix, 0, 5-U_t)

is a valid lower bound on full-support deterministic sacrifice in
that node. Even if pricing stops on a duplicate or at its price
budget, a valid globally priced dual is still a lower certificate,
not a claim of LP closure. Classified numerical solver errors
retain only the inherited bound as NUMERIC_OPEN; unexplained
semantic failures abort. Finite precision tolerances are numerical,
not statistical confidence.

### Complete branch coverage

A complete deterministic prescription assigns one legal action to
each public history, including histories never reached under that
prescription. A reachable rule table omits irrelevant choices.
When a relaxation support contains policies disagreeing at a
reachable history h, select the earliest conflicting history
(time, then lexicographic path) and a conflicting action a of
largest total support weight (lexicographic tie break). Make two
children:

* FIX: choose a at h.
* EXCLUDE: choose one of the other currently legal actions at h.

Their union covers every deterministic prescription in the parent;
the sets are disjoint in full prescriptions, although equivalent
reachable rules may belong to both if h is never reached. Pricing
respects the mask even at unreached histories. If there are no
conflicting reachable actions, the support implements a single
deterministic reachable rule (the INTEGRAL_RELAXATION disposition
records this fact, **not** full-world optimality).

Begin with the inherited M28 mixed lower bound. Process the
lowest-bound unsolved node first (creation order for ties).
Budget: 15 processed nodes per query, up to 60 pricing iterations
per node. Every split creates both children; unsolved children
inherit their parent's lower and remain OPEN_BUDGET. No leaf is
deleted based on an unverified heuristic. The **global**
deterministic lower bound is the minimum lower bound over *all*
final leaves, including integral, open-budget, and numerical-open
leaves. A leaf need not be fully resolved if its lower bound is
already sufficient for global numerical closure.

The full tree and primal/dual certificates are retained. The
independent reference uses a different normalized-belief graph
and pricing recursion, verifies each masked dual's constraints
and global price, confirms each binary partition and complete
frontier, and reconstructs best-first ordering and the global
minimum leaf bound. The inherited M28 anchors and mixed bounds
are manifest-bound; M29 does not re-solve them.

## Feasible witnesses and finite de-randomization comparator

Seed candidate rules with the pure deterministic constituents of
each context's selected M28 witnesses (exact source run, column and
mixture weight) and a pure stop rule. Register every newly priced
reachable deterministic rule in a shared per-context catalog,
deduplicated by complete reachable history/action signature. Each
candidate's master metric vector is retained. The LP can additionally
deduplicate columns with indistinguishable master payoffs *within a
node*, without removing distinct rules from the catalog.

For each preference family, the finite comparator is exactly the
constituent rules of that family's selected M28 witness. It is not
the entire deterministic policy space. Master metrics bound the
full sacrifice of each candidate from below; master cap violations
exclude a candidate. Full replay replaces the bound with a
benchmark interval using the full-support metric guarantees, and
only full-feasible rules provide upper witnesses. Replay the most
promising unchecked finite constituents in score order until their
bounds cannot materially improve the incumbent (or all have been
checked). For all generated candidates, perform up to two
additional promising full replays per preference; replayed
candidates are shared between the two preference families.

The global deterministic upper is the smallest full feasible
sacrifice upper over all replayed rules; it need not be the best
of the entire catalog. Candidate screens retain the bounds of
unreplayed rules. The finite comparator's own lower is the
minimum lower bound among eligible constituents and its upper is
the minimum verified feasible upper. A finite comparator can
therefore close without replaying every constituent. This is not
a global deterministic optimum. The independent verifier
replays every catalog policy on W_m, checks every replayed full
policy's world extrema and actual cap, and verifies all selected
upper witnesses and finite screens.

Let [L_m,U_m] be the frozen M28 mixed interval and [L_d,U_d] the
new deterministic interval. Then

    C in [max(0,L_d-U_m), max(0,U_d-L_m)].

If U_d-L_d<=2e-7 the query is CLOSED_NUMERIC; otherwise BOUNDED,
regardless of how attractive the witness looks. A positive lower
cost is a certified strict separation of optimal deterministic
and mixed performance even when the deterministic optimum remains
incompletely resolved. The fixed master relaxation, finite branch
budget and finite candidate replay budget may all limit closure.
No particular residual is claimed to be caused exclusively by one
limitation without a separate solve.

Let [L_f,U_f] bound the best finite M28 constituent. The benefit of
global deterministic optimization over this finite subset is in
[max(0,L_f-U_d),max(0,U_f-L_d)]. The lower bound can certify the
benefit of a newly found deterministic witness even while R_det
is bounded. Never infer that a zero lower benefit means equality.

## Implementability diagnostics and limitations

Report rule-entry counts and distinct reachable histories in the
M28 mixture and the chosen deterministic witness, first action,
and both selected deterministic witnesses evaluated in both
families. The smaller rule table is a descriptive structural
diagnostic; cognitive burden, real-world constraints on following
a policy, and elicitation costs are not estimated. The deterministic
policy may still be complex. The point of M29 is to quantify the
modeled cost of forbidding randomization, not to assert that a person
should implement a lottery. No actual prevalence, benefit, legal
status, or social optimality of résumé fabrication follows. Market
endogeneity, preference calibration, empirical identification, and
the named platform's practices remain unresolved.
