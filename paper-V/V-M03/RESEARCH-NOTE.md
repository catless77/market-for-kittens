# The Market for Kittens V — V-M03
## NLSY97 supplementary broad-aptitude feasibility audit
2026-12-29 · Working research note, no score–career association estimated

**Disposition: V-M03_SOURCE_AND_BLIND_APTITUDE_FEASIBILITY_QUALIFIED; PRIMARY_APTITUDE_INFERENCE_NOT_ADMITTED.** The source is qualified and a narrower observed-current-occupation endpoint is reproducible. Its fixed household holdout fails the pre-count event guard (20 vs 25). This is a feasibility finding, not a null effect of cognition, a working-memory replication, or an individual eligibility threshold.

### 1. Custody and immutable design

The user supplied the official NLSY97 full cohort 1997–2023 archive, 475,462,343 bytes, SHA-256 8c513e4804e5b07fce0e6b913258747dcf8707c73bb9ae54cce88dbff6d23c28. All seven ZIP entries passed the CRC test. Streamed extraction of the 8,146,039,149-byte CSV verified 305,325 unique and exactly corresponding CSV/SDF reference IDs, every record width, 8,984 distinct respondents, and 1,195 selected CDB/SDF question/year mappings. No full CSV extraction required. The occupational dictionary is byte-identical to V-M02 (506 explicitly enumerated four-digit Census 2002 occupation codes, seven fixed IT core values 1000, 1010, 1020, 1040, 1060, 1100, 1110; no numeric-range imputation).

The pre-count contract was written before examining participant outcomes. A codebook-only correction (also before counts) resolves a storage discrepancy: the raw ASVAB math/verbal percentile R98296.00 uses integers in thousandths, 0..100000. The survey's cross-round test date identifies the month of measurement. The test month must precede the 18th-birthday month strictly and the qualifying interview month. The 7,093 valid percentiles and 7,127 usable test dates reproduce codebook totals. The score is a broad math/verbal aptitude percentile from four ASVAB subtests, not an IQ score, digit span, or a latent working-memory measurement; scores were checked for valid presence but never associated with outcomes. We do not pool with NLSCYA.

### 2. What is observed

The 1997–2010 waves cover the relevant actual ages. YEMP_UID, YEMP_CURFLAG (current at interview) and YEMP_OCCODE-2002 have exactly corresponding slot sets in every relevant year. Official occupation documentation confirms a Census 2002 recode for these years. The roster occupation can reflect job start or last recorded information for some spells; the code need not represent the exact duties at interview. Occupation detail may be missing for short jobs, early freelance reporting is limited, and military work has its own coding. Code validity and same-slot correspondence do not prove complete coverage of all work or all occupation changes.

Primary estimand, separately defined in advance for D02: documented current IT-core employment in the first actual interview at age 24 or 25, conditional on observed anchor, baseline household ID, valid pre-18 aptitude, and no known pre-18 roster core report. This is a snapshot of the recorded channel, not actual first IT entry. A known pre-18 report is excluded conservatively even if noncurrent; absent reports do not prove no prior IT. The anchor is selected regardless of label availability, without replacement when unresolved. Actual interview age must agree with birth and interview month/year (one-year lower age allowed in birth month). No observed interview is imputed.

A unique valid UID, explicit current yes and core code establish a documented positive. To certify current noncore all actual UID slots must have known current flags, all active occupations explicitly valid noncore, no duplicate, malformed/orphan slot or contradictory main current record, and a nonempty current set. A nonempty valid roster with all explicit current flags no and no contradiction is a reported-channel no-current state; not proof of no work. Empty rosters are unknown even when preceding-week CPS status reports no employment. Main-job flag is current or most recent, so secondary current-main status requires explicit current flag. A positive may coexist with unresolved other jobs. Unknown is never recoded as zero.

### 3. Executed blind cohort and support audit

