# II-M06 mathematical specification

## 1. Scope, timing, feasible decisions

Inherit the observable event distributions and cash ledger from II-M05 (which bridges the synthetic II-M04 kernel). The latent world W is L or R, chosen at t=0 and fixed through H. Matched L/R=stable/contraction; stress L/R=stable/distrust. The candidate observes event identities, career state s, cash c and time. The event outcome identifies the transition, reward and resource change in the frozen event table. Market conditions themselves and the actual initial probability of W=L are unobserved.

Career state s comprises U0 (unemployed without the upgraded skill), U1 (unemployed with it), eight employment states, and X (absorbing liquidity distress). Unemployed actions: wait, learn, search, search_more, evidence_search and inaccurate_search (the last is omitted in the truthful set). Employment has work; distress has an absorbing flow. An action must be affordable upfront. No affordable unemployment action causes default. Negative post-event cash forces distress and adds the inherited entry loss. The synthetic integer token ledger, event probabilities and reward flows are inherited exactly. The canonical graph validates that removing inaccurate_search never creates a new default history relative to the all-action graph: the cheapest truthful wait is available whenever any search is affordable.

Let G be the discounted reward sum, including the M04 terminal value at H; distress terminal value is zero. Define E=1(employed at H) and X=1(distressed at H). These terminal indicators are mutually exclusive. E is neither the probability of ever finding a job nor long-run sustained employment. Cash is a binding resource, not a component of utility beyond its modeled effects, and cannot be equated to currency.

## 2. A reference-belief graph independent of the actual prior

Use positive-support reference prior p*=1/2 for graph construction, not as the assumed true probability. For observable event o with likelihoods l=P(o|L), r=P(o|R), conditional on the public state and action, the reference predictive mass and posterior are

    m = p*l + (1-p)*r
    p' = p*l/m  (m>0)

The graph includes every positive-reference-probability history, identified by (t,s,c,p). Zero-likelihood events are excluded; equal likelihood and 0/1 support boundaries are handled explicitly. No grid quantization, sampling or truncation beyond the finite horizon. Double-precision posterior keys use 17 significant digits; algebraically equivalent histories can split due to rounding and extremely close histories can round together. Claims are numerical, not interval-arithmetic or symbolic proofs.

For any admissible perfect-recall policy, conditional on a public action-observation history h, the action selection probabilities (including private independent randomization) cancel in the world likelihood ratio. Consequently the likelihood ratio is encoded by the reference posterior p(h). If mu(h) is the reference probability of h, the L probability is 2*p(h)*mu(h) and the R probability is 2*(1-p(h))*mu(h). The same relation holds after summing histories at a reference node. Aggregate a history-policy's reference action occupancy at each node and divide by reference node occupancy to construct a randomized Markov decision rule at that node (arbitrary valid rule on zero-mass nodes). Induction on time shows it reproduces reference node/action flows, hence both conditional-world expected reward and terminal indicator vectors. This argument uses the frozen event kernels: given W and the state/time/action, the next observable event law, reward and cash update depend on no other history.

Every such randomized Markov policy can be implemented by drawing a complete deterministic action table before W is chosen, independently at each node according to that policy. Each state-time node is visited at most once; thus its same reference occupancy and conditional metrics are obtained. The space of attainable six-vectors is the convex hull of deterministic graph policy vectors:

    v_pi = (U_L,U_R,E_L,E_R,X_L,X_R).

Mixtures in the outputs are ex-ante probability distributions over deterministic rules, not world-specific oracle policies. For a selected column, replay only its own reachable rules. Conditional metrics are computed by separate forward L and R mass propagation with original branch probabilities and discounted utilities; the world is never resampled or revealed.

## 3. Prior ambiguity and decision constraints

For a fixed rule or ex-ante mixture with metric vector v and any actual initial prior p in [a,b],

    U(p) = p U_L + (1-p) U_R
    E(p) = p E_L + (1-p) E_R
    X(p) = p X_L + (1-p) X_R.

These expressions are affine in p, so endpoint checks are exact in the mathematical model. Maximize min(U(a),U(b)) subject to min(E(a),E(b)) >= e and max(X(a),X(b)) <= x. The objective and both probability constraints may bind at different endpoints. This is a fixed-policy worst-prior objective, not per-period adversarial switching, not pointwise optimization separately for every prior, and not a Bayesian distribution over priors.

The full interval [0,1] requires each conditional world's criterion. [0.25,0.75] is illustrative, not evidence-based. Point [.5,.5] recovers a known mixture belief. The five mandates are unconstrained, zero distress, 5% employment and zero distress, 10% employment and at most 10% distress, 20% employment and at most 50% distress. All are synthetic preferences.

