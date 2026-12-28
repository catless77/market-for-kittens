# II-M08 mathematical specification

## 1. Inherited environment and new public state

The hidden world W=(B,M) is selected at t=0 and remains fixed through H=4. B is the base or adverse M07 structural bundle; M is its left or right market world. Both the exact transformed event kernels (hexadecimal probabilities) and cash/reward/terminal assumptions are frozen from qualified M07. Recovery=on is fixed: after entering X, the candidate has the inherited one-time external assistance attempt. We constrain ever distress D, not terminal X.

Canonical cells: matched stable/contraction pair with U0 initial skill and integer cash 0..12; stress stable/distrust pair with U1 initial skill and cash in {4,6,8,12}. These are 17 constructed context/cash cases. The extra-cost M07 context is not part of this canonical study. M07's market, structural and full uncertainty hulls and known point prior are unchanged, as are all five mandates.

The public state is (t,s,c,d,u,pb), plus the reference posterior over W. s is the existing career state (including liquidity distress X), extended by O, an outside option. c is integer cash, d=1 once distress has been entered, u=1 once assistance has been attempted, and pb=1 once a paid-in-time diagnostic has occurred. Both u and pb persist within a trajectory; d never resets.

The information and stop policies do not change the inherited wait/learn/search/work/cash/default law. A default is forced if an unemployed candidate has no affordable existing action. Wait costs one token and always exists when any of the new unemployment actions is physically affordable. The model reader asserts the exact inherited wait bridge on every frozen wait row (state unchanged, cash delta -1, upfront 1, common likelihood 1, utility .12), and the all/truthful default-mask gate is checked on every graph.

## 2. Diagnostic information

A hypothetical credible diagnostic emits one of four labels ("base_L", "base_R", "adverse_L", "adverse_R"). The words are noisy reports, not the true world. Conditional on W, the label's market dimension matches the true market with probability .80 and its bundle dimension matches the true bundle with probability .75. These two components are conditionally independent and their probabilities do not depend on career state or time.

In world order base_L,base_R,adverse_L,adverse_R, the likelihood matrix Q (rows signal, columns world) is

    .60 .15 .20 .05
    .15 .60 .05 .20
    .20 .05 .60 .15
    .05 .20 .15 .60

Columns sum to one. The likelihood of the full event is the joint probability, not a noisy probability of generalized future success. This matrix is a constructed hypothesis; it does not estimate reliability of a career report, expert or service. The actual prior is unknown except for the inherited specified hull. The uniform reference prior is a computational device.

Five nested regimes (listed weakly increasing by modeled value):

1. none: no extra diagnostic or initial signal.
2. probe_fee: optional one-time diagnostic action when unemployed with cash>=1 and pb=0. It consumes a full period, one token, leaves s unchanged, sets pb=1 irreversibly and gives utility .12-.03. It emits Q. The extra .03 is direct utility disutility; no extra token payment. Subsequent search/learning observations remain as before.
3. probe: same action as probe_fee, with utility .12, i.e. cost of spending a period and one cash token relative to other actions but no additional direct utility fee. Not costless at the horizon, not a free pre-entry signal. A candidate may ignore it or defer it in either probe regime.
4. free: one draw of exactly Q before the first period, no time/cash/utility cost, no subsequent diagnostic action.
5. perfect: free exact W revealed before first period, no subsequent diagnostic action. This is a counterfactual upper benchmark, not a practical information supplier, and is still optimized subject to the same prior hull and career/risk constraints.

The four graph families none/probe/free/perfect capture these; the probe fee variant changes utility coefficients without changing the graph. The reference prior over W remains uniform. For exogenous root observation j with conditional-world weights Q[j,i], root reference mass is sum_i Q[j,i]/4 and posterior proportional to Q[j,]. Perfect uses the identity matrix and no initial signal uses a single all-ones row. Equal reference posteriors at roots are pooled by summing conditional-world likelihoods; for canonical diagnostic accuracy all four signal posteriors are distinct. Independent checks ensure each world's root mass sums to one. The candidate does not condition actions on a true prior unknown to them.

## 3. Adaptive stopping and its limits