| Cohort flow | N |
|---|---:|
| Original respondents | 8,984 |
| Valid scaled percentile | 7,093 |
| Test date and household eligible, test strictly before age 18 | 7,083 |
| Known pre-18 core report excluded | 24 |
| Eligible after screen | 7,059 |
| At least one observed age-18–25 interview | 6,938 |
| Fixed age-24/25 anchor | 6,279 |
| Missing age-24/25 anchor | 780 |

The final anchor age distribution is 5,742 age 24 and 537 age 25. 50,107 observed age-18–25 person-waves contain 486 core-positive, 33,205 strict current-noncore, 9,757 no-current-roster, and 6,659 unresolved waves. These are repeated reports, not distinct people or occupation spells.

| Fixed anchor state | N |
|---|---:|
| Current core detected | 100 |
| Current, all reported noncore | 4,605 |
| No current recorded roster job | 832 |
| Unknown | 742 |
| Total | 6,279 |

Thus there are 5,537 classifiable records, including 5,437 report-channel negatives. Unknowns: 513 empty rosters and 229 nonempty unresolved rosters. 70 main-record conflicts, 3 orphan-slot cases, 1 duplicate-UID case and 192 records with unknown active occupations are diagnostic counts that can overlap. A total of 18 anchor records have unlisted active occupational codes; they are not forced to noncore. Valid main current status, parental education, and baseline resources are reported only as availability diagnostics; measurement precedence is not presumed from a same-wave label.

| Fixed household split | People | Households | Core positives | Positive households | Unknown |
|---|---:|---:|---:|---:|---:|
| Overall | 6,279 | 4,862 | 100 | 98 | 742 |
| Development | 4,713 | 3,647 | 80 | 78 | 558 |
| Holdout | 1,566 | 1,215 | **20** | 20 | 184 |

The split uses lexical baseline SIDCODE household order and R 4.5.3 Mersenne-Twister/Inversion/Rejection with seed 20261229, sampling floor(25%) of anchor-observed households, including unknown labels. No shared household between splits. SIDCODE is a baseline clustering identifier, not a biological-family guarantee or sampling PSU. Development classifiable N=4,155; holdout classifiable N=1,382. Concentration proxy E²/sum(household-event-count²) = 96.15 overall, 76.19 development, 20 holdout; not survey effective sample size. The 100/25 planning guard is not a statistical theorem, but is binding here: overall exactly meets 100, holdout fails 25. **Do not fit, reroll the seed, broaden roles, substitute a secondary outcome, or treat this as a cognitive null.** No score association, regression, calibration, threshold, or weighted population result was estimated.

The 100 classified positives give 1.59% of anchors, or 1.81% of classifiable anchors; conditional on classified labels accurate, extreme unresolved-label assignments give 1.59%–13.41% within the recorded channel. These are descriptive unweighted label bounds within the anchored sample, not population prevalence, bounds on lifetime true IT entry, or bounds accounting for the 780 missing anchors or unreported work.

### 4. Supplementary repeated-detection coverage: not an escape hatch

Distinct dated current-core reports at any actual age 18–24: 200 people; through age 25: 223 of 7,059 eligible (219 baseline households); any historical roster core report during the window: 273. Among the 6,279 anchored people, 213 have a current-core detection at some age 18–25 (168 development, 45 holdout). This alternative numerator does not validate the frozen snapshot endpoint. Of 7,059 eligible, only 2,105 have at least one classifiable actual interview at every age 18–25; 96 of those have current-core detection and 2,009 have no detection. The other 4,827 eligible people with no detection lack complete eight-age classifiable surveillance. Even the complete-eight group is not continuous occupational surveillance. No true first-entry timing, lifetime nonentry, persistence, or causal benefit of trying is identified. Main-job snapshot detected 89 people (4,618 documented noncore, 832 no-current, 740 unknown); the primary any-current-job numerator remains 100.

### 5. Synthetic precision (not empirical power)

Sixteen scenarios, 800 synthetic replicates each. Actual development classifiable household size histogram only; fake normally distributed predictors and Bernoulli outcomes calibrated to mean 80 events. Hypothetical predictor odds ratios 1, 1.15, 1.30 and 1.50 per standardized predictor unit; residual predictor variance 1 or .5; household random-intercept SD 0 or .75, with synthetic within-household predictor correlation 0 or .5, respectively. Approximate cluster-score test with normal reference; no score values used, no structural observation/censoring model.

