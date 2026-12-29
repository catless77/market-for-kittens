# The Market for Kittens IV — IV-M16
## Institutional incentive alignment, budget-balanced transfers and conditional choice

2026-12-29 · Constructed comparative experiment · Exact rational certificates

### Executive finding

IV-M15 showed that the private employer-surplus maximizing reliability technology can differ from the technology maximizing joint welfare. IV-M16 asks whether that disagreement can be resolved by a voluntary, budget-balanced sharing mechanism with no outside subsidy.

The answer depends critically on the institution. Across the focused experiment, sharing only the reliability bill is insufficient. Broader fixed surplus sharing can make the welfare-preferred tier acceptable relative to the employer's no-sharing outside option, even while preserving both workers' incumbent worst-case guarantees in many cases. But the same mechanism, when uniformly available across competing tiers, also makes alternative tiers more privately attractive. Every previously accepted candidate-tier case fails a stronger continuous-domain challenge to match a known admitted rival while retaining near-reference welfare.

This separates a **negotiated contract that all parties may accept** from **a rule that aligns the employer's endogenous institutional choice**. The first is sometimes possible; the second is not established by the first, and the blanket sharing rule is insufficient in the certified cases. All conclusions are conditional on the specified constructed game and transfer regime, not real labour-market estimates or policy recommendations.

### 1. Scope, frozen predecessor, and switch cost

Installed IV-M15 is pinned at repository HEAD 2ff0bd9a5c93ce3c933bb385fe8319eec5383355. Its complete directory including earlier references is embedded byte-for-byte; source-check verifies II-M27, II-M38, IV-M01 through IV-M15. The unrelated existing Paper V worktree material is not modified.

The five reliability modes, five scenario groups, three fee curves, review schedules, strategic rules, reservations, risk caps and exact physical moments remain unchanged. As in IV-M15, coarse, medium, fine and exact cost w_jκ, with weights 0, 0.2, 0.6 and 1, respectively. Their rate-error radii are 0.005, 0.0025, 0.001 and 0. Off fixes both nominal and delivered rate to zero; its real resource cost is now τ, separately varied over 0, 0.00025, 0.00075, 0.002 and 0.005.

For all 8 IV-M15 precision prices κ, all 5 off costs τ, and 15 group–technology combinations, use the frozen certified gross tier upper bounds and re-evaluate the exact selected witnesses after the new off cost. Every source witness remains admissible for this sensitivity range. The full no-sharing reference private employer supremum lies in [F_L,F_U], and the no-sharing joint supremum in [J_L,J_U]. Their envelopes use the max of the respective mode lower bounds and upper bounds. A tier is a possible welfare maximizer iff its upper is at least the maximum known lower; a unique retained tier has strict interval dominance. No finite-bank witness alone is called a unique optimum.

The incumbent worker comparison protects the worst-case utility of each actor in the deterministic highest-employer-margin **selected reference witness**. This is not a guarantee relative to whichever unknown exact employer optimum might ultimately be selected, nor state-by-state Pareto improvement. The actor-specific floors are computed independently from the raw ledger. The other comparison uses the inherited zero reservation margins for both workers.

### 2. Two signed, budget-balanced commitment-transfer regimes

Let h be the same signed fixed transfer to each worker. A positive h is a signing payment from the firm; a negative h is the hypothetical voluntary contribution of each worker to the firm. It is fixed before the uncertainty realization and does not vary by action or profile; therefore it cancels in every unilateral deviation, preserving the inherited pure-response relations. A resource cost c is paid once to implement the selected tier. For a particular realization and profile,

    F_net = F_pre − c − 2h,
    W_A = W_A,pre + h,
    W_B = W_B,pre + h,
    J_net = J_pre − c.

