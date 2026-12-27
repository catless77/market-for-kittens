# M20 supplementary materials

**Controlled review | 2026-12-27 | v0.20.0-review**

Read this companion together with the M20 methodological paper. It contains the actual audit and source-specific notes, current interpretation and qualification scope, and the proposed factual-response process. Older M16/M17/M18 observations are retained as historical selection and audit provenance; the M19 and M20 addenda supersede older wording or observation status. For earlier derivations see M15-technical-manuscript.tex through M19-technical-manuscript.tex in the author-source archive; this PDF contains the review-facing diagnostics, not those full historical manuscripts. No underlying confidential transcripts, confidential reviewer reports or third-party chart images are reproduced here.

## Current conditional numerical extensions (main two-procedure premise)

Both P05 labels constrain the binary display. Neither display convention below is empirically identified.

| Procedure | Compatible item denominators |
|---|---|
| Independently round both shares half-up | 4260–4266 |
| Truncate yes; derive no by complement | 4257–4262 |
| Independently truncate both shares | None |

For P06's separate four-category IT-frequency item at hypothetical n=200, exact count enumeration gives:

| Rule | Minimum total | Maximum total | Allocations summing to 200 |
|---|---:|---:|---:|
| Half-up | 194 | 198 | 0 |
| Half-even | 197 | 199 | 0 |
| Half-down | 198 | 202 | 6 |
| Truncation | 198 | 202 | 6 |

The exact-count finite-frame result uses independently rounded half-up shares or truncation of yes with no computed as its complement. It assumes perfect reporting/full reach, 10% maximum outsider records, 80% minimum eligible item response, unrestricted differential response, and the same-item exhaustive binary premise. The generator and checker independently enumerate all feasible frame sizes and compute both extrema. The current diagnosis, not an observed prevalence, is:

| Eligible frame | Minimum positives | Lower share | Strict majority guaranteed |
|---:|---:|---:|---|
| 4791 | 2396 | 50.0104% | Yes |
| 4792 | 2396 | 50.0000% | No |
| 4800 | 2396 | 49.9167% | No |
| 4812 | 2406 | 50.0000% | No |
| 4813 | 2407 | 50.0104% | Yes |
| 5000 | 2556 | 51.1200% | Yes |

At 4800, 426 ineligible yes records and 3840 distinct eligible respondents (2396 positive, 1444 negative) meet all restrictions; 960 nonrespondents are all negative. At 5000, an eligible response floor forces at least 4000 distinct responses. Exactly 21 possible integer frame sizes, 4792–4812, fail to guarantee a majority. The continuous endpoint is an outer bound for finite data. No actual frame size is known.

The finite cap-subgroup witness fixes 20,000 applications, 200 employers of 100 each, at most 131 positive firms and at most seven flags per positive firm. The aggregate cap 917/20,000 = 4.585% allows all 917 flags inside a subgroup of 1000 (91.7%) or all outside (0%). The subgroup labels are unconstrained in the construction. No unique-person or verified-error claim follows.

Monotone treatment response is an individual restriction; the hypothetical counts (2500,102,100,2298) give 2602 treated successes and 2600 untreated successes but 100 harmed entrants. A positive aggregate does not establish individual monotonicity.

## Verification scope and historical example disposition

The historical M17 and M19 checks differ from the M20 editorial checks. The older M17 test script from the independent AI referee was reconstructed from its text read and run privately against the historical M17 workspace; exact original input bytes could not be established. It is not part of this package. The M19 independent code checks every expected paired display, rounding category and finite frame key and all numerical results for the current additions. The M20 build additionally checks the response premise (two display procedures, perfect reporting, full frame coverage, 80% eligible item response and 10% outsider cap) alongside the ordered result roles in the abstract and six ATT table rows, and separately checks their textual presentation in the built PDF. The supplied independent M19 AI-referee script was reconstructed from a text read and replayed privately against the unchanged local M19 build; exact attachment bytes were not established. It is not redistributed. These specific correspondence checks cannot establish correctness of all prose, formulas, figures or typeset locations. Historical CSV labels are explained in ROUNDING-CONVENTIONS.md. The fixed-promotion construction in M18 remains the current construction; the older preferential-promotion witness is historical only.

## Optional editorial sensitivity checks

These are separate conditional variations. None selects an actual chart-generation rule, measures respondent accuracy, supplies a matched comparator or estimates the behavior of a named platform. The author-side base-R generator and independent checker enumerate the expanded frame, exact reporting counts and aggregate display constraints in the source archive.

### Realized reporting accuracy and frame coverage

Keep the two main display procedures, a hypothetical frame of 5,000, full coverage, at most 10% ineligible records and at least 80% eligible response. Let d be a floor on realized specificity **among truly negative eligible respondents**; perfect sensitivity is permitted. At least 4,000 eligible people answer and at most 1,444 recorded no answers are available. The minimum number of true positives is 4,000 − floor(1,444/d) for the following floors. An attaining completion sets m=4,266, D=4,000, all 266 excluded records affirmative, all 1,000 nonrespondents negative and no false negatives.

| Specificity floor | False positives in witness | Minimum true positives | Lower share |
|---|---:|---:|---:|
| 100% | 0 | 2556 | 51.12% |
| 97% | 44 | 2512 | 50.24% |
| 1444/1500 | 56 | 2500 | 50.00% |
| 95% | 76 | 2480 | 49.60% |

A strict majority guarantee requires d > 1444/1500 (approximately 96.2667%). Exactly 56 inaccurate affirmative reports in the stated witness suffice for a tie, not evidence that such errors occurred. Separately, under perfect reporting, extending the target by 112 uncovered negative people turns 2556/5112 into exactly 50%; this varies coverage, not specificity.

### Reversing the complement display order

Keep perfect reporting and the main finite frame assumptions. The alternative computational order truncates the negative share to 33.8% and displays the affirmative as its complement. It permits item denominators 4263–4269. The union of all three compatible procedures is 4257–4269, not the original two-procedure envelope; there is no evidence selecting this additional order.

| Frame | Main two-procedure minimum | Three-procedure minimum |
|---:|---:|---:|
| 4803 | 2399 | 2396 |
| 4813 | 2407 | 2404 |
| 5000 | 2556 | 2553 |

With the additional order, the non-guarantee window expands to 4792–4822 (31 feasible sizes); the minimum becomes 2396/4803 = 49.8855%, and the 5,000-person lower bound becomes 51.06%. Continuous response-floor-only lower bounds under the expanded display set are 52.88% with no outsiders and 49.87% with at most 10%. The main abstract continues to use only the two procedures explicitly stated. Request the unrounded item count and the chart-generation order. Under the main rules, 4792 and 4812 permit a tie but no strict minority; 19 interior sizes permit a strict minority. Frame-size counts are not probabilities.

### A separately reported employer aggregate

