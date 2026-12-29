# The Market for Kittens V — V-M00
## Cognitive Heterogeneity, Career Choice and Optimal Entry into the IT Labour Market

**Protocol v0.1 · 2026-12-29 · Data-source reconnaissance; no empirical results**

Public question: **Should I even try to get into IT?**

### 0. Disposition

PROCEED TO V-M01 DATA ADMISSION, with conditions. The public NLSY79 Child and Young Adult (NLSCYA) documentation establishes a prospective linkage between childhood digit-span measures and subsequent education, occupation, job histories and wages. That is a strong basis for an observational study of cognitive heterogeneity and IT entry. It does not establish that the specific eligible analytic cohort contains enough IT entrants, that childhood span is equivalent to current adult working memory, or that the causal benefit of trying IT is identifiable. No microdata have been processed. The direct full-cohort archive URL was identified, but a local HEAD request failed at DNS resolution in the current execution environment. The empirical gate remains open until the actual data are admitted and a blind coverage/event audit passes.

This is an independent Paper V track; it does not change Paper IV, any predecessor, or any repository branch. The central claim must not depend on Paper IV finishing.

## 1. Research object and boundaries

Study the decision of a prospective entrant, under uncertainty about their own cognitive resources, learning efficiency, preferences, opportunities and employment prospects. We distinguish:

1. Learning introductory technical material.
2. Obtaining observed paid employment in an IT occupation.
3. Maintaining employment and realizing acceptable career outcomes.
4. Choosing whether to spend further time and resources on exploration or training relative to realistic alternatives.

These are different outcomes. Non-entry is not necessarily failure; a person may choose a preferred occupation, have no interest in IT, lack access or face discrimination. IT work is heterogeneous. The primary outcome is technical computing occupation (not employment at a company in the IT industry) using a frozen code-frame crosswalk. The primary broad definition will include programming/software, computer systems analysis, computer support, database/network/system administration, and clearly identifiable information-security occupations where their frames permit; mixed or ambiguous codes are flagged or excluded in the narrow definition. Pure mathematics/statistics, computer hardware engineering, managerial jobs and IT-adjacent roles are separate sensitivity categories rather than silently included. Data cannot identify modern SRE, platform engineering, DevOps or every cloud/security specialty reliably in historical code frames. Do not equate computer-and-mathematical occupation as a whole with software engineering.

Primary study population: eligible NLSCYA children with a pre-employment digit-span baseline and subsequent Young Adult observation in an admissible age/calendar risk window. The linked cohort is children of US women sampled in 1979, not all contemporary adult entrants. The primary start at age 18 is operational, not a normative age of entry; exclude or separately report observed pre-18 IT jobs. For comparability, start with birth cohorts age 18 on/after 2004 (post-introduction of the four-digit occupation frame); later waves' exact frames must be verified. First documented IT employment is not necessarily first lifetime IT employment. Primary prediction horizon age 25 if supported, age 30 secondary, and adult switching from established non-IT employment exploratory. Account for age, calendar period, censored follow-up and gaps. Do not restrict the analysis to observed IT aspirants unless their aspirations are measured and predate the outcome. A documented field-of-study or relevant credential is an exploration proxy, not exhaustive evidence of attempting entry.

The motivating question concerns working memory, not IQ. Backward digit span is one verbal working-memory indicator; forward digit span is an auditory short-term-memory comparator. Neither is the complete cognitive architecture, nor an immutable scalar or validated IT admission screen. Childhood measures are proxies for early measured ability (not measurements of adult state). Repeated measurements, available age/month metadata and nonresponse are important. Cognitive load, learned abstractions, motivation, practice and environmental constraints can matter independently. Treat personal IQ certificates and substitute aptitude scores as outside the evidence base.

### 1.1 Relationship to established research and prospective contribution

