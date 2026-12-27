# What can public evidence identify about the IT mentoring market?

**Exploratory research synthesis — 2026-12-27 — M11 / v0.11.0.** Draft for disclosure review, not a finding of misconduct, not a peer-reviewed paper, and not a population survey. All results below distinguish a published claim, conditional mathematical inference and finite synthetic counterexample. No private candidate or employer records were collected. This analysis contains no individual classifications.

## Executive findings

1. Experience inflation is discussed openly in platform materials and reported by surveyed employers; there is evidence of a reported problem and reported screening adaptations. The public data inspected do not identify its prevalence among applicants, mentees or mentors.
2. The platform's own voluntary survey is potentially informative about its respondents. Even if its reported counts are internally reconcilable and every answer is truthful, modest differential participation can overturn a majority inference in a hypothetical aligned source population. Its actual recruitment and response mechanism are not established.
3. Advertised tariffs, selected offers, reviews and a public roster are not realized revenues, success probabilities, representative satisfaction measures or a conduct census. They are useful for constraints, counterexamples and exposing assumptions.
4. Conditional simulations show incentives for lower delivery effort, paid visibility, delayed postpayment and credential inflation in some environments. Other admissible environments reverse several of these conclusions. The models do not establish that any such mechanism dominates the real marketplace.
5. Employer-side costs can increase even when hiring or retention improves in a model. Dynamic responses can change the affected population and the sign of a modeled benefit. No actual employer externality is estimated. A blanket claim that any practice always wins, or that a single institutional design always benefits all groups, is not justified by these models.

## 1. Evidence ledger and transport restrictions

All newly transcribed quantitative claims are in `data/m11-observations.csv` (28). Source roles and incompatible populations are executable constraints, not just narrative caveats. Source URLs were inspected on 2026-12-27. No representative sampling or independent authentication of platform records is claimed.

