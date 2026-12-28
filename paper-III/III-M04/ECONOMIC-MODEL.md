# The Market for Kittens III — III-M04
## Contract incentives, career retention and liquidity in a bounded dynamic mentoring model

**2026-12-28 · Controlled research milestone · Constructed economics only · No actual provider-effort estimate**

### Abstract

We extend the final Paper II M38 opening and hold-ledger witness dynamics with a transparent mentoring contract, costly placement and retention support, and a separate hypothetical adverse-feedback mechanism. Selected inputs are exact named Paper II kernel trajectories, not invented market data; all added contract terms, effort effects, costs, publication probabilities and decision weights are constructed. We first reproduce the three- and five-period matched ledger advantages and original rule histories on the exact named trajectories used in M38. Under a bounded menu of truthful search rules, contingent revenue can favor placement alone when triggered by a first paid work period; a retained-work trigger may favor both placement and retention. An upfront payment can change affordability and lead to distress or a reserve shortfall even if fully refunded at the end. A separate conditional calculation demonstrates that a visibility regime associated with financial resolution can change the marginal provider incentive from effort to no effort when other parameters lie in a specified region. This is a mathematical possibility, not a finding of intentional suppression or a calibrated estimate of 2R or any named mentor. H1/H2 empirical identification remains blocked.

## 1. Subject, inherited results and scope

Entry root /Volumes/UserData/Users/chistyakov/Projects/SPbNIX/market-for-kittens; HEAD 79f50ef364d613dd1007ac91e2049fcf3c176aa4. III-M03 is integrated and staged, not committed at entry. All 20 entries of its exact manifest verify, SHA-256 29a7d172a71b852190bec3125383682dde3785fa06bcb53f381f773f1a593df3. No predecessor or Git index changed. I-M20, II-M38, III-M01/M02 remain frozen. M03's empirical blocker and M02's H1/H2 definitions and 5pp proposed empirical margin are not reopened or replaced; this is a different, conditional economic model.

M38's `ledger38.R` used an admitted closure trajectory A for its three-period two-objective bound, and named frozen X and closure Y for its five-period hold bound. The exact predecessor files and SHA-256s are in evidence/source-pins.csv and extract.py. We recreate the selection directly from II-M27's raw M16/M17 result tables with exact input-file pins, the same state filters and reachable-state membership conditions as ledger38.R, and r110 regime verification. Small source evidence is sealed; no private data. The source-check target reconstructs this slice byte-for-byte from the repository. No production model changes, original full-support graph generation, global optimization, or full II-M38 replay.

| Named world | Source | Used here |
|---|---|---|
| A | closure / early / p01:w006, initial state 784, subsequent 2184 | H=3 |
| X | frozen / late_deep / p01:w012 | H=5 |
| Y | closure / early / p01:w005, initial state 84, subsequent 2184 | H=5 |

All source labels are from the `low_heavy_J3_B26` scenario. The t=5 kernel holds t=4 as in ledger38.R. Regime r110 has focal hire factor .65, retention factor .8, training factor 1. Only low-skill truthful basic/evidence applications are admitted here. The selected graph is a **subset**, not the 2,457,504-world support or an estimated labor-market distribution. No training, recovery, waiting, inaccurate resumes, shadow employment, provider selection, heterogeneous wages, loan, or macro feedback is introduced in M04. This intentionally keeps the source seam auditable. Those exclusions preclude global optimality and general market equilibrium claims.

## 2. Paper II correspondence

Start with low skill, readiness false, cash three tokens, discount .85, unit bridge income and unit bridge gate. A bridge/build/evidence rule in H3 and the fixed continuation at H5 are the exact M37 rescaled witnesses carried by M38. Original state-path cash was stored on a twice-token scale; our ledger uses four integer ticks per token. We compare every reachable pre-action history, action, original status, readiness, period and scaled cash against the frozen rules.csv; verify the single-column support; then compare J,E,C,T,D,U floors and both ledger advantages.

