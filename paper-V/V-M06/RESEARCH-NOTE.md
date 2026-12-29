# The Market for Kittens V — V-M06
## Should one try? Empirical anchors, partial identification and robust exploration
2026-12-30 · Methodological/computational research note

**Disposition: V-M06_AGGREGATE_EVIDENCE_AND_SHARP_POLICY_BOUNDS_CLOSED; INDIVIDUAL_AND_DYNAMIC_CALIBRATION_NOT_ADMITTED.** The new evidence is real published study-level randomized-program contrasts and administrative aggregates; the decision calculations are conditional. Neither the effects of individual working memory nor a personal career decision threshold is estimated. M01–M04 inference gates remain unchanged.

### 1. Why the empirical question is more subtle than it looks

M05 proved when a low-cost informative trial is valuable in a constructed dynamic model. M06 asks whether available evidence actually tells us whom the information should steer toward training. Knowing that a programme increases the average chance of an IT-related job is not the same as knowing the probability that a particular individual benefits from trying, or whether an early test can identify the benefit. The relevant comparison is what would happen with and without the offer — not the absolute pass or placement rate. The alternative may already be good.

We use a simplified, binary programme-offer benchmark to expose the identification problem. This is not a fitted version of the M05 model and cannot validate the original latent fit or skill assumptions. The decision-theoretic method is related to Manski's established treatment-choice and partial-identification literature; neither Fréchet bounds nor minimax regret is claimed as new. Here they establish precisely what can and cannot be inferred for bounded IT exploration from the available aggregate evidence.

### 2. What actual empirical studies report

| Evidence | Intervention/endpoint | Comparison | Admission |
|---|---|---:|---|
| MDRC WorkAdvance, Per Scholas site, NYC (2016), Table 5.1 | Random assignment to bundled training and employment services; most recent/current IT-target-sector job at Year 2 survey | 61.1% programme vs 20.4% control; reported contrast +40.7 pp | Plug-in marginal pair; reported survey estimates, not raw proportions; 287/265 table respondents, item-specific missingness possible. |
| Aramburu et al. (2021), Argentina/Colombia, Table 5 Panel B col 2 | Random offer of coding course with scholarship; coding-task job at short-term follow-up | Control mean 24.0%; adjusted ITT +6.7 pp (SE 3.1 pp) | Secondary constructed pair (24.0%, 30.7%) by adding adjusted ITT to control mean. 30.7% is NOT a reported arm mean. +9.2 pp LATE is not the offer estimand. |
| England DfE Digital Technology Skills Bootcamps 2023–24 | Administrative programme milestones | 24,200 starts, 65% completion, 31% outcome/start, 47% outcome/completion | Context only: positive outcome includes advancement in existing work and self-employment; not IT-entry probability or causal effect. |
| Novella et al. (2026), Peru | Randomized digital bootcamp; entry-level IT work two years later | Positive IT-related employment result, mixed formal employment/income by course and no overall average effects for those latter outcomes | Qualitative external context only; article says data cannot be shared. |

The PS and WB programmes and endpoints differ; do not pool or interpret them as national labour-market rates. Prior employment in technical roles is possible. The WB authors report an adjusted ITT coding exam pass impact of +14.7 pp (Table 5 Panel A col 2), which supports learning as a possible mechanism, not diagnostic accuracy. The WB application flow had 803 lottery-eligible applicants after a prework and examination from 9,332 initial expressions of interest (Figure 1); this is context on self-selection, not an aptitude or success rate. Those excluded or not completing prework were not randomized. The PS evaluation is also selected on eligibility. Survey nonresponse and estimation uncertainty constrain even the source-specific plug-ins.

M06 uses only aggregate numbers transcribed from public source tables, without individual data or statistical re-estimation. See PARAMETER-ADMISSION.md and evidence.csv for exact locations, definitions, and access status. The previous working-memory and learning-signal datasets did not pass inference gates; no IQ-based cutoff follows.

### 3. Sharp bounds on individual endpoint effects

For each population/intervention separately, binary potential endpoints Y0 and Y1 denote success without and with offer. Assume well-defined assignment intervention and valid marginal estimates as a **conditional mathematical input**, not exact population truth. Let p0=P(Y0=1), p1=P(Y1=1), delta=p1-p0. Define benefit B=P(Y0=0,Y1=1); endpoint harm H=P(Y0=1,Y1=0). These are changes to the specific job endpoint, not personal welfare gains/losses (a different occupation may be preferable).