Multidimensional occupational mismatch and Bayesian learning about ability already have a substantial literature (e.g. Guvenen et al., 2020); task-based comparative advantage is likewise established (Autor and Handel, 2013). Programming aptitude and novice acquisition have also been studied directly (Prat et al., 2020; Graafsma et al., 2023). We do not claim novelty for a Roy-style occupational choice model, correlation between cognition and learning, or the Bellman/EVSI identity. Our prospective contribution is the combination of (a) a prospective direct backward-span measure rather than a generic IQ proxy, (b) explicitly IT-specific occupational entry, durable employment and competing occupations, (c) leak-free validation of practical learning signals in separate educational data, and (d) a transparent bounded exploration/redirect decision exercise that does not confuse predictions, counterfactuals and personal utility. A narrower novelty review at M02 must establish whether the prospective NLSCYA IT-specific analysis has already been done. If it has, seek a clearly stated replication/extension rather than claiming an original finding.

## 2. Research questions, hypotheses and estimands

| ID | Question and predeclared hypothesis | Estimand / evidence | Status at M00 |
|---|---|---|---|
| RQ1 / H1 | Does earlier backward span add predictive information about later technical IT employment? H1: higher age-adjusted backward span is associated with greater probability of observed IT entry. | Primary: standardized cumulative probability by age 25; discrete-time entry hazard, risk difference comparing one within-sample SD higher baseline score. Report CIs and calibration. | Prospective observational test possible, conditional on events and linkage. No causal effect of WM. |
| RQ2 / H2 | Is the cognitive association specific and incrementally useful, rather than a proxy for general attainment? H2: adding backward span to a frozen model containing baseline background, forward span and age-appropriate mathematics/reading achievement improves held-out prediction. | Paired held-out log-loss difference; Brier score, calibration and precision-recall secondary. Compare associations and prediction for technical IT vs other professional occupations; do not condition on future qualifications in primary analysis. | Testable if enough support; comparative occupation models secondary. Null or poor performance is a result. |
| RQ3 / H3 | Does cognition relate to durable IT employment and earnings rather than merely obtaining a job? H3: higher pre-entry span is associated with higher observed persistence among entrants, with direction/size of wage association reported separately. | Among observed entrants with adequate follow-up: IT occupancy at next eligible interview, employment spell duration where job history supports it, real earnings and hourly pay; report selection and attrition. | Secondary observational analysis; sparse event risk and selection are substantial. Persistence is not continuous employment unless observed. |
| RQ4 / H4 | Does early programming performance reveal later learning potential? H4: a fixed early task window's attempt accuracy, error/hint dependence and progress improve held-out later-task or exam prediction over an intercept/prior-background baseline. | Participant-level prediction on untouched later outcomes; temporal/semester validation, no leakage. Cognitive-task association separately in a cognitive programming study. | Public programming process datasets support within-course tests; they are not career-tracking datasets. Direct comparison with WM/IQ on the same person requires joint data; no claim of superiority on separate samples. |
| RQ5 / H5 | When is trying, continuing or redirecting rational under imperfect self-knowledge? H5: under some admissible parameter ranges, cheap informative exploration improves expected utility relative to immediate unrestricted commitment or immediate exit; under others its cost dominates. | Finite-horizon dynamic decision model, sensitivity/partial identification, expected loss/regret against comparators, policy maps and boundary tests. | Constructed decision experiment conditional on parameters. The individual causal value of attempting IT is not point-identified from the observational datasets. |
| RQ6 (future) | Does AI-assisted learning reduce skill barriers, or improve assisted output without durable comprehension? | Randomized assistance regime with baseline direct WM measures and delayed unassisted novel tasks, plus assisted performance and longer follow-up. | Not a core V claim: no verified existing joint data with WM, randomized AI access, and entry outcomes. Requires new data or an appropriate independently verified dataset. |

H1 is the single confirmatory direction. H2 is a predeclared incremental predictive comparison. Other hypotheses are secondary/exploratory; no claims of statistical significance from a multiplicity of alternative role, age, predictor or specification choices. Test two-sided uncertainty intervals even for directional hypotheses. A negative, weak, or non-transportable association is an acceptable substantive result. Do not choose an IQ cut-off, threshold score or career eligibility rule. Discrimination and differential opportunities may affect all observed associations.

## 3. Mathematical model

### 3.1 Measurement and prediction