| Horizon, fixed rule | J floor | E floor | Career-U floor | 6 min(E)+min(U)−U(stop) |
|---|---:|---:|---:|---:|
| H3/A | 0.080613809598 | 0.080613809598 | 0.016795131387 | 0.076015488976 |
| H5/X,Y | 0.154729032898 | 0.094120121905 | 0.047867959491 | 0.000664534670 |

The chosen coordinates reproduce the original M37 full-support floors for these respective witnesses and the M38 unit-ledger raw lower value, on the **matched named trajectories**. This checks correspondence, not a new verification of the full support. Other policies/contracts need not have their full-support worst worlds here. In particular we may not transfer any new M04 floor to the full Paper II world set. At H5 half bridge income with gate fixed at one, the original failed-retry path cannot be retained; the declared fallback defines a different rule, not a new optimality proof.

## 3. Dynamic model

### 3.1 State, rule and metrics

At each period the state contains integer cash, minimum cash so far, career status (search U, career E, outside O, distress X), evidence readiness, first hire time, whether a first paid work or successful work-retention event has occurred, accumulated contingent fee, career occupancy, distress indicator, discounted career utility and public event history. Time is a model period, not days or months. A model hire enters career status at the end of the application period (Paper II J); it is not an empirically verified offer or a documented actual work start.

A basic application costs one cash token; evidence costs two and requires readiness, which costs one to build. Bridge requires >=1 and adds one token, stop costs one and enters outside; working or outside adds one token per period. Use the same M38 flow/terminal rewards and .85 discount (U_career excludes contract fees and is **not** net consumer monetary surplus). Work produces wage cash on stay or separation. There is no wage cash in the application/hire period itself. The unmodified hire/flag kernels retain M38 scaling; the residual is rejection. If the planned action is infeasible, the declared fallback is bridge if available, else default into absorbing distress. This fractional-cash extension defaults below the unit gate when no admissible declared action is available; integer M38's zero-cash case is reproduced. It is not a claim about all actual alternative actions. No recovery in this restricted rule set.

Declared menu of deterministic public-history rules: ledger (bridge/build/evidence, then bridge on failure or work when employed, final evidence if searching), late_evidence (same but deliberately bridge instead of first application at t=3), basic (basic whenever searching), bridge_basic (bridge at t=1 or cash <2 before t=5, otherwise basic), and stop. All rules work if employed and follow outside/distress if absorbing. None sees the world or privately chosen effort. Late_evidence ensures the learner may choose to delay without relying on an upfront payment to force that timing; further rules are possible. No mixtures or optimization outside the menu.

Report J (ever hire), E (career at deadline), K (final-period stay), FRESH=E−K pointwise, C (mean career occupancy), T (first-entry timing weight), U_career, D (ever distress). K is a **specific final-period retention event**, not verified 90-day retention. Separate first paid work and any stay as other indicators. B is new: indicator that cash ever falls strictly below the specified reserve before terminal refund, including payment at enrollment and after each action. It is not the M38 D metric. Report per-world values, minima of expected metrics (not pointwise individual guarantees), maximum per-world risk probabilities, and minimum **expected** final cash across worlds. Do not subtract separate robust minima to calculate a new robust difference.

### 3.2 Contract and conservation

Let d be upfront payment, f a once-only contingent fee in [0,1] token, and r≤d a terminal refund if never hired by H. The learner pays d before any search; no borrowing. Fee trigger is either first_work (first paid work period after hire even if separation during that period) or first_stay (first completed work:stay event). Deduct f from that period's unit wage *after* receipt. No collection at hire, no double charge after rehiring, no unresolved debt or post-H receivables in this model. A final-period hire thus may earn no contingent fee by H. These deliberately simplified arrangements are not the reported deposit/postpay percentages, binding terms, gross/net wage contracts, or advice about real agreements. One cash unit is an arbitrary normalized token, never converted into RUB. Amounts larger than one wage token, installments, tax, defaults, refund before the horizon, dispute-dependent refund and enforcement are outside this model.

Path cash balance is

    cash_H_after_refund = initial_cash - d + cumulative_gross_cash_flow
                          - f * 1{trigger by H} + r * 1{no hire by H}.

