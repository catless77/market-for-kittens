# The Market for Kittens III
## When remedies and reputation interact: selection, contract risk and truthful career decisions in IT mentoring markets

**III-M01 · 2026-12-28 · Research protocol and executable methodological note · v0.1.0**

**Disposition:** foundation / controlled review candidate. Not a completed empirical paper, causal verdict, forecast, legal opinion, or release authorization. No new participants or private data were collected. Project authorship/disclosures and independent human review are pending.

### Abstract

Selected testimonials can be genuine and still fail to identify either the distribution of learner experience or the probability of durable career entry. A recent first-person account of mentoring raises hypotheses about mixed upfront and contingent fees, promised versus delivered services, negotiated refunds, and whether complaint resolution changes review visibility. Published platform descriptions provide both reasons to investigate those hypotheses and counterevidence to a universal exclusion claim. We integrate Paper I's partial-identification and incentive framework with Paper II's distinction between competing career outcomes and constrained truthful search decisions. A finite counterexample constructs two 1,000-engagement populations with identical 210 published records, including 200 verified starts and 10 observed non-starts, but adverse-experience rates of 4% versus 60% and start rates of 70% versus 25%. A realized publication-ratio bound demonstrates how audited selection would narrow the uncertainty. A two-period illustrative contract ledger shows that even a mentorship pathway yielding a better worst-world entry probability can fail a reserve-breach cap because upfront payments occur before any refund. These are constructed mathematical results, not estimates of actual mentoring quality, review bias, prices, career benefits, or provider conduct. We propose an independent cohort audit, a separate dispute-resolution and publication analysis, and a public falsification protocol.

## 1. Research question and prior-paper bridge

**Can an IT mentoring market provide genuine value and genuine published reviews, yet leave prospective learners unable to identify the risk of poor delivery, financial distress, or unsuccessful/durable career entry? Which verifiable measurements distinguish that situation from a market with effective protections and informative feedback?**

Paper I (I-M20) established that selected platform aggregates, worker self-reports, and organizational encounters have different reporting units. It showed that neither a platform's selected placement count nor a published employee-experience statistic identifies a cohort rate or causal effect. Its provider payoff included a fixed fee, success fee, delivery cost and expected remedy losses. It explicitly left the actual enforcement, delivery and selection processes unmeasured.

Paper II (II-M36) supplied a decision framework for truthful actions under a fixed unknown market world, different time-horizon outcomes, cash constraints, and uncertain preferences. It did not estimate mentoring returns, add an explicit paid-mentor contract to its central action menu, or calibrate parameters from Paper I. It studied a low-skill newcomer, whereas the new account is from a person reporting prior commercial experience and relocation. These are distinct strata; do not transfer the focal newcomer model unchanged.

Paper III connects, rather than averages, the predecessor results:

    market demand and screening (Paper I/II)
             ↓
    learner baseline, contract, liquidity, truthful actions
             ↓
    service delivery, search, offer, start, retention and cash outcomes
             ↓                          ↓
    quality experience / complaint    remedy, refund, settlement
             ↓                          ↓
    solicitation → submission → admission/verification → publication → persistence
             ↓
    visible, selected information → next learner's decision

A refund can improve consumer welfare while public feedback remains selected; a fair verification system can exclude false complaints while still altering coverage; an accurate positive review is not a random draw from all engagements. These mechanisms must be assessed separately.

## 2. New evidence and proposed changes to Paper I

The external complaint supplied by the researcher is a **single attributed, unverified testimony** (T01, source register). It points to potentially testable seams. The screenshots, original bot interactions, agreement, payment and refund receipts, provider correspondence, offer status, and video transcript were not accessible. Do not treat repetitions or reposts as independent confirmation. The narrator's assertion of invented offer-field values, if correct, means those fields cannot be used as evidence of employment. No finding of deception, contractual breach, unlawful conduct, coercion or institutional responsibility is made.

