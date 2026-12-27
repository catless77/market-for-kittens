# II-M14 — mathematical specification

## 1. Estimand and inherited model

For an observable context c, let W(c) be the admitted Cartesian joint ambiguity set from M13. World w encodes original strategic environment and one persistent pair (training success, screening pass scale) from {0.35,0.65,0.90} × {0.75,1}. All six pairs are considered possible; no prior or time-varying adversary. Public cash, training cost, fallback payoff, horizon (four periods), event observability, hiring/retention kernels, rival composition and queue mechanisms are unchanged from M13. Information mode is none (no extra diagnostic), though actual observed history still informs future actions. True training and verifiable skill evidence are distinct. No focal false résumés.

A deterministic column pi is a public-history-contingent policy. An ex ante lottery lambda on columns is independent of the hidden world. For each world, replay gives E_w(lambda) = Pr(terminal employed), D_w(lambda) = Pr(ever financially distressed), U_w(lambda) = expected discounted utility including terminal payoffs. The other M11 metrics and first-action probabilities are preserved for replay. These are linear in lambda. Distress is the inherited ever-event flag, not merely terminal insolvency or running out of cash at the end of period four. Utility is in constructed units, **not lifetime earnings**, not wages alone.

Define jointly attainable guarantees from the same lottery:

- e(lambda) = min_w E_w(lambda)
- s(lambda) = -max_w D_w(lambda)
- u(lambda) = min_w U_w(lambda)
- g(lambda) = min_w [U_w(lambda)-O_w] = -max_w [O_w-U_w(lambda)].

O_w denotes the known-world optimum for the **full** menu, including outside exit. Unlike M13 (which used a menu-specific reference for full_no_exit), M14 uses the same full-menu oracle across all menus, including full_no_exit. Therefore menu-comparative regret includes opportunity costs of menu restrictions. It is not directly interchangeable with M13's no-exit regret. Every menu is nested within full; O_w independently computed by one-hot utility pricing and checked against M13. No regret calculated relative to a different information condition's optimum.

## 2. Declared design and scope

Contexts and parameter pairs copied verbatim from M13. 30 public contexts: 24 factorial, 6 central, across three anchor scenarios (low_heavy_J1_B20, high_heavy_J2_B26, low_heavy_J3_B26), cash 4/6, costs 1/3 and outside reward 0/0.36 in factorial; cost 2, outside reward 0.18 centrally. All four nested/related menus in each context for employment frontier: basic, evidence (truthful portfolio investment), full (adds training), full_no_exit (full except stop action). No presumed ordering between evidence and full_no_exit. Hidden bank sizes 24/48/72 by scenario. In six central contexts only, also solve six exact-parameter groups (strategic environment remains hidden), full menu. 120 joint hidden context/menu pools + 36 conditioned pools = 156.

Six distress caps d ∈ {0,0.025,0.05,0.10,0.25,1}; four employment floors t ∈ {0,0.05,0.15,0.25}. At every cap and pool, solve max e subject to D_w ≤ d for all w, then classify all four floor decisions via certified max e. d=1 is no effective cap. All pools have a zero-distress witness (wait four periods with initial cash >=4).

At caps 0,0.10,0.25, for all feasible tested floors, solve max u and max g subject to E_w ≥ t and D_w ≤ d for all w. Scope: full hidden menu across all 30 contexts; additional menus only in six central contexts; all 36 central conditioned full-menu pools. No utility/regret values synthesized for infeasible cells or untreated pools. At the six central hidden full-menu contexts, solve additionally a positively weighted score at every feasible floor among 0 and 0.15 at the same three caps. Report E-D envelope on a 0.005 mesh for visualization, with exact expression valid continuously. All grid choices were made before solve; inherited parameters are not calibrated population distributions.

## 3. Linear program and global certificates

