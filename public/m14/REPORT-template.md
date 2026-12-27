# The market for IT career mentoring: transparency, incentives and the limits of public evidence

**Research synthesis v0.14.0 | 2026-12-27 | Final technical draft: external review and release authorization outstanding**

## Executive summary

A case study of the Russian IT career-mentoring platform 2R raises three distinct questions: whether learners receive the services and information they are promised, whether experience claims made to potential employers are accurate, and whether the business model and hiring institutions reward desirable behavior. These questions should not be collapsed into a single label of honesty. Published descriptions document commercial arrangements, employment success claims, promotion features, and advocacy of experience inflation. Employer surveys document reported encounters with discrepancies and changes in screening. They do not measure platform-wide misconduct, effectiveness or damage.

We re-examined public aggregate statements, formulated identification bounds and constructed counterexamples. A selection ratio of two can already make the survey majority non-robust; incomplete coverage does so even with equal response probabilities. An employer encounter percentage is not an applicant percentage. Selected success counts identify neither cohort outcomes nor causal value added. An illustrative incentive model shows how delayed payment, delivery costs, credible remedy and erroneous penalties can affect comparative incentives, without estimating their actual parameters.

**Conclusion:** concerns about commercial transparency and credential accuracy deserve evidence-based investigation. Neither the critics' strongest allegations nor the strongest claims of effectiveness can be established from the available aggregates. We do not infer that the concerns are absent or harmless. We recommend improvements to disclosure, measurement and fair assessment which are useful even when the magnitude of the underlying problem is unknown.

## 1. Study scope and methods

This is an exploratory public-source case study, not a representative survey, external preregistration, adjudication of individuals, or verified causal evaluation. No students, employers or mentors were recruited, and no participant records were analyzed. The private development study explored structural scenarios for tariffs, placement, liquidity, ranking, competition and employer feedback. Because its full inputs are not public, its numerical simulation outputs are deliberately excluded here. The accompanying public-only base R package generates every quantitative analytical result reported below, from seven aggregate anchor values and explicit synthetic assumptions. It also supplies an independently implemented output checker. Internal red-team and executable checks do not constitute independent human peer review.

We re-inspected the source pages listed in section 8 on 2026-12-27. The sources are self-reports or reports of surveys; their underlying data and historical versions are not authenticated. Methodological prompts were AAPOR disclosure standards and STROBE reporting checklists (M01, M02); we do not claim compliance. The source set was purposefully selected, not a systematic review. Its limits include selection, unknown denominators, translation and attribution uncertainty, event misalignment and absent counterfactuals. No confidence intervals, weighted market estimates, fitted misconduct rates or pooled survey results are presented.

The relational taxonomy distinguishes learner-facing service delivery and truthful commercial disclosure from employer-facing experience accuracy. A service can deliver real skills and still facilitate misleading representations to employers; accurate disclosure to a learner does not authenticate the learner's résumé. Conversely, an advertisement or a high fee alone does not establish commercial deception. We do not assign categories or intentions to named people.

## 2. What the public material establishes

| Source | Published content | What does not follow |
|---|---|---|
| P01 | The platform describes subscription-based access, profile promotion and an auction feature, postpayment in an earnings calculator, and review verification and dispute handling. | Actual rank effects, cash receipts, complaint prevalence, verification accuracy or quality of delivery. |
| P02 | The public mentor code describes agreed service formats and duties of honest feedback and communication about employment and income. | Whether every mentor adheres to these rules or their employer-facing representations. |
| P03 | The statistics page displays 2,602 selected cases and a gross median offer of RUB 290,000. It uses both offer and employment language. | Unique complete entrant denominator, event verification, starts, salary actually received, retention or causal effectiveness. |
| P04 | A platform-published article dated 2025-03-16 advocates experience inflation in résumés as a way to overcome hiring barriers. | Universal instruction, actual behavior, individual intent or efficacy; the article's other claims are not adjudicated here. |
| P05 | A platform survey reports 2,822 affirmative answers and 66.2% on experience inflation. | Prevalence among all platform learners or Russian IT applicants. |
| P06 | CNews attributes to HH a survey of 200 Russian employers, reporting 65% encountered broadly inaccurate CV information in the prior year. | IT-specific or 2R-specific attribution, unique-applicant prevalence, intentional falsification or actual cost. |
| P07 | Habr Career and collaborators report 64% regularly encounter experience inflation; they also describe changes to screening. | Comparable unit/definition to P06, causal effect of any platform, actual verification cost or false-positive rates. |