| Account (all attributed) | Model extension | Evidence that could support or refute it |
|---|---|---|
| Upfront fee plus contingent salary fee; different menus | Deposit / postpayment terms and timing; liquidity risk | Exact dated offer, contract, service tier, payment schedule and salary definition; actual receipts |
| Refund reassurance allegedly differed from later support position | Stated versus applicable refund rule; amount and delay | Complete dated advertisements and conversations, agreement, version, settlement and transaction records; both parties' response |
| Introductory calls counted within an eight-call package, reported six substantive lessons | Promised, delivered, and adjudicated service units | Service definition, dated call logs and course deliverables; distinction between expected quality and contractual requirement |
| Alleged no automated applications over a 2–3 week interval after requesting the service | Promised service access and fulfilled activities; acceptance, offer and start are separate | Eligibility, activation records, execution logs, dates, requested and excluded targets |
| Review path allegedly required offer metadata and review was withheld after partial refund | Review route eligibility, outcome-conditioned collection, complaint resolution, publication | Historical bot and rule versions; all submission paths, audit logs, review text and status reasons, settlement terms, reviewer consent, comparable cases |
| Dissatisfaction reported despite financial settlement | Pre-resolution review content, quality at horizon and financial resolution as different measures | Independent interview, original submissions, adjudicated remedy status and dated follow-up; correction opportunity |

**New independently retrieved source content.** The 2R directory identifies the platform as part of OM's ecosystem and describes both favorable and unfavorable review publication, authentication and dispute handling (P10). A separate indexed rendering includes a negative review with a platform response; this is evidence against an absolute no-negative-publication assertion, not a validation of unbiased coverage. The linked general review rules effective 2026-10-21 distinguish non-offer reviews, (longer) negative-review verification, and verified work starts from duration to offer (P09+). The separate negative-review regulation is named but was not retrieved. A public account on Nazarov's channel explains that the marketplace lacks comprehensive employment statistics, fees can be paid partly upfront, and review handling involves both negotiated termination and contract-based assessment (P11); the exact post date and incident-time rules need alignment. The policy page says subjective evaluations are preserved; the public account describes non-publication of certain subjective feedback. This is a versioned distinction requiring clarification, not proof of inconsistent operation.

Proposed I-M21 addendum **after** checking source versions and obtaining response opportunity; preserve I-M20 as a historical version:
1. Extend P09 to document positive *non-offer* channels, negative-review workflow and separate rule document; distinguish policy from implementation. Do not presume an offer-only route is universal.
2. Add P10/P11 provenance as same-publisher descriptions (not independent outcome data). Explicitly distinguish review validity from coverage and public display from the internal database. Preserve the earlier placement-count identification gap.
3. Add a complaint/refund/publication selection layer and definition of adverse experience independent of contractual violation and career outcome.
4. Distinguish paid novice entry, experienced job change, stack change, and relocation. The case is not evidence that an intervention works or fails for first-time IT entrants.
5. Replace the single illustrative remedy term for new analyses with distinct cash refund, private dispute resolution, sanction and potential reputational consequence. Avoid double-counting those effects.
6. No changes to the earlier survey, flag/exposure or causal bounds are warranted numerically by this testimony. Do not pool unrelated study samples, selected reviews, or self-reported experience. No claim of mentor-assisted fabricated experience is added from T01.

## 3. Measurement model and finite identification

### 3.1 Units and observables

Define a cohort before analyzing outcomes: distinct paid first engagements with one defined service class and enrollment window, each mature at a common horizon H (primary: 180 days; follow-up 365 days and fixed 90 days after first work start). Report repeat engagements, prior experience and location separately. Do not assume one review is one unique person; deduplicate engagements and distinguish multiple services.

For each eligible engagement:
- J_H: at least one actual paid target IT work start by H (not an offer or interview). E_H: employed in target work at H. R_90: still employed at fixed 90 days after a start, with denominator/risk set stated. For experienced workers specify an appropriate target transition and baseline job; do not confuse new start with first-ever IT job.
- D_H: independently elicited binary unfavorable assessment of the *delivery experience* at H using a fixed question and thresholds (not legal violation, not merely failure to obtain an offer). Record both original quality and satisfaction after resolution; a participant may value the refund and still disapprove of service.
- V: separately adjudicated material delivery discrepancy under a dated, predeclared service specification; unknown when incomplete evidence. Never substitute D_H for V.
- C: complaint, initial review content and date; S: resolution status, date, amount and form incl. withdrawal. Refund is separate from complaint closure and from publication.
- A: authentic, eligible, content-admissible submission by an independent assessor under a predeclared scope (disputed, unknown and false/fraudulent labels separate); P: publicly visible by a fixed lag; P_end: persistence at a declared date. Record all invitations, attempts, incomplete forms, submission, verification, appeals, refusals, withdrawals, pending and off-platform channels and eligibility version.