Since B-H=delta, P(Y0=1,Y1=1)=p1-B and remaining mass P(Y0=0,Y1=0)=1-p0-B, nonnegativity exactly yields

    max(0,delta) <= B <= min(p1,1-p0);
    H = B-delta.

Every value in this interval is attained by a valid joint distribution. Under the untested no-endpoint-harm assumption Y1>=Y0, B=delta if delta>=0; no-harm does not follow from a positive average.

| Pair | Average difference | Benefit probability identified set | Endpoint-harm probability identified set |
|---|---:|---:|---:|
| Per Scholas reported plug-in | +40.7 pp | 40.7–61.1% | 0–20.4% |
| WB illustrative ITT-anchored pair | +6.7 pp | 6.7–30.7% | 0–24.0% |

These are sharp identification bounds at assumed marginals, not statistical confidence intervals. In particular the 20.4% and 24.0% figures are *possible upper bounds*, not estimated harmed fractions. Extreme allocations give identical observed PS margins: one has 40.7% benefit, no endpoint harm, 20.4% success under either offer and 38.9% neither; another has 61.1% benefit, 20.4% endpoint harm, no both-success and 18.5% neither. The randomized arm outcomes cannot distinguish those joint potential response tables. The same issue holds even with arbitrarily large samples of the same marginal outcomes. An individual's likely response and cognition are not identified even if the group bounds were precisely estimated.

### 4. Do early diagnostics have guaranteed value?

Let S be a hypothetical binary signal **before** the offer, with prevalence s=P(S=1); it affects the endpoint only through subsequent offer choice. We assume normalized reward 1 per endpoint, offer burden c and diagnostic fee d in these reward units, no monetary or personal-utility calibration. In this specific benchmark the signal is pure information (not a skill-building trial). Relative to no offer, let

    x=E[(Y1-Y0)1(S=1)],  delta=p1-p0.
    NEVER=0; ALWAYS=delta-c;
    PLUS=x-c*s-d; MINUS=delta-x-c*(1-s)-d.

Neither RCT reports the required joint pre-offer diagnostic effect; no x observed. For given marginals and s, P(Y_a=1,S=1) has interval [max(0,p_a+s-1),min(p_a,s)]. The difference x has sharp unrestricted bounds

    L=max(0,p1+s-1)-min(p0,s);
    U=min(p1,s)-max(0,p0+s-1).

To show sharpness, select each of the two allowed signal-success masses separately, then couple Y0 and Y1 within each S stratum (independence conditional on S is one valid coupling). Thus both endpoint x values and all mixtures are feasible. Under hypothetical Y1>=Y0, D=Y1-Y0 is binary with mass delta; coupling D and S gives [max(0,delta+s-1),min(delta,s)], and the shared successes can be assigned within D=0 because p0<=1-delta. Hypothetically validating the direction of signal–causal-effect association means x>=s*delta (for 0<s<1); intersect either interval with this constraint. This is stronger than prognostic accuracy for trained participants, and remains unverified. It does NOT imply nonzero differentiation.

Best immediate action baseline v0=max(0,delta-c). Free signal oracle value is max(0,x-c*s)+max(0,delta-x-c*(1-s)). Subtract v0 to get gross sample-information gain, then d for forced-measurement net information value. Because independence x=s*delta remains admissible in all four variants, minimum gross gain is zero; the sharp maximum is at an endpoint by convexity. Consequently even an oriented signal need not yield any gain, and with positive cost the worst forced-measurement gain is -d. If the upper gain is <=d, no strictly profitable signal rule exists anywhere in that ambiguity interval. Importantly, M05 still permits valuable exploration that builds skills; this negative guarantee result addresses a pure diagnostic with unknown incremental causal informativeness only.

A concrete *sufficient and necessary* certificate for uniform strictly better PLUS than both immediate decisions over a given closed interval is:

    L > c*s + d + max(0,delta-c).

This asks for evidence of incremental causal policy value and a cost/value assessment, not an IQ or predicted coding-performance threshold. A reliable estimate of conditional treatment response with uncertainty is needed to certify the inequality. A similar condition using U applies to MINUS.

