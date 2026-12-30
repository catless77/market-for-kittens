# The Market for Kittens VI — Game of Mentors
## VI-M02: Continuous discretionary effort, hybrid strategies, and competitive response

**2026-12-30 — PASS_CONDITIONAL_HYBRID_GAME**  
Synthetic, theoretical, no claims about real mentors or prevalence. M00/M01 unchanged. This gate investigates H7 and H1, not the later referral, auction, delegation, review or employment hypotheses.

### 1. Decision

Interior mixes can genuinely outperform either endpoint for a fixed competitor. This is not a universal optimal-share result. Competition can also drive both providers toward individually defensible hybrid policies even when both would earn more and learners would achieve more under an endpoint-only counterfactual. The result is a constructive conditional incentive mismatch, not a diagnosis of the 2R platform.

M01 varied package traits independently. M02 endogenizes several traits through a finite discretionary effort budget and distinguishes persuasive promotion from informative educational content. M01's no-referral market kernel is preserved and verified; the new effort technologies and parameter support are prospective assumptions, not estimated from 2R.

### 2. Continuous game

Two ex ante symmetric providers choose x in [0,1] simultaneously; x is the fraction of a unit **discretionary** resource budget allocated to acquisition. A fixed baseline service and curriculum exist even at x=1. The endpoint P is x=0, M is x=1, and any strict interior x is a hybrid. These are resource allocations, not randomization over policies.

Split acquisition into persuasion/sales p=(1-rho)x and informative content i=rho*x. Split remaining effort into direct technical instruction t, maintaining professional currency u, and pedagogy g using a shared exogenous schedule:
- delivery-oriented: (t,u,g)=(1/2,1/4,1/4)*(1-x);
- currency-oriented: (t,u,g)=(1/4,1/2,1/4)*(1-x).

The five allocations sum to one. rho and this remaining-effort schedule vary **between contexts**, not as independent decisions in an equilibrium. The one-dimensional continuous decision x is a tractable slice of the full resource simplex, not an unrestricted five-dimensional optimization.

For a player choosing x, define:

- q = 1/4 + t/2 + 3u/4 + 3g/4 + lambda*i*(1-x) (stipulated share reaching durable skill threshold).
- a = 1 + 3p + (eta + beta*i)*q (attention weight).
- c = 1/2 + p/4 (generic conversion).
- C = 4 + e*t (capacity).
- K = 2 + k*x (per-period resource/opportunity cost charge).

Persuasive effort increases attention and conversion without an independent skill gain. Informative content exposes actual stipulated quality through beta*i*q, while lambda captures teaching-content complementarity. Neither parameter is an observed review mechanism. The common eta is true-quality informativeness. The quality production assumption is bounded: writing A=t/(1-x)/2+3(u+g)/(4(1-x)) for the fixed schedule coefficient (defined directly at x=1), A is 5/8 or 11/16; q(x)=1/4+A(1-x)+lambda*rho*x*(1-x). On the entire support q lies in [1/4,985/1024], c in [1/2,3/4], a>0, C>=4 and K>=2. There is no implicit clipping.

With rival choosing y, generic contacts are G=D*a(x)/(1+a(x)+a(y)), prospective enrollments c(x)*G, admitted mass N=min(C(x),c(x)*G). The outside sink has weight 1. Profit per period U(x,y)=N-K; skill-ready mass Z=q*N. All masses divisible rationals. No reallocation of rejected prospects. A stationary repetition of this no-referral period merely scales profit by a common positive discount sum; we report per-period outcomes, not M01's discounted two-period values. No bidding, platform revenue, actual jobs, borrower debt, delegated staff, exit, endogenous reputation, learning across periods or social welfare here.

### 3. Frozen support and exact method

576 cells: rho=0,1/2,1; beta=0,4; lambda=0,1; eta=0,1,4; D=12,24; e=8,24; k=0,2; two service schedules. alpha=3, c_base=1/2 and slope=1/4 fixed. All Cartesian cells have equal design status, not probability weights (some null-effect axes produce deliberate duplicates). DESIGN.json and cells.tsv were frozen before payoff execution. Evaluate all ordered profiles of the 33-node mesh x=j/32 and its nested 17-node mesh; endpoint game uses x=0,1. Exact pure Nash correspondence includes all payoff ties and labeled profiles; no equilibrium-selection or mixed-strategy claims. In contrast to M01 there is no general proof that a pure equilibrium must exist for all such games; all cells in the specified finite grid happen to have at least one.

