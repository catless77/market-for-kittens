# II-M17 model specification
2026-12-28 | version 0.17.0-II

## 1. Inherited dimensions and payoff accounting

The scope is the same six declared M16 contexts: three vacancy/budget/source anchors (J1/B20 low-heavy; J2/B26 high-heavy; J3/B26 low-heavy), cash 2 and 6; four periods; five persistent demand paths; six training/pass parameter combinations; all source rival profiles and source retention/technology parameters. See baseline/m16/MODEL.md for the two-flow static background payoff equations and M15 focal dynamics. No field calibration enters M17. All focal actions remain truthful.

M17 retains M16's background population of N−1 competitors. Each of the two skill types may be distributed across four categories (out/basic/evidence/inaccurate). All weak compositions consistent with the fixed skill totals are enumerated, rather than only the original M16 source profile. There are 700 profiles in a low-heavy background (4 low, 3 high), and 560 in a high-heavy background (2 low, 5 high); four employer regimes multiply these to 2,800 and 2,240 states. The static game is fixed by scenario/budget, source technology, source retention-shape lambda, pass scale, and current vacancies J; training-success probability does not enter the background payoff. The static graph is computed once per distinct primitive key. States are indexed by the inherited lexicographic weak-composition enumeration, then by regime block in config order.

For every state, use the same M16 static stage payoff, including per-person effort, hires and flags in the occupied category, two-flow retention-adjusted hire payoff, and employer screening/intake costs. Production batches the M16 payoff equations with the same exact finite recursive screening queue. An independent forward-prefix queue evaluates the same payoff using separately expressed aggregate hire/retention/separation accounting. Tagged focal application is evaluated after background selection by inserting one truthful focal applicant as in M16. Batch payoff checks compare against the original M16 per-state calculation.

## 2. Complete strict best-response graph

For occupied category a of type L or H at state (n,g), consider every same-type destination b != a, including out. Compute the private gain

    Delta(a,b;n,g,J) = u_b(n - e_a + e_b,g,J) - u_a(n,g,J).

The counterfactual payoff is evaluated in the destination profile, not the current counts. The action graph has an arc for each occupied category's best strictly profitable destination: gain > epsilon=1e-8, and within epsilon of that category's maximum. This allows different occupied categories to be revision opportunities; it includes M16's single globally strongest worker move when it exists. Employer arcs are all strictly profitable best regime changes within the same tolerance of the global maximum of employer payoff gains. No ties with nonpositive gains generate moves; strict inertia at zero gain is a declared restriction. Multiple best responses are retained.

A state is a pure equilibrium (within epsilon) precisely when no occupied category and employer has a unilateral gain >epsilon, equivalently no outgoing edges. This is the symmetric-count quotient of a finite background game, not a simultaneous switch or a fully labeled worker-by-worker career game. The pure criterion is valid for its declared one-player deviations; state counts do not count permutations of identical workers.

Compute the strongly connected components of the directed graph and label each by minimum state ID. A component is a sink iff it has no outgoing arc to another component. Singleton sink with no outgoing edge is pure. A nontrivial sink permits recurrent strict best responses and is not pure; we call it a closed cyclic component. A nontrivial non-sink SCC remains a possible transient cycle; its existence alone does not force convergence or equilibrium. No choice of a stochastic update rate, scheduler, fairness law or stationary probability is imposed.

Independent graph qualification reconstructs every vertex and edge from the forward-prefix queue, then verifies each claimed SCC by forward and reverse reachability inside the component and the acyclic condensation by topological elimination. This establishes that components are neither split nor merged and that sink labels and stationary states correspond to the entire enumerated graph.

## 3. Full closure correspondence

We preserve the M16 shock trigger: before the first change in current vacancies, no adjustment; after activation, the trigger remains on. At an active stage, from carried background state s in the current-J graph, define

    C_J(s) = {v: s can reach v on a directed path and v belongs to a sink SCC}.

Every finite directed graph has a reachable sink SCC. A pure state in the correspondence is a pure-equilibrium endpoint; every state in a reachable closed cyclic component is retained, whether or not a pure equilibrium exists elsewhere. This is a declared fast-adjustment closure assumption (enter some reachable closed class, then select an endpoint therein); it does NOT guarantee convergence in real time, include infinite non-sink cycling, or assign probabilities within a component. If no pure equilibrium is reachable, no pure-only conditioning or fictitious equilibrium replaces the class.

