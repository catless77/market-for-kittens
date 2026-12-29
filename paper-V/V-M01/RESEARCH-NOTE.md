# The Market for Kittens V — V-M01
## Empirical intake and blind feasibility: NLSY79 Child and Young Adult
2026-12-29 | Working research note, not an inferential result

**Disposition: V-M01 SOURCE_AND_CANDIDATE_EVENT_COUNTS_QUALIFIED; IDENTIFICATION_AND_EVENT_GUARD_PENDING.** The source is usable for studying prospective occupation records; the strict V-M00 primary analysis is not yet admitted. No cognition-career association, individualized suitability judgment, causal effect, or decision threshold has been calculated.

### 1. Data custody and admission

The user downloaded the official full NLSY79 Child and Young Adult 1979–2020 public-use release from the NLS cohort download listing. The locally observed archive is 168,185,033 bytes, SHA-256 `3c9834bcab972edf41413ce950590c4a39a76f9f034584c1adcae38163785c27`. There are seven ZIP members (~6.06 GB uncompressed); full CRC verified. The pinned hash identifies acquired bytes, not a publisher-signed authenticity proof. A streaming extraction verified the exact set of 86,938 unique reference-number CSV columns against the supplied SDF (including 722 supplemental S-prefix variables beyond the C/Y subset), 481 selected CDB/SDF question-name/year entries, and all 11,551 CSV record widths. No provider-supplied import code was executed. Respondent-level selected and canonical files remain local and private. The 11,551 child IDs are unique; 8,673 observed young-adult CASEIDs match CPUBID. Codebook totals independently reproduced: 1,341 nonnegative backward digit scores in 2000 and 4,354 YA interviews in 2020.

The archive contains both childhood assessment-age-in-months variables and repeated raw backward and forward digit scores from 1986 to 2014, YA interview age and interview flags, occupation codes, employer roster identifiers and current-status flags, PIAT standard scores, current job counts, and annual earnings fields. The direct digit-span measure is a noisy task score, not a measured working-memory set-size limit or full IQ. No calibration to an online IQ certificate is attempted.

### 2. Frozen-before-association candidate mapping

- Baseline is the earliest valid backward raw score at assessment ages 120–143 months. Zero is a valid score, negatives are not. Birth year >=1986. Preserve same-wave forward and PIAT comparators. Age 7–11 is the predeclared fallback, not promoted after examining events.
- Primary events are first *observed* core technical IT job records at YA interview ages 18 through 25, in the nine 2004–2020 rounds. Each round provides five numbered 2000 Census four-digit occupation fields. The 2002 update gives the core map 1000, 1010, 1020, 1040, 1060, 1100, 1110; narrowly covers computer science/systems analysis, programming, software engineering, support, databases and networks/systems administration. Do not equate employment in an IT industry with technical work or include adjacent math/hardware/management codes. No role fishing. Age 24 and 30 are predeclared sensitivity endpoints only.
- Screen known pre-18 core records from observed 2000 three-digit 1990 Census (64, 229) and 2002 three-digit 2000 Census (100, 101, 102, 104, 106, 110, 111), plus later four-digit records. Pre-2000 occupation mapping not admitted; the birth restriction and YA age target reduce, but do not prove absence of, earlier jobs. Interview age is not job start age; prior jobs may first be reported after the age of interest. Left censoring and missing interviews remain.
- Non-core group coverage is a **provisional** codebook range check, not an independently enumerated exhaustive non-core crosswalk. Unknown/missing/ambiguous codes are not non-IT. A positive core code is counted regardless of another missing slot. For this candidate run no wave is certified as negative: numeric job-slot agreement does not by itself establish occupation-to-UID linkage or exhaustive job history. Current job flags likewise not linked, so H3 persistence is unresolved.
- YAINTV=1 is an observed interview; 0 and -7 (out of universe) are not observed interviews, never negative employment evidence.
- Split 25% of observed follow-up families, sorted mother IDs, R seed 20261229 (provisional; no association examined). Keep siblings together. No weights or chronological cutoff yet frozen. The extracted subset does not yet include all design variables, detailed background/education, combined digit norms, occupation start/end or wage/hours fields.

### 3. Actual blinded sample flow

| Quantity | Count |
|---|---:|
| Children / mothers | 11,551 / 4,943 |
| Birth year >=1986 | 5,728 |
| Eligible age 10–11 baseline + birth cohort | 3,563 |
| Same-wave valid forward score | 3,563 |
| Excluded for known pre-18 core observation | 2 |
| Eligible after that exclusion | 3,561 |
| >=1 observed YA interview in primary age/window | 3,364 |
| Follow-up families | 2,076 |
| Primary person-waves interviewed | 11,089 |
| People with >=1 documented-group occupation | 3,246 |
| Waves with >=1 documented-group occupation | 9,657 |
| People interviewed at age 24–25 | 2,257 |
| Additional birth-eligible fallback-only baseline people (not included) | 738 |
| Distinct observed IT entrants by age 24 | 86 |
| Distinct observed IT entrants by age 25 | **96** |
| Distinct observed IT entrants by age 30 (sensitivity) | 133 |
| Provisional holdout: families / people / events | 519 / 820 / **26** |
| Development people / events | 2,544 / 70 |