C10 is another secondary CNews account of HH's survey dated 2025-10-15. It reports 54% for any encounter and the same four percentages as P06 (45/24/17/13). If 54 is just the sum of the three displayed encounter categories, it adds no constraint. If the combined count was independently displayed with the same rule, exhaustive categories, unweighted counts and common base, the number of admissible allocations is:

| Display convention | At n=198 | At n=200 |
|---|---:|---:|
| Half-up | 0 | 0 |
| Half-even | 0 | 0 |
| Half-down | 0 | 3 |
| Truncation | 1 | 3 |

At 200, each surviving allocation has 91 never and 109 others. At 198 the sole four-category allocation (90,48,34,26) gives 108/198; nearest displays 55%, truncation 54%. These are conditional consistency checks, not identified survey bases, estimates or a finding of reporting error.

### Comparison rounding and guarantee semantics

With 2,602 confirmed starts and 1,898 confirmed non-starts, 398 additional starts among 500 unknowns are compatible with 3,000 treated starts. An untreated count of 2,900 gives a positive effect of 2 percentage points without a guarantee. A separate 80% capture restriction permits up to 3,252 treated starts; imposing both restrictions together would instead cap at 3,102.

If Yandex's published 73% was rounded half-up to a whole percent, 72.5% is a possible underlying value. For the hypothetical comparison restriction centered on the unrounded share, the strict adverse-sign allowance thresholds change as follows.

| Center | Complete capture | 80% capture |
|---|---:|---:|
| 73% stipulated exactly | 20.96 pp | 7.96 pp |
| 72.5% lowest possible rounded center | 20.46 pp | 7.46 pp |

At 80% capture and 7.5-point allowance, the upper effect is −0.46 pp with the exact center and +0.04 pp with the lowest rounded center. This reinforces the need for a defensible comparison, not a directional inference.

### Opportunity interaction at fixed promotion

Under the current fixed-promotion example, the joint payoff is 0.20 + 0.56 times the joint opportunity probability; compliance pays 0.669. The additivity prediction is 0.55 and the strict winning threshold is 0.8375, so the imposed opportunity interaction must exceed 28.75 percentage points (35 is imposed).

| Joint opportunity premise | Opportunity | Joint payoff minus compliance |
|---|---:|---:|
| Additive | .55 | −.161 |
| Claim-only opportunity unchanged | .75 | −.049 |
| Break-even | .8375 | 0 |
| Constructed interaction | .90 | +.035 |

This particular gain disappears if reduced delivery never improves opportunity at fixed assistance. The model establishes possibility only, not the existence or size of complementarity in the actual market. Under the separate truthful-learning witness with 50 preliminary slots, common 5% erroneous rejection and no refill, both training states give 47.5 expected hires; allocation and retention may differ.

# Current source register and historical provenance

The register below supersedes older labels and unresolved wording in the historical notes. The notes behind it record dated observations, not an authenticated source archive. Source IDs remain stable.

| Source group | Producer / dependence | Current role and unresolved issue |
|---|---|---|
| P01–P04, P08–P09, C04 | 2R published pages | Institutional descriptions or selected-case statistics; policy-to-data mapping, actual practice and cohort missing |
| P05 and C08 | 2R survey report, recruitment and matching public summary | One published item and circulation context, not independent samples; actual questionnaire, frame and linkage missing |
| P06, C01, C10 | Secondary accounts of HH survey | Broad encounter and distinct IT-frequency wording; no primary instrument, common item base or aggregation procedure |
| P07, C05 | Habr Career/Cyberprotect/APKIT HR Club | Same regular-encounter study and indexed headline; different from P06 |
| C06 | Habr Career/Digital Ninja | Distinct reported worker survey; no pooling or common-frame evidence |
| C02, C07 | Yandex/HH or provider annual report | Interview context and nontransportable selected placement reference |
| C03, C09 and cited literature | External research | Mechanism and design precedents; no identified comparison cohort or effect transport |

Source-specific observation notes and the historical selection/addendum record below give URLs, locators, scope and outstanding checks.

# Historical selection and source-authentication ledger


**2026-12-27; controlled review only.** This is a retrospective, bounded audit of public content, not a historical archive or a systematic review.

## Selection and design provenance

M14 selected seven public content sources P01–P07 from the earlier exploratory program. These are five platform sources (P01–P05) and two employer-side accounts (P06–P07). Selection occurred during the iterative research program, after inspecting potentially relevant material; no prospective inclusion protocol, exhaustive candidate log, or independent selection was established. Earlier private analyses investigated tariff/contract observations, applicant signals, mentor economics, employer adaptation and truthful-novice outcomes. They informed the questions explored, including which risks to stress. No earlier private model result, count, transcript, named profile or unverified personal claim is empirical evidence in this public candidate. Thus omitted-source/selection bias remains possible.

For M16 we applied the following *retrospective* inclusion rule to the existing anchors and targeted new candidates: retain publicly locatable material that directly supplies a numerical anchor or describes a relevant institutional practice, and explicitly separate normative policy, promotional claims, personal views, survey reports, and observed outcomes. Admit relevant contrary institutional evidence under the same standard; use external studies as mechanism/context only unless population, program, event, horizon and design align. Exclude individual testimonials/profile claims from numerical use because selection, unique participants and outcomes cannot be independently established; do not infer their truth or falsity from exclusion. Exclude paid/private/identifiable data from the public package. No search-result quota or positive/negative balance count is a measure of truth.

## Historical reinspection and selection decisions (M16)

All seven original URLs returned rendered public text on 2026-12-27. Notes in `source-notes/` are our own selective paraphrases with original URL, locator, role and limits. They are not publisher text copies, original HTTP responses, raw page hashes, independent translation attestations, or evidence that content existed on an earlier date. The exact numerical anchors in the frozen public companion agree with the reported material observed during reinspection. This is a content-correspondence check, not primary-source authentication.

| ID | Decision | Rationale |
|---|---|---|
| P01 | Retain, institutional context | Subscription, visibility, payments, stated verification. |
| P02 | Retain, counterweight | Explicit learner-facing responsibilities and prohibition of misleading learner claims; later text gated. |
| P03 | Retain, selected count scenario | Statistics page; period, event and uniqueness not aligned. |
| P04 | Retain, contextual attribution | Published author viewpoint, not universal instruction. Separate legitimate mentoring alternative noted. |
| P05 | Retain, conditional survey scenario | Count/share and aggregate first-item description; exact frame, item wording and denominator missing. |
| P06 | Retain, broad encounter scenario | Secondary HH account, not 2R/IT-specific. |
| P07 | Retain, descriptive context only | Different regular-encounter question, no pooling or corroborating prevalence. |
| P08 | Add, supportive context | Learner-facing directory and FAQ advertise training, contracts, pricing and review verification. |
| P09 | Add, procedural counterweight | Linked verification rules specifically distinguish factual verification from quality/competence evaluation. |
| C01 | Retain, secondary corroboration | Same HH survey; no second numerical observation. |
| C02 | Context only, comparator rejected | Russian junior recruitment/interview data, not an aligned untreated employment-start cohort. |
| C03 | Mechanism context only | Randomized training study elsewhere; different intervention/population/event/horizon. |
| C04 | Candidate retained in log, no extra anchor | Same publishing ecosystem; adds context but not a verified independent outcome. |
| Individual directory profiles and selected testimonials | Not used as empirical evidence | Nonrepresentative, selective, no independent adjudication or privacy clearance. |

