# II-M07 mathematical specification

## 1. Four persistent worlds and three observable contexts

The hidden variable W=(B,M) is selected at t=0 and remains fixed through horizon H. B is a structural bundle (base or adverse); M is the left or right market world in the corresponding M05 pair. The candidate observes actions, observations, career state, integer cash, recovery eligibility and time, but neither W nor the actual initial prior. The baseline uses the exact M05 event distributions captured by II-M06. The matched pair is stable/contraction and the stress pair is stable/distrust. Both market and structural uncertainty are persistent; nothing is adversarially resampled per action.

Canonical contexts:

| Context | Pair | Initial state | Known search cash surcharge | Search utility surcharge |
|---|---|---|---:|---:|
| matched | stable/contraction | U0 | 0 | 0 |
| expensive | stable/contraction | U0 | 1 | .02 |
| stress | stable/distrust | U1 | 0 | 0 |

All have H=4, and enumerate integer initial cash 0..12. U0 and U1 retain the M05 meanings: unemployed without/with the upgraded skill. The expensive context modifies the known upfront cost and cash delta of every search-family action by one token and subtracts .02 from its modeled utility reward. This is a separate observable context rather than a hidden cost that would leak structural world identity upon payment. Costs of non-search actions do not change. The comparison between stress and matched confounds market pair and initial skill by design; it is not an identified skill treatment effect.

The adverse bundle simultaneously reduces three transition components:

- Training in U0: multiply probability of reaching U1 by .65, transferring the removed mass to U0. Training in U1 is unchanged.
- Search-family actions: multiply all non-none observations (including rejection, early exit and entry) by .75; transfer the removed mass to the none observation. This modifies access opportunity rather than conditional admission or screening; applies equally to truthful and inaccurate search actions.
- Work: multiply probabilities of retained employment outcomes by .8. Allocate removed mass to existing unemployment outcomes proportional to their original probabilities in that market world; if their summed mass is zero, assign to the first existing unemployment branch in source order. The original state-dependent rewards and resource changes are retained on each observed branch.

Mass is conserved separately in every world and every event group. These are coherent joint alternative transition laws, not independent interval perturbations of each row. They do not assert that every derived utility or constraint is monotonic under the perturbation. The base bundle multipliers are exactly one. All reward and resource changes for an observable branch are common across hidden worlds; thus observing them does not reveal a hidden cost beyond the ordinary event observation. Event tables retain human-readable decimals and exact double-precision hexadecimal likelihoods; the independently verified hex values are used to reconstruct rule keys without decimal-parser roundoff.

## 2. Liquidity, recovery and the risk estimand

Inherit M06's action feasibility and M05's cash accounting. Unemployed actions: wait, learn and the four search-family actions. Inaccurate_search is omitted in the truthful set. Employment has work. If no unemployed action is affordable upfront, default takes a full period, forces cash=0 and X, and incurs the inherited entry loss. Negative post-event cash forces X and the same additional entry loss. The cheapest truthful wait ensures that removing the inaccurate action does not change default availability.

The complete public control state is (t,s,c,d,u), with career state s (including X), cash c, d=1 if X has ever been entered, and u=1 if an assistance attempt has already occurred. d is absorbing as an indicator even when X itself is not absorbing. Initially d=u=0. Distress state X carries no cash. Under recovery=off only distress flow is available in X (absorbing). Under recovery=on, if u=0 in X, an additional action recover is available:

- consumes one full period; utility reward -0.30 whether successful or not (waiting in distress gives -0.20);
- sets u=1 irrevocably; no second attempt in the trajectory;
- succeeds with probability .65 in the base bundle and .35 in the adverse bundle (independently of L/R conditional on B), transfers five tokens and returns to U0;
- failure leaves X and zero cash.

The grant is an externally modeled hypothetical transfer, not a loan, promise of entitlement, or loss of skill inferred from evidence. Return to U0 is a conservative specification because the inherited X state does not preserve skill. Further default after recovery is possible; the flag d remains 1. The model does not permit assistance before entering X, does not fund the transfer from employers, and does not model repayment, eligibility rules, or interpersonal obligations.

Terminal metrics are discounted cumulative utility U (same M04 continuation value, X zero); E=indicator of employed at H; D=indicator of ever entering X by H; X=indicator of being distressed at H. E and X are disjoint, D and E need not be! D>=X always. The chance of experiencing distress and not being distressed at the horizon is E[D-X], unconditionally; it does not count all successful assistance attempts if later distress recurs. We constrain D rather than X so successful assistance cannot automatically undo a safety breach. This restores M06's terminal-distress metric exactly when recovery is off.

## 3. Reference belief and randomized policy space

Use a uniform, positive-support four-world reference prior r=(1/4,...,1/4). If likelihood vector l(o) corresponds to an observation conditional on public state/action, the reference predictive mass is q=sum_i r_i l_i and posterior r'_i=r_i l_i/q when q>0. Equal-likelihood observations over positive support preserve the posterior, and zero-reference-mass events are excluded. Intern the public state including d and u and a 17-significant-digit key for the four reference posterior components. No sampling or quantized grid. Keys are floating-point; this is not a symbolic proof or numerical interval arithmetic.

As in M06, for any fixed perfect-recall randomized history policy, the action-selection probabilities cancel in relative world likelihoods. For every history h, conditional-world history probability is 4*r_i(h)*reference_history_probability(h). Reference state/action occupancy summarizes such history policies. Markov randomization constructed from the aggregated reference occupation measures reproduces each world's conditional expected metrics; then an independent draw of a deterministic action table before W is selected implements those occupancies (time-augmented nodes cannot recur). Thus the attainable metric vectors are the convex hull of deterministic graph policy vectors, in the mathematical finite model.