Thus F_net + W_A + W_B = J_net within a common scenario; we do NOT assert equality of their separate worst-case minima. The firm and joint resource cost are counted once each in their distinct accounts. No money enters from an external actor. An equal, bounded fixed transfer is an intentionally narrow transfer structure; unequal transfers, action-contingent bonuses, bargaining protocols, liquidity constraints and real contractual restrictions are not modeled.

The original signing cap K=1/5 remains the upper endpoint of h. The new lower endpoints are:
- Bill-only: h_min = −min(K,c/2). The total worker contribution b=max(0,−2h) cannot exceed the actual reliability bill.
- Broader surplus sharing: h_min = −K. Contributions may exceed that bill, but each worker must still meet their guaranteed utility floor and the common transfer magnitude cap.

Given two actor-specific floors a,b and a cooperative contract with pre-transfer worst worker margins W_A,pre and W_B,pre, the smallest eligible h is max(h_min,a−W_A,pre,b−W_B,pre). It maximizes the firm margin for this fixed physical contract subject to the worker guarantees. The admissibility conditions include h≤K, worker floors, nonnegative net F and J, universal cooperative weak pure response with no alternatives, all risk and productivity conditions, and inherited quality and fee semantics. For each admitted contract, a least-charge alternative is also computed: the largest h satisfying the firm acceptance floor and the upper cap. That interval precisely characterizes the admissible signed transfers for this fixed contract; it is not an optimization across the physical design space.

There is a useful exact bill-only impossibility certificate. For any feasible net contract with h<0 and −2h≤c, setting h=0 without charging c gives gross firm margin at least the original net F, raises both worker margins, and preserves equilibrium and gross J. If h≥0, retain h and remove c. Thus a cooperative or productive bill-only contract maps into an admitted original unsigned-transfer contract in the same tier with gross F no smaller. Any frozen unconditional gross employer upper below the required net employer floor excludes the whole bill-only tier. The cost-conditional IV-M15 upper is NOT substituted for this unconditional bound.

### 3. Conditional acceptance and continuous rival challenge

Main price roster: κ∈{0.0005,0.001}, τ∈{0,0.00075,0.002}, all 15 group–technology combinations, all possible IV-M15-reference welfare maximizing tiers at those costs. For each tier, both transfer regimes and both worker-floor choices are tested. The objective is to retain at least α=0.99 of the reference welfare supremum and strictly exceed the reference no-sharing employer supremum by ε=0.000001. There is no assumption that the reference remains the social maximum after expanding the feasible transfer set.

Strong thresholds use F_U+ε and αJ_U; weak thresholds use F_L+ε and αJ_L. In each, the joint threshold is strengthened by the firm floor plus the sum of the actor-specific worker floors. This strengthening is necessary: the worst-case minimum of the common-scenario sum is at least the sum of the individual minima. A cooperative witness meeting strong floors certifies acceptance against the true no-sharing private optimum plus the strict margin and true 99% welfare requirement. Exclusion at weak floors proves not even the easier condition can be fulfilled, including in the larger productive screen. A gap between them would be reported unresolved, not as evidence of infeasibility.

The search first reoptimizes the fixed transfer for previously certified physical contracts in the tier, then solves exact cooperative cells at candidate qualities. For a quality cell [l,hq], use the optimistic fee at l and mandatory quality interval [hq,1]. Project every weak pure profile over the mandatory delivered rectangle using inherited IV-M14 successive elimination. At all four corners, require some qualifying profile with worker deficits and signed lower endpoint bounded by K, and projected firm feasibility at the optimistic cost and required transfer. If a corner has just one candidate profile, its deficits and firm inequalities must be satisfied by the SAME transfer as every other forced corner, including across different scenarios. This valid cross-forced necessary condition materially tightens the productive outer set. Optional disjunctive common-transfer constraints remain relaxed, so a nonempty necessary set is not proof of actual feasibility. The weak pure profile implications have strict complements; weak ties are not broken in favor of the designer. Where the productive necessary set is empty, the full quality cell is excluded. Physical quality caps use the joint floor plus the real expense. Exact cooperative cells enforce common h across all scenarios and all corners and exclude every other pure response throughout the closed rectangle. All leaves, rate pieces and schedules are independently checked; depth-limited open leaves would be reported as unresolved.