| Hypothetical OR | Ideal complete, variance 1 | Family SD .75, variance .5 |
|---|---:|---:|
| 1.00 | 4.88% | 6.88% |
| 1.15 | 22.75% | 14.13% |
| 1.30 | 62.13% | 33.88% |
| 1.50 | 95.75% | 70.25% |

These synthetic rejection frequencies are not probability H1 is true or certified real-data power. Monte Carlo SEs in synthetic-precision.tsv; some null rejection above nominal 5% reveals approximation limitations. Missing labels, selection, and survey design could further reduce or change precision. The holdout guard fails irrespective of simulations.

### 6. Consequences for Paper V and next milestone

D01 direct backward-digit-span data (V-M02) and D02 broad aptitude (this milestone) both fail their locked primary inference gate. H1/H2/H3 remain unestablished. Separate adult direct-working-memory data with approved access, e.g. HILDA, can be assessed if obtained. No pooled effect, population threshold or recommendation to exclude a person from a profession follows. Any future D02 survey-weighted model would require an appropriate longitudinal design and admitted weights/PSU/strata.

Prioritize D03/D04/D05/H4 (early-task evidence for later learning) and H5 (decision under uncertainty). Public candidates include Graafsma et al.'s cognition-of-coding study with 282 students and an OSF repository, and longitudinal programming logs from CodeWorkout/ProgSnap2 and CSEDM. They offer different measurements: student cognitive tests need not be direct WM, and repeated programming attempts do not automatically include cognitive tests or prospective labor outcomes. Prat et al. 2020 includes working-memory-related measures and small Python-learning sample; raw data admission remains unresolved. Neither candidate dataset was downloaded or fitted here. Audit access, unit, trial timing, target leakage, attrition, and validation before fitting. A mathematical option-value policy can compare cheap exploration vs immediate commitment vs redirection under stated costs and uncertain learning returns; observational career sorting cannot establish the causal utility of attempting programming.

### 7. Source records, execution and limitations

- Official NLS access and source file: https://www.nlsinfo.org/content/access-data-investigator/accessing-data-cohorts ; https://nlsinfo.org/cohort-data/nlsy97_all_1997-2023.zip
- ASVAB overview and codebook supplement: https://www.nlsinfo.org/content/cohorts/nlsy97/other-documentation/codebook-supplement/appendix-10-cat-asvab-scores
- NLSY97 instrument rosters and employers: https://nlsinfo.org/content/cohorts/nlsy97/other-documentation/codebook-supplement/appendix-8-instrument-rosters ; https://nlsinfo.org/content/cohorts/nlsy97/topical-guide/employment/employers-jobs
- Occupation and employment reporting: https://nlsinfo.org/content/cohorts/nlsy97/topical-guide/employment/occupation ; https://nlsinfo.org/content/cohorts/nlsy97/topical-guide/employment/introduction
- BLS exact Census 2002 occupational codes: https://www.bls.gov/tus/iocodes/census02iocodes.pdf ; NLS weighting docs https://nlsinfo.org/content/weights/custom-weighting-program-documentation
- Candidate cognition-of-coding OSF repository (access/contents not yet qualified): https://osf.io/8nax4/?view_only=eb0341df544b435792e436451929e2cd

20 synthetic rule tests passed. Python source extraction, codebook reconciliation, roster audit and primary-support counts executed on the supplied data. Independent R reconstruction from raw selected references reproduced exact person cohort membership, all 50,107 person-wave states, anchor, main and repeated-detection states, and household split/support; this does not independently establish complete underlying occupational history. Synthetic precision and supplementary label bounds executed. The pre-count contract and immutable predecessor digests are retained. The public bundle includes code, metadata and aggregate counts only; no respondent rows, IDs, score values, small round-by-round positive cells, or score-outcome relationships. Private intermediate files were kept in a restricted working directory. No repository write/commit/push performed by preparation.