## 4. Feasibility and robust utility as two linear programs

Let lambda_j >= 0, sum lambda_j=1, and B be the matrix of six-vectors. Let E_k and X_k denote the endpoint mixture outcomes, k in {a,b}.

Phase 1 maximizes -s, with s>=0, E_k >= e-s, X_k <= x+s. The minimum common slack s is in probability units; s>0 certified means no policy mixture can satisfy the original constraints. It is not necessarily the slack required on either individual constraint in isolation. Phase 2, only when phase 1 is feasible to tolerance, maximizes v-U_min with v<=U_k and v>=U_min, keeping the original constraints. U_min=-10 is strictly below attainable utility on the admitted design; the baseline gate checks a conservative flow/terminal lower bound. This shift permits nonnegative auxiliary variables. Reported objectives restore the shift.

Both masters have a normalization equality, probability inequalities and (phase 2) utility inequalities. Let A_j=(1, W v_j), where W collects the signed endpoint rows and its first row is zero. Let b be the rhs (1,-e,-e,x,x[,10,10]). Let y be a dual vector, unrestricted in its first component and nonnegative elsewhere. The auxiliary column enforces sum(y_ineq)<=1 in phase 1 and sum(y_utility)>=1 in phase 2. Every deterministic policy column requires y0 >= -sum(y_q*(W v_j)_q). Thus a single exact scalar pricing DP at weights w=-W' y gives the maximal necessary normalization dual:

    P(w) = max_pi w' v_pi.

At a reference node the discounted conditional-world edge reward has reference coefficients 2*p*l*rwd for L and 2*(1-p)*r*rwd for R. The DP sums the weighted immediate contributions and reference continuation values, then maximizes over feasible actions. Terminal contributions are the same world factors times utility, employment and distress. Any negative weights are allowed. Add a maximizing policy to the restricted master if the corrected global upper gap exceeds tolerance; seeds optimize utility, each world's utility and employment, and negative distress. The final normalized dual y0 is set to the priced value plus 1e-9*(1+abs(price)), after correcting tiny dual sign/auxiliary violations. The resulting rhs·y (phase 2 minus 10) bounds the full randomized problem numerically. A restricted primal feasible mixture gives a lower bound. Independently recomputed pricing, primal feasibility and bound gaps must agree within 1e-7; certified infeasibility additionally requires a strictly negative phase-1 upper bound below -1e-7. Fail closed on unresolved feasibility, excessive gap, duplicate improving column or iteration limit. Ties in pricing use 1e-12 tolerance; reported bounds are not machine-certified interval bounds.

## 5. Comparators and data contract

The discrete menu includes distinct inherited M05 metric vectors for mixed design priors and both adaptive/frozen modes, with eligible action set. Pure-prior designs are excluded because they lack dual-world support and their counterfactual rules are not defined. Each mixed-prior M05 rule is fixed when evaluated under an alternative actual prior. Restricted mixture uses the convex hull of these frozen vectors; global independently solves the reachable randomized-policy space. The menu is a baseline input: exact copies and vector reconstruction are checked; original M05 policies are not replayed by M06. Scope status NO_MENU_POLICY is only a discrete menu result. INFEASIBLE_CERTIFIED for menu applies only to its hull; for global it applies to the whole modeled randomized space, to tolerance. All-action dominance over truthful is weak by set inclusion, not an assumption that inaccurate style yields extra utility.

Every solution row is joined by case/set/interval/mandate/scope, phase rows add phase, and support/dual rows add column/row. A phase-1 feasible witness need not maximize utility. Only the phase-2 support identifies the utility optimizer; an infeasible phase-1 support attains the best common violation. The raw_rc, iteration counts and number of columns are algorithm breadcrumbs; raw_rc is the uncorrected normalization residual, not an independent certificate. Node indices are producer-local identities. The verifier qualifies structural domains and consistent node mapping but does not independently reconstruct those implementation diagnostics.

## 6. What remains outside the model

No endogenous vacancies, entry, matching or wage formation; no employer strategic adaptation; no dynamic market state, emergency borrowing, recovery after distress, family transfers, skill depreciation or long-term job mobility. No utility for wealth, individual risk preference or variance except the specified constraints. No ethical, legal or reputational costs beyond synthetic losses already inherited. No empirical transition estimation, likelihood ranges, confidence intervals, or priors on market states. Neither the support of an optimal mixture nor equality of optimal values proves uniqueness or rules out another equally good inaccurate policy. A model optimum with fabricated claims would be a conditional economic hypothesis, not practical or ethical endorsement.
