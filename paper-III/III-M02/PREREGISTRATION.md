# III-M02 — prospective audit and analysis registration candidate
**Version 0.2.0 · 2026-12-28 · no empirical outcomes ingested**

## Scope and stopping rule
This protocol is frozen for independent review before the collection/inspection of outcome data. It is not externally registered, ethics-approved, or a claim of prior registration; T01 was already known and motivated hypotheses. The unit is a defined service engagement or an eligible review submission, not a Telegram message or an offer. All data templates are empty. This version does not claim that any real provider selectively excludes reviews. Do not recruit participants, submit test reviews, scrape restricted data, or send correction requests without authorization and privacy review.

The primary audit concerns one defined marketplace service population at a time. Predeclare geography, enrollment window, paid first engagement, service group (novice/experienced/stack change), partner sources, applicable policy version and distinct referral/payment frame sources. Duplicate engagements, repeat services, direct/off-platform sales, cancellations, interruptions and unknown coverage are recorded, not silently deleted. Full enrolled cohort must be tracked irrespective of employment, completion, review or refund. A different market or service group is a separate stratum. If the necessary records cannot be obtained, publish only the bounded source audit and mathematical counterexamples, subject to release review. Do not generate synthetic empirical estimates.

## 1. Primary estimands and times

### H1 — observed cohort outcome versus review coverage
- Unit: one unique paid first target-service engagement in a mature enrollment cohort, with no inclusion conditional on outcome. Day 0 is actual enrollment/payment-defined origin, fixed before inspecting outcomes.
- G1: independently verified paid target IT work start by day 180. G0: independently verified no such start by day 180. GU: unknown or disputed start state. Track first-ever entry versus new target job separately; prior employment does not count as a new target start.
- P=1: at least one linked genuine review publicly visible in the defined official review surfaces at day 210 (any valence; dated version and query). P=0: verified no linked public review at that date under the declared surface/frame. PU: unknown coverage/status or linkage. A review seen earlier but removed before day 210 is not P=1; record separately in persistence history. Publication by day 210 (ever visible) is a secondary outcome requiring event history, not the primary snapshot.
- Primary signed gap Δ1 = Pr(P=1 | G1) − Pr(P=1 | G0), conditional on the declared cohort. Positive means observed starters have greater public review visibility. Non-causal: employment could itself affect reviewing and both may share determinants. If sampling or incomplete frame, no entire-market result from simple counts.
- Record independent offer date, actual start date, day-180 employment (in target job, old job separately), target employment across fixed follow-up dates, 90-day retention after actual start and 365-day follow-up with at-risk denominators. Do not infer actual starts from reported offer headers.

### H2 — pre-submission financial resolution versus adverse review visibility
- Unit: unique initial unfavorable review submission, independently authenticated as coming from an actual engagement and content-admissible under preregistered criteria independent of platform approval. Eligibility and fact authentication assessed by independent reviewer, unknown/contested admissibility separately reported; do not make platform verification itself an inclusion gate. Freeze original review valence and dated text under consent. Count mixed impressions using prespecified adverse-overall question and code; separate allegations of objectively ascertainable discrepancy.
- G1: no documented financial resolution at time of initial submission (independently verified unresolved). G0: documented settlement or financial resolution by that timestamp (without conflating refund with satisfaction). GU: unknown. A post-submission settlement does not change initial G. Distinguish full/partial/refund-only, withdrawal, unresolved statements. If someone has no submission, cannot enter H2; H1 and stage audit cover that missing pathway.
- P=1: review publicly visible at day 30 after initial submission (at specified surfaces); P=0: verified not visible; PU: unknown. Keep pending, declined/reason, voluntarily withdrawn, never adjudicated, published then removed and approved but not visible as separate reasons/events. Do not label every P=0 as censorship or non-approval.
- Primary signed gap Δ2 = Pr(P=1 | G1) − Pr(P=1 | G0), i.e. unresolved-at-submission visibility minus resolved-at-submission visibility. Positive suggests lower visibility among previously resolved submissions. This is **descriptive**, not the causal effect of refund. Different case severity, policies, timing, eligibility, voluntary withdrawal and unmeasured confounding are competing explanations.
- Secondary time-varying analysis: among valid, still-unpublished non-withdrawn submissions at a prespecified day-14 landmark, compare documented resolution history before landmark with subsequent status by day 30. Report selection to landmark and event histories; not an adjustment for immortal-time bias that magically yields causal inference. No causal claim without credible exogenous assignment or other identification design.
- The H2 audit frame is the complete independently verified set of qualifying submissions, not all learners. Unknown independent eligibility and missed submissions widen access/coverage uncertainty; H2 cannot describe the entire complaint funnel.