The population estimator of D_H and the publication analysis among genuine submitters are different estimands. For publication comparisons freeze submitted-review valence before any later remedy; D_H is not automatically equivalent to that valence. Report time ordering, allow pre-submission settlements, and do not condition away a selection mechanism. Classification alignment between published reviews and D_H is an explicit assumption of the mathematical example, **not** an established feature of the platform.

### 3.2 Partial-identification result

Assume a finite aligned mature cohort of N distinct engagements; a public observation is a genuine, correctly classified, unique cohort record without false positives or duplicate labels. Let a be observed D_H=1 records and b observed D_H=0. Let D be the total number of D_H=1. The sharp envelope is

    D ∈ [a, N − b],
    Pr(D_H=1) ∈ [a/N, 1 − b/N].

Proof: at least a cases have D_H=1 and at least b have D_H=0. Any integer number from 0 to N−a−b missing cases can be assigned D_H=1, with the others D_H=0. Both endpoints and all intermediate integer counts are attainable. This is a deterministic compatible-count envelope, not a confidence interval. Without an aligned cohort denominator and deduplication, the displayed fraction alone provides no nontrivial population bound (closed limiting envelope [0,1] absent restrictions). With false classifications or overcoverage, Paper I's eligibility/classification layer is required before this argument.

For a,b>0, the realized capture fractions are a/D and b/(N−D). Suppose an independent audit justifies the realized directional ratio constraint 1/Γ ≤ (a/D)/(b/(N−D)) ≤ Γ for Γ≥1. Then

    ceil[N a/(a+Γ b)] ≤ D ≤ floor[N Γ a/(b+Γ a)]

intersected with [a,N−b]. Equivalently enumerate exact integer D and cross-multiply using Γ represented as a rational. An empty set rejects that exact-count/ratio combination (e.g. exact equal realized capture may be arithmetically impossible); it does not refute equal stochastic review propensities. No Γ is justified by T01. Separate empirical modeling is needed for probabilistic capture, sampling error or misclassification.

For a start event, replace a,b with known verified starts and known verified non-starts, not positive and negative reviews. These counts do not identify the counterfactual. Paper I's ATT envelope applies only after coherent cohort/outcome alignment and explicit untreated restrictions.

### 3.3 Constructed observational-equivalence witnesses

All 1,000 records in each possible population are synthetic, every displayed review genuine, correct and aligned by construction. The observed counts are identical; no real cohort or review records are used. Non-adverse does not mean objectively good delivery. Resolved is coded only among adverse cases for this witness.

| Quantity | World A | World B |
|---|---:|---:|
| Eligible engagements | 1,000 | 1,000 |
| Published non-adverse / verified start | 200 | 200 |
| Published adverse / verified non-start | 10 | 10 |
| Adverse share among all 210 public records | 4.76% | 4.76% |
| Adverse share across entire cohort | 4% | 60% |
| Start share across entire cohort | 70% | 25% |
| Resolved adverse cases (illustrative, not publicly observed) | 15 | 520 |
| Ratio of realized adverse to non-adverse publication rates | 1.2 | 1/30 |

The unconditional sharp range for D_H is 1–80%; the start-share range on these synthetic observations is 20–99%. The data cannot tell A and B apart. The calculated adverse bounds at symmetric Γ=2,4,10,30 are 2.5–9%, 1.3–16.6%, 1–33.3%, 1–60% respectively. Audit of capture fractions is valuable; counting additional selected testimonials alone cannot solve the missing denominator or selection problem. The world B witness does not imply that settlement caused missing reviews. The construction is an application of ordinary partial identification, not a novel theorem.

### 3.4 Reviews, remedies and reputation

Factor public visibility by successive conditional stages for the aligned label/outcome strata: invitation/access, attempt, submission, authenticity/admission, publication, persistence. These conditional fractions multiply (by the chain rule, not assumed independence); each may differ by horizon, service, prior skill and remedy outcome. In particular a genuine reviewed learner can disappear from the public sample after no offer, contract conflict, withdrawal, resolution, delay or other policy decisions. Distinguish those pathways from fabricated reviews.

A risk-neutral provider evaluating a particular already-raised complaint may compare a refund R with expected avoided private dispute cost B and expected reputation loss L conditional on public adverse publication (p_0 without refund versus p_1 with refund). The stylized expected payoff difference is

    Δ = B + (p_0 − p_1)L − R.

