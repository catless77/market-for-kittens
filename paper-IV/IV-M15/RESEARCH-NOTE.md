# The Market for Kittens IV — IV-M15
## Endogenous implementation precision and institutional reliability

2026-12-29 · Constructed comparative experiment · Exact rational bounds

### Executive finding

IV-M14 identified a robustness price for error in executing team compensation. IV-M15 asks whether its employer can avoid that price by switching the team-payment channel off or by selecting a more precise execution technology, and whether such precision is worth its real resource cost.

Under the specified finite institutional menu, the hard off switch is the unique employer-surplus maximizing tier in all 15 cases at every strictly positive tested price. In contrast, the joint-welfare optimum favors better execution at sufficiently low prices and switches back to free coarse execution at high prices. At a price of 0.001, four of 15 joint-welfare cases select the intermediate precision tier uniquely, while eleven select coarse execution. This reveals a conditional divergence of employer and total-surplus incentives. It does not imply actual employers ought to turn off team rewards.

All results are conditioned on a costless hard-off switch, hypothetical constant resource prices, the frozen constructed game and pure-profile screen. A positive nominal reward is not necessary for the enabled channel to be selected: the enabled branch still includes nominal zero, with the original IV-M14 leakage at positive uncertainty radius. This is intentionally distinct from guaranteed zero delivery.

### 1. Frozen scope and precision technology

At admission, installed predecessor IV-M14 resides at repository HEAD d34db9ffa1405721719ee730dfe9500fe92312ed. Its entire directory, including nested IV-M13 and earlier references, is embedded unchanged; source checks inspect II-M27, II-M38 and IV-M01 through IV-M14. No prior result is recalibrated.

Preserve all five context groups, three fee curves, four schedules, strategic rules, reservation accounts, quality range, risk caps and exact physical payoff ledger. Only the delivery technology of the existing team reward changes. As in IV-M14, p is the nominal pool, s the nominal team coefficient, q0 the guaranteed quality, k the common signing transfer to each worker. The allowed rate range is [0,0.05].

Select one of five modes before nature realizes uncertainty:

| Tier | Delivered rate | Radius | Cost weight w |
|---|---|---:|---:|
| Off | Exactly 0, and nominal s = 0 | 0 | 0 |
| Coarse | Clipped interval around s | 0.005 | 0 |
| Medium | Clipped interval around s | 0.0025 | 0.2 |
| Fine | Clipped interval around s | 0.001 | 0.6 |
| Exact | Exactly s, including s = 0 | 0 | 1 |

For enabled modes, the delivered interval is [max(0,s−δ), min(0.05,s+δ)]. At s=0 and δ>0 the rate can still be positive. The old Cartesian uncertainty [q0,1] × delivered rate remains intact. Off is a separate structural institution, not simply a nominal zero rate in the coarse channel. Exact is an idealized technology, not a practical promise of perfect execution. The weights represent hypothetical increasing marginal precision costs; no empirical cost data are asserted.

The price κ is the normalized real resource cost of the exact tier, and c_j(κ)=w_jκ is charged once. This is NOT a transfer to workers and does not change any unilateral payoff differences. Let F and J be the worst-case gross employer and two-worker-plus-employer surplus margins relative to inherited reservations. Their net margins are

    F_net = F − c_j,     J_net = J − c_j.

The same expense appears once in each accounting metric, not twice in the joint account. We require both F_net and J_net ≥ 0 in addition to the complete inherited participation, productivity, nonharm and false-victim constraints. The employer funds the technology; no subsidy or cost-sharing is modeled. Both independently optimized objectives reoptimize p, s, q0, k and the review schedule when the mode or price changes.

### 2. Bound construction and real resource costs

At fixed mode j and price κ, maximize gross F with J≥c_j and F≥c_j, or maximize gross J with F≥c_j and J≥c_j, then subtract c_j from the resulting objective. Simply subtracting cost from a gross welfare optimum while ignoring firm participation would be wrong: many IV-M14 welfare witnesses have firm margins below even a small positive precision bill.

For off, the frozen IV-M13 firm benchmark certifies an upper on the zero-rate subset; its maximizing lower witnesses at rate zero attain the same bracket. The zero-rate welfare benchmark directly supplies its welfare upper and lower. For exact-enabled, reuse the unrestricted IV-M13 benchmark upper. For the other three modes, use the corresponding IV-M14 robustness-radius benchmark upper. These are valid gross upper bounds because the positive-cost participation constraints restrict the frozen feasible sets; they need not be tight after restriction.