### 5. Exact numerical experiment and robust policies

The preregistered numerical contract (CALIBRATION-CONTRACT.md) was frozen before calculation. The grid consists of two point-labeled anchors, nine PS ±5 pp marginal-shift cases, three WB ITT ±1.96SE scalar contrasts (control held fixed), seven signal prevalences, seven offer costs, four diagnostic fees, four structural variants: 10,976 labeled rows. Center cases recur with separate stress provenance; 336 distinct LPs after caching by numeric marginals, prevalence and variant. The PS shifts are illustrative, NOT confidence intervals; WB .00624–.12776 is an approximate normal scalar ITT sensitivity, NOT a joint sampling interval for p0,p1 or derived identification bounds. All uncertainty bounds are exact conditional on each input pair. Grid counts are not population probabilities; no distribution or pooling of settings.

Reference: s=.5, c=.20, d=.03. Policy oracle allowed to choose the best fixed rule conditional on known model; actual decision maker does not know x. Robust maximin here maximizes minimum surplus over all x; deterministic minimax regret minimizes worst oracle-minus-policy loss over all x. For an affine fixed policy payoff, min lies at an endpoint; regret is maximum of affine functions, convex, hence max lies at an endpoint. This is sharp over the continuous interval, not a sampled x grid.

| Pair | Assumption | x interval | Net information range | Maximin | Deterministic minimax regret |
|---|---|---:|---:|---|---|
| PS | unrestricted | [-.093,.500] | [-.030,.163] | ALWAYS | ALWAYS (.1630) |
| PS | oriented | [.2035,.500] | [-.030,.163] | ALWAYS | PLUS (.1335) |
| PS | monotone | [0,.407] | [-.030,.070] | ALWAYS | ALWAYS (.0700) |
| PS | both | [.2035,.407] | [-.030,.070] | ALWAYS | ALWAYS (.0700) |
| WB constructed | unrestricted | [-.240,.307] | [-.030,.177] | NEVER | NEVER (.1770) |
| WB constructed | oriented | [.0335,.307] | [-.030,.177] | NEVER | PLUS (.0965) |
| WB constructed | monotone | [0,.067] | [-.030,-.030] | NEVER | NEVER (0) |
| WB constructed | both | [.0335,.067] | [-.030,-.030] | NEVER | NEVER (0) |

Policies in this table are illustrative population-assignment rules under the declared reward and cost, **not recommendations to give or withhold anyone's IT training**. Maximin chooses the best cost-adjusted immediate policy because at independence, no paid screen can beat it and its payoff is constant. Minimax-regret policy can differ — even where orientation is hypothetical: PS oriented PLUS worst net .0735, best .3700, compared with ALWAYS .2070; worst regret .1335 vs .1630. This is a risk criterion trade-off, not proof the diagnostic is effective. If c=.05,d=.01 in the WB constructed near-margin example (as predeclared), unrestricted and oriented net information upper bound .255, monotone upper .015. Unknown joint endpoint harm is consequential: monotonicity removes sign-changing treatment effects but selective offer may still save costs. None of these structural assumptions is validated.

For PS under reference costs and prevalence, certification requires x>.337 (rather than simply positive correlation with success); oriented lower bound .2035 is insufficient. WB constructed reference requires x>.130; under monotone effect the upper bound .067 cannot beat it.

Across the grid, positive net oracle diagnostic gain is possible in 4,016/10,976 labeled rows; **zero** guarantee strictly positive gain everywhere within the row's ambiguity set. 1,232 rows have only screening-dependent deterministic minimax-regret winners (ties among screen rules allowed), but zero have only screening-dependent maximin winners. No probability weight or estimated frequency is attached to these counts. In PS unrestricted 115/196 reference-pair grid rows allow a gain; oriented 79, monotone 64, both 46. In WB constructed unrestricted 105/196, oriented 89, monotone 44, both 27. Orienting a signal can remove the model in which negative signals predict higher treatment effects, hence maximum value can fall away from the symmetric reference; additional restrictions need not improve the extreme information value.

Figure: identification-bounds.png shows the individual endpoint response bounds and the reference net diagnostic value ranges. Full policy outputs, exact witness distributions and parameter cases are included. No randomization over rules optimized, no robust multi-stage policy optimized, and no inferred population distributions.

