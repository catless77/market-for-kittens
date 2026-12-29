# The Market for Kittens V — V-M07
## Should one try? Final empirical acquisition gate and prospective identification
2026-12-30 · Methodological/computational research note

**Disposition: V-M07_ACQUISITION_GATE_CLOSED_NO_ADMISSION.** We did not secure a lawful, supported, design-valid joint pre-offer signal × randomized offer × occupational outcome dataset or sufficient author-approved tabulation. This is a feasibility decision, not a null finding about cognition or training. The original H1–H4 remain unestimated; H5 is a conditional decision-theoretic result. Proceed to M08 manuscript preparation, not retrospective threshold adjustment or an unbounded data search.

### 1. Why this is the final acquisition gate

The original question — whether a person should try entering IT — requires more than a prediction of success given training. It needs the incremental consequences of access or exploration compared with the relevant alternative, the cost of information, and what the person values. M01–M03 investigated direct working-memory/occupation and broad aptitude data without attaining the frozen empirical requirements; M04 examined early learning signals without attaining the frozen validation support. M05 established when an informative, affordable exploration can be valuable in a constructed dynamic decision model. M06 admitted study-specific published randomized-offer aggregates to a separate endpoint benchmark; individual benefit and diagnostic value remained partially identified, even conditional on point estimates. None is an IQ or working-memory cutoff.

M07 asked whether the remaining uncertainty about subgroup causal response could be reduced with existing actual trial evidence. ADMISSION-CONTRACT.md requires (C1) implemented randomized offer design; (C2) verified varying pre-offer signal; (C3) common both-arm occupational endpoint; (C4) authorized and actual sufficient joint data/estimates including design; (C5) pre-effect support and follow-up inspection; (C6) reproducible design-valid estimator and joint uncertainty. The source register is a bounded targeted audit, not a systematic evidence review. A published study average or protocol cannot pass C4. None of eight audit rows passed all six checks. One row groups two excluded quasi-experimental studies; the eight are audit entries, not eight independent RCTs.

### 2. New evidence and remaining access routes

| Candidate | Why promising | Why not admitted |
|---|---|---|
| Brazil: Ferman, Fontes, Cavalcanti (August 2023 pre-analysis plan) | Explicit planned randomized bootcamp offers, baseline logic/reading tests, prespecified heterogeneous causal effects by median scores (§4.4); intended formal ICT employment measures and survey follow-up. | Proposed 1,500 eligible, 800 places and approximately 900 offers, not verified attained sample. No final subgroup outcomes/authorized joint table located. Author's research page lists pre-results acceptance; provider access under NDA and government agreement. Screened sample; logic is not direct working memory. |
| Argentina/Colombia: Aramburu et al. (2021) | Actual trial, baseline questions about coding, prework and selection exam; 803 lottery-eligible, 402 offered and 401 controls, coding-task job endpoint. | No verified varying retained pre-lottery score linked to both-arm job outcomes. Two-round waiting-list assignment corrected for in Appendix A.2; peer encouragement version, country-specific screening, attrition and baseline coders matter. Generic raw pooled 2x2x2 would not establish their adjusted effect. |
| WorkAdvance Per Scholas | Randomized sectoral intervention, strong average targeted-sector job difference in M06. | No verified joint pre-offer assessment. Existing published/controlled-data analyses and supplement link do not establish authorized sufficient data. |
| Year Up PACE | Collection ICPSR 37289 v8 and screening documented, randomized offer. | Files/codebook not verified for retained assessment linkage. Report's 37% vs 4% IT occupation contrast is restricted to employed survey respondents; post-assignment selection, not unconditional ITT. |
| Peru | Positive program effect on entry-level tech employment reported. | Article states authors lack authority to share the data. No attempt to circumvent. |
| Medellin pilot; Chile/Haiti; UK | Additional intervention or descriptive evidence. | No verified target joint table for Medellin. Chile/Haiti quasi-experimental, UK administrative outcome not comparable randomized technical employment endpoint. |

See SOURCE-REGISTER.md for source-specific scope, URLs and access observations. PDF reports/PAP were retrieved; the registry, journal supplement and ICPSR documentation access routes were not verified (local DNS probes failed). No participant files acquired; no author requests sent. The strongest future route is the already-prespecified Brazilian basic-skills analysis, followed by WB author-certified design-adjusted summaries. The draft AUTHOR-TABULATION-REQUEST.md requests only lawful disclosure-reviewed information, no identifiable records, and does not presume availability. Later authorized results would trigger a new prospective gate, not revisions to M07 after seeing outcomes.

### 3. What an admissible table would actually buy

