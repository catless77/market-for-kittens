# The Market for Kittens VI — Game of Mentors
## VI-M01: Analytical competition and strategy-switching boundaries

**2026-12-30 · Disposition: `PASS_CONDITIONAL_STARTER_GAME`**  
**Scope:** stipulated theoretical model; no empirical calibration or provider classification.

### 1. Decision and research question

Can an acquisition-oriented mentoring business win competition despite supplying lower durable skill outcomes than a practitioner-oriented business? When does the relative payoff switch, and can organic referrals or visibility of true quality offset acquisition advantage?

**Yes, such outcomes exist in the stipulated game. No unconditional winner exists.** The two-player game was evaluated exactly on the complete predeclared VI-M00 support: 46,656 parameter cells, 186,624 profiles, and 373,248 period rows (each period row contains both players' channel ledgers). All were independently checked using arbitrary-precision rational arithmetic. A separate 11,664-cell isolated-referral bank adds 46,656 profiles and 93,312 period rows. Fifteen frozen challenge cases add 60 profiles. These are counts of design cells, never market probabilities, empirical confidence intervals, or observations of real mentors.

The central data, challenger data, paired contrasts, exact payoff matrices, source, check receipts and regeneration tooling are provided in this package. The VI-M00 design bytes are unchanged. The additional isolated comparison changes only r_P from 0 to 1 with r_M=1/4, using all matched central cells in the higher-P-rate family; it was frozen before evaluation. No learning or hiring data were collected.

### 2. Game specification

Two ex ante symmetrical providers each commit to a package P (practitioner-oriented) or M (acquisition-oriented) for two periods. Each package's acquisition weight w, generic conversion c, stipulated quality q, fixed cost K, capacity C and referral-requests-per-enrollee rate r are independent axes as specified in `M00-DESIGN.json`. P is not necessarily more capable than M; the grid contains q_P>q_M, equality and q_P<q_M. The outcome q is a fraction of admitted fluid mass reaching a predefined durable skill threshold. It is not a review, employment event or empirically measured learning gain.

Generic attention weight for provider i is a_i=w_s(1+eta q_s), with outside weight 1. For generic prospect mass G_t, provider contacts are G_t a_i/(1+a_i+a_j), outside contacts G_t/(1+a_i+a_j). Generic prospective enrollment is contact mass times c_s. No retry or reallocation. All contacts are unique by construction. The model uses divisible rational fluid masses, not expectations of individual stochastic caps.

Initially G_1=D_1 and referrals are zero. Define D_2=h D_1 and U_i=r_s N_i1, where N_i1 is actual first-period admitted mass. In fixed-total demand:

- R_i=U_i min(1,D_2/(U_i+U_j)) if U_i+U_j>0, otherwise R_i=0;
- G_2=D_2-R_i-R_j.

In additional-referral demand, R_i=U_i and G_2=D_2; disjoint extra prospects are stipulated. Referral conversion c_R=3/4. The two prospective channels are pooled, capped at C_s and proportionally rationed across channels. Hence N_it=min(C_s,c_s G_t a_i/(1+a_i+a_j)+c_R R_it). Period 1 is completed before period 2; no overlapping delivery, no repeat referral beyond the horizon. Unit net contribution m=1, fixed cost K_s per period, provider discounted return:

`U_i(s_i,s_j)=m(N_i1+delta*N_i2)-(1+delta)*K_{s_i}`.

Quality mass is Z_it=q_s N_it. Report total Z and Z/N separately; no denominator is imputed at N=0. Cost is a normalized stipulated charge incorporating acquisition/time opportunity cost; no separate platform transfer or welfare claim. No strategic bidding, actual auction rule, entry/exit, cash solvency, adaptive resource allocation, contract-trigger revenue, actual public review pipeline or welfare optimization is included. This is a package-commitment game, not a game with random choice over packages or a continuous hybrid effort policy.

### 3. Analytical cost threshold (exact)

Write b for the rival's fixed action; recompute the entire two-period market after each unilateral deviation. Let A_P(b) and A_M(b) be the discounted admitted masses N_1+delta N_2 of the deviating player selecting P or M, respectively. Then

`Delta(b) = U(P,b)-U(M,b) = m(A_P(b)-A_M(b)) + (1+delta)(K_M-K_P)`.

For delta>=0 the break-even fixed cost of M is

`K_M*(b) = K_P - m(A_P(b)-A_M(b))/(1+delta)`.

P is the strict best response iff K_M>K_M*(b); M iff K_M<K_M*(b); equality means both are best responses. This assumes the cost shift leaves acquisition weights, conversion, capacity, quality, demand and referral parameters unchanged. It does not say increasing advertising cost could never change those inputs. The threshold is *rival-dependent*: changes in other providers' enrolled mass affect referrals and fixed-total generic demand. An independently computed gross-mass threshold and direct payoff difference agree exactly for both players and both rival choices throughout all banks (central + isolated + challenges).

Across the central support the thresholds span -165/28 to 5141/380 normalized tokens (cells 10896 and 40116, respectively). Negative thresholds and thresholds beyond the grid's observed cost values are valid conditional break-even values, not estimated prices. A cost-only boundary fixture (C10) has K_M*=3 for both rivals; changing K_M to 2999/1000 or 3001/1000 changes Delta by exactly -3/2000 or +3/2000 and switches the unique equilibrium from MM to PP. Exactly at 3 all four pure profiles are equilibria. There is no floating tolerance or rounding in the classifications.

Pure equilibrium follows directly from no strict unilateral profitable deviation (Nash, 1951, *Non-Cooperative Games*, Annals of Mathematics 54:286–295; original definition, https://doi.org/10.2307/1969529). Symmetry implies there is **always at least one pure equilibrium** in this two-action symmetric game: if Delta(P)>=0, PP is a pure equilibrium; otherwise, if Delta(M)<=0, MM is one; otherwise the strict opposite best responses yield both PM and MP. This proves no-pure is impossible within the stipulated symmetric class, not in general or in later multi-action/asymmetric games. All actual matrices satisfy exact player-label transposition. We report the complete pure correspondence; we have not computed mixed-strategy equilibria.

### 4. Central equilibrium results

| Pure equilibrium correspondence | Cells |
|---|---:|
| PP only (strict P dominance) | 27,430 |
| MM only (strict M dominance) | 16,226 |
| PM and MP only | 690 |
| PP and MM only | 1,593 |
| PP, PM, MP | 78 |
| PM, MP, MM | 19 |
| All four | 620 |
| No pure equilibrium | 0 |
| **Total** | **46,656** |

3,000 cells have multiple pure equilibria; 1,008 have at least one exact unilateral payoff tie (multiple-equilibrium cells can also occur without ties). A provider's best policy therefore cannot generally be chosen independently of competitors. Grid counts give no prevalence ordering in the actual market. They also depend on the preregistered support, which includes several favorable cost settings for P and both directions of quality, conversion, capacity and referral comparisons.

Among the 15,552 cells with stipulated q_P=3/4>q_M=1/4, P is strictly dominant in 10,420 and M is strictly dominant in 4,267; the remaining 865 have multiple pure equilibria. In those 4,267 M-only cells, PP produces more total skill-ready mass than MM in every case. Indeed the PP endpoint produces more total skill-ready mass in all 15,552 higher-q_P cells of this *particular grid*. That endpoint ranking is not asserted outside the large 3:1 quality contrast and capacity/attention ranges frozen in VI-M00. Conversely, when q_M>q_P, the PP-only equilibrium occurs in 7,940 of 15,552 cells: neither policy name identifies superior quality or profit.

#### 4.1 Positive-profit witness: selling better can outcompete delivering better

**Cell 15569**, first in lexicographic grid order satisfying a post-analysis *descriptive* witness rule: q_P>q_M, MM-only equilibrium, both homogeneous profiles positive-profit, greater M visibility, no M fixed-cost advantage and no M referral-rate advantage, PP has higher total Z. There are 2,206 cells satisfying those filters; some also differ in capacity or conversion. In this specific witness all four of cost, capacity, generic conversion and referral rate are equal. Parameters: w_P=1, w_M=2; c_P=c_M=1/2; q_P=3/4, q_M=1/4; K_P=K_M=2; C_P=C_M=8; r_P=r_M=0; D_1=D_2=12; eta=1; delta=1/2; fixed total. Effective attention weights 7/4 and 5/2, outside weight 1. No capacity binding or referrals here.

| Player i \ player j | P | M |
|---|---:|---:|
| P | (1/2,1/2) | (0,9/7) |
| M | (9/7,0) | (3/4,3/4) |

Delta(P)=-11/14 and Delta(M)=-3/4. M strictly dominates P, and MM is the unique pure equilibrium. Both are positive-profit when both choose the same policy. Under PP, total N=28/3 and Z=7 (Z/N=3/4); under MM, N=10 and Z=5/2 (Z/N=1/4). The equilibrium brings slightly more enrolled fluid mass but much less stipulated competent output. The result is a constructive counterexample to **necessary alignment** of competitive profit and the chosen educational objective. It is not a claim about 2R, a quality estimate, a moral label, or a full welfare comparison.

At eta=1, the acquisition-oriented provider's larger visibility weight outweighs its lower quality's weaker signal. The relative weight changes under alternative information mechanisms. In this witness cost thresholds are 53/21 against P and 5/2 against M. This yields a transparent parameter boundary rather than a universal strategy ranking.

### 5. H1 — greater quality visibility can help, but not monotonically

All preregistered eta pairs are enumerated, including equal and reversed q controls. The following table restricts to q_P>q_M, holds every other axis fixed, and compares exact unilateral advantage Delta(rival). Counts per contrast: 5,184 matched pairs. Increasing Delta favors P even where Delta remains negative. Equilibrium changes need not indicate improvement in a welfare metric.

| Signal change | Delta(P) + / 0 / - | Delta(M) + / 0 / - | Pure correspondence changed |
|---|---:|---:|---:|
| eta 0 -> 1 | 5,184 / 0 / 0 | 5,184 / 0 / 0 | 628 |
| eta 1 -> 4 | 5,184 / 0 / 0 | 5,037 / 0 / 147 | 681 |
| eta 0 -> 4 | 5,184 / 0 / 0 | 5,184 / 0 / 0 | 1,204 |

**Bounded result:** the large 0->4 change increases each rival-conditioned P advantage in every matched higher-q_P cell. But a stronger signal is not monotonically advantageous: at 1->4, Delta(M) decreases in 147 cells (72 fixed-total, 75 additional-referral). All declines are reported, not discarded. No claim for continuous eta, other attention functions, or actual reviews.

Counterexample (first matching fixed-total witness): cell 10409 -> 10413, eta 1->4. Against M, P's own profitability rises from 141/16 to 9, but M's profit when both choose M rises from 24/7 to 21/5. Thus Delta(M) falls from 603/112 to 24/5, a decrease of 327/560, even though P remains the strict best response. This illustrates both capacity limitation and the fact that informative visibility also improves the incumbent market's attraction relative to the outside option. A stronger quality signal is not a pure zero-sum redistribution; more generic conversion can flow toward both incumbents. At q_P=q_M a common factor can still alter outside leakage and capacity, and the same contrast yields heterogeneous effects (the equal-quality control is not a zero-payoff-effect test). At eta=0, changing only q leaves payoffs exactly unchanged, confirmed in the challenge bank. The engine does not model actual review visibility or claim that ratings can measure q.

### 6. H2 — organic referrals help within the model, while comparison of whole referral policies may reverse

#### 6.1 Analytical monotonicity of an isolated rate change

Under the stipulated demand rules, for fixed w, eta, q, c, capacity, costs and other referral rate, raising r_P alone cannot decrease Delta(P) or Delta(M), provided c_R>=c_P, positive visibility, discount>=0 and unchanged first-period enrollment. This includes the whole grid (c_R=3/4 and c_P<=3/4). Proof:

- First-period enrollments do not depend on r_P. In additional-referral demand G_2 stays fixed and increased P requests cannot reduce P's converted mass; M's when M competes against P is unchanged. Capacity clipping preserves weak monotonicity, so both Delta differences are nondecreasing.
- Under fixed-total, in a PM profile higher P requests weakly increase R_P, weakly decrease R_M (proportional normalization at overflow), and weakly decrease G_2. The reduction of G_2 is no larger than the increase of R_P, since total allocation growth is Delta R_P+Delta R_M with Delta R_M<=0. The P generic exposure share a_P/A<=1 is fixed. The resulting P prospective change is at least `(c_R-c_P*a_P/A)*Delta R_P>=0`. M's generic and allocated-referral inputs weakly decrease. Clipping is monotone. In MM nothing changes.
- In PP, both identical P players' requests increase together, the own allocated increase is dR>=0, and G_2 falls by 2dR. Each share a_P/(1+2a_P)<1/2, so the prospective change is `(c_R-2*c_P*a_P/(1+2*a_P))*dR>=0`. Thus U(P,P) cannot fall while U(M,P) cannot increase, and U(P,M) cannot fall while U(M,M) is fixed. Fixed costs unchanged and nonnegative discount preserve the result. If no demand or no cap slack, ties may occur.

This is an analytical result of the **specified** reduced-form channels, not a novel general law of referrals. If referral conversion is worse than generic conversion, referral generation is not unique, referral incentives have costs, c/q/w change, or search and allocation rules change, the proof no longer applies. In later games a quality-provider referral may cannibalize better customers, require extra expense, hit saturation, or be strategically selected.

#### 6.2 Complete isolated comparison (r_P from 0 to 1, r_M fixed at 1/4)

| Regime | Pairs | Delta(P) + / 0 / - | Delta(M) + / 0 / - | Equilibrium correspondence changed |
|---|---:|---:|---:|---:|
| Fixed total | 5,832 | 5,832 / 0 / 0 | 5,820 / 12 / 0 | 792 |
| Additional referral | 5,832 | 5,796 / 36 / 0 | 5,808 / 24 / 0 | 994 |
| Both | 11,664 | 11,628 / 36 / 0 | 11,628 / 36 / 0 | 1,786 |

Both advantages rise strictly in 11,616 pairs; both are unchanged in 24, and one changes while the other ties in 24. This corroborates the above monotonicity result via independent exact evaluation. No probability weight or empirical referral rate is implied.

#### 6.3 Joint referral-policy contrasts

These compare the *joint* high-P-rate pair (r_P=1,r_M=1/4) against another pair, holding non-referral parameters fixed. Changes affect both providers and must not be interpreted as changing only P's referral rate.

| Comparison to P-high pair | Pairs | Delta(P) + / 0 / - | Delta(M) + / 0 / - |
|---|---:|---:|---:|
| Both zero -> P-high | 11,664 | 11,544 / 0 / 120 | 11,190 / 180 / 294 |
| Both 1/2 -> P-high | 11,664 | 11,580 / 84 / 0 | 11,658 / 6 / 0 |
| M-high -> P-high | 11,664 | 11,616 / 48 / 0 | 11,658 / 6 / 0 |

Adding both providers' referrals from zero can reduce P's relative advantage even when P gets the larger per-enrollment rate. Example 10409 -> 10505 in fixed-total demand: Delta(M) drops by 29/196 while Delta(P) improves. The comparison is not contradictory to isolated monotonicity because M's referral rate changes too.

More importantly, the rate alone is not the referral volume. In 1,488 of 11,664 P-high-rate cells, in the PM profile M generates more period-2 referral requests despite r_M=1/4 versus r_P=1. These are counts over the stated support; they include q orderings where M is the higher-quality provider. The mechanism is first-cohort volume times rate. Fixture C13 demonstrates P receives 2 requests and M receives 3, despite P having four times the referral rate. Therefore recommendations can become a scale feedback mechanism as well as a quality feedback mechanism. Organic referrals are not stipulated to measure actual competence. Distinguish generated requests, allocated referral contacts, conversion, capacity losses and admitted referral customers; full joined period-2 channel contrasts are shipped.

### 7. Exploratory demand reduction (not a hiring shock)

Keeping everything else fixed, h=1 to h=1/2 reduces second-period *base applicant/lead* demand. Among 23,328 matched pairs, Delta(P) rises 13,368, ties 2,520, falls 7,440; Delta(M) rises 17,622, ties 1,728, falls 3,978. Pure-equilibrium correspondence changes in 1,570 pairs. These are exploratory comparative statics of demand, not H6's future labour-market/hiring shocks or provider survival. Reduced demand is not assumed to be shrinking employment prospects, and no new actual labour-market data enter M01.

### 8. Qualification

- Exact native Nim rational engine compiled with checked int64 arithmetic, overflow, bounds and assertions enabled; no floating-point comparison or unchecked release build. Independent Ruby oracle uses arbitrary-precision `Rational` and different derivations of normalized contact shares, capped enrollment and best responses. Both agree field-for-field on all 233,340 profiles (186,624 central + 46,656 isolated + 60 challenge), 466,680 period rows and 58,335 payoff matrices. The oracle checks allocation conservation, non-negativity, conversion, capacity, admission splits, referral timing, revenue/quality accounting, discounting, analytic boundaries and full player-label ledger symmetry: 5,308,485 explicit invariant checks across banks.
- Source/design custody: exact M00 pins, complete decision-grid membership independently decoded, roster hashes frozen before execution. Pure outcomes classified by actual unilateral deviations without excluding ties. Analytic no-pure exclusion proved for this symmetric class.
- Fifteen challenge cases and independent targeted assertions pass (zero demand/capacity, zero referrals, oversubscribed fixed total, additional demand, exact identity and cost switch, one-sided perturbation, eta=0, volume, proportional rationing, independent label swap). Nine executable semantic mutations are killed by exact behavioral mismatches, not merely compile errors: double-count referral conversion, raw contacts instead of prior enrolled, missing capacity, revenue on unconverted contacts, quality used as conversion, fixed-total crowd-out omitted, discount omitted, reversed best-response sign, priority instead of proportional rationing. First witnesses are recorded in the qualification evidence. Independent paired-analysis audit verifies all design matches and exact raw joins and aggregates; no unweighted cell frequency is presented as an empirical probability.
- All raw central, isolated and challenge tables plus contrast tables are in the sealed package, compressed losslessly. `run.sh` reconstructs them and reports checks against the uncompressed result manifest. `verify.sh` checks sealed archive internals, and installation is additive only. See README and `SCHEMA.md` for exact field semantics.

### 9. Interpretation and next gate

What we can tell the public at this point, carefully:

1. It is possible for a competitive mentoring market to reward the business that attracts customers even when another provides more educational value in the model.
2. A strong reputation/referral route can help, but organic growth depends on the number of learners as well as the fraction who recommend the provider.
3. Better visibility of true quality can improve the stronger provider's competitive position; no guarantee of monotonic improvement or of the best educational outcome follows from visibility alone.
4. Profit-maximizing business models depend on competitors, costs, capacity, timing and demand. Several pure equilibria can exist.

These are theoretical conditional statements, **not claims about the competence, marketing behavior or actual success of any named platform or mentor**. P and M are artificial packages. The first model sets quality apart from acquisition rather than deriving quality from time choices, and the visibility/quality/contract values are not estimated. Actual quality proxies are imperfect, and M01 has no actual review model, auction pricing, mentee-specific choices, cash/debt risk, delegated team quality, employment and exit. Section 6's monotonicity relies on the stipulated referral conversion advantage; its conclusion should not be generalized beyond that condition. Source and institution limitations from M00 remain. A full scientific originality/referee review is pending. No platform-specific empirical conclusion or public publication is authorized.

**Recommendation: proceed to VI-M02 (continuous allocation and hybrid best responses).** Establish a finite resource budget for technical teaching, sales/marketing, professional currency and pedagogy; let both acquisition and delivered skill respond to resource allocation under competing opportunities. Explicitly allow complementarity (educational content as both information and teaching material), a third viable hybrid, changes to opportunity cost, and capacity. Do not equate P/M package dominance with superiority of a fixed person or assume all sales subtract from delivery. Report interior best response versus pure endpoints and competitive response, not an isolated optimum as a market equilibrium. Use M01 as qualified reference or limiting test; leave M00/M01 unchanged. Later milestones add organic reputation, teams, specified auction mechanisms, heterogeneous learners, reviews, demand/hiring/survival and external validation. No need to enlarge the game unless it adds a meaningful mechanism.