Searches included the seven direct URLs; the platform's mentoring/skills/contract/review page, P01's linked review-verification rules, platform material on experience inflation, the same HH survey's original source and secondary reporting, a junior IT labor-market comparator and bootcamp evaluation; a bounded query for marketplace reputation fraud. Search strings included “site:2r.ru ментор обучение навыки трудоустройство без накрутки опыта отзывы 2R”; “randomized evaluation coding bootcamps employment impact training programming mentorship World Bank women coding bootcamp”; and “Luca Zervas Fake It Till You Make It”. The extra 2R content sources are deliberately retained regardless of whether they strengthen or weaken a critical reading. No comprehensive platform rebuttal archive or representative mentor/employer response was found or solicited. No claim of exhaustion or absence of contrary material.

## Source custody status

- Origin URL, locator and current rendered-text observation: recorded for P01–P09 and C01–C04 in the notes.
- Local SHA-256 manifest: covers each *author-created observation note*. This detects local changes to the notes; it is not a hash of the external page or underlying dataset.
- Existing historical capture: NOT VERIFIED. Archive availability lookup was attempted for P03, P05, P06 and P07 via archive.org's Wayback availability endpoint, and the retrieval tool could not access all four. General indexed searches for 2R snapshots did not establish a verifiable original historical capture. Other URLs have not been independently checked in an archive. An inaccessible endpoint is not proof that no archive exists.
- Authentic publication/primary survey/independent translation: OPEN. No original HH questionnaire, sampling documentation or original page response with retrieval timestamp/headers was obtained. No preserved origin HTML or WARC is claimed.
- Public archive deposit: NOT attempted; the candidate is not authorized for release. No external snapshots were submitted or accounts created.
- Required next action: when authorized, acquire legally permissible dated origin-page captures or pre-existing public archive snapshots, preserve canonical URL, UTC retrieval time, headers/status and bytes or WARC, SHA-256 the actual capture, and record a permanent archive identifier if available. Verify each claim locator against the captured version; have Russian-language review check the translations/constructs. Retain the review notes separately. If a changed page differs from the observed content, report the discrepancy rather than silently updating the anchor.

## Factual response and release

The project must hold release until truthful authorship, funding/competing-interest and AI disclosures, independent human review, source authenticity, appropriate rights/ethics determination and a documented fair factual-response process are resolved. No contact was made. `RELEASE-READINESS.md` provides a concrete proposed request and decision ledger; it is not a record of outreach or authorization.

## M17 targeted audit addendum (AI referee review)

M17 retains the M16 record above as historical selection provenance. Targeted review extensions were accepted using the same relevance rule, not an outcome-dependent standard. C05 (Cossa news item 345353) is indexed wording evidence only, from the same data producer as P07; direct page access failed. C06 (Habr article 863290) is a distinct 2024 self-report survey; no pooling or transfer of a prevalence estimate is permitted. P06's separate IT frequency categories and P07's frequency wording now undergo conditional consistency checks. P03 first-job median and P09 sections 4.1, 5.3, 7, 14 and 15 now inform outcome-clock, review unit and historical stock distinctions. All are recorded in new notes C05.md, C06.md, M17-addendum.md. Seven P-series pages are platform-published; publication channel and data-producing survey are not independent units. For P03, dynamic filter state is not established by rendered text.

M17 explicitly separates eligibility/overcoverage from reach/undercoverage; exact respondent moments from realized random samples; firm answers from actual application flags; application-level aggregate from platform subgroup; captured starts from actual starts and nonstarts; and current rules from historical data. C05's headline mismatch does not show the underlying proposition false. P06/P07 arithmetic diagnoses only specified rounding/base/category assumptions. C06's comparison is a common-frame hypothetical, not an empirical pooling.

New literature checks concern the context of misclassification, survey nonresponse and breakdown frontiers. No additional primary records or legally preserved historical page captures were obtained. The refreshed note manifest still binds author-created observations only.

The M16 controlled package was the revision input; original repository untouched. The referee report is confidential; the locally reconstructed supplied R-check text and replay are for controlled author use only and must not be redistributed publicly without permission. The paper does not disclose confidential prior research or reproduce the report.

## M18 re-review addendum

See source-notes/M18-addendum.md for direct chart inspection, alternate archive lookup outcomes and source locators, and C07.md for the newly verified annual-report reference point. The original source selection record above remains historical provenance; P08-P09 are additional same-publisher descriptions, not independent validation. The first P05 item's construct is now verified as past self-described experience inflation (binary yes/no); the questionnaire as administered and subsequent item bases remain unavailable. P06 field dates are explicit; employer-sector composition is not established by the reported candidate specialties.

### Producer dependency / inclusion matrix

| Channel / producer | Documents | Role |
|---|---|---|
| 2R | P01–P05, P08–P09, linked P05 graphic | Institutional statements, reported selected cases and one platform survey; not independent validation of conduct |
| HH study | P06 CNews, C01 Kommersant | Same broad employer survey; wording corroboration, not multiple samples |
| Habr Career/Cyberprotect/HR Club APKIT | P07, C05 Cossa | Same regular-encounter study; C05 illustrates claim-unit substitution |
| Habr Career/Digital Ninja | C06 | Distinct reported worker survey; no pooling or shared-population assumption established |
| Practicum–HH, Yandex Education | C02, C07 | Context and provider-reported outcome, explicitly nontransportable |
| Research literature | C03 and cited works | Mechanisms and design precedents, no calibration |

P05 exact current graphic rendering is retained privately with hash; it is not raw origin bytes or a permanent archive. Read-only alternate lookups failed or returned no located record. The original authority, preservation and rights gates are still open. No account creation, public archival submission or factual-response outreach was performed.

### Dependency and privacy audit

The current base-R scripts read the frozen public-package/anchors.csv, review17-anchors.csv, review18-anchors.csv, and declared/derived public-package outputs. Other inputs are stipulated scenario constants. The C07 0.73 reference point is explicitly provider-reported. No stakeholder transcript, individual account, private review count, named personal observation or confidential digest is an input to numerical generation. Prior private materials were not re-inspected; this is a bounded dependency assessment of the delivered reproducibility tree, not an exhaustive audit of the earlier private investigation. Any indirectly identifying detail from source material must still be checked by the accountable author before release. Earlier confidential referee checks are kept in M17 only and not included in the reviewer-facing M18 packet.

