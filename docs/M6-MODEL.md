# M6 — Conditional comparative incentive identification regions

Version 0.6.0; 2026-12-27. See Amendment 005. This is a bounded counterfactual accounting experiment, **not an estimate of conduct-specific returns or a classification of mentors**. W truthful/honest, G materially ambiguous/grey (not established deliberate fabrication), B deliberate material deception/black (requires affirmative independent substantiation in empirical work), U unresolved. These are conduct strategies, not identities; the nomenclature does not imply any cost, collection or loss ordering. Prices, anonymity, complaints, and outcomes do not by themselves establish conduct. Neither the M5 roster nor tariffs contain conduct-specific outcome observations. The methodological starting point is extremizing a functional subject to explicit restrictions (Horowitz & Manski 2006, https://doi.org/10.1016/j.jeconom.2005.02.007); our restrictions are synthetic rather than established population restrictions. Empirical partial identification would require defensible data and restrictions.

## Unit, admission and common exposure

Read one complete M5 output directory with exact 96 main cells, ten M5 stress cells, 10 domestic specialty memberships and six specified seeds per cell. Validate coverage, factor grid, evidence snapshots, roster join, RUB currency, enrolment/funnel/cash accounting, salary/payment and royalty consistency; record bytes and MD5 of each consumed file (integrity receipts, not source authentication). The independent M5 verifier remains the higher upstream arithmetic check. M5 specialty memberships may overlap; never pool counts or amounts. Each counterfactual uses the *same* M5 world, not endpoints obtained by independently varying worlds. Observed public tariffs and labour-source anchors enter only through M5's synthetic output, with all inherited limitations.

For seed-world with enrolled count n > 0, define in RUB per enrolled engagement (including non-placements): F=(upfront+recurring)/n; A=assessed_post/n; C=collected_post/n; D=delivery/n; V=F+C; common royalty r from the M5 scenario. q0=C/A if A>0; undefined if A=0 (the corresponding term is zero). A is modeled assessed exposure, not a lawful receivable, actual maximum bill, or actual realized salary. With n=0 no per-engagement quantity is defined; emit NA and withhold universal comparisons for incomplete domains. M5 synthetic reference contribution is (1-r)V-D. Use no direct class-specific fees, costs, acceptance, retention or collection observations.

For practice j in {W,G,B}, define conditional contribution

```
pi_j = (1-r)*(F*f_j + A*q_j) - D*k_j - V*l_j
```

f = fixed receipt multiplier; q = realized fraction of the common assessed contingent exposure; k = delivery cost multiplier; l = incremental expected accountability-related burden as share of **baseline** gross receipts V. A, enrollment, opportunity, currency, common royalty and time horizon are held fixed. This is not actual profit: no incremental cash-timing discount beyond M5's horizon, genuine legal liability, detection probability, taxes, general operating overhead, or observed sanctions. Differential loss is normalized to zero for W, not a claim that truthful providers face no disputes or costs. The baseline point is M5's synthetic contribution, not a measured truthful mentor.

## Assumption families (all synthetic)

| Axis | Main-box restrictions | Additional stress |
|---|---|---|
| Fixed receipts | matched f_W=f_G=f_B=1; variable f_W=1, f_G,f_B in [.75,1.25] | — |
| Contingent collection | unrestricted q_G,q_B in [0,1]; no_advantage 0<=q_G,q_B<=q_W | local: q_G,q_B in q0 +/- .15 clipped to [0,1] |
| Delivery cost | parity k_G=k_B=k_W (exact shared latent value); overlap k_G,k_B in [.25,1.5]; ordered_savings k_G in [.65,1], k_B in [.25,.65] | reverse_order k_G in [.85,1.25], k_B in [1.25,1.75] |
| Incremental loss | none l_G=l_B=0; zero_floor l_G in [0,.5], l_B in [0,1]; material_floor [.10,.50], [.25,1]; higher_floor [.25,.75], [.50,1.25] | — |
| W-reference uncertainty | point q_W=q0, k_W=1; flex q_W=q0 +/- .10 clipped, k_W in [.85,1.15] | — |

For A=0 use algebraic placeholder q0=0 to parameterize the zero-coefficient block. l_W=0 and f_W=1 throughout. Aside from shared constraints, blocks and strategy parameters are freely variable over their specified bounds. No probability measure over ranges, no economic optimization by agents. Costs may be lower, unchanged, higher, or reversed; the directional savings box is an explicit hypothesis, not a definition of G or B. Loss floors test what would follow if a substantiated incremental expected accountability burden were at least a stated level, not actual probabilities, sanctions or advisable enforcement levels. The main 2*2*3*4*2 design has 96 boxes; 3 fixed supplementary OAT boxes include local post, reverse cost and both jointly. Every box crosses the full M5 design (including its 10 stress cells), without selecting convenient seeds or worlds.

## Exact bounds and robust implications

For ordered pair i-j, define delta_f=f_i-f_j, etc. Then

```
Delta_ij = (1-r)*(F*delta_f + A*delta_q) - D*delta_k - V*delta_l.
L_ij = min Delta_ij, U_ij = max Delta_ij (over the same feasible box).
```

Each term's scalar extrema are attained at feasible vertices of an interval, equality set, or bounded order polytope. Coefficients F,A,D,V and (1-r) are nonnegative. For independent parameters, difference endpoints are x_i,lo-x_j,hi and x_i,hi-x_j,lo. In delivery parity the difference is exactly zero regardless of W-reference uncertainty; simply subtracting independent marginal cost ranges would be incorrect. For ordered q with W range [a,b], G-W or B-W spans [-b,0], while B-G spans [-b,b]. All block extrema can be simultaneously attained for each specific pair because the blocks are separable. Direct feasible witnesses are executable on every fixture; independent Ruby enumeration checks the entire emitted experiment. The resulting continuous within-world pairwise intervals are sharp conditional on these exact assumptions; extrema for different contrasts need not be jointly attainable. Absolute contribution intervals are computed separately and must not be subtracted to manufacture pairwise differences.

For each contrast G-W, B-W, B-G: L>0 strict positive dominance; U<0 strict negative dominance; zero boundaries (tolerance 1e-7 RUB) yield weak dominance including a possible tie; [0,0] tie; L<0<U ambiguous. NA/incomplete scenarios do not support universal dominance. A practice is uniformly weakly/strictly best only if it meets the corresponding sign criterion against *both* comparators in every world in the stated scope. Worst-case relative regret compares the paired upper advantages of the other practices and zero within that finite scenario domain; it is not a forecast or actual decision recommendation.

## Accountability threshold

Remove the differential loss term from the pair and compute its exact upper bound P. For i in {G,B} versus W, an incremental burden of at least max(0,P) RUB per enrolled engagement is necessary and sufficient **as a common lower bound in this separable fixed-world model** to remove a strictly positive incremental incentive for the alternative under every other parameter in the box. If V>0, divide by V to express a fraction of baseline gross. With V=0 and positive threshold, no finite fraction suffices; with zero threshold, fraction zero. World maxima within a cell/scope give common sufficient thresholds (RUB and fraction thresholds are separate); no threshold corresponding to B-G is recommended. These are stress-test quantities for governance discussion, not estimates of actual losses, compliance advice, legal sanctions, or mechanisms for individuals to exploit. No inference about whether the threshold is attainable in practice.

## Aggregation and mandatory sensitivity

- 6,360 admitted seed-worlds; 99 assumption boxes; 1,888,920 paired evaluations, 314,820 cell-level paired hulls (3 contrasts * 99 * 106 * 10). `cell_bounds.csv` includes min seed lower/max seed upper, attaining seeds, descriptive means of seed endpoints, completeness and governance thresholds. Means are descriptive, not policy-population means or confidence bounds.
- `market_bounds.csv` takes min lower and max upper over all cells/seed worlds for each specialty and scope (main, stress, all), witnesses, classifications and threshold maxima. These finite-world hulls bound the union of within-world identification regions; they need not themselves fill that union. `absolute_contribution_bounds`, `uniform_preference` and `universal_preference` report separate absolute, pairwise and cross-specialty tests, not headcount-weighted pooling.
- For each specialty and pair, main design of 96 M5 cells x 96 M6 boxes = 9,216 cells, use the lower hull, upper hull and width separately. For any endpoint y (or width), first-order = Var(E[y|factor])/Var(y), total-order = 1 - Var(E[y|all other factors])/Var(y), computed as deterministic equal-cell finite-design variance decomposition. Eleven factors (six inherited M5, five M6). These are sensitivity to the chosen finite design, not posterior probabilities, frequencies, or real importance measures. Near constant design (range <= 1e-12 relative to max scale) or incomplete design yields undefined sensitivity; no fabricated share. Complement with all separate M5 stress and M6 OAT box results and nested/coupled restriction tests.
- `empirical_identification.csv`: actual prevalence, comparative profits, collection and costs, accountability losses, and equilibrium effects remain NOT_IDENTIFIED. M6 cannot derive expected real returns, actual probability of misconduct or real-world policy effects from public prices and roster. To narrow such bounds would require conduct definitions with independent coding, reliable matched outcome/contract/cost data, defensible sampling and restrictions. The original questionnaires remain valid possible sources. No public claims about named people from these outputs.

## Reproduction

Base R only. `Rscript --vanilla run-m6.R results-m5 results-m6` (output must be new or empty). M5 generated first; explicit actual-input corruption tests and independent Ruby verifier for existing output. All config and M5 consumed evidence receipts copied into output. No network during execution; original M0–M5 sources and outputs conserved. See qualification receipt for executed gates, not just planned work.