Unit money ticks enforce exact accounting; fees never drive wage transition negative under f≤1. Reserve breach tests the prefix before refund. Provider transfer is the same d+fee−refund with opposite sign to the learner. Our refund is automatic and fully executed after the horizon, not a judgment about whether any real learner was eligible. Holding policy and effort fixed, changing r changes only terminal cash/transfer; it cannot change the prior path, J/E/D/B or fee timing. It can change provider effort incentives and thereby change outcomes when effort is endogenous.

### 3.3 Effort technology, fees, and provider objective

The provider chooses costly support e in {none, placement, retention, both} once after seeing the declared contract and learner rule, before the trajectory is known. Effort is not directly observable to the learner. Baseline labor events follow the admitted kernels; placement moves a constructed fraction a=.15 of residual rejection probability into truthful hire, keeping the flag mass constant; retention moves b=.50 of separation probability into stay. These are assumptions, not estimated effects of mentoring, and no fabricated-resume benefits are introduced. Provider costs c_P,c_R are additive; default .04 each, overhead .10. Uniform weight on the named worlds is a **constructed provider belief**, not observed frequency, and a provider may decline at zero reservation payoff. No contract design optimization or actual provider choice is inferred.

Define J_e as mean ever-hire probability, P_e as mean fee-trigger probability. In the neutral-reputation case,

    Π_e = d + f P_e − r(1−J_e) − overhead − effort_cost(e) − constant_reputation_cost.

For matched policy/contract, preference between two efforts e and e' is determined by f ΔP + r ΔJ − Δcost. The upfront payment cancels *directly* from the difference, but affects affordability, fallback paths, the probabilities, and therefore incentives indirectly. It may affect provider participation and learner reserve risk. Refunds alone can incentivize raising J even if no fee is yet payable. If f=r=0 and reputational cost is constant, no costly additional effort is selected; this is a constructed marginal-incentive statement, not an assertion that real providers supply nothing.

Under this model's first_work contract, increasing only the retention support cannot affect J or P: before first paid work there is no changed retention event, and there is only one possible fee and no further fee after it. There is no separate performance-linked reputational reward in the neutral q model below. Thus a positive retention cost is not repaid by the direct monetary payoff, even though changing retention can improve E or K. With first_stay pay the first retention outcome can change P; retention effort may then be worthwhile, or reduced probability of payment may make other effort unprofitable. This is the multitask incentive issue, not a universal recommendation for one trigger.

### 3.4 Reputation and hypothetical resolution visibility

To isolate a possibility without pretending to know complaint rates, let q=.25 be a hypothetical probability of an adverse service evaluation, independent of labor result and chosen effort in this bounded illustration. It is *not* no-hire, a legal discrepancy, or actual criticism. Suppose, purely for the example, every paid no-hire refund (r>0) has documented financial resolution and no other engagement does. Financial resolution is not satisfaction. Let v_U and v_R be probabilities that such a hypothetical adverse evaluation becomes visible under unresolved and resolved states. They are exogenous possible marketplace regimes, not empirical H2 estimates. They bundle all visibility pathways, not only moderation; no platform choice/optimization, deliberate concealment, or demonstrated implementation is modeled. If r=0 all are unresolved for this illustration.

With r>0 and reputational loss L per visible adverse evaluation,

    expected visible adverse = q[v_U J_e + v_R(1−J_e)];
    Π_e = d + f P_e − r(1−J_e) − cost(e) − L q[v_U J_e + v_R(1−J_e)];
    ΔΠ = f ΔP + [r − Lq(v_U−v_R)] ΔJ − Δcost.

When v_U=v_R, the extra term cancels. If resolved evaluations are less visible, the marginal refund incentive may be reduced, zero or negative. This is an analytical consequence of the explicit assumptions; neither the complaint nor the dashboard identifies q, L, visibility, provider cost, financial resolution state, or actual effort-response curves. Conversely, effort could reduce adverse evaluations, resolution need not affect visibility, or provider reputational incentives could outweigh other incentives. A future study may vary those assumptions or model a platform's independent objective. We have **not** derived a platform strategy or general equilibrium.