## M19 targeted second re-review and inclusion decisions

The current M19 addendum in source-notes/M19-addendum.md records fresh public reinspection of the C06 first graphic, P03/P09 field rules, CNews, close mentoring-design literature and C08 recruitment evidence. The two public channel ranges and separate repost were retrieved; direct individual-post and form lookup failed. The evidence supports network circulation and perceived-pressure framing, not verified membership, selection risks or an independent dataset.

| Candidate | Decision | Scope |
|---|---|---|
| C08 invitation and repost | Retain recruitment context | Same linked form; evidence of public circulation, not invite count or verified sampling frame |
| C08 results summary | Retain dependence context | Matching P05 count/share and follow-ups, no independent sample |
| C06 first graphic | Retain recorded labels | 18% yes, 11% formerly yes, 71% no; no additional independent sample |
| C09 Polish mentoring experiment | Retain design precedent | Randomized oversubscribed admissions; do not transport estimates |
| P03/P09 field mapping | Retain targeted clarification | Clock and pay fields may differ; no inferred bias |

The M19 generator adds only four observed display labels (P05 negative share and C06 chart categories) to the frozen inputs; C08 and C09 are contextual evidence only. Replayed independent supplied M17 checks are confidential author-review inputs, not evidence about real populations, and not redistributed in the M19 package. The M19 finite-frame and cap-subgroup extensions are conditional analytic examples, not estimates. No raw public chart is included in the reviewer packet. The M18 private rendering remains in the controlled author-source archive only.

# Source-specific observation notes

## C01 — Kommersant secondary report
URL: https://www.kommersant.ru/doc/8121289
Reinspection: 2026-12-27; browser-search rendered text; date 2025-10-16.
Locator: article, lines 100–113.
Observation: Corroborates HH attribution and broad 65% prior-year encounter share.
Role: Corroboration of P06 reporting, NOT an independent survey. No numerical pooling.


## C02 — Yandex Practicum–HH study
URL: https://practicum.yandex.ru/promo/work-guide/konkurenciya-v-it/
Reinspection: 2026-12-27; browser-search rendered text; study labeled 2025.
Locator: heading, methodology and stated investigation of candidate attractiveness and interview invitations.
Observation: Addresses junior IT recruitment, education and interview-invitation outcomes based on résumé/vacancy records.
Role: Russian positive-mechanism context; excluded as a quantitative untreated six-month employment-start comparator. Different event, program, frame and design.


## C03 — Independent educational comparator literature
URL: https://documents.worldbank.org/en/publication/documents-reports/documentdetail/670761624977598623
Reinspection: 2026-12-27; bibliographic record and searchable paper extract.
Locator: World Bank Policy Research Working Paper 9721 (2021), Aramburu, Goicoechea, Mobarak; results on skills and jobs using coding.
Observation: A randomized coding-bootcamp study in Argentina and Colombia reports improved coding skills and greater probability of tech/coding employment, but the paper also reports weaker short-run overall employment. This supports a legitimate training mechanism, not universal benefit.
Role: Mechanism literature; excludes transport of effect sizes or baseline rates to 2R.


## C04 — Additional platform-published experience-inflation article
URL: https://2r.ru/blog/articles/nakrutka-opyta-v-2024-2025-godah-kak-gramotno-pisat-v-rezyume
Reinspection: 2026-12-27; indexed text.
Observation: Presents inaccurate experience claims as a response to hiring barriers and distinguishes them from competence.
Role: Considered as adverse institutional context; not admitted as another independent event, prevalence estimate or verified practice. P04 already anchors the narrow publication claim; retain this candidate so the selection process is inspectable.


## C05 — Cossa headline and lead
URL: https://www.cossa.ru/news/345353/
Published date in index: 2025-12-01.
Observation: 2026-12-27; search-indexed headline and lead visible, direct page retrieval failed.
Original-language locators: headline “Две трети айтишников «накручивают» опыт”; lead “две трети (64%) сталкиваются с ним регулярно”, referring to surveyed employers. Search query included Cossa news item 345353 and 64%.
Translation/scope: headline assigns behavior to IT workers; lead refers to employer experiences. Not proof that the underlying study itself misstates the unit or that the headline proposition is false.
Dependency: same joint Cyberprotect/Habr Career/HR Club APKIT research as P07. Not a second data set.
Status: indexed correspondence only; no authenticated original captured page or independent translation. No respondent records.


## C06 — Habr Career / Digital Ninja survey
URL: https://habr.com/ru/specials/863290/
Published: 2024-12-03. Reinspection: 2026-12-27; rendered article text.
Locators: headline “Накрутка опыта в резюме: 29% IT-специалистов делали это”; opening participant description (“1399 респондентов” and “194” hiring-side respondents); first results section.
Observation: 29% reported having inflated experience and 71% never. Overall survey participation 1,399 workers/job seekers and 194 hiring-side respondents. Exact item denominator and graphic not independently authenticated.
Scope: distinct self-report survey; not the same population, frame, question, period or sample as P05 by any established evidence. No pooling, extrapolation or statistical significance claim. Common-frame computation is an exact-moment hypothetical.
Status: rendered text, not origin bytes or primary questionnaire; independent translation outstanding.


## C07 — Yandex Education annual report
URL: https://education.yandex.ru/annualreport2025
Reference period: 2024/25 academic year; reinspection 2026-12-27.
Locator: Practicum section, 73% and the adjacent employment-program condition.
Observation: Provider reports 73% of graduates finding work within six months when using its employment program. The exact underlying denominator and matched comparison data were not authenticated.
Role: Explicit reference center for hypothetical transport sensitivity only. Different program, graduate selection, endpoint and time origin from first-time 2R enrollment; neither untreated baseline nor estimated treatment effect.


## C08 — Public circulation and matching results summary

Observation date: 2026-12-27. Rendered public channel pages, not original bytes or participant records. The public recruitment message describes an anonymous 13-item questionnaire about experience inflation, characterizes the practice as a response to perceived hiring pressure, invites forwarding to IT contacts and promises qualifying channel owners access to results in exchange for sharing. No channel audience count is used as an invitation count.

- Invitation: https://t.me/s/m0rtymerr_channel?before=3331 ; post 3310 identified by the reviewer, rendered lines 75–85 on reinspection. The surrounding channel rendering contains the message, form code d7hYioDudRBuEPut5 and March 8 deadline (not proof of actual field dates).
- Repost: https://t.me/s/dejavu041?before=2362 ; M19 rendered lines 294–303. Search by form code d7hYioDudRBuEPut5 and description: request to broaden the experience-inflation survey sample. M20 indexed excerpt again contains the code and request; the live range did not reproduce that line locator. Evidence of circulation only.
- Results: https://t.me/s/m0rtymerr_channel?before=3366 ; post 3347 identified by reviewer, rendered lines 58–73, title and >4,200 overall, 2,822 first-item affirmative, 66.2% affirmative and multiple follow-up percentages matching P05.
- Direct path lookups for the invitation and results posts failed, but the channel-range renderings returned the content. Direct read-only attempt to open https://forms.gle/d7hYioDudRBuEPut5 failed. No submission, contact, login or identity verification was attempted.

