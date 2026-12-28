# The Market for Kittens III — III-M05
## Adversarial stress of the contract model: broader career support, conditional feedback, split compensation and liquidity timing

**2026-12-28 · Bounded research result · No empirical provider-behavior or marketplace verdict**

### Abstract

We attempt to refute or narrow M04's conditional incentive and liquidity counterexamples rather than fit its assumptions to a particular complaint. The entire central finite M16 kernel bank of 1,080 labeled background trajectories, together with the two selected named closure trajectories retained from M04, is replayed with all eight focal M27 regimes. Exact equality of inputs consumed by the fixed low-skill rules reduces 8,656 label-regime pairs to 800 computational classes; multiplicities are retained, not used as market frequencies. At the original M04 publication contrast the preferred effort switches from placement to none under the hypothetical resolution-linked visibility regime throughout this finite enlarged support, even for an arbitrary prior over its labels. This result is not robust to all feedback and effort mechanisms: attenuating the resolution mapping, allowing effort to improve service evaluations, or changing the relation between adverse evaluations and employment restores other incentives in explicit tests. Split first-work and first-stay fees reveal finite-world threshold differences. Earlier unconditional rebates reduce or preserve cash-shortfall risk on unchanged histories, but a cash-dependent search rule may change actions and reverse that ordering. We preserve the earlier empirical identification blocker and make the scope of the claims falsifiable.

## 1. Predecessor custody and coverage

Entry repository HEAD bb219a2 (III-M04 installed and clean; main ahead one commit). M04 SHA256SUMS SHA-256 39ae993e6900a3e30ed526910f967d80ce2c97da530f24c44e540751d113b8e6; all 30 entries verified. No changes to I-M20, II-M38 or III-M01–M04. M03 H1/H2 admission rules remain intact. No contact, personal data or new real cohort records.

`extract.py` pins the exact M27 M16 kernel CSV, M27 manifest and focal-regime CSV, and exact M04 manifest plus all subordinate files. It extracts every **low-skill** basic/evidence row of the M38 central `low_heavy_J3_B26` finite bank: 1,080 labels × four dates × two actions. The finite labels include frozen, worker-first and firm-first background rules from the source; no new background paths generated. A, Y from M04 are the two additional named closure trajectories; M04 X is already one of the finite labels and is checked against its exact selected kernel rows. Two closure labels are not representative of the closure set. Date 5 uses date 4's kernel (M38 hold convention). A is extended to H5 for the new stress study; H3 A remains the original correspondence check.

All eight focal regime rows are present. Hire intensity is scaled by the stored screen factor and rejection adjusted, flag unchanged; retention by stored retention factor. Training factor is inert because no training transition is in these rules. Exact equality of the consumed kernel tuple (raw h,f,retention by action/date) plus screen and retention factors defines equivalence. There are 200 distinct consumed trajectory signatures and four active focal factor combinations, hence 800 classes. The 8,656 pairs (8,640 finite, 16 named closure) map one-to-one to rows in generated/world-class-map.csv. No tolerance clustering or omitted label counting. Each class receives the same result for every member; label multiplicity does not assign probability. Relative class/label counts are summaries of a deliberately defined support, not empirical frequencies.

**Scope:** M38's full support has 2,457,504 labels including 306,108 closure background sequences times focal regimes; we do not regenerate or optimize that full support. This result covers the central finite part plus two selected closure labels under the M04 fixed rule, not arbitrary skill, vacancy, training, duration, recovery or deception dynamics. No general equilibrium, platform optimization, robust optimization over all learner policies, or full-support claim. M04's exact model (small copied source) is compared to the new ledger for 1,440 matched H3/H5 cases across its five rules, effort combinations, cash, fee triggers and refund choices. No M04 code changed.

## 2. Analytical high-cash certificate

