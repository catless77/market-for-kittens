# The Market for Kittens V — V-M04
## Prospective programming-learning feasibility: CodeBench temporal holdout
2026-12-30 · Working research note, no score–outcome association estimated

**Disposition: V-M04_CODEBENCH_SOURCE_AND_BLIND_TEMPORAL_FEASIBILITY_QUALIFIED; H4_PREDICTIVE_INFERENCE_NOT_ADMITTED.** The source supports auditable early-programming features and later independent exam labels, but the frozen holdout outcome-resolution guard fails (three distinct exam grades vs five required). This is a feasibility decision under our chosen protocol, not a null result about whether programming trials are informative. A three-level ordinal or bounded outcome can be modeled in principle; doing so here would change the pre-data admission decision. No outcome association was fitted.

### 1. Source custody

The user provided the two official UFAM CodeBench release 1.81 semester archives published 2024-10-24. Gzip streams were read through the trailer (integrity/CRC) during the primary audit. Relevant files were streamed in memory without expanding the archives to disk. Exact safe paths and duplicate logical regular-file checks, source schedule type/clock/assessment membership checks, and recorded-ID checks executed. Neither archive nor private respondent/assessment attempt rows are redistributed.

| Semester | Role | Compressed bytes | SHA-256 |
|---|---|---:|---|
| 2018-1 | Development | 270,473,928 | 6141ecad9e93b58c981a0e47397811aae946f00b0b3dd9d2173d861280506790 |
| 2019-1 | Temporal holdout | 258,414,153 | 380ddb6c6efde0c329eed1ac6b2867fddee4a148883ce8e096673a2f4608ab2e |

Publisher reports 465 and 489 students in nine classes each. The actual archive contains exactly these numbers of distinct recorded student IDs, but 486 and 507 enrollment folders. The publisher's paper documents homework and supervised exams on the same platform, question-block randomization, separately logged tests/submissions and assessment-specific grades. The general final grade combines coursework and exams, so it was deliberately NOT used. No evidence that it is possible to predict occupational entry or direct working-memory capacity from these data.

### 2. Frozen protocol and blind source corrections

Pre-acquisition contract SHA-256 78d70454ef2eb8d4518ebcb5a264fbb00e0728dfa5cdb83079ec4eddeab51f42; unchanged. The earliest scheduled Python homework release defines the class landmark 14 days later (exclusive feature cutoff). Select the first scheduled exam beginning 7–56 days after the landmark, without substituting a later or easier exam. Features: at least three distinct linked homework assessment/exercise pairs with known unambiguous scores. Only actual submissions on or after release and before the landmark, within each assessment's own interval, count. Scores at tied timestamps must agree; missing/invalid scores invalidate the task rather than turn into zeros. No exam/test runs, future records, final grades, personal fields or unrecorded activity enter early features.

Fixed comparison: M0 development-mean intercept; M1 effort (log task count, log distinct task/timestamp counts, log active days); M2 adds mean first score, fraction initially perfect, mean improvement (best-minus-first). Training-only scaling, unpenalized intercept, ridge 0.1, clipping to [0,1], fixed later holdout, paired MSE improvement over M1 and M0. The independent exam score is divided by 10. Adequate outcome requires linked in-window exam submission plus coherent nonblank grade. No feature/outcome associations or prediction metrics calculated on actual subjects.

The first blind scan demonstrated why source qualification matters: the official current archive grade header is 'grade (0-10)', not the older website-example header 'final score  (0-10)'. The catalog count is distinct IDs rather than enrollment records. Two irrelevant 2018 assessment rosters had missing exercise lines/IDs despite known schedules. Some logged exercise IDs are absent from assessment membership. The versioned source-format amendment (SHA-256 328289da4f15e0971839d687c287ce23aa66713a4ac888d481053e9df5545b2d) resolves these correspondence issues without changing age/time window, target selection, model, holdout or guards. The source paper independently confirms the actual grade header. The roster of every selected early homework and target exam must be complete; irrelevant invalid memberships are not inferred. Grade counts must match declared question blocks. Unlinked early tasks cannot enter predictors; unlinked in-window target submissions make that target unresolved even if another valid linked submission exists. Initial and amended aggregate audit receipts are retained; no blind failure was overwritten.

