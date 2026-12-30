# The Market for Kittens — Paper VII, M01
## Before the first job: empirical feasibility of childhood life-history markers

**Scientific disposition: D1_NOT_ADMITTED; executable feasibility qualification PASS.** The proposed primary NLSCYA repeated-leisure-reading analysis must not advance to predictor–outcome modeling. This is a sample-support and identification failure, NOT evidence that childhood interests are unrelated to later career choices.

### Why this study and why no test

We aim to investigate naturally occurring prior interests and behavior, not to evaluate a prospect through a task or assign an aptitude score. M00 identified a historical longitudinal cohort recording childhood activities before adult job information. We asked whether it could support a narrow association study as the first step towards broader, language- and programming-independent life-trajectory research. Later AI-assisted work would need independent contemporary/prospective evidence. Prior Paper V remains separate.

### Design and execution boundary

The locally frozen v1.0 pre-count contract selected the first two scheduled adjacent 1992–2000 rounds at age 10–14 (December-31 age from birth year, then both actual Child Supplement assessment ages required to be 120–179 months); no replacement for missing earlier waves. Repeated summer leisure reading was selected only as a narrow observable activity proxy, not a measure of curiosity or self-initiation. First-wave maternal education and family encouragement of hobbies provide limited measured context; missing resources and opportunity remain. The first actual Young Adult interview at ages 28–32 in 2004–2020 fixes the only adult observation. No choice of anchor by occupation, no imputation of noninterviews as non-computing, and no broadening of the seven originally defined computing occupation codes. A deterministic family-separated 75/25 partition was frozen before counts. Only availability of baseline fields entered eligibility for the ready population; reading values never entered selection. No predictor-value by outcome tables or models were calculated. See `source/ANALYSIS-CONTRACT.md` and `source/freeze.json` for exact requirements and the preserved `PRECOUNT.sha256` manifest. The local timestamp is not an external preregistration. Paper V results with different endpoints and some predictor marginals were previously known.

### Measured coverage