P05 and the employer reports address related problems, but their producers, frames, questions and units differ. Repetition and agreement in broad direction are not statistical independence or corroboration of a common prevalence. Published advocacy warrants scrutiny of incentives and disclosures; it is not a census of mentors or students. Attributed claims from the controversy and inaccessible historical accounts are not reproduced here.

## 3. Quantitative identification and sensitivity

### 3.1 Survey reach and response selection

Assuming the reported count and rounded share refer to the same item, and ordinary half-up rounding to one decimal percentage point, compatible respondent denominators are integers 4,260 through 4,266. The lower limit of 4,200 mentioned on the page is not the actual item denominator. If the respondent's true affirmative fraction is q and selection risk ratio R (affirmative versus negative) lies between 1/gamma and gamma, the reachable-frame fraction lies between q/(q+gamma*(1-q)) and q/(q+(1-q)/gamma). Reporting sensitivity and specificity lower limits first bound q by allowing classification error. If coverage is c, the unobserved remainder ranges freely; the overall bounds are c times the frame lower endpoint and c times the upper endpoint plus 1-c.

| Conditions (accurate reporting) | Conditional target interval |
|---|---:|
| Equal response risk, full coverage | {{SURVEY_FULL}} |
| Equal response risk, 75% coverage | {{SURVEY_PART}} |
| Response ratio bound 2, full coverage | {{SURVEY_SEL}} |
| Response ratio bound 2, 75% coverage | {{SURVEY_BOTH}} |
| Unrestricted selection and unknown coverage | {{SURVEY_UNRESTRICTED}} |

These are partial-identification intervals over all compatible rounded denominators, not confidence intervals. The complete grid crosses seven denominators, seven response ratio bounds (including unrestricted), three lower sensitivity bounds, three lower specificity bounds and six coverages (2,646 rows). Fourteen explicit probability witnesses reproduce the respondent fraction with true frame prevalence 25% or 75%, both at a hypothetical 25% response rate. Actual response and reach remain unknown. Unknown reporting error can further widen bounds.

### 3.2 Employer exposure and dependence

Assuming 200 respondents share the displayed whole-percent encounter item, half-up rounding permits 129 or 130 positive firms. For equal exposure count n, an iid report rate r obeys 1-(1-r)^n=e where e is firm encounter probability. With arbitrary dependence and equal marginal report probabilities, the range is [e/n,e]; conditional on an encounter, one uniformly located report or all reports attains the endpoints. Across 144 scenarios we vary exposure count, rounding, classification sensitivity, false positives and dependence, retaining incompatible scenarios as undefined.

At e=65%, n=100 and perfect classification, the iid rate is **{{FIRM_IID}}**, while arbitrary dependence permits **{{FIRM_DEP}}**. These are hypothetical exposure-level rates; no individual applicant prevalence follows.

M14 adds unequal exposure volume with no assumption that large and small firms have the same encounter propensity. In a hypothetical set of 200 firms with k positive firms, each has an integer exposure count from a to b. A positive firm has at least one reported discrepancy, a negative firm none. If total exposure volume is unknown, the smallest flag share is k/(200*b), achieved with all firms at b and exactly one flag in each positive firm. The largest is k*b/(k*b+(200-k)*a), achieved with every positive firm at b and all its exposures flagged, every negative firm at a. Given total T, the lower share is k/T and the upper is min(k*b,T-(200-k)*a)/T; all group exposure totals are attainable by integer allocations.

With k=130 and 5 to 500 exposures per firm, the unknown-volume interval is **{{FIRM_HET}}**. Even if the mean is known to be 252 exposures (the hypothetical integer midpoint), it is **{{FIRM_MEAN}}**. These extreme joint assignments are not predictions; they show why encounter rates cannot identify flag prevalence without volume and dependence restrictions. The full 56-row stress grid includes known and unknown totals, with 112 feasible extremal witnesses. The unequal-volume analysis counts reports, not verified inaccuracies, and does not model repeat candidates. No empirical exposure counts or reporting sensitivity were supplied.

### 3.3 Selected cases and comparative causal effect