### Separate learner outcomes and incentives
Independently collect D_H (standardized unfavorable view of original service at day 180), post-resolution satisfaction, V (adjudicated material delivery discrepancy under dated promises/contract; unknown when incomplete), fee triggers, payments, refunds, time and cash constraints. H1/H2 are about visibility, neither estimates D_H nor V. Keep quality, claim validity and employment separate. The M01 count bounds for prevalence require alignment and correctly classified unique records. H3 (causal employment benefit), H4 (liquidity risk) and H5 (incentives) remain secondary: actual contracts, cash/alternatives plus outcome processes and credible causal designs are needed. Do not infer motive from settlement.

## 2. Data dictionary and admission

### historical-audit-template.csv (empty)
One row per fixed cohort/stratum/question and as-of date; known 3×3 joint counts:
- cohort_id: privacy-preserving stratum code, not person ID.
- question: H1 or H2, separate units; service_group and policy_version identify declared scopes. The scope roster, referral/payment frame and policy history are required separately; merely typing a label does not prove it.
- coverage: complete_audited_frame or partial_or_sample. Complete requires independent reconciliation to frame, no unknown external membership, unique units within declared scope, and certified correct known labels. A sample or partially covered frame never receives a population-level classification from the checker.
- frame_units: all units in the tabulation (not known-only denominator), must equal the nine cell counts. If coverage partial_or_sample, this is tabulated units, not total marketplace.
- window_start/window_end: inclusive enrollment dates for H1; initial submission dates for H2, ISO 8601. as_of: extraction date, at least 210 days after latest H1 origin or 30 days after latest H2 submission; per-unit outcome evaluated at exact follow-up date, not extraction date. Date check is necessary, not sufficient, for actual maturity.
- horizon_days=180 for H1, 0 (not applicable) for H2. publication_lag_days=30. These conventions fix times before collection.
- g1_public, g1_not_public, g1_unknown: G1 counts mutually exclusive and exhaustive. g0_ analogous; gu_ unknown/disputed G. Each is a non-negative integer, neither fractional survey weighting nor duplicate links. Blank cells rejected; unknown belongs in explicit categories. At least one known member in each group required to report comparison bounds; otherwise unresolved. Maximum 1,000,000 rows of counts per table unit to maintain exact-double cross-product threshold arithmetic.

### funnel-template.csv (empty, collection dictionary only)
One row per same cohort/stratum/version/as-of and criterion. yes/no/unknown must sum to eligible_units; not necessarily nested because some routes are spontaneous and missingness is stage-specific. Criteria: initial access known, solicited (separate source), attempt, completed initial submission, independent authentication, content-admissibility, platform verification, approved, ever published by lag, visible at lag, withdrawal, appeal, status pending. Record event ordering and route types in controlled audit source; aggregate jointly by G/outcome and pre-submission resolution when privacy permits. For conditional stage denominators, explicitly provide aligned upstream denominator, not ratios of marginal stage counts. This template is not yet a full stage-graph validator; use independent event-level reconciliation before data admission.

Only coded, aggregate numeric data belong in the repository. No personal identifiers, raw chats, bank details, screenshots, LinkedIn identifiers, contracts or employee/employer records. Private originals accessed under agreed consent with limited access and retention, with qualified independent reviewers. Record small-cell privacy suppression as bounded unknown rather than fabricate data. Public and confidential layers separated. No ethics approval or exempt status is asserted. An independent sampling/statistical design is required if census-quality data cannot be obtained; predeclare membership/selection mechanisms, clustered uncertainty, refusal, noncontact, linkage and validation. Authenticity misclassification cannot be repaired by missing-cell bounds alone; separately bound false positives/negatives using Paper I.

## 3. Sharp finite missingness frontier

For observed 3×3 counts x, rows G1,G0,GU and columns public, not public, unknown, let a,b be known group totals; u,v,w be GU counts with public/not-public/unknown. At least a,b>0. Define Δ=p1−p0 for the complete finite cohort after assigning each missing group or publication status all compatible labels.