Independent Python recomputation matched eight R sample-flow and event-count metrics exactly. The numerator is a count of **observed** distinct entrants under a narrow historical occupation definition, not an estimate of cumulative incidence; observation gaps are nontrivial. Do not divide 96 by 3,364 and call it a person's probability of successfully entering IT. The 100/25 planning guard is not met; neither is an admitted denominator. The 133 sensitivity count does not replace the primary outcome.

### 4. Measurement and observation feasibility

Same-wave PIAT standard-score availability among the 3,563 cohort/baseline-eligible people: math 3,543; reading recognition 3,548; comprehension 3,508. Span-only pooled marginal counts (`span-marginal-pooled.tsv`) provide distribution support without a score/outcome cross-tab. No correlations or subgroup outcome models were run.

All 11,089 primary waves have a known current-job count; 4,186 have zero current jobs at interview (not a no-job interval). 9,677 contain an observed job-history UID; 8,721 have exact nonempty slot-presence matching between the occupation positions and roster positions, but 36 have roster positions beyond five. The roster and occupation masks also disagree in some waves. Slot-link semantics need independent verification before inferring negative occupation states, current IT occupancy or durations. Of the 96 candidate entrants, 82 have a later YA interview (current IT status still unknown pending linkage), 14 do not. 9,557 primary waves have nonnegative annual earnings values; these are all-job earnings in the reference year rather than IT-specific wages. No per-job wage or hourly-pay coverage claim.

### 5. Precision planning (hypothetical, not power certification)

The 96 overall events, with only 70 development events, suggest a very small model even under optimal observation. Using the proxy information I = E(1-E/N) V / D, N=3364, E=96, residual standardized predictor variance V in {1, 0.5}, and generic design effect D in {1, 1.5, 2}, SE(log OR) approx 1/sqrt(I). The reproducible 50,000-draw Gaussian-score simulation uses hypothetical OR 1.15, 1.30 and 1.50 per SD and two-sided 5% rejection. These planning values were chosen for generic weak/moderate scenarios, not fitted or preregistered numeric effects. They do not model censoring, imperfect labels, discrete-time hazards, multiple covariates, weights, family concentration, or prediction calibration. Even the optimistic independent, unadjusted proxy gives ~27%, 72%, 97% rejection fractions respectively; with D=2 and V=.5 the information proxy is just 23.3 effective events. This is illustrative upper-support reconnaissance, not realized power; compute simulation-based precision and effective sample size after the risk set and survey design are actually admitted. Do not oversell failure to reject as equivalence.

### 6. Next decision: V-M02

1. Obtain verified source-linked occupation/roster/start-end/current field definitions and a complete explicit occupation dictionary, audit missingness, time-at-risk and age-at-job ambiguity. Require credible negative states and censoring treatment; check repeated UID job changes and pre-18 coverage. Retain the observed-positive finding unchanged.
2. Freeze the baseline specification, age-window, role map, split, background/PIAT covariates, design/weights definition, time validation and simulation precision **before any score–outcome modeling**. Compare only prespecified alternatives and report their purpose transparently. No post hoc expansion of roles, score cutoffs, or outcome ages to cross the guard.
3. Given 96/26 and unresolved denominator, do not proceed directly to the intended H1/H2 predictive fit. If support remains inadequate, report bounded descriptive feasibility and separately seek another direct-WM cohort (HILDA authorization/documentation permitting) and/or use NLSY97 as a broad-aptitude comparator, explicitly not a WM measure. H3 is contingent; H4 programming-course prediction and H5 exploration/decision model can proceed independently without converting occupational sorting into a personal eligibility rule.
4. The causal question “should I try IT?” is still not identified by these records: attempts, learning effort, alternatives, constraints, opportunity, preferences and counterfactual outcomes are not jointly observed. A low-cost exploratory-learning policy with feedback is the subject of H5, not a recommendation determined by cognitive scores.

### Sources (primary; checked during intake)

- NLS public full cohort listing: https://www.nlsinfo.org/content/access-data-investigator/accessing-data-cohorts ; archive https://nlsinfo.org/cohort-data/nlscya_all_1979-2020.zip.
- NLS digit span assessment: https://www.nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/assessments/wechsler-intelligence-scale-children .
- NLS occupation and work history documentation: https://nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/employment/occupation ; https://nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/employment/work-experience .
- NLSY79 codebook supplement Attachment 3 (2000 and 2002 occupation classifications): https://www.nlsinfo.org/sites/default/files/attachments/121217/att300.pdf ; independently BLS 2002 Census code list https://www.bls.gov/tus/iocodes/census02iocodes.pdf .
- Earlier 1990 occupational classification: https://www.nlsinfo.org/content/cohorts/nlsy97/other-documentation/codebook-supplement/attachment-1-census-industrial ; US Census NLMS PUMS Appendix D.
- Acquired CDB/SDF/CSV reference concordance and codebook marginals: `archive-receipt.json`, `variable-map.tsv` and `aggregate-counts.tsv` in this milestone.

No public-use respondent rows, IDs, detailed age-by-year event cells, or actual personal IQ records are distributed. Independent Python verification is of sample-flow arithmetic from the same canonical candidate mapping, not independently resolved source-link semantics. The 20 synthetic checks cover the archive intake and R blind audit; actual input extraction/normalization and independent count reproduction were executed on the pinned release. No direct repository mutation, staging, commit or push was performed.