Given a fixed pre-offer binary signal S (not a post-treatment score), a randomized offer A, and the same binary specific occupational endpoint Y measured in both arms, define subgroup offer ITT effects delta_s=E[Y1-Y0 | S=s]. Even a sound estimate of delta_s does not reveal the joint individual potential outcomes, the causal effect of cognitive ability, or an individual's optimal career. It can identify a population-level increment in expected endpoint attainment under a specified fixed decision rule.

M06 assumed a pure information signal with cost d (not a trial that improves skill), offer burden c, and endpoint reward normalized to 1. Define p=P(S=1), delta=(1-p)delta_0+p delta_1 and x=p delta_1. Relative to no offer, the four fixed deterministic options have surplus

    NEVER = 0
    ALWAYS = delta-c
    PLUS = p*(delta_1-c)-d
    MINUS = (1-p)*(delta_0-c)-d.

If endpoint observations are complete and the design permits simple standardization within randomized blocks, subgroup effects can be estimated from both-arm proportions. Instead of dropping missing follow-ups or making them zero, in each arm/block/signal cell with n assigned, m ascertained, y observed successes, the completed endpoint proportion lies between y/n and (y+n-m)/n. Standardize to the assigned target population's block distribution within S, not respondents. The respective subgroup contrast extrema L_s and U_s subtract opposing arm endpoints. Each extremum is attained by a feasible endpoint completion, independently across the two signal strata. The convex hull of feasible paired completed-data plug-in effects is the rectangle [L0,U0] × [L1,U1]. Interior points need not be integer completions; all four corners are attainable.

The exact finite-sample *completion-sensitivity* certificate for PLUS strictly better than both immediate options for all completions is

    p*(L1-c)-d > 0     AND     (1-p)*(c-U0)-d > 0.

If instead both inequalities using U1 and L0 hold, strict superiority is possible at their common corner. Equalities do not certify strict superiority. The two comparisons follow directly by subtracting NEVER and ALWAYS from PLUS. Contrast intervals for x and delta cannot be varied independently: they share delta_1. Evaluating the four corners preserves that relationship. Affine utility extrema and maximum oracle regret (a convex maximum of affine differences) occur at corners. Thus we can evaluate min/max payoff, deterministic maximin and minimax regret for all missing-endpoint completions without arbitrary simulations. This is a different uncertainty set from M06 and has a strictly narrower, conditional, plug-in interpretation.

**Not a confidence region:** even complete randomized outcomes are noisy estimates of causal effects. Worst-case completion bounds concern possible completed-data estimators, not exact population effects. Design-valid randomization/sampling intervals, dependence, measurement and transport uncertainty and cost uncertainty must be incorporated jointly before empirical policy certification. Adaptive/clustered/randomized waiting-list designs need distinct estimators; the template must not be used directly on the WB trial. No newly measured outcome, calibrated cost or identified joint change is claimed.

### 4. Executable illustration (all counts synthetic)

The protocol and fixtures were fixed before outputs. All 24 tabulation rows are made-up integer counts; never participant observations. At c=.10, d=.02 (endpoint reward units, not dollars or estimated preferences), three key examples:

| Synthetic case | delta_0 | delta_1 | Average ITT | PLUS min–max surplus | PLUS uniform strict advantage? | maximin / minimax regret |
|---|---:|---:|---:|---:|---|---|
| Complete heterogeneous | -.20 | .40 | .10 | .13 to .13 | Yes | PLUS / PLUS |
| Complete homogeneous | .10 | .10 | .10 | -.02 to -.02 | No | NEVER or ALWAYS / same |
| Heterogeneous, 30% endpoint unascertained in each cell | [-.44,.16] | [-.02,.58] | [-.23,.37] | [-.08,.22] | No | NEVER / PLUS |
| Two blocks with different sizes, signal shares, allocation and follow-up | [-.088889,.166667] | [.121212,.269697] | [.026667,.223333] | [-.008333,.073333] | No | NEVER / PLUS |
| Exact tie | .06 | .14 | .10 | 0 to 0 | No | NEVER, ALWAYS or PLUS / same |

In the first two cases both unconditioned arm risks are identical, .30 and .40; in the heterogeneous example selection has a genuine endpoint surplus within the artificial model, whereas in the homogeneous one the signal costs .02 and contributes nothing. In the incomplete case, missingness alone defeats strict superiority despite the ascertained counts being proportional to the heterogeneous example. It is still possible, and PLUS minimizes worst regret (.09 compared with .27 for NEVER and .33 for ALWAYS). This is not a robust real-life career rule: the four actions, costs, unknown outcomes and regret criterion are all specified for the illustration. In the block case, the signal population fraction is .55 and block composition differs across groups; the assigned-denominator standardization and complete set of missing-outcome extremes matter.