**Continuous best response certificate.** At selected fixed rival actions y (both endpoints and every rival choice in the fine-grid pure NE), bracket the true global maximum over x in [0,1]. For interval [l,r], calculate q_hi exactly using the quadratic vertex when inside. Since coefficients are nonnegative, a(x) <= a_hi=1+3(1-rho)r+(eta+beta*rho*r)q_hi. Also c(x)<=c(r), C(x)<=C(l), K(x)>=K(l). Because a/(1+a+a(y)) increases with a>0,

    U(x,y) <= min(C(l), D*c(r)*a_hi/(1+a_hi+a(y))) - K(l).

Use a complete dyadic cover beginning at spacing 1/32, subdividing where needed to obtain a global bound within 1/100 token of a directly evaluated feasible lower witness. Store the complete interval partition, lower-witness action, exact global lower and upper values. The proof checker independently verifies every interval, signs, cover, feasible lower and enclosing bounds; no grid interpolation is assumed. The continuous unilateral regret of fine-grid pure profile (x,y) is bounded by the certified best-response interval minus its actual payoff, for both players. Our frozen epsilon target is 1/10 token per player per period. This is an epsilon-Nash certificate, not a claim of exact continuum equilibrium, nor a search of every possible continuum equilibrium.

### 4. H7: Is a hybrid profitable?

| Mesh | Unique pure NE cells | Multiple NE cells | At least one NE with both players interior | All pure NE both interior |
|---|---:|---:|---:|---:|
| Endpoints | 428 | 148 | 0 | 0 |
| 17 nodes | 451 | 125 | 380 | 308 |
| 33 nodes | 485 | 91 | 384 | 344 |

Every row totals 576 cells. At least one rival action admits a strict hybrid gain above both endpoints in 418 coarse cells and 420 fine cells; 2 new cells appear on refinement and none disappears. At the fine mesh, 13,110 of 19,008 fixed-rival cell/action comparisons have a strictly positive gain over the best endpoint. In 334 cells every fine-grid rival action allows such a strict gain. This is an exact feasible continuum witness (the interior action belongs to the continuous set); the absence of a grid gain elsewhere is not proof of continuum endpoint optimality.

In all 2,139 targeted fixed-rival optimizations, the global best-response interval was at most 0.01 token wide. 18,123 out of 18,131 fine-grid pure profiles satisfy the epsilon=0.1 continuum regret certificate, in 572 out of 576 contexts. The other four contexts (0013,0061,0109,0157) share the same effective parameters because rho=0 makes beta and lambda irrelevant. Each has two symmetric fine-grid equilibria at x=23/32 and x=24/32. The x=23/32 profile has proven unilateral regret at least 156645/1394432 ≈0.11234, above the tolerance. For x=24/32 the bracket [3/32,2051/20416] straddles 0.1; qualification is unresolved at that tolerance, not proven violation. We report all eight without smoothing, selection, or a post-hoc looser cutoff. A capacity kink explains these off-grid deviations.

When rho=1 and eta=beta=0, acquisition brings no additional attention or conversion, C is nonincreasing and K nondecreasing. Hence P is always a weak best response, strictly so if k>0. If capacity is slack and k=0, every allocation ties in profit (but not necessarily quality). This supplies an analytic endpoint/null control.

### 5. Commercial versus educational outcomes

Restrict the comparison to 217 cells having a unique endpoint-restricted pure equilibrium and a unique fine-grid pure equilibrium with both providers strict hybrids. No selection is imposed on the other contexts.

| Fine-grid hybrid vs endpoint counterfactual | Cells |
|---|---:|
| More total skill-ready mass AND more combined provider profit | 52 |
| Less skill-ready mass, more combined provider profit | 102 |
| More skill-ready mass, less combined provider profit | 33 |
| Less skill-ready mass AND less combined provider profit | 30 |

