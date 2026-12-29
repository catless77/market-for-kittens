# The Market for Kittens V — V-M02
## Observation identification, family-level support and conditional preregistration
2026-12-29 · Working research note, no score–career association estimated

**Disposition: V-M02_OBSERVATION_AUDIT_AND_CONDITIONAL_PROTOCOL_FROZEN; H1/H2/H3_INFERENCE_NOT_ADMITTED.** The previous event numerator is reproduced and observation gaps concretely quantified. This is a negative feasibility result, not a cognitive null result or a claim that IT is unsuitable for anyone.

### 1. Custody and additional variable admission

Pinned NLSCYA 1979–2020 archive: 168,185,033 bytes, SHA-256 3c9834bcab972edf41413ce950590c4a39a76f9f034584c1adcae38163785c27. M01 already verified all ZIP CRCs. Fresh extended extraction reverified archive hash, 86,938 CSV/SDF reference IDs, every row width, 11,551 records and CDB/SDF question/year equality for **1,451 selected fields**. Additional variables: question-loop and roster start/stop dates, current-status flags, paid work query and military/current job counts, baseline maternal education, demographic audit fields and survey weights. All 481 original M01 selected columns were compared cell for cell against the new extraction; exact agreement. Prior-round maternal education is valid in 3,498 of 3,561 eligible participants after pre-18 screen; same-wave mother's education in 3,538 (not presumed measured before assessment); child weight positive in all 3,561 (not admitted as longitudinal weight). No predictors examined jointly with outcomes.

The earlier exact 7 core codes are retained. The official BLS Census 2002 occupation list provides **506 explicitly enumerated four-digit code values**, extracted from the occupation section (not the industry section), all unique including the 7 core codes, rather than the M01 provisional numeric group ranges. Included table is a numeric transcription. 11 nonnegative occupation slots in the primary window fall outside this list, remain unknown.

### 2. What the survey can and cannot tell us

The NLS work-experience guide describes an employer-based history. Start/stop dates track the employer, not the date when roles within the employer change. Some shorter/lower-hours jobs do not receive occupation detail; history collection changed in 2010 with prior-current employers carried forward. The questionnaire documents direct current status and the first-loop current-employment branch; slot ordering is not proof of cross-wave occupation identity. Therefore an exact slot match alone is insufficient and even an employer with an identified current occupation can have held different occupations within the interval.

Candidate correspondence rule: require explicit start month/year equality for the same slot, a unique date-compatible roster candidate, independent same-loop current flag agreement or ending-date agreement when not current, no conflicting flags, no negative duration or duplicate UID in the wave. Never infer permutations or assign occupations to extra roster slots, never use employment tenure to date an occupation. This is conservative candidate evidence; equality of dates cannot prove employer identity. Strict all-reported non-core requires each roster position supported by this link and an exact noncore code, no duplicate IDs. Explicit no paid work requires Q7-1=no, no current jobs, nonmilitary, and no roster/coded occupation record. The restricted survey question universe is why many people who did not work may still remain unknown. Unknown is never recoded as nonentry.

| Primary observed-window diagnostic | Count |
|---|---:|
| Interviewed person-waves | 11,089 |
| Roster entries | 16,922 |
| Same-position exact start-month/year matches | 11,145 |
| Strong date/status-compatible candidate links (not proven identity) | 8,896 |
| Waves carrying jobs beyond occupation slot five | 36 |
| Waves with duplicate roster UIDs | 39 |
| Positive core detection waves | 151 |
| Explicit no-paid-work waves | 887 |
| Strict all-reported linked non-core waves | 3,515 |
| Unresolved waves | **6,536** |

The four reported states partition the interviewed waves; 58.9% are unresolved by this conservative contract. Some unresolved records contain a valid noncore occupation, but a code for one job is not exhaustive negative evidence. Even the 4,402 no-paid or linked non-core waves are negative evidence only for the observed reporting channel, not all-time IT work.