Upper completion: fill known-group unknown publication as public in G1 and not public in G0; assign GU public to G1, GU not public to G0. Allocate k∈{0,…,w} twice-unknown people to G1+public and the remaining w−k to G0+not-public. Then

    U(k) = (x11+x13+u+k)/(a+u+k) − x21/(b+v+w−k).

Lower completion: fill known-group unknowns in the reverse direction, GU nonpublic to G1, GU public to G0. Allocate k of w to G1+not-public and the rest to G0+public:

    L(k) = x11/(a+v+k) − (x21+x23+u+w−k)/(b+u+w−k).

The sharp interval is [min_k L(k), max_k U(k)]. Proof: filling unknown publication status in the favorable direction cannot reduce the upper objective. Moving a public unknown-group record from G0 to G1 weakly raises G1's rate and weakly lowers G0's; moving a nonpublic record in reverse also weakly increases the difference. Known groups remain nonempty. For jointly unknown records choose a favorable status conditional on which group they enter, leaving only k. Reverse for lower. Each extremum constructs a valid completion. No assumptions of missing-at-random, stochastic capture or independence. Feasible points need not fill the entire real interval (finite counts), but endpoints are attainable.

The code enumerates k and produces endpoint witnesses. Ratios evaluated in floating point; selection can tie at ordinary numerical precision, but classification at the 5pp margin compares all candidate numerator/denominator products exactly under the stated size cap. The test suite enumerates every completion independently for small tables. If a group known count is zero or frame incomplete, withhold corresponding population statement.

**Primary proposed practical margin: δ=0.05 (5 percentage points)** for each gap. Operationally it is a candidate maximum disparity of interest; ask independent reviewers and stakeholders to preapprove/justify or amend before opening data. Not a legal threshold or empirically validated social cost. For a fully audited finite cohort with correctly known labels:
- If lower > δ: every compatible completion has materially positive gap.
- If upper < −δ: every completion has materially negative gap.
- If lower ≥ −δ and upper ≤ δ: all compatible completions lie inside the proposed practical margin.
- Otherwise unresolved. The boundary is inclusive for within-margin. Exact finite interval is not a confidence interval; a zero-including range is not equivalence.

For independent probability samples, confidence intervals/uncertainty for missingness bounds (incl. multiplicity) must be designed separately; no inference from the census classifier. As a *planning illustration only*, independent balanced simple random samples of equal size n at worst-case Bernoulli variance have an approximate 95% difference half-width 1.96 sqrt(.5/n). A 5pp half-width needs n≥769 per group in this simplified variance calculation; it is not an equivalence-test power calculation. Account for clustering within mentor/cohort, unequal groups, rare resolutions, missing/out-of-frame units and desired precision; independent statistician to preregister final sample size and testing method. Primary H1/H2 report separate counts and intervals; any formal joint claim across them needs predeclared multiplicity control. No post-hoc subgroup search cast as confirmatory.

## 4. Falsification and public governance

Predeclare H1, H2 directional predictions but welcome any sign: a tight audited interval within the margin weakens the corresponding practical disparity hypothesis; an opposite-signed material interval contradicts the nominated direction. Large missingness can leave the question unresolvable. An authenticated original case may establish a bounded individual fact, not platform-wide prevalence. A versioned workflow supporting no-offer submissions rebuts a universal no-offer policy claim; proof the learner had access at the relevant time requires dated route evidence. Compare all relevant feedback, including genuine positive cases.

If desired, randomize an ethically neutral solicitation or independent review route, assigned before outcome, with clear consent, independent follow-up, and intention-to-treat analysis. Do not fabricate reviews or randomize denial of legitimate rights/support. Effects of publication policy or mentorship on employment require credible causal designs; observational descriptive differences do not suffice. Correct source errors openly, preserve versioned receipts, and share only authorized aggregate evidence. No request has been sent.

## 5. Output status

Constructed verification examples (not observed): equal visibility [0,0]; complete disparate counts [0.60,0.60]; a missingness example [−0.238095,+0.619048]. The last cannot establish even a direction. The default analysis emits an empty empirical-results table. This is a gate, not evidence that the gaps are zero. Do not claim real-market effects or freeze post-data thresholds.