These four counts are conditional design counts, not expected outcomes. A higher-profit hybrid can serve more learners yet deliver fewer skill-ready graduates. Conversely hybrids may improve both, and competition may reduce both. The endpoint comparison is an artificial restriction on available choices, not a feasible equilibrium with interior deviations permitted. Profit and Z are not welfare.

**Witness 0027 — profitable but educationally inferior hybrid.** rho=0, beta=lambda=0, eta=1, D=24, e=8, k=2, delivery schedule. The endpoint-only unique equilibrium is (0,0), each profit 52/19 ≈2.737, total Z=315/38 ≈8.289, skill-ready rate 7/8. The unrestricted 33-node game's unique equilibrium is x=y=14/32 (43.75% discretionary acquisition), each profit 23539/6992 ≈3.366; Z=3360357/447488 ≈7.509; rate 77/128 ≈60.16%. Both players' continuum unilateral regrets are at most 59/6992 ≈0.00844. At rival x=0, a hybrid x=10/32 beats the best endpoint by 5/4. This is a counterexample to necessary educational alignment.

**Witness 0219 — acquisition-effort arms race.** Same D,e,k,eta and schedule, but rho=1/2, beta=lambda=0. Endpoint-only unique (0,0) as above. Fine-grid unique x=y=18/32 (56.25% acquisition), each profit 29657/11744 ≈2.525, total Z=4445919/751616 ≈5.915, skill fraction 67/128. Both parties and skill output decline relative to endpoint coordination. Deviating from (0,0) to x=16/32 while rival remains P yields profit 3, a unilateral gain 5/19 over the endpoint optimum. The hybrid NE has rigorously bounded unilateral regret <=456395/30698816 ≈0.01487. It is not an exact continuum equilibrium claim, nor evidence of deliberate harm by actual people.

**Content complementarity.** In 96 cells, some interior mesh action has strictly greater q than P. For 0433 with rho=lambda=1 and delivery schedule, q(x) is maximized at x=3/16: q=233/256 ≈0.910 versus pure P 7/8=0.875. Here beta=eta=0 and conversion unchanged, so profit can be flat; an educationally productive action need not be privately incentivized. Other cases improve quality without necessarily raising total Z. This feature follows from the explicitly stipulated reuse technology; it is not empirical proof that YouTube creation improves teaching.

### 6. H1 and paired comparative statics

2,880 paired contexts across isolated axis changes, exact source joins. For equilibrium quantities, compare **full ranges**: "up" means after-min strictly exceeds before-max; "down" reverses that; identical ranges and overlapping/touching ranges reported separately. An overlapping range is not a null outcome or a selected equilibrium. Quantities use the 33-node pure equilibrium correspondence, not an inferred exact continuous equilibrium.

For eta 0->4, both endpoint P-minus-M unilateral payoff differences strictly increase in all 192 matched pairs. Mean acquisition share range is entirely lower in 148, identical in 24, overlaps/touches in 20. Total skill-ready output range is strictly higher in all 192, while total profit range declines in 6 and rises in 186. For eta 1->4, mean x declines in 140 and is identical in 52. This is a favorable H1 result on **this restricted effort technology**, not a general law about reviews; M01's different packages and referral structure produced reversals, which remain valid.

For lambda 0->1, both endpoints' advantage is exactly unchanged in all 288 pairs, because i*(1-x) vanishes at both endpoints. Yet the hybrid feasible set changes: mean x range strictly increases in 63, decreases in 22, same in 196, overlaps in 7. Total Z range strictly increases in 120 and decreases in 3 (152 same, 13 overlap). Complementarity is not necessarily a route to less acquisition effort.

Improving informative content reach beta 0->4 lifts the equilibrium Z range in 94, lowers it in 58 (120 same, 16 overlap). Switching all acquisition from persuasion to information (rho 0->1) increases Z range in 138, decreases in 24, leaves it same in 16, overlaps in 14. It lowers combined profit range in 152, raises it in 16 (16 same, 8 overlap). Informative content is not intrinsically commercially or educationally superior at market equilibrium. The model permits truthful informational reach to attract prospects while direct service capacity falls.