### 5. Is a real future study feasible at ordinary sample sizes?

A simple prospective planning benchmark for an interaction h=delta_1-delta_0, with equally allocated arms within each pre-specified group and independent complete binary observations, uses variance at most 1/[N*p*(1-p)] under the independent-binomial approximation. For two-sided alpha .05, approximate 80% power, normal quantiles yield N_eff >= (z_.975+z_.8)^2/[p(1-p)h^2]. This is a worst-variance approximate planning benchmark for fixed group sizes, not a guarantee or power analysis of a particular trial. A balanced p=.5 example:

| Absolute subgroup ITT difference | Complete effective N | Nominal N at 85% retained |
|---|---:|---:|
| 5 pp | 12,559 | 14,776 |
| 10 pp | 3,140 | 3,695 |
| 15 pp | 1,396 | 1,643 |
| 20 pp | 785 | 924 |

At hypothetical complete balanced N=803 and 1,500, illustrative MDEs are 19.8 pp and 14.5 pp, respectively. WB's 803 is eligible sample, not effective follow-up N; Brazil's 1,500 is planned (with actually proposed imbalanced allocation), not realized N. These values are not estimates of these studies' power; actual event variance, randomization design, selected range, missingness and outcome multiplicity matter. Retention scaling is naive proportional information loss, not an adjustment for informative nonresponse. Effort to show merely a positive average or a prognostic association is not the same as adequately powering a treatment-by-signal interaction or certifying decision value. A large interaction also does not by itself establish either strict inequality.

For a new study, M06's proposed prospective design remains appropriate: voluntary adult aspirants measured before offer with direct WM and distinct practical tasks; appropriately validated signal; randomized support/training offer; define technical versus adjacent occupations, both arms and alternatives; record persistence, burdens and preferences. An actual learning trial that changes skill must be separately randomized, with delayed unassisted performance and employment outcomes. A fixed prespecified decision rule should be evaluated on independent data, not optimized and tested on the same people. No IQ-based eligibility exclusion, normative concentration on IT, or inference beyond the selected population is justified.

### 6. Qualification and custody

- Python exact Fraction construction: 5 fixtures, 24 synthetic cell rows, 36 precision scenarios, 8 audit entries. 10/10 unit tests passed, including bad support/duplicates/missing cells, all-gates admission, arm/signal symmetry, assigned denominators, strict boundary and uncertainty.
- Separate base-R implementation enumerated 275 endpoint-completion assignments (all per-cell missingness extremes), computed utility directly from selected arms and weighted endpoints, checked 252 output values/constraints, planning cases and no-admission status. PASS. It is independent of the Python optimization algebra; verification is of the synthetic mathematical template, not the underlying studies.
- 10/10 compiling semantic mutants killed by the unit suite, including any-gate admission, false support, missing-as-zero, wrong denominator, unweighted strata, omitted fee, non-strict certification, wrong regret, retention and interaction sample size. No empirical model fitted. No participants or suppressed counts in outputs.
- Predecessors unchanged. Entry HEAD 8b997986132ab8db3452b6e9a0d9a78ad2c2970e; V-M06 manifest SHA-256 c22b116287d9ffa0deccbc23802ac87d6f80ba71064b993a91987755384c446b. Repository integration limited to V-M07 directory; independent of Paper IV HEAD. No direct mutation, commit or push authorized/performed in the source repo.

### 7. Paper V consequence, and next milestone

The scientific contribution can be a research-feasibility and methodological working paper: (i) document preregistered cognitive and early-learning inference gates, their concrete limits and why we abstained; (ii) state the conditional exploration result from M05; (iii) connect real aggregate RCT evidence to partial-identification limits from M06; (iv) explain what actual joint evidence would resolve in M07 and its feasible prospective power/design considerations. No publishable positive/negative claim about working memory predicting IT employment, no empirical individual decision threshold, and no IQ cutoff. H1/H2/H3/H4 are NOT ADMITTED, not rejected or accepted; H5 supported only as conditional mathematics/constructed experiments.

**M08:** prepare a complete draft working paper with the original protocol, honest empirical flow, mathematical proofs and counterexamples, citations, accessible abstract and reproducibility manifest. Then independent referee review. Do not keep searching for datasets indefinitely. If a valid released author result appears later, evaluate it under a separate prospective design gate. 

Sources: primary references and exact links in SOURCE-REGISTER.md, M06 RESEARCH-NOTE.md and M00–M05; the Brazil PAP and other public sources were inspected through web retrieval, not participant data. The conditional bounds and treatment choice approach build on established decision-theoretic and partial-identification ideas, not a claim of novelty for those general methods.