Let m(lambda) = (e,s,u,g). For each objective choose nonnegative weights a over these four metrics, at least one positive. Employment = (1,0,0,0), utility = (0,0,1,0), regret = (0,0,0,1), balanced = (1,1,0.25,0.25). The balanced weights are declared numerical illustration, not elicited preferences; utility and regret trade off against probability units. Both utility and avoidance of regret enter, including their correlation; these are not independent statistical constructs.

We solve max a·m(lambda) subject to the all-world cap/floor and sum lambda=1, lambda>=0. For every positive-weight metric j introduce hypograph variable z_j >=0, with actual guarantee z_j + ell_j and ell=(0,-1,-20,-40). The shifts follow the inherited finite utility bound (-20,20), probability bounds, and the difference of two utilities. The objective is sum a_j z_j + a·ell. Each hypograph row bounds z_j + ell_j by the appropriate signed per-world linear metric, including -O_w for g. Because weights are positive on introduced coordinates, the attained optimal hypographs equal the actual worst-world guarantees. Unused metrics still replayed and reported.

In generic master form A(lambda) + H z ≤ b, first row sum lambda=1. The column-generation algorithm retains the M11 deterministic policy pricing and M13 row-restricted simplex loop, with a new multi-hypograph dual. For fixed master column pool, solve the restricted LP. Project inequality dual masses to nonnegative, ensure sum of multipliers on every hypograph auxiliary ≥ a_j, and compute w = -A^T y in world-metric space (the simplex equality row has zero A before summation row is set to 1). Globally price max_pi w·v(pi) via full dynamic programming on the public history tree. Set free equality multiplier to price + 1e-9(1+|price|). This makes y feasible for *every deterministic column*, not just generated columns. Full upper bound = y·b + a·ell. Lower bound = actual weighted guarantee of the replayed support mixture. Gap target 1e-7; independent verifier enforces primal/domain, all rows, global price, and gap. The restricted LP may use row generation internally; its dual is lifted to all rows with omitted multipliers zero and checked. No speed claim. Only exact used support policies delivered; not all generated columns.

To classify a target t at cap d, compare max-employment primal lower L and dual upper H: FEASIBLE_WITNESS if L>=t-1e-10; INFEASIBLE_CERTIFIED if H<t-1e-6; otherwise BOUNDARY_UNRESOLVED. The first is a numerical feasibility statement. No ambiguous cell is silently treated as feasible/infeasible. A shared column pool ensures the max-employment witness is available for feasible constrained U/g solves. The verifier derives the complete set of problems/statuses independently and refuses missing problems.

## 4. Continuous two-dimensional employment–distress envelope

Let f(d)=max e(lambda) with D_w≤d for all w. The attainable downward-closed set in (d,e) is convex because lotteries mix all world metrics linearly; f is concave, nondecreasing. All cap-specific upper certificates support f *at every d*: if the solved cap is d_i, bound is H_i and beta_i is the sum of its nonnegative cap-row dual multipliers, then

    f(d) <= min(1, min_i[H_i + beta_i(d-d_i)]).

Only b's cap RHS changes, not policy feasibility columns, dual signs, auxiliary rows or global pricing. The dual is therefore valid even where a different cap binds.

For each solved cap i, replay yields actual worst distress delta_i and guaranteed employment e_i=L_i. A mixture of witnesses i,j using weight q has D≤(1-q)delta_i+q delta_j and E≥(1-q)e_i+q e_j (possibly strict because worst worlds differ). This provides a feasible lower hull, the maximum of all single witnesses with delta_i≤d and all pairwise lotteries satisfying d. With one cap constraint, an optimal convex combination of the finite witness guarantees needs at most two supports. In numerical code, clamp delta_i to [0,d_i] only within verified primal tolerance. This improves the lower bound compared with mixing the declared caps. Upper and lower expressions apply over the continuous interval [0,1]; the 201-point CSV/plot samples those expressions. Observed mesh gaps are not a proven maximum gap over the continuous domain. We do not claim exact enumeration of breakpoints, extrapolation beyond the ambiguity set or universal continuous parameter coverage.