Interpretation: there is concrete evidence of public network-based circulation and a plausible source of nonprobability selection and framing. The observed message does not establish administered wording apart from the separately observed P05 chart, actual field dates, recruitment reach, unique eligibility, filtering, linkage, response probabilities or a verified match between the invitation and final records. The repost is not a second survey; the matching results summary is not independent validation. No individual respondent identifiers, contact details or view counts are recorded. The recruitment evidence supplies no numerical model inputs.


## C10 — Additional HH survey account

URL: [CNews article, 2025-10-15](https://www.cnews.ru/news/top/2025-10-15_vrut_i_ne_krasneyutrossijskie). Reinspection 2026-12-27; first two paragraphs under the opening subheading (rendered lines 79–82). Attributes 54% to HH representatives and reports 45/24/17/13% for the IT-specific categories. Same survey reporting cluster as P06; aggregation method, item base and weights unknown. Separate conditional diagnostic only.

## M17 targeted source reinspection — 2026-12-27
All observations below are paraphrases from rendered text, not independent verification of underlying records.

- P03 (https://2r.ru/statistics), headline metrics and first-job section: 2,602 cases; gross RUB 290,000 median offer overall; separate first-job median gross RUB 265,000 (locator “Офферы на первой работе”; display label “медиана”). The rendered page includes all-directions and period controls; selected dynamic period/filter state and mapping to headline metrics were not independently established. No cohort dates or individual denominators inferred. Offer duration and job start are separate.
- P09 (https://wiki.2r.ru/s/85e8f1c3-24be-4dc3-b7bd-2bb8ae5e79bd/doc/verifikaciya-otzyvov-ThmSS8QQOz), reached via P01's verification link. Stated effective date 2026-10-21. Section 1.1 scope is fact verification, not quality or competence; sections 3.1–3.2 distinguish review categories; sections 4.1 and 5.3 require actual start and 30-day minimum for positive offer-bearing review, but training clock ends at offer. Sections 7.1–7.2 generally limit reviews to one per training and allow separate-service exception. Sections 14.1–14.2 distinguish internal storage/publication and changes with subscription status (positive versus negative review rules differ). Section 15 describes historical verification; verified older reviews with missing fields may enter mentor metrics after data completion. Not a claim that the P03 aggregate uses precisely this stock or that historical records meet today's rules.
- P05 (https://2r.ru/knowledge/articles/rezultaty-oprosa-nakrutka-opyta-v-it), first count/share described by prior notes and reinspection; reviewer translates first graphic as asking whether respondent has ever inflated CV experience. Current text supports the self-report description; independent visual reinspection of the exact graphic/instrument was not established. No eligibility or enrollment-time information verified.
- P06 (CNews, see P06.md), separately reports IT frequency categories never 45%, sometimes 24%, rarely 17%, often 13%. These are distinct from any-inaccuracy prior-year 65%. Conditional integer consistency diagnostic; unknown item base, display rule, weights, item routing and question.
- P07 (Habr Career, see P07.md), lead reports regular encounters 64%, body reports several times weekly 35%, monthly 31%. Conditional disjoint/same-base/union diagnostic; no such reconstruction claimed.
- C05/C06: see separate notes. The former is same underlying study as P07; latter not a comparable probability sample established. Additional literature: Molinari 2008 (10.1016/j.jeconom.2007.12.003), Horowitz and Manski 1998 (10.1016/S0304-4076(97)00077-8), Masten and Poirier 2020 (10.3982/QE1288), publisher metadata/abstracts inspected for contextual citations. These are precedents, not original estimates or proofs of field assumptions.


## M18 reinspection and evidence limits (2026-12-27)

## P05 exact first-item chart

- Article: https://2r.ru/knowledge/articles/rezultaty-oprosa-nakrutka-opyta-v-it
- First graphic linked from article: https://storage.2r.ru/v1/files/4ff1c614-e13c-4761-a6f5-7b7a31147e88?w=800
- Original displayed question: «Накручивал(а) ли ты когда-нибудь опыт в резюме?» Literal translation: “Have you ever inflated your experience on your résumé?” Yes 66.2%, no 33.8%.
- Visual inspection succeeded on 2026-12-27. The 1000×563 PNG returned by the web renderer is retained in evidence/P05-first-item-rendered.png for the author’s controlled research use. SHA-256: 95c000b6b3e9223d6eb899a032cfec7871f4497c910aa00cd54ffd94bea96dcd. It is the image representation returned by the renderer, not authenticated origin bytes, HTTP headers, a historical snapshot, a full questionnaire or an independently certified translation. Do not publicly redistribute the graphic absent permission.
- Article text reports over 4,200 participants and 2,822 affirmative records selected for later analysis. The 4,257–4,266 conditional denominator union is consistent with that total floor. Later summaries span motivations, grades, advice, job search/screening, disclosure and probation; exact later bases, routing, multiple responses, dates, selection and recruitment are unknown. No later percentage is used for prevalence, causation or actual program conduct.
- Full administered questionnaire, frame and outsider fraction remain open. The first-item construct is now known as self-described past behavior, not an audited falsehood, onset since enrollment, or mentor attribution.

## P06 employer study

- CNews 2025-10-15: https://www.cnews.ru/news/line/2025-10-15_nakruchennyj_opyt_v_it
- Lead and sample: HH surveyed 200 Russian employers on 2025-09-02 through 2025-09-15. Broad inaccuracy encounter, not IT-specific. Body separately reports IT frequency distribution. Article lists candidate specialties associated with reported inaccuracies; this is not respondent-sector composition. The employer sector mix, underlying respondent roles, selection, raw counts and IT-item base are not disclosed by the retrieved account. Targeted HH searches did not locate the matching original instrument. No replacement with an unrelated survey.

## Comparator reference point

- C07 Yandex Education annual summary, 2024/25: https://education.yandex.ru/annualreport2025 (indexed and inspected with report locator "73%" and accompanying employment-program condition). Statement pertains to graduates seeking work through the Practicum employment program. No aligned untreated enrollment cohort, original item-level denominator, common event or time origin confirmed. Use solely as a reference center in a conditional sensitivity exercise; no credible transfer allowance claimed.
- C02 Yandex Practicum–HH 2025: https://practicum.yandex.ru/promo/work-guide/konkurenciya-v-it/; methodology and invitation comparisons inspected. Not a job-start comparison.
- A targeted search for the specific HSE junior correspondence audit mentioned by the reviewer did not identify a sufficiently matching primary study; no number attributed or used. The referenced bootcamp trial remains design context rather than a local effect benchmark.

## Archive attempts (read only)

- Prior Wayback availability lookups for P03/P05/P06/P07 were inaccessible (M16/M17 record).
- archive.ph exact-origin lookups for P05 and P06 failed accessibility; archive.today exact-origin lookup for P05 also failed. Web tool normalization encoded the embedded scheme and did not return a capture; do not infer archive absence.
- Targeted Perma.cc indexed searches for P05 and P06 yielded no matching record. Service documentation (https://perma.cc/docs) describes account-mediated creation of a Perma Link. No account assumed, no capture submitted, no public record created. Author authorization and rights review remain necessary.
- Direct read-only retrieval attempt for the P05 original page from the workspace failed DNS resolution. No raw HTML/header artifact retained.
- Current graphic rendering preserved as above, not historical archival closure. Permanent citation archive and original-byte capture remain open.

All notes are author observations, not the underlying records. Private stakeholder materials were not accessed in this revision and are not inputs to public calculations.


## M19 targeted reinspection — 2026-12-27

This addendum supersedes older observation status where inconsistent.

- P05: previous direct current chart inspection established both displayed labels. The paired-label logic is corrected: nearest-half-up on both yields 4260–4266; truncate yes then compute complement yields 4257–4262; independently truncate both yields no compatible denominator. These are conditional on same exhaustive unweighted binary item; response base and actual display procedure remain unknown. C08 gives evidence of public circulation, not respondent-level linkage; see C08.md.
- C06 first graphic: followed the first result-section image link in https://habr.com/ru/specials/863290/ (rendered article lines 58–64). Current visual chart URL https://habrastorage.org/r/w1560/getpro/habr/upload_files/b04/da8/f78/b04da8f7886f02cbc4cd731a7f7b7985.png ; labels 18% yes, 71% no, 11% formerly yes, not now. Graphic labeled November 2024. Ever share 18+11=29%. Definition box around lines 51–53 includes duration, skills, tasks and results. Chart visually verified, image not redistributed; questionnaire/actual item base and construct equivalence to P05 still unknown.
- P06 CNews reinspection: https://www.cnews.ru/news/line/2025-10-15_nakruchennyj_opyt_v_it ; dated 2025-10-15, lines 77–78 for 65%, 200 employers and September 2–15 fieldwork; IT-frequency subsection is distinct from broad prior-year item. Conditional tie enumeration is not a finding of reporting error.
- P03 (https://2r.ru/statistics) locators: lines 12–24 for 2,602 and RUB 290,000; lines 41–55 for verified offers, gross and first-offer clock; lines 61–74 for first-job median 265,000 and filters. P09 linked on page (also from P01): https://wiki.2r.ru/s/85e8f1c3-24be-4dc3-b7bd-2bb8ae5e79bd/doc/verifikaciya-otzyvov-ThmSS8QQOz . Direct retrieval failed but link-follow returned current text. Sections 6.1 (lines 229–240), 6.3 (251–253), 7.1–7.2 (255–266), 13–15 (419 onward). The policy includes guaranteed monthly additions in gross, permits reduced public amount for privacy, selects the offer leading to work when only one leads to work, and separates publication, retention and metric inclusion. This may differ from the first-offer clock described by P03. The statistics field mapping and policy at time of record collection remain unknown. No direction or amount of bias is established.
- C09: Athey and Palikot, NBER working paper 34750, January 2026, DOI 10.3386/w34750; https://www.nber.org/papers/w34750 . Primary abstract reports randomized oversubscribed admissions to network mentoring and skill-signaling challenges for women in Poland, with technology employment at twelve months. Design precedent only, neither effect sizes nor untreated baseline used in 2R calculations.
- C03 reinspection: [World Bank working paper 9721](https://documents1.worldbank.org/curated/en/670761624977598623/pdf/Coding-Bootcamps-for-Female-Digital-Employment-Evidence-from-an-RCT-in-Argentina-and-Colombia.pdf); Sections 4.5–4.6 and Tables 5/7. Authors report gains in coding skills and tech jobs but a negative short-run any-employment effect. Randomized offers and participation effects must be distinguished. No transport.
- No new historical source capture, raw origin bytes, participant-level data, independently certified translation or human peer review. Source-owner clarification, ethics/rights and public deposit still not authorized.


## P01 — Mentor recruitment
URL: https://2r.ru/become-mentor
Reinspection: 2026-12-27; browser-search rendered text, not original HTML.
Locator: subscription and ecosystem features (rendered lines 63–80, 137–145); potential income calculator (172–194); review verification and dispute discussion (239–261).
Observation (paraphrase): The platform advertises subscriptions, promotion, profile visibility, an auction feature, upfront/outcome payments in its calculator and review checks. It also describes supporting mentors with learning materials and resolving complaints.
Scope: Published self-description; no realized bookings, payment, enforcement, error rate or quality measurements.
Role: Original institutional-context source. Source snapshot/independent translation/underlying records not authenticated.


## P02 — Mentor code
URL: https://2r.ru/knowledge/articles/kodeks-mentora
Reinspection: 2026-12-27; browser-search rendered text.
Locator: public mentor responsibilities, rendered lines 21–46.
Observation (paraphrase): Specifies knowledge transfer, professional communications, honest feedback, agreed sessions, confidentiality, avoiding conflicting interests and misleading representations to students about labor market, guarantees or incomes. New-student contracts required from 2026-01-01 per the displayed text. Later content requires login.
Scope: Normative public wording, not observed compliance or a complete accessible rulebook. Relevant contrary evidence to a categorical claim that the platform publishes no learner-facing protections.
Role: Original institutional-context source. Source snapshot/independent translation not authenticated.


## P03 — Selected student statistics
URL: https://2r.ru/statistics
Reinspection: 2026-12-27; browser-search rendered text.
Locator: headline and method, rendered lines 7–50.
Observation (paraphrase): The page displays 2,602 cases, median offer RUB 290,000 gross and mean time to offer five months. It describes data collected over recent years, gives verification/actual-employment language and measures learning duration to first offer. The selected case period and exact event/uniqueness do not follow from these statements.
Scope: A reported selected-outcome count, potentially cumulative; not a mature enrollment cohort, employment-start numerator, realized salary or causal estimate.
Role: Original numerical anchor (count, offer median descriptive only). Raw page and underlying records not authenticated.


## P04 — Platform-published article dated 2025-03-16
URL: https://2r.ru/blog/articles/galera-ot-hh-ili-dzhuny-po-deshevke
Reinspection: 2026-12-27; browser-search rendered text.
Locator: date and opening (15–20); alternatives in conclusion (56–62).
Observation (paraphrase): A bylined article presents résumé experience inflation as a response to hiring barriers. It separately presents outcome-paid mentoring and job-readiness support as alternatives.
Scope: An attributed article, not the policy of every mentor, prevalence, behavioral effect or independent evidence about the hiring practices discussed.
Role: Original institutional context. Source snapshot and translations not independently authenticated.


## P05 — Platform experience-inflation survey
URL: https://2r.ru/knowledge/articles/rezultaty-oprosa-nakrutka-opyta-v-it
Reinspection: 2026-12-27; browser-search rendered text.
Locator: opening and first results, rendered lines 7–16.
Observation (paraphrase): States over 4,200 people completed the survey, 2,822 answered affirmatively to the first question, and 66.2% reported inflated résumé experience. Later analysis selects affirmative respondents. Exact question instrument, eligible invitation frame, item response denominator, rounding and missingness are not disclosed in the visible text.
Scope: Reported self-report among respondents, not an independently adjudicated material false claim nor evidence that all respondents are clients.
Role: Original common-item numerical scenario; actual denominator not established.


## P06 — CNews account of HH survey
URL: https://www.cnews.ru/news/line/2025-10-15_nakruchennyj_opyt_v_it
Reinspection: 2026-12-27; browser-search rendered text.
Locator: article dated 2025-10-15, lines 75–81.
Observation (paraphrase): HH representatives are attributed a 65% prior-year employer encounter rate for broadly inaccurate CV information; fieldwork 2025-09-02 through 2025-09-15 with 200 Russian employers.
Scope: Broad Russian employer-level survey, not IT-specific and not 2R-specific; same-item and rounding are conditional. C01 corroborates reporting of the same survey, not a second sample.
Role: Original numerical anchor. Primary question and counts not obtained.


## P07 — Habr Career/Cyberprotect/HR Club APKIT
URL: https://habr.com/ru/companies/habr_career/articles/976114/
Reinspection: 2026-12-27; browser-search rendered text.
Locator: article dated 2025-12-12, lead and hiring sections, lines 22–54.
Observation (paraphrase): Reports 64% of employers regularly encounter inflated experience, alongside other encounter and screening items. Distinct question and respondent frame from P06.
Scope: Not a unique-applicant count, verified falsification rate or attribution to 2R. No pooling with P05/P06.
Role: Original descriptive context; no anchor to the identification frontier.


## P08 — Learner-facing mentoring directory
URL: https://2r.ru/mentors
Reinspection: 2026-12-27; browser-search rendered text.
Locator: introductory claims, levels and services (7–66); choice steps (81–104); FAQ (174–177).
Observation (paraphrase): Advertises learning skills, interview practice, career advice, upfront review of contracts and prices, positive and negative reviews with verification, and the ability to seek one-off help.
Scope: Platform claims, not audited fulfillment or representative outcomes. A relevant counterweight to purely misconduct-oriented selection.
Role: Added contextual source; introduces no numerical anchor and no individual profile evaluation.


## P09 — Published review-verification rules
URL: https://wiki.2r.ru/s/85e8f1c3-24be-4dc3-b7bd-2bb8ae5e79bd/doc/verifikaciya-otzyvov-ThmSS8QQOz
Reinspection: 2026-12-27; browser-search rendered text, accessed through P01's verification-rules link.
Locator: principles and section 1.1–1.2, rendered lines 0–56. Displayed effective date 2026-10-21.
Observation (paraphrase): The rules describe platform staff checking the factual history of mentoring and claimed results, not rating service quality or assessing mentor competencies. They state confidentiality and nondiscrimination principles, and allow subjective opinions. The stated process and effective date do not establish how cases are handled in practice.
Scope: Public procedural counterweight, not an independent audit of accuracy, fairness or enforcement. Its explicit scope prevents conflating verification with proven educational quality.
Role: Added contextual source; no new quantitative anchor.



# Release readiness and proposed factual-response process (M20)

**Status: BLOCKED — controlled review only.** This document is a preparation checklist, not evidence that any outreach, ethical clearance, external review, publication, author authorization or source authentication occurred.

## Release gate ledger

| Obligation | Evidence needed to close | M20 disposition |
|---|---|---|
| Source captures and translations | Dated original or legally permissible archive bytes, URL/locator, actual capture SHA-256, independent verification including Russian wording, discrepancies logged | PARTIAL; current P05 chart rendering inspected and hashed, historical archive/raw origin still open |
| P05 instrument and denominator | Exact as-administered questionnaire, routing, dates and enrollment-relative onset; unique eligible frame and outsider fraction, invitations, eligible item participation, missingness and rounding | PARTIAL; both chart labels and public circulation verified; actual item bases, eligible frame and linkage open |
| P06 primary underlying study | HH questionnaire, sampling, category exclusivity, item routing/weights/base, coding, fieldwork and counts; P07 regularity definition | OPEN; secondary reports of one survey, not an original questionnaire |
| P03 cohort and comparator | Dated aligned unique entrants, policy version and review-to-statistics mapping, confirmed starts/nonstarts/unknowns and capture/follow-up, credible untreated comparator | OPEN; no aligned external benchmark established |
| Authorship/accountability | Named or appropriately disclosed pseudonymous authorship as permitted by the actual venue; verified contact/accountability; contribution statement | OPEN; author identities and venue not confirmed |
| Funding/interests | Truthful statements from accountable authors, not invented “none” | OPEN |
| Ethics and rights | Determine applicability with relevant venue/authority; permissions for reuse, translation, privacy and source preservation | OPEN; no independent approval/exemption claimed |
| Independent scrutiny | Human statistical/methodological and industry review, response log | OPEN; AI-assisted critique is not human peer review |
| Factual response | Offer fair opportunity to affected parties; record response, dates and corrections; preserve disagreements | OPEN; draft below not sent |
| Public package and deposit | Approved source/document version, rights, stable public archive/repository/identifier, final artifact hash | OPEN; controlled review package only |
| Release decision | Accountable author and rights-holder authorization for exact version and venue | OPEN; not authorized |

Neither anonymized peer review nor a public pseudonym is, by itself, proof of accountability or lack of conflicts. Journal requirements differ. The draft retains a concise controlled-review marking; remove it only when the release gates and venue permit.

## Proposed factual clarification request (NOT SENT)

**Draft addressed to the platform's authorized representative, after the author confirms contact and release scope.** Use appropriate identity, address and reply channel; do not solicit individual participant records or private credentials.

Subject: Request to verify publicly described mentoring services and aggregate statistics

We are preparing a methodological case study of what public career-mentoring statistics can support. It is not a finding of wrongdoing or a claim that mentoring is ineffective. Before proceeding, we would welcome corrections or additional public evidence concerning the following descriptions.

1. Does your published mentor code accurately describe current learner-facing obligations, contract/disclosure practices and the scope of any employer-facing claim-accuracy requirements? Are there relevant public revisions or contextual statements we should include?
2. The statistics page displayed 2,602 cases and a median gross offer of RUB 290,000 during our 2026-12-27 reinspection. What date range, inclusion rules, uniqueness criteria, definitions of offer/accepted offer/employment start and follow-up apply? Is the count cumulative? Is there an independently auditable aggregate enrollment and capture denominator? When multiple offers exist, does the aggregate use the first offer or the one leading to work? Are median amounts computed from underlying verified gross amounts (including guaranteed monthly additions) or public displayed amounts that can be lower for privacy?
3. Your survey report states 2,822 first-item affirmative answers and 66.2% reported experience inflation. We observed the binary chart question about ever inflating CV experience. Could you confirm wording as administered and provide recruitment, eligible invitation frame, field dates, item denominator, routing, missing responses, exact unrounded item total, display rounding and complement order and the distinction between platform clients and wider respondents? Can you confirm whether the publicly circulated 13-item form and matching channel summary refer to the exact final analytic records, and describe filtering and deduplication?
4. We read the published verification rules as checking factual mentoring/results rather than rating educational quality or mentor competencies. Is that correct? Are there public statistics or independent audits of review approval, rejection, disputes, erroneous decisions or other oversight?
5. Please identify additional countervailing material on legitimate skills training, truthful applications, feedback, complaint resolution and retention that should be considered in a balanced account. If our source characterizations are inaccurate, please identify the affected wording and the preferred factual correction.

We invite a response within [reasonable agreed period after confirmed delivery, e.g. 14 calendar days, with flexibility for an extension]. We will distinguish sourced corrections, factual disagreements and additional claims, avoid publishing private participant records, and provide appropriate attribution subject to consent and venue requirements. Nonresponse would not be treated as confirmation of an allegation.

**Separate request to HH/authorized survey producer, if approved:** seek the exact September 2025 survey questionnaire, wording for the reported 65%, sample and inclusion definition, item response count and survey recruitment/weighting. In particular ask for respondent-sector composition, the broad item and separately reported IT frequency category denominator/weights. Was C10’s 54% independently tabulated/displayed for the same non-never cases or summed from displayed components? Do not equate P06 with 2R.

### Response log template

| Recipient role | Authorization scope | Exact request/version | Delivery confirmation/date | Response and attributable evidence | Changes/disagreements | Closure reviewer |
|---|---|---|---|---|---|---|
| Platform | PENDING | PENDING | NOT SENT | NONE | NONE | PENDING |
| HH/survey producer | PENDING | PENDING | NOT SENT | NONE | NONE | PENDING |
| Independent domain reviewer | PENDING | PENDING | NOT SENT | NONE | NONE | PENDING |

## Reporting readiness map

This manuscript is a public-source methodological case study, not original cohort, case-control or cross-sectional participant-level research; formal STROBE checklist compliance is not invoked. See the [official scope and checklist resources](https://www.strobe-statement.org/checklists/). A future genuine cross-sectional/cohort study should complete the applicable official checklist. We do not reproduce the STROBE checklist or imply approval. The following is our own diagnostic readiness map for the case study.

| Area | Current handling | Residual limitation |
|---|---|---|
| Design, objective, setting and dates | Title, abstract, sections 1–2 and source log define exploratory design and reinspection date. | No preregistered source-selection protocol. |
| Eligibility, recruitment, participant flow | No new participants; source-specific units in table 1. | P05/P06/P07 underlying inclusion and item response not audited; flow diagrams unavailable. |
| Measurement and confounders | Separate report vs target, units, event definitions; explicit sensitivity and causal restrictions. | Primary question instruments, validation and confounder measures missing. |
| Bias, sample size, uncertainty | Scope stated; sensitivity/assumption frontiers; no pooling. | No probability design or study power calculation; not a confidence interval. |
| Missing outcome and response data | Item-response and capture-floor sensitivity; explicit conditions. | Actual missingness and underlying denominators unknown. |
| Statistical outcome/comparison | Conditional, sharp envelopes and constructed scenarios; independent executable checks. | No empirical adjusted estimate, confidence interval or causal conclusion. |
| Generalizability | No numerical transfer from external literature; candidate comparator suitability documented. | No aligned comparison frame or transport bound. |
| Funding, competing interests, ethics | Explicitly unresolved; AI use declared. | Accountable author must supply truthful disclosures and venue-specific assessment. |

For the third-party surveys, AAPOR's [disclosure standards](https://aapor.org/standards-and-ethics/disclosure-standards/) are a reference for source audit, not a claim that our study or the producers comply. For P05 and P06, the original question instrument, target population and selection method, recruitment/response dispositions, weighting, field procedures, and item-level denominator are unavailable or incomplete. We report available counts and fields as attributed, and distinguish P06 from other reports. All are open verification items rather than reconstructed values.

## M17 additional controls

- C05 direct page remains inaccessible; indexed text supports the recorded wording observation, not an authenticated historical snapshot. Verify original before release.
- C06 instrument and item base, platform eligibility, report onset and overlap remain unestablished. Do not treat the two surveys as measurements of one target.
- Confirm app exposure counts and subgroup-linkage privacy/consent, flag vs organizational-answer recall, false positives and validated classification.
- Confirm P03 historical policy, filters, deduplication and record eligibility; actual job start vs offer date; unverified starter/nonstarter statuses.
- Check the exact source/PDF build receipt; independent human review remains outstanding. The earlier M17 controlled archive included confidential reviewer-check material; M18 excludes it. Do not redistribute M17 reviewer material without permission. No outreach undertaken.

## M18 remaining actions

- Current P05 chart wording reverified; no primary instrument, archive or denominator authenticated. Alternative archive lookups performed without a located permanent record. Secure author-approved route to capture/deposit; do not misstate failed attempts as archive absence.
- C07 benchmark remains selected and nontransportable; no actual transfer allowance inferred. Ask a human methods reviewer to inspect the whole packet and an independent labor-market/HR reviewer to evaluate opportunity, adjudication and workload assumptions. A domain-informed legal/consumer-protection review may be needed for publication; no legal conclusion is asserted.
- Author identity/permission, funding/conflicts, ethics/rights, factual-response outreach and formal deposit remain blocked until the accountable author explicitly supplies and approves them.

## M19 remaining actions

- Obtain the administered form, recruitment and record-linkage confirmation for C08/P05. Public network circulation is observable; no actual item response floor, sensitivity/specificity, frame size or inclusion cap has been established.
- Resolve P03 date/amount fields and historical policy mapping; ask for the actual P06 tie rule and item base. Do not infer errors or bias from conditional inconsistencies.
- Independent human review and the accountable author's disclosure, rights/ethics determination, factual-response and public-release authorization remain mandatory. No outreach undertaken. This version addresses the AI referee's methodological and verification findings, not the empirical or release gates.

## M20 editorial closeout and remaining actions

The M19 AI referee recommended substantive closure subject to editorial correction; M20 changes the qualification wording and navigability, and presents optional calculations separately from the main envelope. No human peer review, authenticated records, independent translation, author disclosures, rights/ethics determination, factual-response outreach, public archive or release authorization is established. This is a controlled editorial candidate. Further review should focus on evidence and accountability rather than treating additional AI critique as formal peer review.