### 6. Independent verification

- Python standard-library exact Fraction arithmetic, 10,976 rows, 11 passing unit tests (including degenerate probabilities, signal symmetry, and explicit witness construction).
- Independent base-R oracle enumerated all feasible basic vertices of 8-cell joint probability LPs with mass, both marginals, and signal constraints; monotonicity removes prohibited cells, orientation adds nonnegative slack. It independently computes policy welfare and regret from distributions; checks all 10,976 rows, 336 distinct feasible LPs, 24 joint signal distributions (192 cells) and four potential-outcome distributions (16 cells). Source contrast correspondence, zero gain at independence, thresholds and all extrema PASS; tolerance 1e-8.
- 10/10 compiling, source-level semantic mutants killed by targeted tests: individual harm, Fréchet bound, unjustified orientation, missing fee, strict inequality, regret comparison, LATE as ITT, omitted offer cost, monotone bound, fee in certification.
- All source transcriptions audited against primary public tables; no raw data access, no re-estimation and no "independent replication" of the underlying RCTs claimed. Sampling and nonresponse uncertainty are not jointly propagated; next milestone must secure sufficient data before such inference. Exact point/stress anchors do not transport across locations, study eligibilities or occupation definitions.

### 7. Paper-level decision and proposed next milestone

M06 substantially clarifies the empirical limit of H5: actual intervention evidence can inform a **conditional population-level endpoint benchmark**, but not an individualized answer to "should I try IT?" A positive average training effect can coexist with uncertainty about who benefits; a brief trial can be worth trying under M05 assumptions, but positive information value does not follow from high average placement or from a prognostic test alone. Without credible diagnostic associations and utility/cost measures, a universal screening or exclusion rule is unsupported. Non-entry can be an excellent decision given a person's preferences and alternatives. The data cannot establish a WM capacity or IQ threshold.

M07 can be a tightly bounded acquisition and decision-identification gate: seek lawful, study-specific pre-offer signal × assignment × outcome tabulations, inspect eligibility, support and missingness before estimation; separate a signal measured before randomized offer from an exploration action that itself changes skill. See PARAMETER-ADMISSION.md for operational design. If access or design fails, close empirical calibration as not admitted and prepare a methodological working paper with data limitations and a prospective study protocol. Do not continue indefinitely or manufacture evidence.

### References and source provenance
- MDRC (2016), The WorkAdvance Study: https://www.mdrc.org/sites/default/files/2016_Workadvance_Final_Web.pdf ; Table 5.1 printed pp.119–120.
- Aramburu, J., Goicoechea, A., Mobarak, A. M. (2021), Coding Bootcamps for Female Digital Employment, World Bank WPS9721. DOI https://doi.org/10.1596/1813-9450-9721 ; Table 5, Figure 1 and design in section 2.
- Department for Education, Skills bootcamps starts, completions and outcomes, 2023–24: https://explore-education-statistics.service.gov.uk/find-statistics/skills-bootcamps-starts-completions-and-outcomes/2023-24 ; methodology https://explore-education-statistics.service.gov.uk/methodology/skills-bootcamps-starts-completions-and-outcomes .
- Novella, R., Freund, R., Rosas-Shady, D. (2026), Digital skills for better jobs: Experimental evidence from a bootcamp training program in Peru, Journal of Development Economics 182, 103838. https://doi.org/10.1016/j.jdeveco.2026.103838 .
- Manski, C. F. (2004), Statistical Treatment Rules for Heterogeneous Populations. Econometrica 72(4), 1221–1246. https://doi.org/10.1111/j.1468-0262.2004.00530.x .
- Manski, C. F. (2013), Treatment Choice in Heterogeneous Populations Using Experiments without Covariate Data. https://arxiv.org/abs/1301.7400 .
- Paper V M00 protocol; M01–M05 research notes and qualification evidence. V-M05 predecessor manifest SHA-256 8f0b3ab53859b644ae0c6bcde24856353cade253210e57f35a239397ef6df16c.

Repository entry HEAD 1dcdee35fcb0a2aad559e3dbfd36bac836a46e0e (Paper V M05 completed). Concurrent unrelated repository work is not locked. No existing paper files edited, no git staging, commit or push.