Use the H5 ledger rule: bridge, build, evidence at t=3; if employed work, otherwise bridge at t=4; at t=5 work when employed, otherwise evidence. Let h be conditional truthful hire probability at t=3 and y at t=5 in the current world and effort, with flag still separate from hire. Let s be the common low-skill stay probability under the regime and effort. Under enough cash for every realized planned action, the H5 end-state events have closed forms:

    J = h + (1−h)y
    E = h s² + (1−h s)y
    K = h s²
    FRESH = (1−h s)y
    P_work = h
    P_stay = h s

Here P_work is probability of at least one paid career work period by H; P_stay is probability of at least one completed work:stay. They differ from J, K and E. Terminal fresh hire receives no wage before the horizon ends. Proof: only an initial t3 hire supplies a t4 work transition; if retained at t4, t5 either stay or separate; otherwise the final application can hire with y. Those separated at t4 have already entered and hence count in J even if they do not regain work. J counts the first hire rather than repeat hires.

This certificate needs cash to make all planned actions feasible, not just an assumed rule. With initial net cash at least four tokens, bridge net +1, build cost 1, application cost 2 and work wage 1 with total one-time fee ≤1, all original H5 branches are feasible. Check: net cash ≥4 at t3 before evidence follows t1 bridge and t2 build; ≥2 after evidence. At t4 the wage less pending fee cannot decrease cash, or bridge adds one. Every later application has ≥2 cash. These conditions suffice; they are not necessary. The high-cash publication and split-fee cases meet them (cash 8, deposit 3 or 1, no rebate during period). 6,400 independent full-path comparisons on the 800 classes with all four support efforts and both effort-effect settings confirm every analytical outcome. Independent path correspondence verifies the same structural paths across all five high-cash fee splits.

### 2.1 Contract extension

Use integer quarter-token arithmetic as before. Upfront d; two once-only contingent portions f_w and f_s at first paid work and first stay respectively, total ≤1. Both can arise during same paid work period; debits after wage receipt, no debt. A guaranteed no-hire refund r at end of horizon remains as in M04. Independently define unconditional rebate g (not tied to hiring or dissatisfaction), promised to every engagement at an agreed after-action period or after the horizon. Require r+g≤d. Earlier contractual rebates are deliberately distinct from early forecasts of no-hire refund eligibility; we do not advance a contingent refund without knowledge of the condition. No interest/discount applied to provider cash receipts; provider costs use normalized tokens. Fee/receipt amounts, horizon and eligibility are synthetic, not actual contract interpretations.

Expected net transfer to provider:

    d − g + f_w P_work + f_s P_stay − r(1−J).

With fixed effort/path probabilities, unconditional rebate timing does not change this total; it can change which paths become affordable. M04's one-trigger contract is the special case f_w=0 or f_s=0, g=0. Every path checks both fees once, every rebate once, conditional refund once, nonnegative cash, realized transfers in opposite directions and exact cash conservation.

## 3. Generalized adverse-evaluation and resolution mechanism

Let j=0/1 denote no hire/hire by H (not satisfaction). Define q_ej as a *hypothetical* probability of an adverse service evaluation conditional on labor history j and support effort e. Define s_j separately as probability of documented financial resolution among those adverse evaluations, conditional on j. These are assumptions, not estimated complaint prevalence, legal breach, or platform decision. In M05 s_j is fixed across efforts within a scenario; it is not automatically determined by refund. Relative reductions in q can be applied by placement and/or retention effort at specified rates. Let v_U and v_R be conditional visibility under unresolved and resolved states. This includes any processes affecting visibility, including user behavior, eligibility, timing and platform procedures. It is not a pure moderation probability. We do not infer deliberate suppression, platform motives or actual rule implementation.

For a fixed world and policy,

    V_e = (1−J_e) q_e0 [(1−s0)v_U+s0 v_R]
          + J_e q_e1 [(1−s1)v_U+s1 v_R].
    Π_e = d − g + f_w P_work,e + f_s P_stay,e
          − r(1−J_e) − overhead − cost_e − L V_e.

Therefore the matched effort comparison satisfies

    ΔΠ = f_w ΔP_work + f_s ΔP_stay + r ΔJ − Δcost − L ΔV.