Private acceptance is not global tier-choice alignment. For each accepted target-tier contract, examine the two frozen IV-M15 reference witnesses (firm and joint) in each other tier, optimizing their signed fixed transfer under the same rule and the identical actor floors; impose ordinary net firm and joint participation, not the target's welfare-retention requirement. This finite bank can prove that a particular offered contract is dominated, but cannot prove there is no better contract in its tier.

The stronger challenge takes the best admitted known rival firm margin R* and asks whether ANY physical target-tier contract under the same rule and worker floors can match it while retaining 99% of reference joint welfare. Weak firm floor is exactly R*, not R*+ε: even a tie would invalidate a strict exclusion. Weak joint floor is the max of αJ_L and R* plus the two worker floors. Strong thresholds use R*+ε and αJ_U with the same guarantee strengthening. The same full continuous quality proof covers the target tier. If the weak set is excluded, even a hypothetical different near-reference-welfare target-tier contract cannot privately beat or tie the known feasible rival. This is stronger than finite-bank comparison and rules out that target tier as a private optimum at the specified welfare retention and guarantee floors for a uniformly available sharing rule. If a strong witness were found it would beat only the known rival, not establish global optimality over every other possible contract. We do not impose the target welfare floor on competitors; an institution enforcing such a floor globally would be a different mechanism.

<!-- BEGIN COMPUTED RESULTS -->

### 4. Quantitative findings

**600** no-sharing sensitivity references; **372** conditional acceptance decisions; **171** additional known-rival challenges. All dispositions use exact rational evidence.

Positive tested prices only (7 per group–technology combination; 105 cases per switch cost):

| Off-switch cost τ | Off unique employer tier | Coarse unique | Medium unique | Fine unique | Exact unique | Unresolved/tied tier |
|---:|---:|---:|---:|---:|---:|---:|
| 0.00000 | 105 | 0 | 0 | 0 | 0 | 0 |
| 0.00025 | 60 | 0 | 0 | 0 | 30 | 15 |
| 0.00075 | 45 | 0 | 0 | 0 | 60 | 0 |
| 0.00200 | 15 | 0 | 0 | 6 | 75 | 9 |
| 0.00500 | 0 | 0 | 15 | 6 | 84 | 0 |

Conditional acceptance, across all candidate welfare tiers at the two main prices and three main off costs:

| Transfer rule | Worker floor | Accepted | Excluded | Unresolved |
|---|---|---:|---:|---:|
| bill_only | reservation | 0 | 93 | 0 |
| bill_only | incumbent | 0 | 93 | 0 |
| surplus | reservation | 93 | 0 | 0 |
| surplus | incumbent | 78 | 15 | 0 |

The 90 group–technology–price–cost contexts generate 93 welfare-candidate-tier cases, because a pair of tiers cannot be separated in one context per main off cost. Each candidate is tested independently; this is not 93 independent observations.

| Price κ | Off cost τ | Surplus sharing with incumbent worker floors: accepted | Excluded | Unresolved |
|---:|---:|---:|---:|---:|
| 0.00050 | 0.00000 | 14 | 2 | 0 |
| 0.00050 | 0.00075 | 14 | 2 | 0 |
| 0.00050 | 0.00200 | 14 | 2 | 0 |
| 0.00100 | 0.00000 | 12 | 3 | 0 |
| 0.00100 | 0.00075 | 12 | 3 | 0 |
| 0.00100 | 0.00200 | 12 | 3 | 0 |