### 3. Executed empirical support and cohort flow

The 2018-1 and 2019-1 archives contain 204 and 212 assessment metadata files and 154,549 and 124,793 logical members respectively. All nine classes in each semester support an unambiguous selected exam. No class has an earlier scheduled exam before the landmark. The selected exam starts 7–23 whole days after the landmark in development and 7–21 in holdout.

| Cohort flow | Development | Holdout |
|---|---:|---:|
| Enrollment folders | 486 | 507 |
| Distinct recorded IDs (publisher totals reproduced) | 465 | 489 |
| Multi-class IDs | 14 | 8 |
| Shared recorded IDs across semesters (same intersection) | 53 | 53 |
| Enrollment records excluded (multi-class; holdout also overlap) | 35 | 77 |
| Remaining with fixed target | 451 | 430 |
| At least one linked early submission | 336 | 363 |
| Fewer than three valid early task pairs | 128 | 84 |
| Qualified early task window | **323** | **346** |
| No linked target submission observed (apart from separate unlinked category) | 88 | 207 |
| Target with unlinked in-window submission, unresolved | 0 | 11 |
| Linked target submission, coherent grade | **235** | **128** |
| Linked target submission, grade unresolved | 0 | 0 |
| Complete cases | **235** | **128** |

The 53 shared raw IDs are conservatively excluded from the holdout; no recorded ID is shared by the final model-ready sets. The source does not establish an independently validated natural-person linkage across semester anonymization; absence of shared IDs is not proof of no shared people. Within-semester multi-class ambiguity excluded before feature construction.

Early-qualified complete-case fraction: 235/323 = 72.76% versus 128/346 = 36.99%. Among target-supported enrollment records after ID exclusions the fractions are 52.11% and 29.77%. These are unweighted observation-channel fractions, not course completion or attrition rates. In particular, a missing linked exam attempt is not evidence that a student failed; late submission, coverage or nonparticipation cannot be separated from these data. Variations in exam scheduling, topic, cohort or observation could influence transportability. The 2019 complete cases are especially selected. In time-linked early tasks, 887 development and 1,258 holdout tasks have missing or conflicting scoring records; they are not replaced with zeros. Relevant unlinked execution files number 16 and 43; the latter includes 20 unlinked exam files with in-window submissions. None is used to establish a valid target or early task.

### 4. Outcome resolution is the decisive guard failure

| Guard | Requirement | Development | Holdout |
|---|---|---:|---:|
| Model-ready participants | >=100 / >=75 | 235 (PASS) | 128 (PASS) |
| Target-supported complete-case classes | >=5 each | 9 (PASS) | 9 (PASS) |
| Largest class fraction | <=50% | 40/235 = 17.02% (PASS) | 34/128 = 26.56% (PASS) |
| Distinct observed target scores | >=5 each | 5 (PASS) | **3 (FAIL)** |
| Known cross-semester recorded-ID overlap | 0 | 0 (PASS) | 0 (PASS) |

Exam resolution diagnostic, computed only from assessment metadata: five development classes selected two-question-block exams, four selected three-block exams. All nine holdout classes selected two-block exams. An exam block is a question candidate group (not every alternate problem in that block). Only three distinct scores occur in the admitted holdout labels. This confirms restricted target resolution in this particular design; it does not demonstrate that all possible two-block exams have only three possible scores, since scoring may include partial credit. Missingness is another serious limitation.