For each price and tier, revalidate all candidate witness margins under the actual delivery rectangle and exact fee. If an admitted witness closes the inherited bound within 0.00001, no new upper proof is necessary. Otherwise solve the cost-conditional problem. Search fixed quality with the inherited quality first, and cover the full quality domain if needed, partitioning the nominal rate into the inherited closed affine pieces. The inherited optimistic productive-screen necessary conditions require at every mandatory corner a qualifying weak pure response plus worker participation and firm threshold; all potentially pure responses anywhere in the rectangle satisfy the allowed flags and optimistic gross floors. Full lower witnesses require unique CC throughout the actual rectangle and both net margins nonnegative. At any quality leaf, either independently check exclusion at the cost-conditional objective threshold or explicitly inherit the unconditional source upper. The global upper is the tighter of the source upper and aggregate leaf bound.

The off mode has precisely zero nominal and delivered rate; the exact mode has a zero-width delivered interval but retains continuous nominal s. The independent raw verifier checks that distinction, provenance of the precise frozen benchmark, every gross margin, the single cost deduction, both net participation conditions, fee, false-victim cap, and every new conditional-quality leaf. For each tier, a cooperative lower and a productive upper bracket either screen's true supremum. The bounds do not assert equality beyond tolerance.

### 3. Menu envelopes and continuous price bands

The predeclared prices are 0, 0.00005, 0.00010, 0.00025, 0.00050, 0.001, 0.002, 0.005. There are 15 group–technology combinations × 5 tiers × 2 objectives × 8 prices = 1,200 tier-price decisions.

For each case, objective and price, the full menu lower L=max L_j and upper U=max U_j bracket the true menu optimum. Tier j can be excluded if U_j<L. Equality is not exclusion; a unique remaining tier is a certified choice. In particular, selection of an incumbent does not alone identify the true maximizing tier. Coarse and off are free regardless of κ. The remaining three modes have positive cost weights. At κ=0 all are free; the precision-class label is by weight, not realized payment.

Define B_paid and B_free as the respective best net objectives in the two classes. Subtract the free upper from the paid lower for a conservative lower bound on the gain of precision, and the free lower from the paid upper for a conservative upper. Only a strictly positive lower or strictly negative upper certifies a class preference.

Price increases have two effects: a larger direct charge and a smaller feasible gross set because both participation floors weakly rise. At any interior κ of a band [l,h], the gross lower witness for tier j at h remains feasible, and its net value is G_L,j(h)−w_jκ. The low-price gross upper G_U,j(l)−w_jκ is a valid bound for the entire band. If the high-price feasible lower of one tier strictly exceeds the low-price upper of a rival at both endpoints, the affine difference is strictly positive throughout. This removes the rival uniformly; no interpolation of the exact optimum or ranking between grid points is assumed.

Because free tiers are constant and every positive-weight tier has a nonincreasing net optimum, the sign of the gain of precision cannot increase with κ. Thus the last tested strict precision-class gain and first tested strict free dominance bracket the transition wherever both are observed. This is a conservative interval, not an exact willingness-to-pay threshold.

<!-- BEGIN COMPUTED RESULTS -->

### 4. Quantitative findings

**1200/1200** tier-price decisions certify an absolute gap at most 0.00001. 1090 use the frozen unconditional bounds directly; 110 use new conditional covers (3,006 leaves). There are 240 menu envelopes, 210 continuous closed price bands, and 30 break-even accounts.

At each price, the counts below report the sufficient strict comparison of the best precision-weight-positive class against the best free class. At price zero, all tiers are actually free; “precision strictly better” then means a technology comparison, not willingness to pay.

| Price κ | Firm: precision better | Firm: free better | Firm: unresolved/tie | Welfare: precision better | Welfare: free better | Welfare: unresolved/tie |
|---:|---:|---:|---:|---:|---:|---:|
| 0.00000 | 0 | 0 | 15 | 15 | 0 | 0 |
| 0.00005 | 0 | 15 | 0 | 14 | 0 | 1 |
| 0.00010 | 0 | 15 | 0 | 13 | 0 | 2 |
| 0.00025 | 0 | 15 | 0 | 8 | 4 | 3 |
| 0.00050 | 0 | 15 | 0 | 7 | 7 | 1 |
| 0.00100 | 0 | 15 | 0 | 4 | 11 | 0 |
| 0.00200 | 0 | 15 | 0 | 0 | 15 | 0 |
| 0.00500 | 0 | 15 | 0 | 0 | 15 | 0 |

Unique tier certificates (a strict interval dominance, not the tie-broken best feasible witness):

| Price κ | Firm off | Welfare off | Welfare coarse | Welfare medium | Welfare fine | Welfare exact | Welfare unresolved/tie |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 0.00000 | 0 | 0 | 0 | 0 | 0 | 15 | 0 |
| 0.00005 | 15 | 0 | 0 | 0 | 0 | 8 | 7 |
| 0.00010 | 15 | 0 | 0 | 2 | 0 | 6 | 7 |
| 0.00025 | 15 | 0 | 4 | 2 | 2 | 0 | 7 |
| 0.00050 | 15 | 0 | 7 | 7 | 0 | 0 | 1 |
| 0.00100 | 15 | 0 | 11 | 4 | 0 | 0 | 0 |
| 0.00200 | 15 | 0 | 15 | 0 | 0 | 0 | 0 |
| 0.00500 | 15 | 0 | 15 | 0 | 0 | 0 | 0 |