## 4. Constructed results

### 4.1 Multi-task payment trigger (matched worlds, fixed ledger rule)
Cash=5, upfront=1, contingent=1, refund=0, no reserve requirement in this contrast, costs .04 each, no reputation loss. H=5 named X,Y.

| Trigger | Provider's best response | min J | min E | min K |
|---|---|---:|---:|---:|
| first paid work | placement | 38.484% | 24.874% | 6.764% |
| first successful stay | both | 38.484% | 31.062% | 13.122% |

The same constructed hire/effort technology and nominal fee can induce different allocation of support. This does not make the second contract dominant: the fee-event probability and provider profit differ, cost assumptions matter, and outcomes are scoped to this fixed rule and slice. In H=3 with the ledger rule, final-period hires have no work event within H; fP=0 for either trigger, and with no refund and constant reputation the optimizing provider effort is none. Ignoring payment timing would miss this case. The 216-cell effort grid varies placement and retention cost, fee, refund and trigger, at fixed cash 5, d=1, named worlds and no reputational loss. It contains cases selecting none, placement, retention or both. Counts of cells are *not* probabilities or frequencies.

### 4.2 Liquidity: financial return is not historical protection
The original no-contract H5 ledger witness at cash 3 has D=0 but worst-named-world B=95.486% when reserve=1 (baseline M38 did not impose B). It is important not to claim the original witness satisfies the new reserve constraint.

In the constructed fee=1 first-work contrast, cash=3 and d=.5, fixed ledger rule, provider selects placement under both refund variants. Compare r=0 with automatic r=.5 at horizon:

| Quantity | No refund | Full terminal refund |
|---|---:|---:|
| min J | 21.568% | 21.568% |
| min E | 6.764% | 6.764% |
| max D | 87.922% | 87.922% |
| max B | 100% | 100% |
| min expected terminal cash | .621 | 1.013 |

The refund helps eventual cash, not past distress. At cash 5, fixed rule and same contingent fee, increasing d from 0 to .5 with full terminal refund moves max B from 0 to 11.402% while D remains 0 and min E stays 24.874% in these cells. A .10 reserve cap would reject this rule even with unchanged employment performance. In general d need not have a monotone observed outcome effect because a public fallback changes timing. Deliberate delayed search is included as a separate strategy precisely to avoid falsely interpreting fallback as an advantage of payment itself.

The bounded learner calculation chooses ex ante between self-search and a specified contract and one of the five declared rules, knowing the provider best-response set under constructed uniform world weights. It refuses unaffordable deposits, possible provider decline (including zero-profit ties), or any max D or B above .10. For provider-effort ties it takes the worst of all tied efforts and named worlds separately for each learner metric; no favorable tie assumed. Among feasible options maximize E or J floor as declared, then the other, then minimum expected terminal cash; ties at 12-decimal rounded scores favor self and declared rule order. This is lexicographic career preference, **not an econometric estimate of demand, willingness to pay or total consumer utility**. The resulting 144 menu choices are fully enumerable and depend on chosen rules and constraints, not global robust optima. As a constructed illustration, at cash 3, d=1 and full refund, first-work fee=1, the selected mentor late_evidence rule attains min E≈19.590% with max B=0; at d=.5 the selected self late_evidence rule has min E≈5.634%. Here the refund can motivate placement even when the only hire is at horizon and there is no fee collected by then. These cells alter effort selection and reserve feasibility; no monotonicity or general pricing claim follows.

### 4.3 Publication-regime counterexample and analytic breakpoint
Set cash 8, d=3, f=.5 first-work, r=.5 never-hire refund, c_P=c_R=.04, q=.25, v_U=1, ledger policy, H5 X,Y. At L=4:

| Hypothetical visibility regime | Best response | Profit none | Profit placement | min E |
|---|---|---:|---:|---:|
| v_R=1 (same as v_U) | placement | 1.53801 | 1.67598 | 24.874% |
| v_R=.25 | none | 2.16146 | 2.13006 | 9.412% |