If Δ>0, settlement is privately cheaper. If p_0=p_1, it can still be worthwhile when B>R. No inference about unobserved intent, causation, real sanctions, profit or negotiation follows. Resolution can be good for both parties. The question is whether information necessary for future consumers is lost despite a genuine, independently classified experience; privacy and due-process alternatives must be included. In a separate ex-ante provider game, add expected private remedy and reputational consequences exactly once to Paper I's payoff, allowing compliant and noncompliant cases to both produce complaints. The static conditional comparison above is **not** a solved repeated-game equilibrium or evidence of any actor's behavior.

A useful design comparator: preserve accurate review content plus an explicit status such as resolved or contested, subject to privacy, truthful content verification, consent and appeal, rather than treat financial settlement as automatically equivalent to quality. Also model actual complaint outcomes, consumer utility, audit cost, malicious or unsubstantiated reviews and provider due process. Neither always-publish nor always-suppress is assumed optimal.

## 4. Contract layer and truthful career choice

### 4.1 Reported contract menu (scenario, not verified prices)

T01 reports RUB 149,000 upfront + 50% of salary and a different menu of RUB 79,000 upfront + 120%. It mentions a RUB 73,000 partial return; arithmetic leaves RUB 76,000 out of the reported RUB 149,000 (a refund of about 49.0%, not exactly half). We do not know binding terms, required wage base, installments, tax/currency, contingent event, refund eligibility or whether the packages are comparable; the report of a friend is not a matched comparison. Do not treat the amounts as market statistics.

Under a hypothetical one-wage-base contract with deposit d, postpayment multiplier α, probability p of triggering that payment by H, conditional mean fee-base W, and refund r paid only if no trigger by H, expected undiscounted net fees are

    E[F] = d + p α W − (1−p)r.

In this scenario only, no-refund fees (thousand RUB) for the two reported menus differ by 70−0.7pW. They tie at pW=100, holding outcome distribution and services fixed. If p=1, that means W=100; if p=.5, W=200. This is neither a contract interpretation nor a buying recommendation. A later refund may reduce total fees but cannot retroactively restore search runway. For general contracts use a dated event-contingent ledger with actual fees and refund timing, enforceable trigger definitions and alternative outcomes.

### 4.2 Minimal bridge into Paper II (constructed two-period example)

We introduce only two truthful rule choices at entry: self-directed search vs a stylized mentoring package. The hidden strong or weak world is fixed for the full horizon and unknown to the worker. Both worlds and both rule outcomes are fully specified in data/career-worlds.csv; they are illustrative, not empirical. A two-period career model with conditional start probability h1 in period 1 and h2 if still never started, and retention probability r after a first-period start, has

    J = h1 + (1−h1)h2,
    E = h1 r + (1−h1)h2.

No re-entry after separation in this toy; distinguish these outcomes from fixed post-start retention. This is not a replay of II-M36.

Cash tokens are not money or months; a new paid contract costs d tokens at t=0 (self d=0, mentor d=3); one token is debited before each search period. At a first start, a single wage of 3 tokens is received immediately, with contingent fee 1 for mentor and 0 for self. No further wage is modeled. If no start by the end, mentor refunds 2 tokens and self refunds 0. No borrowing; all at-risk search costs must be affordable absent wages. A reserve-breach indicator H_b equals 1 if cash drops strictly below the reserve of 1 after any debit and before a later wage or refund; it does not force cessation. This differs from Paper II's distress convention and should not be equated to it.

| Initial cash | Rule | Worst-world ever entry | Worst-world deadline job | Worst-world breach |
|---:|---|---:|---:|---:|
| 5 | self | 36% | 31% | 0% |
| 5 | mentor | 46% | 39% | 72% |
| 6 | self | 36% | 31% | 0% |
| 6 | mentor | 46% | 39% | 0% |

A no-early-start pathway at initial cash 5 crosses the reserve before the second draw even if the late refund restores cash. If maximum allowed breach risk is 10%, mentor alone is infeasible at cash 5 despite higher guaranteed entry. A lottery over the two complete rules, chosen **before** the world and independent of it, can put at most 10%/72% = 13.8889% on mentoring and maximize worst-world entry at 37.3889%. Cash 6 makes mentoring feasible in this toy, with optimum 46%. The code enumerates feasible mixing interval endpoints and intersections of world-specific affine objective lines. These are conditional guarantees, not individual recommendations or calibrated risk budgets. A lottery is a mathematical convexification, not a proposal for actual random buying.