At t=1 source state is retained. Before activation the correspondence is the identity even if the state is not stationary. After activation each reachable selected endpoint becomes the next stage's carried state, with demand path fixed. Thus a full closure world is a persistent source/parameter/path with an entire reachable endpoint sequence. This is not a period-by-period independent redraw or an adversary who observes the focal's private outcome.

Construct the layered exact support by integer prefix dynamic programming. Let c_t(v) be number of distinct endpoint prefixes ending in v. Starting c_0(source)=1, use

    c_t(v)=sum_{s: v in C_t(s)} c_{t-1}(s),

where C_t is identity before activation. The recurrence counts endpoint histories, not the number of improvement paths inside a stage (which could be infinite due to cycles). It also describes all possible trajectories by its start/end correspondence. Counts are guarded as exact integers <2^53. They do not weight either the stage or career optimizers.

Output layers and reach summarize all prefixes. reach_states contains each activated (graph,start,end) correspondence once. Combined with the exact identities at inactive periods and the per-base/path start rows, it represents the complete layered world set. marginal contains all possible endpoint tagged kernels at each period/source/path and the exact prefix count ending there. No omitted endpoint contributes zero by assumption.

## 4. Explicit bounded selector panel

The full support is too large for naive dense robust history-tree LP enumeration (one graph alone has 113 reachable closed states over three active periods, so 113^3 possible sequences for that source/path). Rather than discard no-pure cases or claim panel optimality over full support, the executable declares three deterministic endpoint selectors before final solution:

- least: select least state ID among all reachable sink endpoints;
- greatest: select greatest state ID;
- cycle_middle: prefer cyclic endpoints if available, then select lower median by state ID; if none, lower median over all eligible endpoints.

Each selector is persistent and applied at every active period with state carry. No selector optimizes the focal's payoff or exploits specific résumé contents. State ordering is arbitrary, so these are illustrative reachable paths, not a model of measured equilibrium selection. Identical realized sequences from different selectors within a source/parameter/path are deduplicated; panel_selection preserves all three selector labels and mapping.

The panel retains all 2,160 M16 finite trajectories and adds the distinct realized closure selector trajectories. Six pools: frozen, worker_first, firm_first, closure (selector identity unknown within group), finite_joint (exact M16 three rules), and joint (finite_joint + closure panel). All condition on hidden source, path and persistent parameter; no prior. Same flex menu and M15/M16 objectives. The M16 optimizer and frozen optimizer are literally transferred to the expanded panel. Transfer support failures remain unresolved without invented continuation; feasible claims in the full bound section below use an explicitly defined completion rather than silently filling histories in transfer.

For each panel pool, known-world oracle, sparse master LP, global deterministic pricing and normalized-independent replay give certified primal and dual endpoints (tolerance 1e-7). For maximization write R objective as negative worst regret. Finite_joint must reproduce M16 joint, the three constituent conditional pools must reproduce M16, and joint panel value cannot exceed either finite_joint or closure value. These exact panel certificates do not certify the full-closure optimum.

## 5. Full-closure robust bounds, all endpoint sequences

Let F = union of M16 finite-speed worlds plus every full layered closure trajectory (not just the three selector trajectories). Panel P is a subset of F, so for each max-min objective and common cap/floor the panel certified upper bound is also an upper bound on the full problem. If panel mandate is proved infeasible, the full mandate is infeasible. Panel feasibility alone does not imply full feasibility.

For a fixed panel mixture, retain the policy on every supplied public history. To obtain an implementable policy on full support, complete at absent histories using the first available of stop, work, outside, distress, default, wait. Availability depends only on public state and cash; this is a fixed truthful completion. This completion is used only for the full-envelope witness, not the literal transfer claims.

### 5.1 Total variation coupling

Fix a source/parameter/path and one real closure-panel reference trajectory r. For each period t, let d_t(r) be maximum total variation distance between r's tagged application outcome vector (hire, flag, reject) and any reachable marginal endpoint vector, maximized over the four truthful skill/application categories. All non-application transition probabilities and per-action/outcome rewards match across these worlds. For any full trajectory at this same source/path, and any common policy, the probability of histories having diverged by period t under a sequential maximal coupling is at most

    eta_t(r) = 1 - product_{j<=t}(1-d_j(r)).