Suppose, only for illustration, the 2,602 selected cases are unique, verified successes of 5,000 treated entrants with complete capture. Both constructed worlds then have success rate {{CAUSAL_RATE}}. If every treated entrant would have succeeded untreated, the average treatment effect on the treated is negative; if none would have succeeded untreated, it is positive. Both worlds reproduce the same observed treated cohort and reported success count. The attainable endpoints are **{{CAUSAL_ATT}} percentage points**.

The 64 explicit potential-outcome tables vary hypothetical entrant counts (3,000, 5,000, 10,000, 20,000), minimum success capture (0, 0.5, 0.8, 1), integer success endpoints and untreated outcome extremes. A 0 capture floor leaves capture unrestricted, not zero actual capture. No actual cohort denominator, event alignment, capture or untreated outcomes are established. Neither extreme world is asserted plausible.

### 3.4 Institutional incentives: an illustrative, dimensionless model

This is a new transparent mechanism example, not numerical calibration from past private models or public advertised prices. Consider the incremental contribution of cutting a promised learner-facing service relative to delivering it. Normalize one fee unit to 1. Let s be upfront resource savings, delta the difference in realized net receipts before any remedy at t months, i a monthly discount rate, q the probability a genuine violation incurs a remedy, f the probability a compliant delivery erroneously incurs the same loss L. All inputs are synthetic; the loss represents net disutility, not necessarily a fine. Delta does not include that loss. Ignore other changes to demand or welfare.

The shortcut advantage is G = s + delta/(1+i)^t - (q-f)*L. Strictly negative G discourages this hypothetical shortcut in the specified comparison; strictly positive G favors it. There is no assertion that a particular mentor cuts service. The threshold is q > f + (s + delta/(1+i)^t)/L. Values outside [0,1] signal infeasibility or automatic satisfaction under the scenario, not estimated probabilities.

Cross s=0.05, 0.20, 0.40; delta=-0.30, 0, 0.30; t=0, 3, 6; i=0, 0.02, 0.05; q=0, 0.125, 0.25, 0.5, 0.75, 1; f=0, 0.05, 0.15; L=0.1, 0.5, 1, 2. This gives 5,832 settings and 72 policy cells across q, f, L, with 81 economic settings per cell. All grid frequencies are counts of chosen settings, not probabilities. A numerical tolerance of 1e-12 marks ties.

| Assumed loss = 1 fee unit | Conditional range of G (fee units) |
|---|---:|
| q=0.50, f=0 | {{POLICY50}} |
| q=0.75, f=0 | {{POLICY75}} |
| q=0.75, f=0.15 | {{POLICY_ERROR}} |

Only {{ROBUST_COUNT}} of the 72 hypothetical policy cells strictly discourage the shortcut in every retained economic setting. This is a finite design statement, not an optimum or recommendation for sanction sizes. False penalties can erode compliant delivery incentives even when enforcement improves. Delay matters only for nonzero deferred receipts and discounting; no assumptions establish actual delays, costs, or remediation accuracy. Real mentor entry/exit, bidding, student learning, employer-side costs and equilibrium feedback are not solved by this illustration, and a learner-facing compliance incentive does not establish employer-facing accuracy.

## 4. Synthesis of the research program

| Mechanism investigated | Defensible public conclusion |
|---|---|
| Fees, royalties, delayed postpayments, cash flow | Advertised terms and selected offers cannot determine realized net contribution; measure cash receipts, refunds, delivery cost and time. |
| Adaptive promotion, mentor competition and composition | Paid visibility can change exposure incentives in principle; the direction of actual price or quality selection is unresolved. |
| Learner-facing versus employer-facing integrity | These are distinct axes; published advocacy and learner duties coexist as statements. Neither validates universal conduct. |
| Employer externalities, screening feedback and credential inflation | Employers report discrepancies and screening changes. This does not identify incremental costs, truthful applicants displaced, retention or equilibrium effects. |
| Institutional design | Transparency, fair verification and remedy quality are testable mechanisms. The synthetic example establishes parameter dependence, not an empirical ranking of reforms. |