For the full extension, embed actual payment debits, delivery and search support (including time congestion), eligibility and refund clocks, uncertain compliance, verified offers/starts, separation and bridge work into Paper II's public-history model. Keep a single fixed-world support across components; don't independently minimize each period or allow policies to know latent worlds. Treat learner resources and fees in a dated ledger; utility weights/preferences remain unspecified unless elicited. Compare enrollment against matched truthful self-study, independent mentorship, bridge work, or other real feasible options. Do not optimize employer-facing fabrication.

## 5. Prospective measurement and falsification programme

This is a proposed registration after hypothesis generation, not a claim of prior registration or completed empirical study. Freeze the final protocol, margins, sampling design, analysis code and scope before accessing follow-up outcomes. The case was selected because it was striking; no frequency estimate may use it.

| Hypothesis / question | Primary testable target | Evidence that would weaken or reject the substantive claim |
|---|---|---|
| H1: outcome-conditioned review coverage | Stage-specific invitation/access, valid submission and publication fractions for no-start/start strata at common H; standardized and stratified counts | A version-matched audit demonstrates genuinely accessible equivalent no-offer routes and small or absent measured coverage gaps with adequate precision. |
| H2: resolved adverse feedback disproportionately disappears | Among independently authenticated, otherwise admissible submissions, compare publication and persistence by frozen prior valence and dated resolution status; distinguish pending, voluntary withdrawal and nonpublication | Comparable publication/withdrawal distributions with tight uncertainty bounds, or evidence that different content/eligibility, time, withdrawal or policy versions explain the disparity. No causal inference from nonrandom settlement. |
| H3: published success stories identify neither cohort outcomes nor causal return | Unique mature cohort starts/non-starts/unknowns, calibrated capture, eventual retention, comparator with same target/horizon | Census-quality aligned outcomes and valid causal design narrow the relevant intervals sufficiently; authentic positive reviews alone cannot overturn the logical counterexample. |
| H4: upfront financial risk can reverse feasible choice | Actual fees/refunds/timing, expenses, liquidity before/after, service alternatives; review both positive and adverse learner outcomes | Audited terms/runway, services and outcome kernels establish no material additional reserve breach at nominated reserve thresholds, or robust benefit/feasibility across declared supports. |
| H5: refund visibility changes incentives | Policy permits or excludes resolved accounts, status, settlement terms, appeals, real provider and consumer costs | Independent evidence of a publication-neutral process (p_0=p_1 conditionally, with uncertainty), or costs and mechanisms outside the hypothesized incentive region. Do not infer motive from a refund. |

Operational comparisons must not equate no offer with poor quality; attempt non-publication status cannot be assumed from absence in a channel. Primary H1/H2 analysis: report absolute percentage-point differences and exact counts with uncertainty under the chosen independent sampling design. An initial proposed practical-equivalence margin is 5 percentage points for each preregistered primary coverage gap; confirm or change with domain reviewers **before** collecting outcomes, justify by user decision relevance, and calculate power/precision for clustering and attrition. A failure to detect a difference is not equivalence. If data are observational, report standardized descriptive association plus missingness sensitivity; claims of causal effects of publication rules require exogenous policy assignment, an appropriately designed trial or defensible natural experiment. A randomized neutral solicitation or independent review route could test access and reporting; it cannot randomly assign learners to poor service or waive rights. Analyze assignment-to-route (ITT) first. Do not introduce fake reviews or impersonate customers.

### Core audit: request an independent mature-cohort frame

- Obtain dates and unique, privacy-protected engagement IDs from the complete marketplace referral/payment frame and mentors' records where transactions occur off-platform. Specify bounds for missing enrollments, duplicates, renewals and direct sales. Verify counts against independent receipts under consent; provider self-reported counts are not a census unless validated. Stratify by service, contract version, mentor, country/market, prior paid IT experience and month.
- Sample invitations from that frame independently of employment, complaint and refund. Collect a standard delivery rating at fixed H, original promises and actual delivery, actionable milestones, outcome, and resolution history. Record non-contact and refusal; model bounds for coverage, item response and classification as in Paper I. Follow-up at H=365 and fixed 90 days post start; censoring and unavailable follow-up reported.
- Match stage-level counts and dates to original bot/form routes, archived rules, separately versioned negative-review guidance and internal event/reason logs. Review validity assessed blind to valence as far as practicable; separate minimal factual authentication from quality evaluation. Adjudicate false positives/negatives in both directions. Count pending and withdrawn; report platform appeal and retention status.
- For causal enrollment effects, a defensible assignment of invitation/available slot (intention-to-treat) with valid outcome tracking is a potential design; effects of enrollment need additional assumptions. If infeasible, retain partial identification and report selection sensitivity. Do not transport a benchmark from Paper I/II or another country/cohort.
- Public data release should use aggregate validated tables, a data dictionary, source versions, extraction/query rules and reproducible code. Avoid raw payment/chat/employer/contract identifiers, photos or CVs; suppress small cells while maintaining explicit missing-count intervals. No scraping gated private records or deceptive test submissions. Obtain participant consent, ethics and legal review where required; none claimed here. Report provider and complainant responses and unresolved discrepancies. A credible response can correct facts and change the model inputs; silence is not evidence.