Separately compare stop=off and stop=on. When on, an unemployed candidate with at least one token may choose stop. It takes the whole current period, consumes one token, yields .08 utility, and transitions to career-exit state O. Thereafter O has deterministic outside_work, with utility .18 per period, net cash +1 per period and terminal outside value .10 (discounted at H). O is absorbing for this horizon: no target-career re-entry, no training/search/work actions, no recovery use in O. No stop is available directly from employment or X; X must first be recovered to U0 if assistance succeeds. Prior distress flags persist even after exiting.

The outside employment/income is a deliberately specified **hypothetical available alternative**, not a freely supplied real job or recommendation to leave a profession. It guarantees its modeled continuation once affordable; real availability and its value are unknown. Its employment is **not** counted as E, the target-career terminal employment indicator. The candidate who stops can meet a safety-only target but may fail an employment floor. There is no terminal skill value in O beyond the stipulated .10. Joining O also does not generate or remove past distress. Stopping is an option, not an obligation.

Terminal/trajectory metrics for each world are U (discounted utility with continuation values), E (terminal target career employment), D (ever liquidity distress), X (terminal distress), O (terminal outside option, equivalent to stopping because O is absorbing), P (whether an optional delayed diagnostic was used). In any world E+X+O<=1 and X<=D. O and E are mutually exclusive; D and E or O need not be. Prior-hull extrema for O and P are reported but not optimized directly. An optimum may have positive P even when the probe adds no optimal utility because it can replace waiting with no additional disutility in a tied policy.

## 4. Attainable randomized policies and information dominance

For a fixed perfect-recall randomized history policy, the action selection probabilities cancel from likelihood ratios. With a uniform positive reference prior, conditional-world history probability is 4*r_i(h)*reference_history_probability(h), where r_i(h) is the corresponding reference posterior. The production graph interns nodes by public state/time plus a 17-significant-digit four-component posterior key. Reference mass at roots may be distributed across several observed signals; it then propagates forward using reference predictive event probabilities. Markov randomization constructed from the aggregated reference occupation measures reproduces all six conditional-world metric blocks; an independent draw of a full deterministic action table before W is selected implements those occupancies (time-augmented nodes cannot recur). Thus the attainable metric vectors are the convex hull of deterministic graph policy vectors, in the specified finite mathematical model.

The policy- and information-set comparisons have explicit emulations:

- Optional probe with a fee can ignore the diagnostic and reproduce any no-signal policy.
- Eliminating the additional utility fee preserves all feasible physical trajectories and weakly increases utility, so the two probe modes have identical feasibility sets (utility is not itself a mandate).
- A free initial signal with the same Q can reproduce a delayed probe strategy by ignoring the report until the time when that strategy would acquire it. The candidate then waits, whose physical state/cash effect is exactly the same as the probe, and reads the stored report for subsequent choices. The report distribution conditional on W and the preceding public history is the same as the delayed observation when the candidate ignores it until that point. Internal memory of intended acquisition is allowed (perfect recall). The lower utility-fee case is exactly reproduced, and the positive-fee case is weakly improved. This argument would not necessarily hold for an extra cash surcharge or a signal whose law changed with history; those mechanisms are not assumed here.
- With perfect initial revelation, a randomized policy can generate an artificial signal conditional on the revealed W and ignore extra information, reproducing the noisy-signal policy. This is a Blackwell-style information ordering, with the constrained metric vectors preserved under such policy emulations, not merely an unconstrained expected-value theorem.
- Stop-on includes stop-off; all-actions includes truthful-only. Nested prior hulls make robust mandates weakly harder, not easier, and constrain the same stochastic policy.

All inequalities apply to the whole finite randomized strategy space and the given utility and E,D mandate, not to an arbitrary diagnostic if it changes incentives or physical resource allocation. No claims are made about monotonicity of the specific exit or diagnostic-use rates.

## 5. Constrained optimizer