M04's special case is q constant, s0=1/s1=0 for its assumed refund/resolution linkage, and one fee trigger. Then ΔV=q(v_U−v_R)ΔJ. This sign is not forced by H1 or H2. For example, with q dependent on labor result or effort, even v_R<v_U can coexist with ΔV≤0, or better effort can reduce q enough to change the best response. We do not interpret a complaint rate as the complement of the placement rate.

### 3.1 Prior-robust incentive comparison

A provider chooses one of four ex ante effort combinations or declines (payoff 0), maximizing expected payoff under a prior over the **declared** worlds. We do not know that prior. For any pair of effort alternatives, compare their payoffs separately by world. For arbitrary priors on a finite support, the minimum and maximum of their expected difference are exactly the minimum and maximum of worldwise differences, attained by point-mass priors. A single option is the strictly unique best response for every prior iff it strictly beats every alternative (including decline) in each world. With a numerical tolerance of 1e-10 we require it to be unique by that convention at every point mass; then it is unique by that same gap criterion under all mixtures. Common weak responses mean each world's near-optimal set contains the option; they are within the tolerance for any mixture. If different point masses select different options, report these as explicit witnesses and no uniform unique response. The union of point-mass optima is not the complete possible best response set for arbitrary interior mixtures. E.g. payoffs across two worlds A=(2,−1), B=(−1,2), C=(.75,.75); C wins at equal weighting even though not at the vertices. We make no absent-interior-option claim. No observed provider beliefs or frequencies.

### 3.2 Results: adversarial checks on M04 publication regime

Original M04 constructed parameters: cash=8 tokens, d=3, f_w=.5, f_s=0, r=.5, g=0, p_lift=.15/r_lift=.50, effort costs .04 each, overhead=.10. q=.25, s0=1, s1=0, v_U=1. In two M04 named worlds its equal-weight breakpoint is reproduced; on the expanded support:

| Hypothetical setting | Uniform unique provider BR across all priors | Point-mass alternatives if not uniform |
|---|---|---|
| Neutral visibility v_R=1, L=4 | placement | — |
| Linked visibility v_R=.25, L=4 | none | — |
| Linked v_R=.25, L=3 | none uniform | none: 28 classes; placement: 772 |
| Partial resolution, s0=.5 | placement | — |
| Resolution independent of hire, s0=s1=.5 | placement | — |
| Retention effort halves adverse-evaluation probability | both | — |
| Both support efforts each halve adverse-evaluation probability | both | — |
| Adverse evaluations conditional .45 no hire/.10 hire | placement | — |
| Reversed resolution probabilities, s0=.25/s1=.75 | placement | — |
| Smaller effort effects .02/.15 | none | — |
| Higher effort costs .12/.08 | none | — |

Except named changes, use linked L=4 setting. Exact per-world payoff comparisons against all effort choices **and declining** are in publication-worlds.csv, and every setting's min/max none-versus-placement gap and witnesses in publication-summary.csv. Counts of effective classes and labels in this table are not frequency estimates. "none" is the actual no-additional-effort option, while "none uniform" means no single option uniquely wins at all point-mass priors.

The original contrast is robust to every provider belief on this expanded finite support *at those stipulated parameters*. Neutral min/max placement-minus-none profit difference is +.06971 to +.14259 tokens; linked L=4 is −.03354 to −.02131. But the mechanism is **not structurally robust** to weaker resolution linkage or effort-sensitive feedback. In the retention-quality case, placement alone still loses to none pairwise, yet both becomes the unique overall optimum. Pairwise contrasts cannot be treated as selection among every effort. In particular, M04's first-work direct payment result does not imply retention effort is never valuable: service-quality reputation can reward it indirectly.

For M04's special case where ΔV>0 and no fee is contingent on stay, the pairwise tie is

    L*_w = (.5 ΔP_work + .5 ΔJ − .04)/ΔV.