The full trajectory need not be independently resampled; the marginal maxima are merely conservative suprema. Couple the same ex ante lottery draw. Terminal E and D differ in expectation by at most eta_H. For U use discounted global flow reward range B_t and global discounted terminal range B_T (overinclusive sets including every available reward):

    b_U(r) = sum_t B_t eta_t(r) + B_T eta_H(r).

Then |U_F(pi)-U_r(pi)| <= b_U(r) uniformly over all lawful history policies pi, so also |oracle_F-oracle_r| <= b_U(r). Consequently the regret upper is regret_r+2b_U(r). For a fixed policy, any of the reference panel trajectories bounds every full trajectory of that source/path; take the tightest valid bound per metric, not an average.

### 5.2 Marginal-product replay (stronger for employment and distress)

For each source/path, period, skill and truthful action take componentwise minima and maxima of hire/flag/reject over all reachable endpoint kernels. Do not normalize these vectors: their sums can be less or greater than one. The average over marginal kernels is used solely to construct the union of possible public histories (a positive probability in any marginal gives positive average). It is not a latent-world prior. Non-application probabilities remain exact.

For any full trajectory, probability of any completed deterministic policy history equals the product of its conditional event probabilities. It lies between the products of the marginal minima and maxima along that history. These products can be propagated without enumerating the latent trajectories. Let l(h), u(h) be these lower and upper leaf weights, E(h), D(h) the terminal event indicators, v(h) the discounted history utility, and v_min a global lower bound on utility. Then

    E_lower = sum_h l(h) E(h)
    D_upper = min(1, sum_h u(h)D(h), 1 - sum_h l(h)(1-D(h)))
    U_lower = v_min + sum_h l(h)(v(h)-v_min).

The bounds hold simultaneously for every full closure realization. Since an ex ante mixture is linear in conditional expected metrics, average each policy's bounds using its support weights. Combine each lower bound with coupling by maximum, and each upper bound by minimum. Regret can use the minimum over reference oracle upper bounds minus the product-replay utility lower bound. Independently combine exact finite-speed policy metrics, then reduce over source/path classes. This yields a robust feasible value witness when cap/floor are satisfied. It is conservative because min/max at different periods/outcomes may be realized at different states, thus broadening the uncertainty, not asserting such combinations occur.

### 5.3 Candidate repair and cross-objective rescue

Outside-stop is always available at entry, with zero terminal target employment, zero distress and exact inherited discounted utility. If a candidate mixture's full distress upper exceeds its cap, reduce its weight to cap/D_upper and assign the complementary weight to outside-stop. For utility and regret compare the lower bound against outside-stop itself. No lower mandate witness is claimed solely from panel feasibility. Reuse any full-feasible candidate from the other objectives whose employment lower and distress upper satisfy the mandate. If outside-stop improves the utility lower, mix it up to the exact employment floor, preserving safety. For rescaled mixtures record the source objective and final panel weight; these reconstruct the actual policy mixture. Use tolerance 1e-10 for deterministic tie/infeasibility checks. Candidate tables retain the original per-objective attempt and final bounds retain the best demonstrated mandate witness.

This yields certified intervals for the full optimization problem (or certified infeasibility), not necessarily tight intervals. No lower-bound search over every possible policy is attempted; a large gap is an explicit limitation, not failure of the stage model.

## 6. Output and limitations

stage_graphs, stage_states, stage_edges are complete graph certificates; reach, reach_states, layers, marginal and panel_selection encode exact support plus explicit selectors. closure_trace and kernels/worlds encode only panel closure trajectories together with unchanged M16 finite trajectories. oracle and optimization certificates are panel-specific. coupling and envelope_witnesses carry full-support bound computations, candidate_bounds and full_bounds distinguish original and rescued witnesses. Four derived summaries report graph, reachable starts, exact counts vs panel worlds and career contrasts.

Initial/source selection, fixed background counts, complete knowledge of myopic stage primitives by background agents, no switching costs, shock trigger and sink closure are constructed assumptions. Focal training, outcome and employment never affect background dynamics. No convergence times, fairness or probabilistic selection, individual labor-market flow depletion, full dynamic strategic equilibrium, calibrated probabilities or causal effect is established. Counts are finite design coordinates. Methodological findings can reverse under other primitives or adjustment rules. The full-support bound results are explicit, not claims of a point-identified full optimum when their gaps remain open.