For individual i, let latent resources theta_i = (W_i, R_i, S_i, A_i, ...), where W is working-memory processing capacity, R abstract reasoning, S processing speed, A attention/self-regulation, and other factors may include domain-specific aptitude. The data do not separately identify all components; use observed measures directly in primary estimation rather than fit an unidentified latent-factor model.

At age m, write test measurements abstractly as

\[
X^{B}_{im}=f_B(W_i,\theta_{-W,i},m,\text{conditions})+\epsilon^B_{im},\qquad
X^{F}_{im}=f_F(\theta_i,m,\text{conditions})+\epsilon^F_{im}.
\]

B = backward digits, F = forward digits. They are distinct but correlated noisy indicators, with possible test-age, language, cohort and administration effects. The main observed score uses an age-adjusted raw backward score (norms supplied for total span only); predefine age 10–11 earliest eligible valid assessment, or a wider 7–11 window only as a transparent prespecified fallback if the age-window support is inadequate. No invalid negative codes become scores. Freeze age/month standardization using training data alone and retain raw units as a sensitivity. Use repeated scores for reliability and measurement-error sensitivity, not to pick each participant's best score. Include age-normalized forward score and earlier/simultaneous PIAT math/reading as comparators. Do not relabel PIAT as IQ or ASVAB as working memory.

Let T_i be age/date at first observed qualifying IT job; D_it indicates first observed event during an interval conditional on being at risk, with earlier non-IT work not treated as absorbing. The principal discrete-time model on eligible observed intervals is

\[
\operatorname{logit}h_{it}=\alpha(\text{age}_{it})+\lambda(\text{calendar}_{it})+\gamma^\top X_i+\beta_B Z_i^B+\beta_F Z_i^F+\eta^\top P_i.
\]

X contains pre-baseline background (demographic/household opportunities for adjustment and subgroup auditing); P contains pre-specified contemporaneous/earlier achievement. No causal interpretation of beta_B. Age/calendar/cohort are not separately identifiable without restrictions; avoid saturated age-period-cohort estimates. Estimate the first-entry cumulative probability over an admissible horizon from survival (1 - product of 1-h) with censoring, exposure and survey design handled explicitly. If a valid outcome date is only interval-observed, use discrete observation intervals rather than invent precise dates; model length/exposure or use fixed wave-based intervals. Lost follow-up is not a non-entry event. Verify observation and job roster conventions, including gaps and job flags. Death, non-employment and incomplete reporting must be distinguished where possible. Predeclare how to handle left-censored and uncertain histories.

Models frozen before held-out evaluation:

- M_base: age/period structure + baseline background.
- M_ach: M_base + forward digit span + prior achievement.
- M_wm: M_ach + backward digit span.
- M_flex (secondary): shrinkage/nonlinear score response, only if event support permits.

H2 primary predictive estimand: Delta = LogLoss(M_ach) - LogLoss(M_wm) on held-out families, with time/age-window survival labels and censoring treatment consistent between models. Delta > 0 indicates incremental predictive information; not causal. Also report discrimination/calibration accounting for rare outcomes; a high accuracy from classifying everyone as non-entry is not evidence. Compare simple baseline incidence and negative-score-shuffled checks. Family-level split, never child-level leakage across siblings or same-person repeated records. Consider out-of-cohort temporal validation; no post-outcome features. Cluster uncertainty at mother/family, apply appropriate design/longitudinal weights for population estimands, and report unweighted estimates and missingness/attrition sensitivity. Do not use a wave weight as if it were automatically a valid multiwave weight; document target population and construction. Primary unweighted/generalization-limited prediction and survey-weighted population description can differ. Predictive fairness/calibration across adequate strata, without using protected traits for exclusion, and report insufficient subgroup support honestly.

Persistence: model transitions between study/out-of-work, non-IT employment and IT employment. Among entrants with observed follow-up define next-interview IT occupancy; separate spell duration and return after exit where observable. Estimate descriptive standardized earnings/pay differences using comparable calendar dollars, hours and observed occupation; do not interpret as counterfactual wage gains from choosing IT. Post-entry wages are selected and may be censored/top-coded. Negative/zero wages, employment absence and missingness are different states. Productive performance and actual individual utility are not observed in NLSCYA.