All 800 classes have positive ΔV here, and L* ranges from 2.9382853299 to 3.3101426538. For any prior, the pairwise breakpoint is a positive-weighted average of worldwise breakpoints. Below the minimum (away from ties) placement beats none for every prior; above the maximum none beats placement for every prior. This is a pairwise statement only; at sufficiently large loss the provider could decline. Do not extrapolate actual profit or threshold from the evidence. At L=3 there are opposing point-mass witnesses, whereas L=4 gives the unanimous full choice shown. Exact breakpoints appear in publication-breakpoints.csv. No assumption of the missing full closure support, no uncertainty from statistical sampling, no actual calibrated L, q, s or v.

## 4. Split fee sensitivity

Under high cash, no reputation loss, no change to refund and fixed placement effort, retention support changes s while neither J nor P_work changes. Thus its direct incremental profit is

    f_s h Δs − c_R.

Only the first-stay part of the compensation rewards this particular retention event directly. When h Δs>0, the tie is f_s* = c_R/(h Δs). The earlier unconditional rebate cancels directly from this comparison under unchanged paths. This identity does not hold for arbitrary cash-limited histories: fees can affect future actions. Non-neutral reputation introduces additional ΔV; other pay/quality arrangements may provide different incentives. These are not empirical fee recommendations.

Across all 800 classes and both placement statuses at c_R=.04, the first-stay fee thresholds range .4287 to 3.3080 tokens. Some exceed the permitted one-wage fee, making retention unattractive under the corresponding *matched effort* comparison. They do not prove that the global provider optimum lacks retention for every other contract or world.

At c_P=c_R=.04, total fee 1, deposit 1, refund 0, no reputation loss, fixed ledger rule, cash 8, compare the complete provider choice across point masses:

| Fee share on first stay (rest on first work) | Placement-only classes | Both-effort classes | Unique response for every prior |
|---:|---:|---:|---|
| 0 | 800 | 0 | placement |
| .25 | 800 | 0 | placement |
| .50 | 708 | 92 | none uniform |
| .75 | 332 | 468 | none uniform |
| 1.00 | 82 | 718 | none uniform |

60 split-fee settings vary c_P and c_R, with all five splits. More retention-weighted compensation can change effort, but even a pure first-stay fee is not universally sufficient to induce retention in the declared finite support and cost model. The distribution across support is not the chance of each effort. Full-support different worlds, observable service provisions, long-run pay, and effort costs can change the ranking. No actual provider's contract is evaluated.

## 5. Earlier rebate timing: theorem and counterexamples

Hold effort fixed at placement and the contingent fees, upfront payment, unconditional guaranteed rebate amount, no-hire refund (zero in these cells), reserve (one token), source world and public-history rule identical. Compare unconditional rebate after period-2 action/fee versus after horizon. Both entitlement and amount are the same in these tests; this **is not** a comparison of a conditional deposit return with a different eligibility rule. The early rebate is paid regardless of job or complaint, including when outside/distressed. No cash is credited before its contracted time.

For a fixed complete action/outcome history, earlier rebate makes cash before the terminal payment weakly higher at every corresponding time, and final cash identical. With the same realized actions, earnings and fee triggers, the minimum cash cannot decrease and prior risk cannot increase. This is a pointwise ledger identity. If the identical public rule is cash-dependent, however, earlier cash may unlock a different action; then histories/earnings/fee events need not be the same, and no global monotonicity follows.

In the 36 matched release-time cases (three initial cash values, three upfront amounts, .5 or full rebate, two fee splits), enumerate the exact complete structural tree for both release dates. Independent checks on every effective class and path confirm all extrema. Example contrasts, ranges in percentage points on early-minus-late visibility-independent career metrics:

| Cash, upfront, unconditional rebate, fee first work=1 | Δ deadline E | Δ reserve breach B |
|---|---:|---:|
| 3, 1, 1 | +13.20 to +24.42 | −42.42 to −21.57 |
| 3, 1.5, .5 | −29.11 to −2.22 | +100 to +100 |
| 5, 1, 1 | 0.00 to 0.00 | -18.66 to -6.47 (unchanged paths) |