Among the 2,881 baseline-eligible people born 1986–1995 (four nominal age-eligible rounds through 2020), 1,466 had actual age-eligible interviews in all four nominal rounds. 78 people have a detected core record by age 25; 61 have no detection and strict report-channel coverage at every nominal round; **2,742** others have no detection and unresolved coverage. This is a disjoint diagnostic decomposition, not incidence estimation. Some of the 78 detections need not have complete schedules. The 61 are not verified lifetime non-entrants; even a complete nominal schedule cannot recover changes inside an employer or uncoded jobs. Hence the first actual IT entry hazard and causal effect of attempting IT are not identified. No replacement denominator is manufactured.

### 3. Entrant support and prospective inference

Exact preserved primary counts: 86 distinct detections by age 24, 96 by age 25, 133 by age 30 (sensitivity only). 3,364 participants with at least one primary opportunity, 2,076 follow-up families. R independently reconciled candidate person/round states and reproduced the M01 held-out family assignment/counts.

| Family split | People | Families | Detected people | Detected families |
|---|---:|---:|---:|---:|
| Overall | 3,364 | 2,076 | 96 | 93 |
| Development | 2,544 | 1,557 | 70 | 68 |
| Holdout | 820 | 519 | 26 | 25 |

The event-family concentration proxy E²/sum(cluster-event-count²) equals 90.35 overall and 66.22 development; not a survey-design effective sample size or a proof of independence. A midpoint chronological diagnostic on mature cohorts with cross-band families excluded yields 16 early-band and 28 late-band detected participants; support is small, not an alternative primary split. H3: among 96 positive participants, next actual interview gives only 6 date-compatible same-loop current-core candidates, 15 explicit zero-current statuses, 61 unresolved, and 14 without later interview. No persistence rate or occupation-spell duration admitted.

The original 100/25 planning guard fails overall even before requiring valid negative observation and precision. No widening roles, baseline age, or follow-up horizon based on results. Keep this cohort as substantive feasibility/partial-identification evidence. The conditional analysis contract freezes outcome/measurement definitions, training-only transformations, censoring restrictions, family and temporal split, baseline controls, comparisons and weighting limits. The strict guard is a decision criterion, not a statistical theorem. The source documents custom multiwave weights; one wave's sampling weight cannot be used for this target. Weighted population inference and actual event timing remain inadmissible.

### 4. Executed synthetic-only precision analysis

16 scenarios, 800 synthetic replicates each. Actual development family size histogram only; fake normally distributed predictors and fake binary outcomes calibrated to mean 70 events, under generic OR 1, 1.15, 1.30 and 1.50 per standardized predictor unit. Conditional predictor variance 1 or 0.5; family random-intercept SD 0 or 0.75, within-family synthetic predictor correlation 0 or 0.5 accordingly. Cluster-score statistic (normal reference), not an empirical cognitive model and not real-world power: it assumes complete outcomes and does not simulate structural ascertainment or time/censoring effects.

| Hypothetical OR | Ideal complete, variance 1 | Family SD .75, variance .5 |
|---|---:|---:|
| 1.00 | 5.25% | 4.50% |
| 1.15 | 21.50% | 11.50% |
| 1.30 | 56.63% | 30.63% |
| 1.50 | 90.25% | 61.38% |

These are synthetic rejection frequencies for the specified score statistic, not probability that H1 is true. Monte Carlo SEs in synthetic-precision.tsv. One null scenario rejection 7.25% rather than nominal 5%; the approximation is imperfect, particularly with small clustered event counts. No precision certification follows. The optimistic scenarios already suggest limited ability to detect modest effects, and real missingness is substantially worse.

### 5. Supplementary data feasibility: separate tracks