Demand and cost contrasts are also reported without a general monotonicity claim. For D 12->24, mean acquisition range increases in 67 and falls in 133 (86 same, 2 overlap). Reversing this contrast shows that shrinkage can induce more or less acquisition rather than a universal response. Raising k 0->2 lowers mean x range in 166 (58 same, 64 overlap). Neither change models survival, hiring or cash constraints.

### 7. Literature and novelty audit (bounded)

- Holmstrom & Milgrom (1991), *Multitask Principal–Agent Analyses: Incentive Contracts, Asset Ownership, and Job Design*, JLEO 7 special issue, 24–52, Cambridge/Stanford author copy: https://web.stanford.edu/~milgrom/publishedarticles/Multitask%20Principal%20Agent.pdf. Scarce effort across tasks and incentives are foundational; M02 does not invent multitask allocation, nor does it model optimal incentive contracts.
- Grossman & Shapiro (1984), *Informative Advertising with Differentiated Products*, REStud 51(1), 63–81, https://doi.org/10.2307/2297705. Informative advertising and competitive consequences predate this model. Their matching/price force is not our fixed contribution/divisible lead market.
- Bagwell (2007), *The Economic Analysis of Advertising*, Handbook of Industrial Organization 3, https://doi.org/10.1016/S1573-448X(06)03028-7. Persuasive/informative/complementary roles and quality competition are established categories; our content-reuse term is a specific assumed production complement, not a general new advertising theorem.
- Anderson & Renault (2013), *The Advertising Mix for a Search Good*, Management Science 59(1), 69–83, https://doi.org/10.1287/mnsc.1120.1575. Strategic content disclosure is established; our rho is an exogenous sensitivity parameter, not a solved disclosure game.
- Grunewald & Kräkel (2017), *Advertising as signal jamming*, IJIO 55, 91–113, https://doi.org/10.1016/j.ijindorg.2017.09.003. Advertising can interact with quality uncertainty and duopoly competition; M02 deliberately does not yet include signal manipulation or price choice.
- M00's L08–L10 remain relevant to the next referral milestone.

Focused scholarly search and abstract/accessible-source screening on 2026-12-30, not a systematic literature review or a proof of originality. Existing theories already explain promotion incentives, multitasking and competitive divergences. The contribution at this stage is a bounded **domain-specific computational construction**, exact conditional counterexamples and reproducible sensitivity in the mentoring interpretation. No priority claim, empirical identification or publication-grade novelty verdict. A deeper search is needed before submission.

### 8. Qualification and next milestone

Exact arbitrary-precision rational implementation (Ruby stdlib, no Python); independent expanded-polynomial exact evaluator and deviation/interval-cover verifier agree throughout 576 contexts, 627,264 ordered profiles, 99,270 certificate leaves and 2,139 global BR intervals; 6,840,792 explicit checks. Independent paired audit of 2,880 contrasts and all aggregate counts. Ten targeted behavioral challenges, six exercised implementation mutants rejected by exact mismatches. M01 no-referral market kernel correspondence across all 233,280 eligible period rows (466,560 player comparisons, five exact fields per player). All results including adverse cases sealed; run.sh independently reconstructs outputs against byte hashes. Full partner allocation and quality technologies are not calibrated and may be unrealistic; there is no empirical uncertainty model. Exact fixed-rival continuum certification does not settle exact continuum equilibrium existence, uniqueness or global correspondence; only the stated epsilon witnesses qualify. High-precision certification uses Ruby rather than M01 fixed-width Nim to avoid fraction overflow at refined interval endpoints.

**Next VI-M03 — Endogenous organic referrals and reputation.** Carry a bounded lead stock forward from actual enrolled/skill outcomes; separately model recommendation probability, referral volume, visibility, conversion, negative experiences, overlapping or finite networks, lag, and initial networks. Compare fixed-total versus additional demand and preserve zero-referral M02 as a limiting test. Make the outcome conditional on horizon, network, capacity and skill quality, not on mentor labels. Keep paid promotion distinct from endogenous referral stock and public reviews until their dedicated gates. M02 is not permission to publish or classify real providers.