At each cap, separate epsilon-constrained utility and regret programs use fixed employment floor t. Their witnesses need not be Pareto efficient in all four dimensions because ties can be dominated. Positively weighted witness is distinct: if another policy weakly improves *all* four guarantees and strictly improves metric j by delta, its score improves at least a_j delta. It remains feasible for the original t,d. A certified upper-lower gap epsilon bounds any such improvement by epsilon/a_j (plus numerical tolerance). This supplies a quantitative non-dominance certificate at the solved witness, not a proof of exact arithmetic or exhaustive enumeration of the four-dimensional Pareto frontier. Reported “max_dominating_*_improvement” fields are mathematical gap/weight quantities conditional on numerical certificate tolerances, not extra decimal precision. Declared 1e-6 practical comparison tolerance exceeds all Pareto gaps.

## 5. Disclosure comparison

Among six central contexts, exact training success and screen scale are disclosed at entry, with six possible groups p. For one scalar maximin guarantee (E, U, or negative regret g), subject to the same all-world E,D constraints, the regime optimum is min_p group optimum: choose one policy for each observed p, then evaluate the worst group. It is feasible iff every group feasible. Lower and upper are minima of group bounds; common oracle and caps/floors maintained. No prior over groups. This decomposition is **not** used for the balanced multi-guarantee score: min/sum over groups need not commute. Parameter revelation is not full strategic-world revelation. Score comparisons use the same per-context units and shared reference, never pool unrelated contexts.

## 6. CSV schema and independent qualification

Keys:

- oracle: context_id, environment; known_world_optimum (full menu).
- pools: context_id, group, menu; mandates flag, graph worlds/nodes. "mandates" flag denotes constrained utility/regret scope, not feasibility.
- solutions: pool keys + cap, floor, objective; lower/upper/gap and actual four guarantees (distress/regret displayed positive).
- certificates: solution key; pricing value, iterations and restricted column count.
- dual: solution key + row; RHS and multiplier for full row set.
- support: solution key + column; positive mixture mass.
- columns: pool keys + column, environment; all nine M11 metrics and first-action probabilities.
- rules: pool keys + column, t, path; reachable public state, action.
- feasibility: pool keys + cap,floor; status.
- supporting_lines: pool keys + cap; attained worst distress, lower, upper, slope of global cap upper line.
- envelope: pool keys + 201 mesh caps; lower/upper/gap (witness hull and minimum supporting line).
- feasibility_counts: menu/cap/floor; 30 hidden contexts with counts by status.
- menu_gains: context_id/cap/from/to; paired certified gain interval and classification (basic→evidence, evidence→full, no-exit→full). Strict if lower gain>1e-6; no material gain if upper≤1e-6; otherwise unresolved. Nonnegativity established by menu containment.
- disclosure: central context_id/cap/floor/objective; statuses, scalar bounds and paired gain interval/classification, including infeasible/unresolved cases.
- tradeoffs: pool key/cap/floor; utility optimum versus regret optimum, actual paired employment/distress and objective sacrifice/reduction.
- pareto: central hidden full pool/cap/floor; positive weighted witness, gap/weight coordinate improvements conditional on all other coordinates no worse.

Independent verifier imports only reference implementations from frozen M13/M12/M11: reconstruct exact queue and augmented bank; build normalized reference-probability graph separately from production raw-likelihood graph; replay deterministic policy rules and check all columns; derive full LP rows by individual coordinates; check every support, target, dual auxiliary, global dynamic pricing and bound, without invoking producer optimizer. Recompute known-world oracle and M13 matching mandate results; check all expected keys, coverage and statuses. Independent report reconstruction uses scalar pairwise lotteries, independent grouping and comparisons. Analytic toy demonstrates exact optimum and multiple hypographs; semantic mutations test missing/wrong rules, support, cap/floor, dual, pricing, values, statuses and derived reports. Fresh full solve reproduces sixteen canonical CSVs byte-for-byte in isolated directory.
