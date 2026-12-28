# II-M12 — Sensitivity, interactions and decision frontiers

## 1. Baseline and estimand

M11 supplies the four-period tagged-entrant decision model, M10's strategic slices and the M08 restricted-master simplex. Preserve those sources unchanged under baseline/m11. The original 51 cases under no diagnostic (510 solutions, 51 history graphs, 752 oracle rows) are reproduced against the frozen tables, with no change to the original assumptions or solver. Full M11 document is included at baseline/m11/MODEL.md.

The decision problem is a perfect-recall finite-horizon partially observable process, with a persistent unknown strategic environment w. The entrant chooses only truthful actions. An environment inherits seven fixed rival counts and the employer regime from one of M10's admitted pure equilibria after removing a tagged low-type entrant. There are 108 source slices, of which 95 admit one or more pure equilibria and 13 are excluded; 244 tagged origins deduplicate structurally to 88 environments (2–14 per market). No weights or probabilities over these 88 are assumed. No-pure and mixed-equilibrium worlds are not modeled; omissions constrain the ambiguity set.

All public-state dynamics, earnings, retention, truthful effort, evidence, cash, separation, distress/recovery, terminal value and baseline information channel are inherited from M11 except the following designed coordinates: H, outside flow reward, training success probability, training cash cost, screening pass scale, relative diagnostic accuracy and diagnostic utility fee. Cash and utility are distinct constructed units, no currency/month inference. The entrant starts unemployed, low-skill, not evidence-ready, cash b. Horizon H counts action periods and terminal target employment; changing H changes both opportunities and accumulated cash needs and the observation time of terminal employment. The frozen tree already accepts arbitrary finite H, but its original reader validated H=4. The M12 wrapper reads the canonical M11 configuration, explicitly validates H∈{3,4,5}, and overrides only the six named dynamics; screen scale enters the queue separately. Every H is independently verified.

## 2. Screening stress

We vary **conditional pass severity**, not the share of dishonest applicants and not the efficacy of a real background check. For each admitted source environment reconstruct the exact representative queue primitives. Write p_i,f_i for pass and flag probabilities conditional on being screened, for all six active type/action categories. At scale k∈{.75,1},

    p'_i = k p_i
    f'_i = f_i + (1-k)p_i/4
    rejection'_i = 1 - p'_i - f'_i.

Thus 25% of lost pass mass is classified as flagged rejection, 75% as unflagged rejection. Both truthful and inaccurate rival categories receive the same transformation, so this is a harsher/noisier selection stress, **not** an improvement in discrimination. Every original w is retained, no dedup based on new probabilities. Rival counts, application weights, intake loads and employer budget/evaluation times are fixed. Reinsert tagged L/H with basic/evidence action; run exact queue with changed p' for all categories. Stopping at capacity depends on pass, so focal hiring probability is not simply old hire times k. Convert expected focal cell hires and flags to per-person probability by cell count. The conditional retention of truthful entrants remains unchanged. 704 kernel rows = 2 scales × 88 worlds × 4 truthful focal combinations. Reference forward-prefix queue uses independent enumeration rather than producer's backward queue.

This is a fixed-rival post-admission counterfactual. Changing selection severity would generally change strategic incentives, equilibrium composition or employer policy; those feedbacks are deliberately frozen. It is not a new game solution, and no stress scale asserts actual screening behavior.

## 3. Declared design (fixed before outcome solving)

Canonical design digest: f5749e9ce31b846d392a8cbac213f5316fd049a55e81d2d4fbd41db707b0f5e0 (SHA-256 of config/design.csv). This is an internally fixed, reproducible design, **not** a publicly registered protocol.

| Panel | Cells | Design |
|---|---:|---|
| Benchmark | 51 | All original M11 markets/cash cases, no diagnostic, original parameters |
| Factorial | 96 | 3 anchors × full 2^5 crossed factor grid, H=4 |
| Horizon | 42 | 2 anchors × H∈{3,4,5} × integer b=0..6 |
| Information | 32 | 2 anchors × b∈{4,6} × accuracy∈{.50,.65,.80,1} × fee∈{0,.10}, three diagnostic modes |
| Fallback | 28 | 2 anchors × b∈{4,6} × outside flow reward from 0 to .36 in .06 steps |
| Total | 249 | 313 distinct case/mode graph records; no cell frequencies |