### 3.2 Learning and exploration

Let k_t denote acquired technical knowledge, a_t an action (explore, train, apply, redirect), r_t the intended role, and u_t resources/support including mentor or tool availability. One candidate transition family is

\[
k_{t+1}=k_t+g(k_t,\theta_i,r_t,a_t,u_t)+\xi_t,\quad
Y_t\sim p(y\mid k_t,\theta_i,r_t,a_t,u_t).
\]

Y includes timed practical performance, correctness, help use, delayed transfer or other chosen learning signals. Parametric g (e.g. saturating learning) is provisional, not justified by NLS job data; repeated tasks and difficulty control are needed. Fit simple progression models in the programming dataset, then compare robustness. Task sequence is nonrandom; no causal claim about practice/hint usage from endogenous observational logs. Keep people separate across datasets; no synthetic individual-level join or assumed correlation between cohort and coding datasets.

Entry probability depends on actual knowledge, search effort, resources, employer screening and market state. For the decision exercise use a reduced form p(entry | k, theta, search, market), with observable aggregate constraints and explicit uncertainty over unobserved bridges. Observational NLS hazard is a descriptive reduced form, not the structural response to forcing training. Models of wages conditional on occupation do not identify counterfactual pay for an individual switching roles.

### 3.3 Finite-horizon decision / optimal stopping

At decision period t, state s_t=(b_t,k_t,r_t,e_t,m_t,B_t), where b_t is the decision maker's belief over aptitude/learning/market factors, e employment/education state, m market condition, B remaining time/resources. The belief updates after signals using Bayes' rule if a likelihood is specified. Actions:

- E: low-cost bounded exploration / practical task;
- L: continue structured learning (possibly mentorship);
- J: seek a qualifying job;
- S: pursue an alternative IT role or training route;
- A: redirect to another occupation or maintain existing work.

All actions can have time, cash, effort, enjoyment, uncertainty and opportunity costs. For an explicitly chosen utility and discount beta in (0,1],