Each column has sixteen coordinates (U_i,E_i,D_i,X_i; i=1..4 in the order base_L,base_R,adverse_L,adverse_R). A common mixture over columns applies before any W or prior is known. Conditional metrics are computed by separate world-probability propagation along the selected rule. The controller does not observe W, infer it with certainty without an observation, or switch policy according to the true prior.

## 4. Prior polytopes

In world order above, the vertex sets are:

- point: (.5,.5,0,0).
- market: (.25,.75,0,0), (.75,.25,0,0).
- structural: both market vertices plus (0,0,.25,.75), (0,0,.75,.25). Arbitrary convex combinations permit arbitrary mixture of the two bundles, with left-market probability in [.25,.75] within either bundle if it has positive probability.
- full: all four unit vectors.

The sets are nested. For each fixed conditional metric vector v and prior p, E_p[v]=p·v is affine; the extrema over each convex hull occur at its vertices. No credibility weights or empirical bounds on priors are assumed. In particular full ambiguity means robustness to each of four **selected** worlds, not arbitrary labour-market conditions.

Maximize min_p U(p) subject to min_p E(p)>=emin and max_p D(p)<=dmax. All five M06 mandates are retained, including the unconstrained criterion. Utility and each risk/benefit may bind at different prior vertices. Additional terminal-distress and nonterminal-distress recovery extrema are descriptive outputs, not optimization constraints.

## 5. Constrained optimizer and certificate

For columns v_j, choose lambda_j>=0, sum lambda_j=1. Each world metric vector is their convex combination. Phase 1 maximizes -s with s>=0 and E(p)>=emin-s, D(p)<=dmax+s at every vertex; s is the minimum common probability-unit violation. Only phase-1 feasible problems proceed to phase 2: maximize robust v-U_min with v<=U(p) at all vertices, original constraints and v>=U_min=-10. Shift the reported objective by U_min. The model gate verifies a conservative lower bound on utility.

The small-row two-phase revised simplex is inherited verbatim from M06; the specialized masters now have normalization plus 2K or 3K constraint rows, K=number of prior vertices. In natural <= sign convention Wmat has rows minus E vertices, positive D vertices and (phase 2) minus U vertices, and zero normalization row. The nonnegative inequality dual vector y must satisfy sum(y_ineq)<=1 for the phase-1 slack auxiliary or sum(y_U)>=1 for the phase-2 utility auxiliary. The normalization multiplier is free. Maximizing over the entire deterministic policy space at weights w=-Wmat' y gives pricing function P(w). All policy inequalities hold if y0>=P(w).

Scalar pricing uses weighted conditional-world immediate rewards (4*r_i*l_i*discounted_reward) and reference continuation values. Terminal values use the same reference factors, including ever/terminal distress indicators. Add a priced deterministic column whenever corrected upper-minus-primal exceeds 1e-7. The normalization dual becomes P(w)+1e-9*(1+abs(P(w))) after correcting tiny sign and auxiliary dual violations. The rhs·y (phase 2 minus 10) is the corresponding numerical global bound. Feasible primal mixtures and corrected upper bounds must agree within 1e-7. Certified infeasibility additionally requires phase-1 upper<-1e-7 and a positive common slack beyond tolerance. Ties at 1e-12 use first maximizing action; all claims are floating-point numerical certificates, not formally verified real-arithmetic bounds. Any unresolved status, invalid probability, or failed pricing/replay gate stops the run.

The unused X coordinates have zero objective/constraint weight; they remain important for interpretation. Support rows for phase 1 are feasibility or minimum-violation witnesses, not utility-maximizing recommendations. Only phase 2 identifies certified utility-maximizing mixtures.

## 6. Runway and qualification

For each context, set, recovery availability, prior hull and mandate, evaluate **every** integer cash value from zero through the configured maximum. Report first feasible cash, number of feasible cash values, exact list of those values, and any adjacent feasibility reversals. No binary search, monotonicity assumption, interpolation, or extrapolation. A missing first_feasible value is bounded by the tested grid. In the canonical design no adjacent reversals are observed; that is numerical evidence, not a theoretical claim for general assistance schemes.

The oracle does not import production code. It independently checks the event transformation and exact encoding, expands an unmerged action-observation history tree, and verifies all pricing bounds by propagating raw conditional-world path likelihoods (without using belief aggregation in the pricing recursion). It uses the sequential reference posterior only to look up supplied rule keys, and replays selected histories with fixed-world probabilities. Thus it can detect restrictions or numerical errors in producer graph pricing. The oracle also reconstructs unique graph node/action/edge counts, verifies all support, dual and solution records, exhaustive runway aggregation, nesting over policy and prior sets, and overlap with M06 at the matching base-only point/market priors, no recovery/surcharge. Iteration and column-count diagnostic domains are checked, not independently reconstructed as algorithm histories.

## 7. Limits

No endogenous hiring, employer screening response, wages, feedback, aggregate labor demand, entry competition, utility risk preferences, endogenous grants, recovery without assistance, or real-world calibration. The bundles and expenses are constructed sensitivities, not empirical ranges, and the short horizon is selected for executable exhaustive checks. Inaccurate résumé action is an inherited abstract counterfactual, not a description or optimization of real-world falsification techniques. The model does not assert ethical/legal or practical desirability of any such action.