Factorial anchors: low_heavy_J1_B20 (small vacancy/tight budget), high_heavy_J2_B26 (M11's detailed runway case), low_heavy_J3_B26 (larger vacancy/looser budget). They intentionally span different structural settings; the anchors are not representative or random samples of the 12 markets. Each anchor has 32 complete cells.

| Factor | Low | High | M11 baseline |
|---|---:|---:|---:|
| Initial cash b | 4 | 6 | case-dependent |
| Outside flow utility y | 0 | .36 | .18 |
| Training upgrade probability | .35 | .90 | .65 |
| Training cash tokens | 1 | 3 | 2 |
| Screening pass scale k | .75 | 1 | 1 |

Crossed design independently varies training efficacy and cash cost, includes full interactions (reported first and second order; all higher-order cell combinations retained). The screens reflect known scenario conditions in each solve. Horizon and information use the first two anchors; fallback uses the latter two. Outside stop reward .08, net cash +1 per O period and terminal outside value .10 are fixed even at y=0. Zero outside flow is not absence of the option. Training disutility remains −.15 independent of cash cost. Probe always costs one period and one cash token; “zero fee” eliminates the additional utility fee only. Accuracy 1 perfectly identifies the high/low *class* relative to the midpoint of the market's low-basic hire extrema, not the actual environment. Accuracy .5 is an uninformative negative control. Free relative signal precedes the first action; paid probe is optional, at most once. Baseline other parameters and the career mandate (.15 terminal E floor, .10 ever-distress ceiling) fixed.

No factor probabilities are assumed. Parameter settings are known to the optimizer in each case; the policy is reoptimized rather than held constant. This is conditional sensitivity, not cross-parameter robust policy optimization. The finite crossed design explores all 32 combinations of the selected bounds at each anchor; not all points in a continuous parameter box, other market compositions or omitted worlds. Identical configurations in separate panels are retained to support declared comparisons, not treated as independent measurements.

## 4. Objectives and certificates

Full simplex ambiguity over w: ex-ante private randomization among deterministic perfect-recall policies. Let U_w,E_w,D_w denote expected discounted utility, probability of terminal target E, and probability of ever entering distress, respectively. Maximin maximize min_w U_w. Career mandate adds all-world E_w≥.15 and D_w≤.10. Feasibility phase minimizes nonnegative common violation s such that E_w≥.15−s, D_w≤.10+s; a positive certified minimum means mandate infeasible, and no original-mandate value or witness is reported. Minimax regret minimizes max_w(U*_w−U_w), where U*_w is optimal with w known under the corresponding full/full_no_exit menu and no mandate. Internally optimize negative regret (higher is better).

Menus: basic (truthful basic search), evidence (+evidence-building and evidence search), full (+genuine training), full_no_exit (full without stop). All other legal state-specific actions inherited. Benchmark/factorial/horizon solve all four menus at no diagnostic; fallback and information solve the matched full/full_no_exit menus, information across none, probe_relative, free_relative. Regret only for full/full_no_exit. Compare regret only across information modes **within the same case/menu/oracle**, not across outside menus with different oracle. No inaccurate focal action in any pool.

M11 frozen pricing solver evaluates weighted linear metrics by exact full-history dynamic recursion, then iteratively generates deterministic policy columns for restricted master LP. Dual global pricing upper bounds certify optimum within numerical tolerance 1e−7. Independent verifier uses a normalized-reference-probability tree and independent backward pricing, reconstructs all public state transitions, replays reachable history rules including mixtures, checks primal feasibility, dual signs, global price, and both phase certificates, and re-solves the known-world benchmarks. All panels use same solver and verification structure. This is numerical qualification of a finite model, not verification of model realism.

Nested contrasts use intervals from certificates, not arbitrary policy-witness action counts. If objective value in menu A is [L_A,U_A] and in nested menu B is [L_B,U_B], true difference is enclosed by [L_B−U_A,U_B−L_A]. Set eps=1e−6 utility units (decision classification tolerance, not statistical precision). Labels:
- GAIN_CERTIFIED if both feasible and lower difference > eps.
- EPS_EQUIVALENT if both feasible and upper difference ≤ eps (nested menus ensure nonnegative true difference).
- UNRESOLVED_NEAR_EPS otherwise, no forced classification.
- FEASIBILITY_RESCUE or INFEASIBLE_BOTH for mandate status changes/absence of both original objective values.
A feasible-to-infeasible nested change is rejected. Slack bounds derived independently from the phase-one bounds on maximized −s. Contrast on slack is A minus B, positive reduction. This distinguishes expansion of the feasible set from utility improvement and from merely a different witness.

## 5. Analytic immediate fallback frontier

When b≥1, stopping immediately has known utility

    J_exit(H,y) = stop_reward + y sum_{t=1}^{H-1} delta^t + delta^H terminal_outside.

No strategic probabilities enter it. Define gap Δ(y)=V_full(y)−J_exit(H,y)≥0 because immediate stop is an available policy. Certified interval is [L_full−J_exit,U_full−J_exit]. Classify strict gain over immediate exit if lower gap>eps, immediate exit eps-optimal if upper gap≤eps, otherwise unresolved. Cash zero gives UNAVAILABLE_AT_ROOT. Strict gap means some contingent policy improves on immediate exit; it need not search immediately or exclude later exit. Eps-optimal means the immediate-exit policy is within tolerance of optimum, **not** that it is uniquely optimal or a recommendation to abandon a career.

Under fixed other parameters, Δ(y) is nonincreasing: every deterministic policy's linear coefficient in y is expected discounted outside-flow periods, no greater than the immediate-stop annuity. Subtracting J_exit makes every per-world policy gap nonincreasing; mixing, taking min over w, and maximizing over the unchanged policy set preserve this ordering. The verifier checks the adjacent sampled interval ordering. The fallback panel reports the last tested strict-gain point and first tested eps-optimal point. This brackets the eps switch within the chosen grid; no exact continuous boundary or uniqueness claim. Higher outside rewards do not change target employment directly.

## 6. Factorial effects and switches

Within an anchor metric F is represented by a certified interval from value, slack or nested contrast. For a main effect f, for each fixed context of the four other factors subtract low from high. For two factors f,g, for each fixed context of the three others take the difference of high-minus-low f at high g minus that at low g. Average the resulting 16 or 8 interval contrasts across contexts with equal design weight; this is descriptive arithmetic, not an expectation over labor-market conditions. Propagate bounds with correct signs (lower positive terms minus upper negative terms; reverse for upper). Report min of context lower bounds, max of upper, and counts of positive (>eps), negative (<−eps), eps-zero, unresolved contexts. Seven metrics: full maximin utility; full mandate slack; outside maximin option value; evidence and training slack reduction; full mandate feasibility indicator; gap over immediate exit. 3 anchors × 7 metrics × (5 main+10 pair)=315 effect rows. Opposite signs in different matched contexts demonstrate parameter interactions even where a mean is close to zero. Equal weighting is not empirical probability and no Sobol/inferential index is claimed.

All 240 matched factorial low→high pairs (3×5×16) include labels for full mandate feasibility, immediate exit, evidence/training mandate contribution and outside maximin contribution. Thus both changes and nonchanges are explicit, not selected examples. Horizon runway is first feasible among every integer b=0..6, no extrapolation above six.

## 7. Data schema and qualification

| Output CSV | Contents |
|---|---|
| design | case ID, panel, market, cash, H, six sensitivity coordinates |
| slices, origins, worlds | exact M11 source admission and fixed-rival provenance |
| kernels | pass scale + tagged queue probabilities and screening inputs |
| oracle | case/menu known-world utility optimum |
| graphs | case/mode tree sizes |
| solutions | case/menu/mode/objective bounds, status, slack and selected conditional witness summaries |
| policy_metrics | objective witness metrics and first action probabilities by environment |
| certificates, dual, support | phase-wise lower/upper/gap/price, dual rows, policy mixture weights |
| columns, rules | deterministic policy world metrics and reachable history rules (initial cash distinct from node_cash) |
| contrasts | nested menu/signal comparisons with certified intervals and classifications |
| exit | exact immediate-fallback value and robust gap interval/classification |
| exit_frontiers | sampled outside reward switch bounds for four market/cash contexts |
| runway | exhaustive integer cash grid and first tested feasible point by market/H/menu |
| factorial_metrics | interval metric rows for every factorial cell |
| factorial_effects | signed first/second order contrast intervals and context signs |
| factorial_switches | all matched factor pairs with classification changes |

Tests independently reconstruct canonical design coverage; compare original M11 selected tables and all 51 no-diagnostic case solutions, graphs and oracles; verify both screens via separate queue algorithms; reproduce the 313 history graphs, full primal/dual certificates and all support policy metrics; and reconstruct the seven reporting tables using relational matching and explicit corner differences rather than the production signed-vector algorithm. Files and predecessor manifest are hashed. Full run and report must reproduce all 21 CSVs byte-for-byte on the qualified host/R version. No human peer review or empirical/live qualification of M12 is claimed.