Pinned NLSY79 Child and Young Adult 1979–2020 public-use snapshot, 168,185,033 bytes, SHA-256 `3c9834bcab972edf41413ce950590c4a39a76f9f034584c1adcae38163785c27`. All counts are unweighted; the cohort is children of the original NLSY79 female cohort, not a random sample of all contemporary workers. See official [age](https://nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/household/age), [survey instruments](https://nlsinfo.org/content/cohorts/nlsy79-children/using-and-understanding-the-data/survey-instruments), [sample weights](https://nlsinfo.org/content/cohorts/nlsy79-children/using-and-understanding-the-data/sample-weights) and [custom weights](https://nlsinfo.org/content/weights/nlscya). Longitudinal weights/design would need to be qualified separately.

| Stage | Count | Share of 5,896 nominal-pair children |
|---|---:|---:|
| Source child records | 11,551 | — |
| Scheduled childhood pair | 5,896 | 100% |
| Both actual child assessment ages in range | 2,721 | 46.15% |
| Both childhood summer-reading observations valid | 2,062 | 34.97% |
| Baseline-ready (reading plus measured context and family ID) | 2,033 | 34.48% |
| Any age-eligible adult interview anchor (all nominal-pair children) | 3,571 | 60.57% |

The age at Child Supplement assessment proxies CSAS administration timing; actual child invitation/noninterview is not independently resolved. Of all nominal-pair children, the earliest fixed adult anchor was absent for 2,325. Official [retention documentation](https://nlsinfo.org/content/cohorts/nlsy79-children/intro-to-the-sample/retention) explains staggered fielding of older respondents; lack of anchor does not imply lack of employment.

Standalone reading margin (not linked to occupations): among the 2,062 valid pairs, 783 reported leisure reading at both rounds, 744 at one round, and 535 at neither. Another 3,834 nominal-pair children were unresolved. These are survey responses to two particular items, not childhood-wide measures of personality or enduring interest. Organized activity was separately observed: 705 yes/yes, 717 mixed, 629 no/no, 3,845 unresolved. We do not know which of these profiles is associated with later computing occupations.

### Adult reported-channel outcome support

| Classification | All eligible | Baseline-ready | Development | Validation |
|---|---:|---:|---:|---:|
| Documented core computing occupation | 73 | 43 | 31 | 12 |
| Linked all-reported noncore | 522 | 272 | 207 | 65 |
| Explicit no paid work | 346 | 173 | 129 | 44 |
| Unresolved despite adult interview | 2,630 | 1,254 | 945 | 309 |
| No qualifying adult interview | 2,325 | 291 | 224 | 67 |
| Total | 5,896 | 2,033 | 1,536 | 497 |
| Unresolved including absent anchor | 4,955 | 1,545 | 1,169 | 376 |
| Unresolved share | 84.04% | 76.00% | 76.11% | 75.65% |
| Distinct families with core detections | 71 | 43 | 31 | 12 |
| Distinct families with comparators | 747 | 397 | 303 | 94 |

The 43 and 12 are detections of at least one of the seven historical core occupation codes at the fixed anchor. They are NOT counts of successful IT careers, career starts, or verified current roles. Among all 3,571 observed anchors there were only 12 current-core candidates meeting the strict linkage witness; even this is not a validated job identity. The roster has 5,351 positive UID entries but only 1,876 strict same-slot date-compatible links, and 14 anchor interviews have roster jobs beyond the five occupation slots. Fifteen anchors have duplicated UID. The conservative noncore definition therefore cannot be assumed to identify true non-IT careers. NLS documents [historical occupation codes](https://nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/employment/occupation), [employer histories and roster](https://nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/employment/work-experience), and [collapsed skip/noninterview codes](https://nlsinfo.org/content/cohorts/nlsy79-children/using-and-understanding-the-data/noninterviews-and-item-nonresponse). The observed-channel proportions must not be interpreted as labour market prevalence.

### Predeclared guards — seven of twelve fail

| Necessary guard | Required | Observed | Result |
|---|---:|---:|---|
| Core detections, total baseline-ready | >=100 | 43 | Fail |
| Core detections, development | >=75 | 31 | Fail |
| Core detections, validation | >=25 | 12 | Fail |
| Positive mother clusters, development | >=50 | 31 | Fail |
| Positive mother clusters, validation (precision screen) | >=93 | 12 | Fail |
| Unresolved, development | <=20% | 76.11% | Fail |
| Unresolved, validation | <=20% | 75.65% | Fail |

The five comparator support checks pass; all required checks must pass. The 93-family planning proxy was frozen as an intentionally conservative screen (ideal independent binomial Wilson 95% half-width about 0.10, not a survey-adjusted power calculation or a model evaluation). Even the simpler inherited 100/25 case floor fails; the disposition does not depend on adopting the stricter precision proxy. Even **all nominal-pair children** yield only 73 detections without baseline requirements, so merely eliminating measured-context completeness would not solve the inherited minimum. And relaxing observation-quality thresholds would leave massive unresolved outcomes. No rescue by widening age, merging occupation categories, dropping ambiguous cases, pooling changed childhood coding, or joining predictor magnitudes to outcomes.

### Secondary technical-exposure coverage (not an association study)

D3 is a different exposure question; it already assumes some domain exposure and is not a substitute for a programming-independent study. The 1998 and 2000 marginal audit included all nominally age-eligible children in each wave, regardless of eligibility for the primary pair. The denominator for the following standalone distributions is self-reported computer users (helper 1–6), not all children or unique longitudinal people. In 1998, 1,541 such users were observed (281 reported teaching themselves); 393 reported some programming frequency (141+90+86+76), 1,084 reported never, and 64 were unresolved. In 2000, 1,238 such users (261 self-taught); 315 (129+76+54+56) reported some programming frequency, 896 reported never and 27 were unresolved. These wave marginals are not linked to adult outcomes. No D3 hypothesis admitted. In both waves, valid skip/nonuse and nonresponse are distinct from a valid 0-never response. The actual table contains every category separately.

### Decisions and limits

1. Do not execute D1 association modeling on the frozen NLSCYA design. The empirical feasibility result says the available historical records are insufficient for this proposed claim. No evidence either way about the underlying substantive relationship.
2. The life-history approach remains scientifically plausible but not yet empirically demonstrated; a childhood history must not be a gate, label or proxy for ability. A person without a familiar stereotyped hobby may succeed; a person with it may not. We cannot recommend declaring oneself qualified or unqualified from these counts.
3. Prefer independent data acquisition to outcome-definition rescue. For M02, pursue the actual age-10 British cohort constructional play/reading questions and adult occupations. The [BCS70 age-10 sweep](https://cls.ucl.ac.uk/cls-studies/1970-british-cohort-study/bcs70-age-10-sweep/) reports 14,875 participants; this is not the eventual linked sample. The [activity histories SN 6943](https://datacatalogue.ukdataservice.ac.uk/studies/study/6943) are safeguarded, with reduced occupational detail. [SN 9115](https://datacatalogue.ukdataservice.ac.uk/studies/study/9115) has controlled access (data-owner approval, safe researcher training, UK-based access and approved secure environment); no access obtained. Determine whether a safeguarded sweep contains a prospectively defined sufficiently specific code; if not, use a qualified UK-based research collaborator/secure application, or a separately defined broad occupation question. No attempt to circumvent restrictions. The original age-10 maternal questionnaire asks about construction toys, reading and other activities, not a specific dinosaur preference.
4. Independent prospective life-history study could deliberately sample people across technical and nontechnical careers, including failed entry, departure, late entry and currently deciding prospects. Register and measure outcomes separately (entry, persistence, satisfaction, earned income, externally judged work); model selection/recall/resource confounding and use blinded coding. Post-AGI outcomes require a prospective study of actual AI-assisted work; no historical linkage calibrates that future market.

### Qualification boundary

See qualification logs and source manifests. Actual metadata selected 868 exact fields and checked 390 label values; original 86,938 reference header agreement verified. Source hash/size, exact row count, standalone marginal outputs and synthetic rule tests are in evidence. No person rows distributed. Independent R replay uses the same transient projection and separately reimplements the classification and family partition, not independent data acquisition. Original R equality assertion rejected a named-vs-unnamed vector despite zero numeric mismatch cells; a comparison-only verifier revision was recorded, with original frozen source and failure preserved. A fresh extraction and census were byte-identical to the frozen original. The corrected independent R verifier matched all 135 aggregate cells, including the independent family split. All 20 synthetic rule tests passed. The frozen manifest verified unchanged after replay. The local freeze and evidence do not establish external peer-review or preregistration.