- 186 analytical bill-only exclusions; 259 independent weak-cover leaves for the remaining acceptance tests.
- Among the 171 accepted contracts, the least required total worker contribution for the specific admitted contract ranges from 0.026068 to 0.088109 normalized units. 171/171 require more than the reliability bill even at the least-charge endpoint of the specific contract. This is not a global minimum contribution across all possible contracts.
- 171/171 accepted fixed witnesses are strictly dominated on employer surplus by an admitted alternative tier under the same transfer rule and identical actor-specific floors.
- Reoptimizing over the entire welfare-candidate tier at the weaker inherited welfare threshold and a firm floor equal to the admitted rival produces 171/171 exact exclusions, 0 witnesses beating the known rival, and 0 unresolved challenges (2,392 cover leaves). Thus the rival finding is not merely a comparison of fixed witnesses.

<!-- END COMPUTED RESULTS -->

### 5. Interpretation and limits

Cost sharing alone solves a financing problem, not an opportunity-cost problem. In the focus roster, the reference employer's private surplus alternative is stronger than even the target tier's unconditional gross firm bound. Giving the employer the entire implementation bill cannot overcome that. A broader voluntary contractual transfer reallocates existing joint surplus and can make a specified near-welfare-optimal contract privately attractive relative to the original menu, with nonnegative reservation-relative worker margins and in many cases both incumbent guarantees intact.

However, if the same broader transfer rule becomes available for alternative institutions, the private outside option changes. The admitted rivals need not themselves retain high joint welfare. The certified continuous challenges show that the target tier cannot match these rivals at near-reference welfare in all the accepted cases, even under the weaker thresholds. The distinction between bilateral acceptance and competitive endogenous selection is essential. The results are not a universal mechanism-design impossibility theorem; they concern equal bounded noncontingent transfers in this frozen menu and specific robust targets.

Off-switch engineering cost is not incidental: it can overturn IV-M15's firm-preferred mode without changing the welfare-preferred mode over much of the specified range. The cost values and magnitude cap are hypothetical normalized ledger units, not currency, percentages of pay, empirical willingness-to-pay estimates, or a recommendation that employees contribute compensation to employers. The model omits legal, ethical and bargaining-distribution constraints. No compulsory levy is assumed. The guarantee comparison protects each actor's separate robust utility in the selected reference contract, not all realized states. Dynamic employer learning, mixed equilibrium completeness, actual market competition and endogenous risk technology remain outside this milestone.

A natural closing experiment for Paper IV is a tier-contingent or global welfare-floor institution: restrict the sharing opportunity itself to verified welfare-compatible contracts and investigate whether endogenous participation, verification expense, and alternative tiers undo its incentive alignment. Then freeze the model and prepare a reviewable working paper instead of expanding the parameter space indefinitely.

### 6. Reproduction and related work

Seven exact CSVs contain the reference sensitivity envelopes, conditional acceptance decisions and quality proofs, least-charge intervals and rival diagnostics, and known-rival target challenges with their continuous-domain covers. The primary solver and independent raw-ledger verifier use distinct coefficient orderings and independent cross-multiplication/convex disjunction logic. Verification covers both actor guarantees, fees, resource cost, signed transfer bounds, raw profile ties, strict floors, no external transfers, and exact reference upper provenance. The synthetic fixtures test incompatible common transfers across forced scenarios and optional corner cost accounting; 24 compiled semantic mutants and 12 evidence-tamper probes complement the raw proof replay and exact seven-CSV regeneration.

The model is related to transferable-utility bargaining and participation constraints, but does not select a Nash-bargaining solution. See Galichon, A., Kominers, S. D., and Weber, S. (2019), “Costly Concessions: An Empirical Framework for Matching with Imperfectly Transferable Utility,” Journal of Political Economy 127(6), 2875–2925 (the transferable-utility special case provides the additive accounting analogy); and standard principal–agent participation/incentive constraints. Neither literature reference supplies the constructed economy's assumptions or proves these numerical results.

The installer verifies the complete frozen predecessor chain and performs full qualification before copying. It never writes to the existing milestone directories, stages, commits or publishes.