The same effort technology, fee and refund are maintained. The coefficient on ΔJ in the second row is .5−4(.25)(.75)=−.25. For the matched none-versus-placement change, ΔJ≈.22582055 and ΔP≈.13012509, so when v_R=.25 the profit equality occurs at

    L* = (.5 ΔP + .5 ΔJ − .04)/(.25*.75*ΔJ)
       ≈ 3.2585831884 tokens per visible adverse evaluation.

The executable grid spans L=0..8 under both visibility regimes, and the isolated computed breakpoint returns the tie set {none,placement}. With the same effort costs and q, retention alone adds no monetary gain under first-work pay (as above). At L=3 the model chooses placement under v_R=.25; at L=4 it chooses none. This is a **counterexample to universal incentive alignment**, not evidence that any actual refund, reviewer policy or individual has this incentive. The relation is conditional on the specified hypothetical resolution mapping, q independent, and all other terms fixed. A provider with effort-sensitive quality, different reputational payoffs, enforceable service deliverables, other fee triggers or other world beliefs may behave differently. Discussion of the platform is restricted to how an exogenous visibility regime could change a provider's payoff; no actual platform objective is inferred.

## 5. Relation to Paper I and III-M02/M03

Paper I establishes the informational problems of selected testimonials; M03 observed the dashboard's offer-conditioned corpus and demonstrated partial identification under missing coverage. None of those sources supplies labor-effect parameters or provider effort, refund/cost/reputation primitives. M04 tests the economic proposition that success-contingent pay alone guarantees aligned incentives: even when payment is truthful and enforceable, the proposition is false in this bounded example because the measured trigger need not reward durability, cash timing matters, and the external reputation mechanism can alter marginal payoffs. This is consistent with the classical multitask principal-agent literature, not a new claim about actual individuals.

An empirical test requires dated contracts and actual payment events (upfront/contingent triggers, amount/base, cash due versus paid, deadlines, refund criteria/timing, service-delivery effort and costs, provider revenue model); independent job starts, retention and peer/self comparator outcomes; aligned review-submission and publication statuses, complaint and prior-resolution histories; and credible causal designs for effort or policy effects. M02/M03 H1/H2 remain blocked; no case is authenticated or adjudicated. Do not back-calibrate from selected offer sizes, the historical complaint or constructed plots. See PAPER-I-ADDENDUM-M04.md for controlled conceptual revision; no I-M20 edits.

## 6. Methodological context and limitations

- Holmström, B. (1979), Moral Hazard and Observability, Bell Journal of Economics 10(1), 74–91. https://ideas.repec.org/a/rje/bellje/v10y1979ispringp74-91.html (abstract inspected). Imperfect observability motivates distinguishing effort, outcome and verifiable contract trigger.
- Holmström, B. and Milgrom, P. (1991), Multitask Principal–Agent Analyses: Incentive Contracts, Asset Ownership, and Job Design, JLEO 7 special issue, 24–52, DOI 10.1093/jleo/7.special_issue.24 (publisher metadata and author-hosted introduction inspected). Multidimensional performance rewards can redirect effort; our example is a small explicit application, not reproduction of their full model.
- U.S. Dept. of Labor, WIOA Performance Indicators, https://www.dol.gov/agencies/eta/performance/performance-indicators (retrieved 2026-12-28). This is merely an example of distinguishing employment at different follow-up horizons from conditional earnings; no assertion of applicable law/standard for this marketplace.

Exact cash ticks, floating-point probabilities, small enumerated path trees, 1e-10 tie tolerance, restricted five-rule menu. Inputs and outputs are constructed except verified predecessor identities and named theoretical kernel values; no empirical validation, full-support extension, external registration, legal opinion, or independent human review. M04 did not contact any party and does not make a statement of wrongdoing. M05 should focus on adversarial review, wider policy/world/effort sensitivity and adversarially bounded or analytic claims before any public release. More elaborate optimization cannot substitute for audited data.