For deterministic column j record 24 world metrics in order (U_i,E_i,D_i,X_i,O_i,P_i; i=1..4). Choose lambda_j>=0 with sum lambda_j=1 before W or any initial signal. Given fixed conditional metric vector v and prior p, E_p[v]=p·v is affine, so extremes of the prior hull occur at its supplied vertices. Phase 1 maximizes -s, s>=0 subject to E(p)>=emin-s, D(p)<=dmax+s at every vertex; s is the minimum common violation in probability units. Only if feasible to tolerance, phase 2 maximizes robust utility v-U_min with v<=U(p), original mandates, and v>=U_min=-10. Shift the reported objective by U_min and compare utility optima only where both scopes are feasible. The model gate verifies a conservative utility lower bound.

Use the general M06 small-row simplex copied identically through M07. In natural <= sign convention Wmat has minus E vertices, positive D vertices, and phase 2 minus U vertices; normalization row is zero. Nonnegative inequality dual y must satisfy sum(y_ineq)<=1 for phase-1 slack or sum(y_U)>=1 for phase-2 utility auxiliary. The normalization multiplier is free, and all policy-column inequalities follow when y0>=P(w)=max_pi w·v_pi with w=-Wmat' y.

The scalar pricing DP uses immediate conditional-world reward factors 4*r_i*l_i*discounted_reward and reference continuation values. Terminal values include all state and indicator blocks. The fee variant subtracts the additional utility fee at probe event time with the same discount and conditional-world factors. Initial signal roots' priced values are averaged with their reference probabilities, not independently maximized against different priors. Add a priced deterministic column while corrected upper minus primal exceeds 1e-7. The corrected normalization dual is P(w)+1e-9*(1+abs(P(w))), after tiny dual sign/auxiliary corrections. The resulting rhs·y (phase 2 minus 10) bounds the full randomized problem numerically. A feasible primal mixture gives a lower bound. Certified infeasibility requires the phase-1 upper<-1e-7 and a positive common slack beyond tolerance. Unresolved status, failed mass or pricing/replay checks, duplicate improving column, and excessive iterations fail closed. No belief quantization beyond floating point, no Monte Carlo. This is not a symbolic real-arithmetic proof.

Support records for phase 1 are feasibility or minimum-violation witnesses, not utility-maximizing recommendations. Only phase-2 support identifies robust utility optima. Terminal X,O,P coordinates receive zero objective/constraint pricing weight here. Their extrema are descriptive outputs, not additional mandates.

## 6. Comparisons, runway and qualification

Comparison.csv joins the independently solved scopes by fixed context/cash/action set/stop/hull/mandate or information mode. It includes adjacent information-regime differences, none-to-free, none-to-perfect, and stop-off-to-on. Axis field identifies the changed scope. Value_gain is only defined when both problems have a feasible robust optimum. The reduction in common violation and the Boolean feasibility rescue are separate. A perfect-information rescue is not assigned an artificial infinite utility gain.

Runway.csv reports first feasible tested cash, all tested cash and all feasible cash with an exhaustive flag (true only when all integers from zero through max are included). The matched grid is complete up to 12, stress sparse. No interpolation, binary search, or extrapolation.

The independent oracle imports no production R code. It validates Q by separately reconstructing both marginal signal dimensions and checking exact encodings. It enumerates the unmerged action-observation history tree including initial signal probabilities and roots, directly prices using raw conditional-world likelihood products rather than reference occupancy, and directly propagates supplied policy histories and metrics. The sequential reference posterior is used only for corresponding rule lookup. It reconstructs graph node/action/edge/terminal/root counts, validates all support, dual and solution records, output comparison and runway tables, the information and other nesting invariants, the identical probability-feasibility regions of two probe fees, and every overlapping M07 solution with no info/no stop/recovery on. Exact decoded M07 inputs are frozen; the M07 economic transformation itself is not re-estimated or independently re-verified in M08. Solver iteration and number-of-columns domains are checked, not independently replayed as implementation histories.

## 7. Limits

No endogenous congestion, strategic employer adaptation, labor-market equilibrium, actual signals' verification costs, calibrated runways, realistic outside-option access, longer-term income distribution, or personal/ethical/legal appraisal. The outside option is known, deterministic and permanent in the short model, while actual career switching and benefits arrangements are uncertain. The structural bundles and signal channel are hypotheses. The abstract inaccuracy action is inherited and not a procedure for fabricating or evading checks. A phase-I advantage on an infeasible target is distinct from a genuinely feasible utility improvement.