### Minimal requested aggregate table (not yet data)

One row per fixed cohort/stratum and as-of/lag date; mutually exclusive cells including unknowns. Independently audit totals:
1. Eligible engagements; duplicates/exclusions; mature vs immature/unknown; prior experience; enrollment period; service/price/refund tier; applicable rules.
2. Verified H-start, H-no-start, unknown; H-employed and since-start retention risk sets separately; fees paid, fee triggers, refunds/amount/date in bands, original refund rule.
3. Independently elicited D_H and unknown; adjudicated V and unknown; original review valence, complaint state, remedy status and time; preserve separate classifications.
4. By aligned outcome/review/settlement strata (with missingness), number solicited, access/attempts, completed submissions, genuine/admissible, declined/reason, pending, withdrawn, published and still visible; cohort denominator plus conditional denominators.
5. Audit sensitivity/specificity, frame coverage and record linkage quality. Denominator mismatches reported, never silently filled.

## 6. Next milestones and stopping rule

| Stage | Deliverable / evidence gate |
|---|---|
| III-M01 | This protocol, constructed finite witnesses, review bounds, contract ledger, independent executable checks; no empirical model verdict. |
| III-M02 | Versioned case/official-source audit, evidence recovery with consent, source correction request, preregistered measurement dictionary and margins; if inaccessible, mark unverified. Draft controlled Paper I addendum, independent Russian-language check. |
| III-M03 | Independent pilot cohort/funnel data if permissions and sample frame available. If absent, do not manufacture a dataset; publish a transparent bounded mathematical analysis after release review. |
| III-M04 | One matched extension of Paper II with fixed-world contracts and robust criteria, stress-tested against affordability, delivery, refund delay, outcome and preference uncertainty; no exhaustive redevelopment of II. |
| III-M05 | Reproduce all figures, assess empirical identification and alternatives, red-team source claims, test falsifiers, publish corrections. Independent human expert and participant/affected-party review. |
| III-M06 | Final author-approved public paper, open code/data dictionary, versioned release (GitHub plus archival DOI if appropriate), dated response log. |

Stop extending the theoretical model when the central counterexamples, count envelopes, matched liquidity comparisons and declared falsifiers are verified and the next inference depends on unavailable data rather than mathematics. Do not keep adding constructed worlds to manufacture a real-market verdict. A model can be publicly useful even if the empirical conclusion remains unknown.

**Public falsification principle:** Invite Anton Nazarov, mentor/platform representatives, researchers and learners to critique the same versioned assumptions, evidence and code; specify which dataset, policy version or counterexample would change the conclusion. We bear the burden of supporting factual claims. Neither a request to respond nor a disagreement substitutes for independent evidence; a lack of response is not a concession. See RESPONSE-REQUEST.md for a draft in Russian, not sent.

## 7. Reproduction and declarations

Base R source and two synthetic CSVs are contained in this package. Run `Rscript run.R` and `Rscript verify.R`, or `make qualify`. The finite implementation checks count consistency, 1,680 small-count selection-ratio comparisons, observational-equivalence invariants, fee and settlement arithmetic, an independent ledger expectation formula, and a two-rule optimum with dense-grid and line-crossing checks. Six deliberately incorrect implementations were rejected by the same verification suite. These are bounded mathematical/software checks, not independent replication of the two predecessor engines, proof of real-world behavior, or a full formal verification. See SOURCES.md for source status. No private source material or raw personal data is redistributed. A language model helped draft and implement this milestone; author review/disclosure, independent methodological review, affected-party factual correction and publication authorization remain outstanding. Code and generated result tables are ready for a public repository after those release checks and license approval.
