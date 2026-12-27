# M16 joint response to Sonnet 5.5 and Kimi K3 (with Gemini findings carried forward)

**2026-12-27 — controlled review candidate v0.16.0-review.**

All three critiques concern M14, not the subsequent M15/16 revisions. Their independent arithmetic assessments agree except for Sonnet's tentative recount of the grid; that disagreement is resolved below from the frozen source. We do not claim independent human peer review. Reviewer praise and recommendations are not empirical evidence.

## Adjudication

| Finding | Disposition in M16 |
|---|---|
| **S1, K1**: tautological/no-assumption bounds, arbitrary settings and length | M15 continuous frontiers retained; M16 adds response-rate measurement, both strict sign directions and actual conditional threshold conditions. Main body substantially shortened; M15 detailed derivations retained separately. No stress assumptions described as calibrated. Reframed as methodological case study. |
| **S2**: main survey unknown, social desirability and item denominator | Joint response-floor, ratio, coverage and reporting-error restrictions (sharp), explicit self-report construct and selection concerns; item wording/denominator remain OPEN. P05 not presumed a client survey. No cross-report corroborating pattern claimed. |
| **S3**: employer model not aligned | P06 broad Russian employer encounter share, not IT/2R specific; P07 regular encounters context only. Per-exposure results retained solely as hypothetical measurement frontiers; both rounding conventions covered. No invented credible exposure ranges. |
| **S4**: deletion test and verification stats inflated/private mutants | Inventory retained for technical custody, no count-led argument, no private mutation claims. M15 and M16 reproducible semantic controls supplied, separate from source validity. |
| **S5**: deterrence grid and thin model | Continuous strict boundary with tie treatment. M15 two-market joint deviation maintained, learner participation conditional and no equilibrium claim. Clarified q/f as net probability of remedy conditional on violation/compliance; distinct loss distributions would require conditional expected-loss comparison; risk neutrality explicit. |
| **S6, K2, K3**: source selection, circular provenance, omitted candidates | Re-inspected seven original pages, added P08/P09 supportive procedural material, logged C01–C04 and selection rationale with omissions. Source note digests are NOT publisher-page hashes. Attempted historical archive lookup for key sources failed; raw capture, authentic historic versions, independent translation and primary records OPEN. No retrospective claim of preregistration or complete old search log. |
| **K4**: asymmetric mechanism emphasis | New matched all-truth qualification/retention model with slack and binding hiring capacity, positive learning, outsider opportunities and aggregate retention. Sourced affirmative-mechanism context; numerical scenario independently checked. No publication of private M10 model; no effects attributed to 2R. |
| **K5 / S minor literature** | M15 already added missing methods/enforcement, nonresponse, resume/credential and signaling studies. Added actual coding-bootcamp randomized evaluation and reputation-market research. No external effect sizes or rates transported. |
| **K6 / S release**: disclosure, archive, venue and right of reply | OPEN. Explicit gate ledger, proposed neutral platform and HH clarification questions, response log. NOT SENT. Human review, actual identity/funding/conflict declarations, venue determination, archive and approval require author action. |
| **S minor rounding** and K half-up concern | Explicit exact half-up and truncation tests. P05 nearest 4260–4266, truncation 4257–4262, union 4257–4266; no exact-half integer tie. P06 nearest 129–130, truncation 130–131; conservative upper flag bound recomputed using 131. |
| **S minor survey minority criterion** | Explicit strict majority iff lower > 1/2, minority iff upper < 1/2. Under symmetric restrictions that permit perfect reporting/equal response, observed share allows a majority, so failure to prove a majority cannot prove a minority. |
| **S minor capture** | Clarified potentially cumulative count, mixed offer/start events, and lack of exact cohort period. Capture is a conditional floor with no empirical plausible range; no alignment claimed. |
| **K minor stress gamma** | With union rounding, perfect reporting, Γ=10, c=.75, no response floor: 12.26–96.37%. Reported in abstract. |
| **S/K minor figure and notation** | Kept one central frontier figure with explicit “not a confidence interval” label; removed broad interval figures and deleted ambiguous count-heavy tables, retained technical source. Encounter probability denoted e_f. |
| **S/K reporting checklists** | Formal STROBE compliance dropped because no original participant-level observational design; independent reporting-gap map and AAPOR source-disclosure readiness in supplement. |
| **S/K minor internal markers** | Consolidated status: clear controlled-review first-page notice and two-word running status, not a supposed submission. Keep until authorized; no false authorship. |

### Specific Sonnet recount clarification

The actual M14 loss axis is L = {0.1, 0.5, 1, 2}, not 2.5. The 72 cells in the frozen `public-package/expected/incentive_hulls.csv` are 4 loss levels × 6 q levels × 3 f levels. Exact strict discouragement is 0, 0, 4 and 8 cells respectively: 12/72 total. The q=.75, f=.05, L=1 example has upper endpoint exactly zero (within stated numerical tolerance), so is excluded from *strict* discouragement; it has ties, not positive gain throughout. Kimi's recomputation is consistent with the distributed data. The paper no longer presents the count as a result.

### New conditional findings

- For known item-response fraction a≥α, at fixed respondent prevalence z a feasible frame prevalence satisfies p≥αz and p≤1−α(1−z). Combine with selection-ratio bounds by max/min. Both endpoints are attainable via explicit response risks under the symmetric restriction (or closure cases).
- With full frame coverage, perfect reporting and α=.8, the population lower bound is 52.92%; at c=.9 a response-only strict-majority threshold is α>83.98%. P05 does not supply α or c.
- The all-truth matched pedagogical training example depicts slack and binding capacity: with capacity 120, mentored hires rise 30→60, other hires stay 40, all retained rise 53→83. With capacity 50, mentored hires rise 21.43→30, other hires fall 28.57→20, and total retained rises 37.86→41.50. These are expected masses under a stipulated allocation rule, not empirical market estimates. The intervention changes qualification and retention, not claim accuracy or outside parameters.
- P09's published verification rules explicitly limit verification to the reported facts of training and outcome; service quality and mentoring competency are outside its definition. This is relevant positive procedural context, not independently verified implementation.

## Executable evidence

The source archive preserves the 20-file frozen M14 public companion and the M15 computational layer. The M16 extension independently enumerates compatible rounded count sets, verifies endpoint feasibility by constructing response risks and checking binding constraints, checks the conservative employer flag cap, reconstructs trained/untrained mass allocations, checks zero capacity and verifies all new LaTeX value bindings. The semantic mutants must execute, produce outputs, and fail the independent checker; fresh numeric CSV/TeX outputs must be byte-identical. These are verification gates, not empirical validity or a claim about a private campaign.

## Next decision

A further AI revision can help polish the manuscript, but the scientifically binding gates now depend on obtaining authorized historical source captures, primary instruments, aligned data, author and funding disclosures, right of factual response and human review. M16 does not publish, send or certify any of those items. See `SOURCE-AUDIT.md` and `RELEASE-READINESS.md`.