1. **NLSY97 (D02)**: official February 2026 full release covers 1997–2023/24; 8,984 original participants, 7,093 with the 4-subtest math/verbal ASVAB summary percentile. Can audit documented technical occupations after measured aptitude; use youth cohort age and job-history/occupational frame rules separately. This is broad aptitude, not backward digit-span and not replication of W. No bytes acquired yet; archive link from official listing is https://nlsinfo.org/cohort-data/nlsy97_all_1997-2023.zip (web tool cannot stream this archive). Request the user download it if using D02 next, or use a custom Investigator extract. Do not pool incompatible measures or assume event count.
2. **HILDA (D06)**: current Release 25 available subject to approval. Release 24 manual confirms backward digit-span variable _ctbds in waves 12, 16, 24 (2012, 2016, 2024), with differing interview-mode eligibility. General Release occupation resolution is two digits, but ANZSCO 2006 submajor code **26 ICT Professionals** is a useful narrower group (does not include all support technicians). Main-job two-digit code _jbmo62 is documented; four-digit detail is restricted. A separate adult prospective transition to observed main-job ICT employment can be designed if approved data is obtained, using pre-baseline history, age structure, mode and longitudinal weights. It is not the identical NLS cohort or entry endpoint. No access permission or case counts assumed. DSS provides approved data to eligible researchers; confirm current release and overseas/institutional eligibility directly before applying.
3. **D03/D04/D05 and H4/H5**: independently establish whether low-cost early programming tasks predict subsequent learning. H5 can compare low-cost exploration, commitment and redirection under explicit uncertainty, opportunity and cost assumptions. No observational career sorting result proves the causal utility of trying. This preserves the central research question even if the H1 direct-WM career model cannot be identified with presently admitted records.

### 6. Source records and verification

- NLSCYA occupation, work and employer overview: https://www.nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/employment/occupation ; https://www.nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/employment/work-experience ; https://nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/employment/introduction .
- 2020 Section 7 public report: https://www.nlsinfo.org/sites/default/files/attachments/210224/6.Section%207_%20On%20Jobs_Employer%20Supplement_YA2020.html ; Q7-2HA, Q7-27AH, Q7-27C and Q7-28B/C routing. Same-loop direct fields checked in acquired CDB/SDF; complete round-by-round survey-to-roster construction not independently confirmed.
- Official BLS Census 2002 occupation codes, pages 7–17: https://www.bls.gov/tus/iocodes/census02iocodes.pdf ; NLSY79 Attachment 3 core cross-check: https://www.nlsinfo.org/sites/default/files/attachments/121217/att300.pdf . Numeric dictionary enumerated from all occupation-section document lines and exact core preserved. The 11 unlisted observed slots remain unknown, not forced into noncore.
- NLS custom weights: https://www.nlsinfo.org/content/weights/nlscya ; https://nlsinfo.org/content/weights/custom-weighting-program-documentation .
- NLSY97 cohort, download and ASVAB documentation: https://www.nlsinfo.org/content/cohorts/nlsy97 ; https://www.nlsinfo.org/content/access-data-investigator/accessing-data-cohorts ; https://www.nlsinfo.org/content/cohorts/nlsy97/topical-guide/education/administration-cat-asvab .
- HILDA Release 24 manual: https://melbourneinstitute.unimelb.edu.au/__data/assets/pdf_file/0008/5465492/HILDA-User-Manual-Release-24.0.pdf ; Release 25 data users https://melbourneinstitute.unimelb.edu.au/hilda/for-data-users ; eligibility https://www.dss.gov.au/long-term-research/accessing-our-datasets ; ABS ANZSCO 2006 code 26 definition https://www.abs.gov.au/ausstats/abs%40.nsf/Product%2BLookup/A3D7E89E4F30A825CA2571E2008354A4 .

18 synthetic rule tests passed (including missing/unlisted codes, duplicate UID, extra slots, conflicts, ambiguous dates, impossible duration and refusal to infer a permutation). Actual extended extraction and observation audit executed, R independent state/count and holdout reconciliation executed, synthetic precision executed. Adding preceding-wave background availability preserved private person and wave states byte-for-byte. Independent aggregation is not independent validation of source linkage. No raw records, personal identifiers, score-outcome associations, small round-by-round event cells, or calibration performance estimates distributed. No repository write/commit/push performed by preparation.