| Source | Published description | What is not established |
|---|---|---|
| [2R survey](https://2r.ru/knowledge/articles/rezultaty-oprosa-nakrutka-opyta-v-it) | 4,200+ participants; 2,822 affirmative; 66.2% reported experience inflation. Motives include first job (60.9%) and HR filters (80.9%). | Sampling frame, item denominators, response rates, independent verification, comparability with platform enrollment |
| [2R statistics](https://2r.ru/statistics) | 2,602 selected successful cases; 290,000 RUB gross monthly median; first-work median 265,000 RUB; mean time to offer 5 months | Unique aligned enrollment denominator, completeness, failures, actual income, causal value added |
| [CNews report attributed to hh.ru](https://www.cnews.ru/news/line/2025-10-15_nakruchennyj_opyt_v_it) (2025) | 200 surveyed employers, 65% reporting encounters with inaccurate CV information over a year | Individual exposure counts, comparable IT-specific definition, item denominator and sampling design |
| [Habr Career, Cyberprotect and APKIT report](https://habr.com/ru/companies/habr_career/articles/976114/) (2025) | 99% awareness, 64% report regular encounters with experience inflation, 31% strengthened document/recommendation checks, 21% introduced mandatory tests or live coding | Number answering each item, exposure window, independent outcome/cost measures |
| [Popova and Tyumeneva (2025), DOI 10.14515/monitoring.2025.6.2803](https://doi.org/10.14515/monitoring.2025.6.2803), pp. 190–191 | Two junior developer profiles in Moscow, age 25 vs 52, reported application/outcome counts | Experiment on fabrication, actual hiring, platform outcomes or national representativeness |

The two employer sources report encounters in organizations, not the fraction of individual candidates. The HH report's broader inaccuracies category and the Habr experience-inflation category are not interchangeable. The sources cannot be combined into a pooled estimate or meta-analysis. The two employer reports need not be statistically independent. Deleting any one of the three survey source families leaves some report of discrepancies, but deleting the platform survey removes the candidate-side report in that particular synthesis; no deletion case identifies prevalence.

M9's relational taxonomy distinguishes material claims made to employers from commercial conduct toward mentees. A mentor may be transparent with a mentee while facilitating a materially false claim to an employer. Conversely, inadequate or expensive service alone does not establish intentional commercial deception. The study owner's proposed universality of facilitation and awareness is an explicit scenario, not an observed enrollment-weighted census. No class shares are inferred from advertising. M6–M8 used an older taxonomy: their W/G/B labels must not be reinterpreted as M9 categories.

## 2. Identification: platform survey

Assume 2,822 and 66.2% refer to the same question and denominator, with rounding to nearest 0.1 percentage point and half-up tie rule. The exact possible denominators are 4,260–4,266, corresponding to 66.15096%–66.24413%. This is a reconciliation of published numbers, not independent confirmation of the number of participants.

Let q be the actual affirmative fraction among respondents; r the reported fraction. Assume classification sensitivity Se and specificity Sp. With Se in [se_min,1] and Sp in [sp_min,1], the attainable q interval has endpoints max(0,(r−1+sp_min)/sp_min) and min(1,r/se_min). Let R be the ratio of response probabilities for actual affirmative vs negative members of a hypothetical common sampling frame. The prevalence *within that frame* is p=q/(q+R(1−q)). Restrict R to [1/gamma,gamma]; gamma=0 in files denotes unrestricted selection closure, not R=0. Without a verified sampling frame, these conditional bounds cannot be transferred to the platform or Russian IT.

| Maximum response probability ratio gamma | Perfectly accurate answers | Se and Sp each at least 0.8 |
|---:|---:|---:|
| 1 | 66.15–66.24% | 57.69–82.81% |
| 1.5 | 56.58–74.64% | 47.62–87.84% |
| 2 | 49.42–79.70% | 40.54–90.59% |
| 3 | 39.45–85.48% | 31.25–93.53% |
| 5 | 28.10–90.75% | 21.43–96.01% |
| 10 | 16.35–95.15% | 12.00–97.97% |
| Unrestricted | 0–100% | 0–100% |

These are unions of conditional identification intervals over rounding-compatible denominators, not confidence or credible intervals. Under perfect reporting, the selection ratio at which the lower bound first reaches 50% ranges from 1.9543 to 1.9624. Thus a participation ratio of 2 is sufficient to undermine a majority inference even with perfect reporting. This says nothing about whether an actual ratio of 2 occurred.

441 complete factorial rows cover denominator, gamma, Se and Sp, plus a 378-row restricted design excluding unrestricted selection. Exact variance decomposition attributes 97.75% (95.60% bounded-gamma-only) of total-order variance of interval width to gamma in these particular unweighted designs. Not an empirical variance share or a calibrated probability. Rounding contributes little; selective observation matters much more.

The survey also reports 77.3% non-revelation, 48% no probation difficulty, 26.2% passing despite difficulty, and 3.1% dismissal. Denominators, follow-up, and verification are not established. We do not add outcome categories or label non-revelation an employer detection rate. With known aligned coverage c and accurate observed outcomes, the missingness-only interval is [c r_lo, c r_hi+1−c], with printed rounding uncertainty; c=0 gives no restriction. See `outcome_missingness.csv`.

The earlier stakeholder-reported 0.52% negative review share is not an independent satisfaction measurement. If review labels were perfectly accurate and publication probability ratios restricted to gamma=10, dissatisfaction in a hypothetical aligned frame could range from 0.052% to 4.968%; unrestricted gives [0,1]. M1's different, broader assumed publication mechanism yielded 0.052%–67.65%. Neither is an actual dissatisfaction estimate.

## 3. Employer encounters and an external study

Assume all 200 HH respondents answered and the rounded 65% used nearest whole-percent half-up rounding: possible positive counts are 129 or 130. With exactly n independent identical exposures per employer, true-positive reporting probability Se, false-positive reporting probability fp and exposure-level prevalence p, the encounter probability is 1−(1−[Se p+fp(1−p)])^n. Under the declared grid of n, Se=.25/.5/1 and fp=0/.002/.01, the feasible conditional exposure-level hulls are:

| Reviews per employer | Implied prevalence, broad inaccuracies |
|---:|---:|
| 5 | 17.89–75.75% |
| 20 | 4.09–20.45% |
| 100 | 0.0306–4.18% |
| 500 | 0.00693–0.839% |

Six of 72 design combinations are incompatible and retained as such. Real firms have heterogeneous applicant counts, correlated exposures, and heterogeneous recognition. These are inversion stress cases, not applicant or IT prevalence estimates. The Habr percentages corroborate reported concern and adaptive screening only.

The age-profile correspondence study reports 110 applications for each profile in Table 1 but Table 2 describes only 107 older and 106 younger outcomes. The older profile has five recorded invitations, the younger 18; invitation includes expressions of interest and/or assessment steps. Conditional on the classified outcomes being a subset of sent applications, enumerate all 20 ways to allocate unresolved invitations:

| Quantity | Finite all-attempt range |
|---|---:|
| Age 52 invitations | 5/110–8/110 = 4.55–7.27% |
| Age 25 invitations | 18/110–22/110 = 16.36–20.00% |
| Age 25 minus age 52 | 10/110–17/110 = 9.09–15.45 percentage points |
| Overall invitation | 23/220–30/220 = 10.45–13.64% |

Complete-case overall invitation: 23/213 = 10.80%. The paper's tables differ by seven applications; absent underlying paired outcomes we do not decide why, perform an iid significance test, or use these quantities as placement probabilities. This is evidence about invitation differences within the reported experiment, not evidence that fabrication improves offers.

## 4. Successful case accounting

2,602 and the separate stakeholder-reported 2,550 offer-related records are different anchors; never add them. Let N be a hypothetical aligned enrollment cohort, f the fraction of displayed cases representing unique in-window successes, K=f C, and c_min the minimum ascertainment fraction of all successes. All counts are integers. K>N means infeasible. Otherwise total successes lie in [K,min(N,floor(K/c_min))], with upper N if c_min=0. The lower and upper rates divide by N. With no counterfactual, a treated-cohort causal binary contrast has bounds [lower−1,upper].

For example: taking C=2,602, N=5,000, f=1 gives 52.04–100% with no minimum ascertainment; if c_min=.8, 52.04–65.04%. Even in that hypothetical case the causal effect is bounded only by −47.96 to +65.04 percentage points. Neither 5,000 nor .8 is an established platform quantity. The 150-row full sensitivity design exposes rather than hides these dependencies. Earlier M1 implied enrollment ranges for its assumptions: approximately 1,587–204,000 (stakeholder 2,550) and 1,619–208,160 (2,602). These are not measurements of enrollment.

## 5. Conditional mechanism synthesis M0–M10

228 finite-design metric hulls, 84 count records, 44 adversarial target/domain statuses and 399 policy/objective rows are reconstructed from the predecessor outputs. Sign counts refer to design cases or matched seed/cell contrasts, not probabilities of real scenarios; no pooled denominator. A bound on a finite case bank is not a continuous global theorem.

| Stage | Reproducible result and limitation |
|---|---|
| M0–M2 | 33 source-reported original inputs and 9 original hypothesis statuses. M2 finds 134/1,080 expanded capacity cases inconsistent with their own hypothetical probability constraint. Incremental delivery margin negative in 1,832 and positive in 2,056 of 3,888 cases; light-minus-intensive ranking 45 negatives and 81 positives of 126. Conditional incentive is sign-mixed. |
| M3 | Increasing paid visibility increases light enrollment in all 192 matched cell means, with placements lower in 162 and higher in 30; net difference positive in all 192. Increasing audit detection increases modeled detections in all 288 cell means; placements decrease in 248, increase in 32 and are unchanged in 8. Light/intensive denotes delivery specification, not morality; these effects depend on model assumptions. |
| M4 | Longer delay increases funding gap in 26/192 cells, unchanged in 166; starts decline in 100, unchanged in 92. Mentor net and adaptive/entry effects are mixed. Public tariff waves record 27 and 61 distinct tariff IDs separately, not realized contracts. |
| M5 | 117 nominal tariff IDs in full snapshot; strict missing-menu fraction ranges 78.26–100% across specialty roster membership slots (GO 84%; DE 100%). Under the missing-tariff scenario, expensive-minus-cheap contribution is positive in 1,859 and negative in 61 of 1,920 matched seeds; placements positive 496, negative 840, unchanged 584. Neither coverage nor these effects identify actual revenue. |
| M6 | Legacy all-scope contrasts B−G, B−W and G−W have zero strictly-positive lower hulls in each of 990 market/regime cells. W is weakly best across all specialties in 10/99 regimes; G and B each 0/99. No universal proven ranking. |
| M7 | Legacy W displacement in 9,938/2,518,148 nonempty reference records; 412 separately empty. Policy/stress domains have materially different counts (43,035/1,192,227 and 16,854/226,971 nonempty). These correlated synthetic cases have no population weighting. |
| M8 | The reference/systematic search finds no eligible counterexample for F1/F2 in its tested bank where eligibility holds. Adaptive search finds 5/54,257 and 5/46,481 respectively; stress finds 46/44,770 and 44/37,250. A universal finite-model claim can be falsified by one valid witness; none found is not proof. This concerns legacy taxonomy and hypothetical cases, not actual mentor prevalence. |
| M9 | In the legacy-policy p01 fixed-cohort bank (6,360 records), false-claim branch has higher employer nonwage costs in 6,216 (144 zero); outside hires decrease in 5,106, increase in 1,092, unchanged in 162; employer surplus decreases in 4,900, increases in 1,316, unchanged in 144. Conditional externalities, not measured losses. |
| M10 | Among 6,216 active baseline-adaptive cases, higher costs in 6,182, lower in 34; novice retained mass decreases in 122, increases in 6,094; employer surplus decreases in 2,759, increases in 3,457. The novice subgroup is endogenous, so this is not the M9 outside-cohort estimand. Near-stationary distinct endpoints in 32/6,216 baseline adaptive and 50/59 small-outside active cases; 0/6,216 baseline skills. The particular temporary-skills pulse has 0/59 persistent cases under the criterion. No proof of asymptotic equilibrium or real hysteresis. |

Policy results retained separately by objective, model and domain. M9 p02 has zero regret for employer surplus and mentored retention on its restricted sweep but nonzero outside-retention regret; exploratory panel rows differ. In M10 sweep, skills minimizes max regret for employer surplus and novice retention, adaptive for total retention. These are finite modeled decision trade-offs, not mandates for employers. The 399 rows preserve objective-specific witnesses, minima and regret values. No universal empirical ranking.

## 6. What remains unidentifiable, and what public data would help

All 15 target quantities in the estimand ledger remain NOT_IDENTIFIED: actual facilitation, mentee awareness and fabrication, commercial deception toward mentees, six-month cohort placement, dissatisfaction and review fabrication, net mentor contribution, causal placement effect, individual applicant prevalence, detection, retention, causal truthful-novice effects, employer resource cost, and actual equilibrium. Fraction quantities retain [0,1]; causal fraction differences retain [−1,1]; monetary/category quantities have no stated finite statistical identification region. All nine original hypotheses retain their original evidentiary status; three new mechanisms remain unidentified. This is more defensible than converting advocacy, public claims or synthetic world counts into a single probability.

Public-only, in priority order:

1. Dated aggregate enrollment denominators and follow-up disposition counts for the same cohort, definitions, specialties and censoring horizon as published outcomes; explicit coverage, deduplication and outcome verification methods.
2. Published survey methods: sampling frame, recruitment channels, item denominator, missingness, response-selection information. Even aggregate frame/disposition information would help more than additional simulated worlds.
3. Dated aggregate fee, refund, complaint, postpayment and royalty settlement totals, audited where feasible, rather than personal website nominal prices. Preserve roster snapshots with missingness, not identity matching.
4. Independent employer surveys or public aggregate administrative studies with applicant-exposure denominators, common definitions and follow-up; distinguish technical skill, experience accuracy, screening cost and retention. Use already published work; do not stage deceptive applications or solicit identifiable CVs.
5. Longitudinal aggregate applicant and employer adaptation data if investigating feedback or multiple equilibria. For causal inference, require a credible design and alignment before making quantitative estimates.

For an anonymous public report, release only aggregate evidence and reproducible code, versioned protocol and limitations, with an independent methods review and a factual right of reply where appropriate. Do not equate anonymity with proof or use names to assign unobserved conduct. No legal conclusions are drawn.

The M11 conclusion is not that the critics or platform are correct. It is that several economic mechanisms are mathematically plausible, some simplistic universal claims fail conditional stress tests, and current public observations are insufficient to resolve the magnitude or distribution of actual harm. More synthetic models alone will not solve empirical identification.