The second row is a constructed adversarial counterexample to **unconditional** earlier-payment-risk reduction under a fixed cash-adaptive rule. Begin with 3, pay 1.5, bridge to 2.5, build to 1.5. If rebate .5 arrives after build, cash=2 at t3, permitting evidence expenditure that leaves zero cash (reserve=1 breached on every path). Without early rebate the t3 evidence action is unaffordable, so the declared rule bridges instead, conserving liquidity and applying later. A different learner rule could choose to bridge even when evidence is affordable; we do not claim that early cash worsens the optimum over all rules, nor that an early rebate is undesirable in practice. The first example shows the opposite, and unchanged-history cash monotonicity remains intact.

For a nonzero unchanged-history example, with cash 5, deposit 1, full rebate 1 and split fee .5/.5, ΔE=0 and ΔB ranges −18.66 to −6.47 points. The path set is identical; only earlier cash prevents reserve breaches. All 57,600 matched world/contract path evaluations and 100 unchanged-structural-history checks are independently interpreted. No endogenous provider re-selection in these timing contrasts, hence they isolate release and public-rule response. No counterclaim about actual financial rights, refunds, or advice.

## 6. Scientific relevance and stopping rule

Classical performance-incentive research gives an appropriate motivation, not an external validation of marketplace behavior. Courty & Marschke studied strategic performance reporting in a government organization (Journal of Labor Economics 22(1), 23–56, 2004, DOI 10.1086/380402; publisher abstract inspected). Heckman, Heinrich & Smith studied a historical job-training performance system (JHR 37(4), 778–811, 2002; NBER Working Paper 9002, DOI 10.3386/w9002, abstract and metadata inspected), distinguishing short-run measured performance from longer-run impacts. Different institutions, populations and designs; no quantitative result is transplanted.

The adversarial result is not "all mentors have an incentive to suppress reviews" or "postpayment is bad." Instead: (i) authenticated selected testimonials and a success-contingent fee alone do not identify cohort outcomes or guarantee incentive alignment; (ii) timing and verifiable performance trigger matter; (iii) an illustrative reputation mechanism remains mathematically plausible across a substantially larger theoretical support while explicit counter-assumptions refute universality; (iv) no actual publication/quality/effort/contract effect has been estimated. The actual original dispute remains unauthenticated, no independently verified H1/H2 cohort or review-submission frame admitted, no actual alternative-provider controls or causal data. Source-level evidence from M02/M03 remains separated from this model. Public absence, silence and unavailable records do not establish wrongdoing. We did not contact Anton or publish anything.

Proposed stop: stop adding numerical worlds for a real-market verdict until independently reconciled data change the admission gate. M06 should consolidate I/II/III contributions and limitations into an independently reviewable manuscript and public model/response protocol, with adversarial refutation invited. More complex hypothetical computation may expand conditional questions but cannot recover absent empirical denominators, actual agreements, fee events, comparable outcomes or authentic review histories. The present package is a bounded research milestone, not a fully reviewed paper, external preregistration, final public release, or independent human verification.

## 7. Reproduction

`make qualify` regenerates every CSV byte-for-byte, verifies the 8656→800 map, 1440 M04 code correspondences, 6400 analytical-versus-path computations, 8800 publication intersections, 48000 split-fee settings, 57600 independent timing replays and witnesses, and exact empirical-empty status. `make mutants` deliberately alters semantic seams; `make source-check REPO=/path/to/market-for-kittens` reconstructs selected input evidence from exact pinned sources into scratch. All source/empirical provenance is in data/ and evidence/source-pins.csv. Python standard library only; floating-point probabilities, exact integer quarter-token cash, numerical 1e-10 comparison tolerance. No independent formal proof by theorem prover, no independent human review or claim of empirical effectiveness. The analytic proofs above and independent executable oracle are complementary.