The five-level threshold is our prespecified planning guard, not a mathematical theorem or a universal requirement for predictive modeling. We did not fit a binary/ordinal outcome, alter the threshold, aggregate more exams or switch semesters after inspecting the support. No empirical model comparison, calibration, estimate, confidence interval for predictive improvement, H4 rejection or acceptance, or career recommendation is licensed. The pre-acquisition ridge code is retained and qualified on synthetic data only. The actual complete-case private table is saved for independent correspondence, not analysis.

### 5. Independent qualification

Independent Python replay uses raw tar members, separate metadata parser, separate event delimiter reconstruction and feature calculation, and its own fixed class landmark/target selection. It reproduces exact recorded person keys, class, number of early tasks, six numeric features and target grade for all 363 complete rows, with tolerance <=1e-12; 19 and 20 aggregate count fields reconciled. It separately verifies archive SHA-256, all numeric support guards, and zero recorded-ID overlap; no score–feature association was computed. The primary gzip audit checks whole compressed streams, while the independent parser compares raw relevant file correspondence, not complete underlying real-world learner histories.

24 synthetic parser/time/grade/state checks and 6 synthetic archive-level checks passed, including explicit grade-header change, incomplete roster, unlinked examination contamination and grade block count mismatch. R synthetic model checks confirm planted predictive signal, prediction bounds, invariance to holdout row/label changes, overlap refusal and handling constant predictors. No fitted empirical outputs or participant data were included in the repository payload.

### 6. Interpretation and next steps

The three applied cohorts (D01 direct backward span, D02 broad aptitude, D05 programming trial) now have explicit, reproducible barriers to the locked primary models. H4 remains answerable in principle; D05 demonstrates an actual chronologically separable early-to-later linkage, not that early programming predicts success. A fresh, preregistered M05 can examine a richer endpoint before observing its labels: e.g., a fixed aggregate of the first two or three distinct subsequent exams in an entirely unused temporal development/holdout pair, with explicit missingness rules and score support; or a separate CodeWorkout dataset with timestamped exercises and a continuous final exam score. New cohorts must be chosen by source metadata, not to rescue this holdout. Do not mix this holdout with development cases or treat it as confirmatory for a reformulated endpoint. The 2018/2019 data can motivate design but should not be re-used as an untouched validation set for an amended endpoint.

In parallel, prioritize the H5 finite-horizon option-value decision model. It can derive regimes where a low-cost self-test is rational versus immediate commitment or redirection under stated uncertainties, explicitly without pretending an empirical WM-to-career success probability exists. This directly addresses the central question while keeping empirical validation conditional. Cognitive measurements from Graafsma/Prat remain separate potential evidence, not joined to CodeBench. No IQ cutoff or judgement of a person's eligibility follows.

### 7. Primary source references

- CodeBench official 1.81 release, catalog, schema, examples: https://codebench.icomp.ufam.edu.br/dataset/
- Development and holdout downloads: https://codebench.icomp.ufam.edu.br/dataset/files/cb_dataset_2018_1_v1.81.tar.gz ; https://codebench.icomp.ufam.edu.br/dataset/files/cb_dataset_2019_1_v1.81.tar.gz
- Coelho et al., RBIE (2023), dataset schema, homework versus supervised exam, execution and grade examples: https://journals-sol.sbc.org.br/index.php/rbie/article/download/3334/2478/17513
- Cross-context generalization study, early assignment data and final grade (not equivalent to this target): https://acris.aalto.fi/ws/portalfiles/portal/131068758/G_is_for_Generalisation_-_Predicting_Student_Success_from_Keystrokes.pdf
- Source catalog (anonymized logs): https://splice.cs.vt.edu/datasetcatalog/item/31
- CodeWorkout final exam candidate (separate account access needed): https://pslcdatashop.web.cmu.edu/Files?datasetId=3458 ; https://educationaldatamining.org/EDM2023/proceedings/2023.EDM-long-papers.7/index.html

Repository entry HEAD 4c2a47eed5d557f2df426b09f20d01dfd20ac374, Paper V predecessors unchanged; no repo write, staging, commit or push done by preparation.