Across all 128 subsets of the seven content sources, we evaluate 13 scope propositions (1,664 decisions): seven individual descriptions, a cross-report pattern, three source-dependent calculations, the purely hypothetical incentive mechanism, and identification of actual market targets. A deleted source causes the corresponding claim to be withheld, never treated as false or automatically established by another source. The incentive mechanism persists as conditional arithmetic, never as observed behavior. No design promotes any actual market target or authorizes release.

The unresolved quantities include enrollment-weighted behavior and awareness, commercial deception and actual fabrication prevalence, placement, dissatisfaction and review authenticity, net mentor contribution, causal placement effect, applicant prevalence and detection, probation retention, changes for truthful novices, employer resource costs and market equilibrium. There is no estimate of any of these fifteen target quantities in this report.

## 5. Practical evidence and institutional priorities

These are measurement and governance proposals, not adjudications, blanket hiring rules or estimated policy gains:

- Platform and mentors: publish plain-language precontract obligations, fee schedules and refund conditions; report mature unique enrollment cohorts and separate offers, accepted offers, employment starts, follow-up, withdrawals and missing outcomes. Disclose promotion separately from quality indicators. Record realized aggregate receipts and complaint resolution with denominators; independent audit should assess verification errors and remedy access.
- Employers: assess directly job-relevant skills and independently validate material claims consistently where appropriate; avoid assuming a candidate's mentor affiliation proves anything. Define whether records measure firms, exposures, applications, unique applicants or hires. Track time, verification errors, retention and comparable hiring outcomes. Use proportionate procedures with opportunities to correct errors rather than treating all flagged profiles as confirmed misrepresentation.
- Researchers: collect aligned data or obtain credible independent aggregate audits; report sample recruitment, question wording and item denominators. Establish a defensible comparative design before causal claims. Report disagreement and negative evidence alongside favorable results.

The result is a research agenda supported by nonidentification arguments and a conditional mechanism example, not a finding of actual deception by individual people or a claim that the marketplace is harmful or harmless overall.

## 6. Reproducibility and limitations

Run the accompanying public-only package offline using base R. It generates nine CSV tables and this report from declared public aggregates and scenario assumptions. The independent verification script checks every grid, witness and report value without importing production code. The byte manifest covers the package contents; it is not source authentication. Historical source archives and independently validated translation/attribution are outstanding. Sensitivity ranges are investigator-chosen, not calibrated distributions. There is no coverage of all possible models and no inferential population sampling.

The private developmental research and stakeholder materials are excluded from the public package. No individual tariff, source transcript or identified participant record is needed for the public analytical results. No claim is made that the package replicates those earlier private experiments.

## 7. Authorship, disclosure and publication status

AI-assisted anonymous working authorship; funding and competing-interest disclosures are not yet established. Anonymous authorship is not evidence that conflicts or funding are absent. No external human peer reviewer has approved this report, and no stakeholder was contacted or given a factual-response opportunity in preparing this version. Source preservation, independent statistical and industry/source-language review, full truthful disclosure, factual-response opportunity, disclosure review, and explicit release authority for the exact revision remain pending. The current text is a final technical candidate **NOT AUTHORIZED FOR RELEASE**. It is not a legal determination or an instruction to make individual hiring decisions.

## 8. Public sources (accessed 2026-12-27)

- P01. 2R mentor recruitment: https://2r.ru/become-mentor (promotion, ecosystem, calculator and verification).
- P02. 2R mentor code: https://2r.ru/knowledge/articles/kodeks-mentora (public responsibilities).
- P03. 2R selected student statistics: https://2r.ru/statistics (headline and methodology).
- P04. Platform article, 2025-03-16: https://2r.ru/blog/articles/galera-ot-hh-ili-dzhuny-po-deshevke (conclusion).
- P05. Platform survey: https://2r.ru/knowledge/articles/rezultaty-oprosa-nakrutka-opyta-v-it (opening, first result).
- P06. CNews account of HH survey, 2025-10-15: https://www.cnews.ru/news/line/2025-10-15_nakruchennyj_opyt_v_it (lead and sample description).
- P07. Habr Career and collaborators, 2025-12-12: https://habr.com/ru/companies/habr_career/articles/976114/ (lead and screening).
- M01. AAPOR disclosure standards: https://aapor.org/standards-and-ethics/disclosure-standards/
- M02. STROBE reporting checklists: https://www.strobe-statement.org/checklists/

Source descriptions are paraphrases of published content; the page locators are not independent validation.