\[
V_t(s)=\max_{a\in\mathcal A(s)}\{u_t(s,a)-c_t(s,a)+\beta\,\mathbb E[V_{t+1}(s')\mid s,a]\},\quad V_T(s)=U_T(s).
\]

The alternative career has its own attainable trajectory and value, not zero by convention. Utility expectations include employment risk, non-monetary preferences and alternative returns; provide sensitivity to time horizon, discounting, training and income loss, constraints and preferences. Compare policies under a common budget: immediate redirect; commit without information; bounded explore then re-evaluate; sequential exploration/learning; role switch. Value of sample information before cost, in the one-shot version, is

\[
EVSI=\mathbb E_Y\max_a \mathbb E[U(a,\theta)\mid Y]-\max_a \mathbb E[U(a,\theta)].
\]

Costly exploration is preferable to immediate decision only if its net value (including delay/alternative opportunity costs) is positive relative to the relevant competing policies. Free optional information having nonnegative expected value under standard correctly specified assumptions is a mathematical result, not an empirical discovery. We are interested in *costly imperfect* information and uncertainty about the parameters. Evaluate policy regions over parameter sets: robust try, robust redirect, unstable/insufficient evidence. A robust redirect region is a model-based preference- and constraint-dependent statement, not an aptitude ban. No personalized career policy from a score alone. A calibrated forecast can inform the analysis, but observed outcomes under self-selected actions cannot identify the expected outcome under an unchosen action.

## 4. Data-source admission register

Documentation verified on 2026-12-29; microdata acquisition, record counts, schemas, licenses/terms and event counts must be verified at V-M01. Exact URLs below identify sources; they are not claims of locally acquired bytes.

| Source | Availability / documented measurements | Admissible uses and limitations |
|---|---|---|
| D01 **NLSY79 Child and Young Adult (NLSCYA, US)** | Public-use NLS Investigator extract or full cohort archive; documentation covers 1986–2020. Childhood `DIGITByyyy`, `DIGITFyyyy`, `DIGITyyyy`, `DIGITZyyyy` in 1986–2014; after 1996 ages 7–11. Raw forward/backward subscores each 0–14; norms for total score only. Young Adult job occupation (Census codeframes), job-history IDs/dates (1994–2020), wages, earnings, education and training. Child/mother IDs and weights. 11,551 known children born to NLSY79 mothers, 8,673 ever Young Adult interviewed as of 2020 documentation; neither is the analytic sample. | Primary RQ1–3. Link within cohort by CPUBID/CASEID and family/mother ID. Work history/retention, wages and first recorded IT job. Specific young-adult skill/learning attempts, preferences, rejection and productivity not observed exhaustively. Confirm occupation codes and follow-up. Historical, US cohort, not 2026 labour market. |
| D02 **NLSY97 (US)** | Public-use NLS Investigator or cohort download. CAT-ASVAB 1997: 7,093 have the four-subtest math/verbal summary percentile; questions on prior computer use, occupational and employment histories. | External/general aptitude check; not direct WM, not a replication of the backward-span coefficient. No cross-person joins with D01. |
| D03 **Graafsma et al. (2023), Cognition of Coding**, n=282 | Paper declares openly available data in OSF project 8nax4; first-hand data-file listing could not be opened in current web tool. Logical reasoning, pattern recognition, algebra, grammar learning and vocabulary learning, course-related and generalized programming performance; exact variables and attrition need inspection. | Cognitive dimensions versus learning outcomes, conditional on actual OSF record acquisition. Not a direct WM/occupation cohort; class-selected sample. |
| D04 **Prat et al. (2020)**, n=36 analyzed | Open paper and supplementary materials; availability statement says data in article/supplement/GitHub, remaining data upon request. Ten 45-minute Python sessions; fluid reasoning, WM, inhibition, language, numeracy, subsequent rate, accuracy and declarative knowledge. Participant-level data not yet verified. | Mechanistic precedent and potential sensitivity analysis if participant-level data obtained. Small selected sample; not career evidence or stable prevalence/calibration. |
| D05 **CSEDM / ProgSnap2 (CS education)** | CSEDM 2019: 89 students, 38 problems, seven weeks, attempts, timestamps, correctness and hint events, catalog describes access through DataShop signup. CodeWorkout S19/F19 and other datasets publicly catalogued; inspect actual later outcome labels and access. | RQ4 progression/early signal prediction using clean person/time split. No direct WM or subsequent IT jobs; missing attempts are not automatic failure labels. No claim of causal hint efficacy. |
| D06 **HILDA (Australia)** | 2012, 2016, 2024 waves have backward digit span; earlier waves also reading/processing-speed tests (mode-dependent); longitudinal labour-market and income data. Release 25 documented. General Release access for overseas applicants subject to current DSS guidelines; EU/UK/Canada/NZ applications with Australian-based collaborator; restricted release unavailable outside Australia. | Ideal adult WM replication if approval/collaborator and IT detail are confirmed. Optional, not a critical path dependency. No data requested or approval assumed. |
| D07 **OECD PIAAC Cycle 2 (2023)** | Public-use files, codebooks, surveys, literacy/numeracy/adaptive problem solving across 31 participating countries; occupational detail varies with file/disclosure. | Auxiliary adult task/proficiency and employment cross-section; not WM or prospective entry, no causal claim. Optional. |

### Primary data acquisition and variable contract (M01)

Official full cohort download: `https://nlsinfo.org/cohort-data/nlscya_all_1979-2020.zip` (listed by NLS at the documented cohort downloads page). Prefer a custom extract via NLS Investigator `https://www.nlsinfo.org/investigator/` if full archive size is unsuitable. NLS states standard downloads include `.dat`, `.cdb`, `.csv`, import `.R`/`.sas` and tagset. Do not assume format, archive size or hash until bytes acquired. Request:

- `CPUBID` (`C00001.00`), `MPUBID` (`C00002.00`), YA `CASEID` (`Y00001.00`), date/age at measurement and interviews, cohort/birth year and interview status.
- All available `DIGITB{year}`, `DIGITF{year}`, `DIGIT{year}`, `DIGITZ{year}`; ascertain exact reference IDs from codebook; retain valid-skip flags.
- PIAT math, reading recognition/comprehension; PPVT where comparable; pre-exposure family background, access/educational variables, demographic audit variables; test language/mode if documented.
- YA job-history roster unique IDs, current flags, start/end dates, each linked occupation classification per frame, job/primary employment/hours/wage records, total labour earnings, nonemployment and interview dates. Preserve job change and duplicate job identity. Job roster `JOB-HISTORY_UID.##`, `JOB-HISTORY_CURRFLAG.##`, start/stop-date fields (exact names/frame and eligibility in each round are subject to variable dictionary).
- `HGCyyyy`, `HSTDEGREEyyyy`, `SCHOOLyy`, education/field of study and credentials when actually collected/mapped. Field of study is optional pending coverage; no assumption of observed attempts.
- `CSAMWT*`, `YA*WEIGHT*`, `SAMPWT79` and appropriate sampling/design fields; investigate custom longitudinal weights.

Store raw public microdata in a local private ignored data area, only share metadata and permitted aggregated outputs, never respondent IDs, raw personal-level data or personally identifiable details in a public repo or artifact. Preserve source, date, archive hash, codebook and release; obey data-provider terms. A separate public code/extract-tag manifest can enable lawful replication. Use the existing R workflow; no dependency on IV model code. M01 must not fit cognitive-outcome coefficients before fixing data exclusions, occupation map, risk sets, endpoints and training/holdout split.

## 5. Identification and failure gates

M01: admit actual files and report SHA-256, codebook/variable inventory, count of eligible people (not person-period rows), families, baseline span scores and valid follow-up, employment episodes and nonemployment coverage, first IT events by coding frame and age window, next-interview persistence eligibility, income coverage/missingness, score distribution and family/time split sizes. Document reasons for each loss and frame ambiguity; no raw respondent rows in deliverables. Freeze definitions without inspecting predictor–outcome relationships. Inspect event counts and observation support only; simulate precision/power under predeclared plausible weak/moderate effect sizes and evaluate effective sample size with clustering/weights. Provisional guard: aim for >=100 independent IT entrants overall and >=25 held-out IT events before fitting a modest predictive model; this is a planning check, not a proof of adequacy. Adjust model complexity to support; if inadequate, report descriptive intervals/feasibility, prioritize larger broad aptitude cohort separately, or seek a second direct-WM cohort (D06). No data-dependent role fishing. No manufactured results or imputed IT episodes.

M02: freeze protocol, data dictionary, occupation crosswalk, inclusion/exclusion, negative/missing code handling, chronological and family split, analysis weights/estimands and simulation-based precision report. Reproduce sample flow independently and review before inference.

M03: primary observational H1/H2, robust missingness/age/score sensitivity, calibrated holdout prediction, explicit uncertainty; H3 only if support allows. Report null results and selection effects.

M04: D03/D04/D05 acquisition and learning-prediction feasibility; fit simple held-out trajectories, replicate across semesters if possible. No joint inference that coding behavior is better than WM unless same individuals and comparable baselines/outcomes are available.

M05: finite-horizon decision model, exact small-case tests, structural assumption ledger and transparent parameter uncertainty. Compare policy value, losses/regret, and decision regions. Calibrate only identifiable descriptive components; treat cross-dataset bridges, preferences, selection, costs, non-observed human capital and modern demand as sensitivity assumptions. If the robust decision map is uninformative, publish that limitation rather than tighten ranges without evidence.

M06+: external validation, audit and referee process. A prospective voluntary learning trial can later test same-person predictive utility, feedback-based continuation and AI/mentor effects (comparable tasks, delayed transfer, preregistered primary outcome, consent and ethical review, no use of scores to deny opportunity). Career outcomes would require longer follow-up. No recruitment or human-subject data collection is authorized by M00.

### Publication boundary

The defensible near-term result is an observational analysis of pre-entry cognitive measures and IT employment, paired with a bounded data-informed decision model and an independently evaluated educational signal study. This can be a meaningful paper even if observed cognitive associations are negligible. The stronger personalized question of whether an individual *would benefit from attempting IT* remains partly unidentified without data on attempts, individual alternatives/utility, interventions, and credible causal designs. Report this as a substantive limit. Avoid asserting an IQ requirement, inferring intrinsic suitability from occupational sorting, or claiming applicability to modern AI-assisted entry from pre-2020 histories. Paper V is independent of Paper IV; no production/repository modifications are required.

## 6. Sources and provenance

- NLSCYA overview and sample: https://www.nlsinfo.org/content/cohorts/nlsy79-children ; https://www.nlsinfo.org/content/cohorts/nlsy79/intro-to-the-sample/nlsy79-sample-introduction
- NLSCYA digit span, definitions, age eligibility, scoring: https://www.nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/assessments/wechsler-intelligence-scale-children
- NLSCYA occupation, job histories and earnings documentation: https://nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/employment/occupation ; https://nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/employment/work-experience ; https://nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/employment/wages
- NLSCYA education, linkage and sample weights: https://nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/education/introduction ; https://nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/education/training ; https://www.nlsinfo.org/content/cohorts/nlsy79-children/using-and-understanding-the-data/linking-children-young-adults-and ; https://www.nlsinfo.org/content/cohorts/nlsy79-children/using-and-understanding-the-data/sample-weights
- NLS access and full archive listing: https://www.nlsinfo.org/content/getting-started/accessing-data ; https://www.nlsinfo.org/content/access-data-investigator/accessing-data-cohorts
- NLSY97 aptitude and occupations: https://www.nlsinfo.org/content/cohorts/nlsy97/other-documentation/codebook-supplement/appendix-10-cat-asvab-scores ; https://www.nlsinfo.org/content/cohorts/nlsy97/topical-guide/employment/occupation
- US Census occupation classifications and crosswalks: https://www.census.gov/topics/employment/industry-occupation/guidance/code-lists.html
- Graafsma, I. L., et al. (2023). The cognition of programming: logical reasoning, algebra and vocabulary skills predict programming performance following an introductory computing course. Journal of Cognitive Psychology. DOI: 10.1080/20445911.2023.2166054. OSF as listed in paper: https://osf.io/8nax4/?view_only=eb0341df544b435792e436451929e2cd
- Prat, C. S., Madhyastha, T. M., Mottarella, M. J. & Kuo, C.-H. (2020). Relating Natural Language Aptitude to Individual Differences in Learning Programming Languages. Scientific Reports 10, 3817. DOI: 10.1038/s41598-020-60661-8. Full text and data statement: https://pmc.ncbi.nlm.nih.gov/articles/PMC7051953/
- SPLICE ProgSnap2 and CSEDM datasets: https://cssplice.org/progsnap2/index.html ; https://splice.cs.vt.edu/datasetcatalog/item/6 ; https://github.com/thomaswp/CSEDM2019-Data-Challenge ; https://github.com/CSSPLICE/ProgSnapToolkit
- HILDA Release documentation and cognitive scores (Release 24 manual, section 4.17; Release 25 page): https://melbourneinstitute.unimelb.edu.au/hilda/for-data-users/user-manuals ; https://melbourneinstitute.unimelb.edu.au/__data/assets/pdf_file/0008/5465492/HILDA-User-Manual-Release-24.0.pdf ; https://melbourneinstitute.unimelb.edu.au/hilda/for-data-users
- DSS HILDA access rules (verify current eligibility before applying): https://www.dss.gov.au/long-term-research/accessing-our-datasets ; https://ada.edu.au/wp-content/uploads/2026/05/Longitudinal-Studies-Data-Access-and-Use-Guidelines-V7.0.pdf
- OECD PIAAC Cycle 2 database: https://www.oecd.org/en/data/datasets/piaac-2nd-cycle-database.html
- Guvenen, F., Kuruscu, B., Tanaka, S., & Wiczer, D. (2020). Multidimensional Skill Mismatch. American Economic Journal: Macroeconomics 12(1), 210–244. Working-paper source: https://www.nber.org/papers/w21376
- Autor, D. H., & Handel, M. J. (2013). Putting Tasks to the Test: Human Capital, Job Tasks, and Wages. Journal of Labor Economics 31(S1), S59–S96. Working-paper source: https://www.nber.org/papers/w15116