For the joint-welfare objective, the region between the largest certified strictly positive precision-class gain and the smallest certified strict free-class dominance is an enclosing uncertainty interval for the sign change. The lower endpoint can be zero; no positive-price gain is inferred from that endpoint alone.

| Group | Fee | Last certified precision gain | First certified free dominance |
|---|---|---:|---:|
| A5_private_strict | linear | 0.00100 | 0.00200 |
| A5_private_strict | convex | 0.00010 | 0.00050 |
| A5_private_strict | steep | 0.00100 | 0.00200 |
| A5_both_cost_uncertain | linear | 0.00100 | 0.00200 |
| A5_both_cost_uncertain | convex | 0.00050 | 0.00100 |
| A5_both_cost_uncertain | steep | 0.00100 | 0.00200 |
| H3_all_cost_uncertain | linear | 0.00010 | 0.00025 |
| H3_all_cost_uncertain | convex | 0.00000 | 0.00025 |
| H3_all_cost_uncertain | steep | 0.00010 | 0.00025 |
| H5_private_cost_uncertain | linear | 0.00050 | 0.00100 |
| H5_private_cost_uncertain | convex | 0.00025 | 0.00100 |
| H5_private_cost_uncertain | steep | 0.00050 | 0.00100 |
| C3_both_cost_uncertain | linear | 0.00010 | 0.00050 |
| C3_both_cost_uncertain | convex | 0.00005 | 0.00025 |
| C3_both_cost_uncertain | steep | 0.00010 | 0.00050 |

- Employer: 0 of 105 entire price bands certify precision-class dominance, 90 certify free-class dominance, and 15 remain unresolved or span a tie/switch. 90 bands certify a unique tier throughout.
- Welfare: 46 of 105 entire price bands certify precision-class dominance, 37 certify free-class dominance, and 22 remain unresolved or span a tie/switch. 56 bands certify a unique tier throughout.

<!-- END COMPUTED RESULTS -->

### 5. Interpretation and limits

The free hard off switch changes the firm objective substantially because the original maximum firm witnesses already have nominal zero and the off switch removes worst-case unwanted positive team transfers. Improved execution of an enabled mechanism can instead increase welfare through its incentive effects even though the employer must pay the reliability bill. Joint welfare is not the firm's revenue: the additional cooperation rents may accrue to workers. The opposing optima constitute a conditional incentive divergence, not a finding of actual employer misconduct.

The high-price joint-welfare choice is coarse, not off: the preferable free technology for total surplus can differ from the preferable free technology for the employer. Intermediate precision wins uniquely at some prices. The outcome is not obtained by evaluating one frozen contract: every price admits reoptimized contracts and enforces post-cost firm participation.

The assumed free off switch is a substantial modeling choice. In practice hard disablement can itself have engineering, contractual or opportunity costs; a paid shutoff would change the comparison. The exact tier is an ideal bound, and the precision weights are illustrative; other relative cost functions can reverse which paid level is preferred. The experiment is not a continuous precision-production function, a calibrated reliability cost study, a mixed-equilibrium analysis or a dynamic strategic learning model. The same quality technology and scenario sets are frozen, errors are bounded with a Cartesian structure, and fees remain committed exactly. The findings cannot establish real deception prevalence or empirically optimal HR practice.

The natural next question is whether an institutional cost-sharing or transfer design can align the private employer decision with the joint-welfare preferred reliability level without assuming external subsidies. Then consider a paid hard-off switch as sensitivity and decide how close the model is to a final working-paper specification.

### 6. Reproduction and related work

Evidence: five exact CSVs (tier-frontier, conditional-cover, menu-frontier, price-bands, switches), the frozen complete IV-M14 chain, source pins, independent raw-ledger and envelope audits, 15 targeted accounting assertions plus an independently checked synthetic crossing/tie fixture, 20 compiled semantic mutants, 11 evidence-tampering probes, computed-note correspondence, and deterministic fresh regeneration.

The uncertainty set is selected by a first-stage mode choice; this is conceptually related to Nohadani, O. and Sharma, K. (2018), “Optimization under decision-dependent uncertainty,” SIAM Journal on Optimization 28(2), 1773–1795, doi:10.1137/17M1110560. Their robust-optimization setting is distinct from this game's weak-pure-response projection and does not validate our economic assumptions. No probabilistic model of execution error is imported.

The installer verifies the complete frozen predecessor chain, rejects overwrites and Git-ignored destinations, and runs full qualification before copying. No repository commits, branches, publication files or remote references are changed.
