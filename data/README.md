# Evidence dictionary (v0.1.0)
CSV inputs are UTF-8. sources.csv: source identifier, type, directly resolvable public URL or private Library source ID, retrieval date, description and scope. observations.csv: one numeric reported/illustrative claim per row; the locator specifies original timestamps, line ranges or page lines; unit, period, population, evidence_class, allowed_use, qualification are mandatory. claims.csv: hypothesis status register, both stakeholders' source locators, additional source, evidence needed. A source confirming a statement was made is not independent proof of the underlying alleged fact. Snapshot pages may change; numbers are frozen as transcribed on 2026-12-26, not fetched at execution. Original transcript files were read in the conversation; this bundle contains only paraphrases, IDs and locators, not full transcript bytes or hash attestations. Later custodian must archive raw evidence with hashes, verify captions against audio and verify public-page extraction. Web public page lines are retrieval locators rather than durable anchors; preserve date and exact URL. 
CRIT and ANTON observations are claims, not independently established numbers. Public Habr descriptors are as displayed and not comparable salary estimates against 2R successful cases. HH endpoint is a future source; no credentials or queries included. No raw personal data, prices for named individuals or personal account identifiers collected. Sources were already viewed before the proposed preregistration. See protocol section 4.

## M2 additional evidence
`industry-benchmarks.csv` has separate IDs, retrieval URLs/locators, populations, units, periods, evidence classes, restricted model uses and caveats. `industry-context.csv` has qualitative observations and non-transferable limitations. `config/parameter-provenance.csv` classifies reported anchors, external references, unobserved model assumptions and unidentified estimands. No survey responses or fabricated individual records. No population placement estimate from HH stocks or Practicum's selected-group report. See the M2 model contract for exact uses.

## M3 stakeholder evidence
`m3-stakeholder-evidence.csv` and `m3-stakeholder-context.csv` separately capture a mentor's published rebuttal, accessed 2026-12-27. The reported counts are approximate cross-sectional stocks, not complete cohort trajectories. No private CRM evidence or embedded images were audited. The model's numerical stress scales are declared separately, not calibrated provider parameters. Acknowledgments and denials are not estimates of prevalence or verification of actual moderation.

`m3-advertised-tariffs.csv` is a late supplementary documentary snapshot of the public Go tariffs on the mentor's own site retrieved 2026-12-27. It verifies advertised price structure (not actual transactions); same interested source, not independent outcome confirmation. Its public page currently gives longer advertised time ranges (3–5 months with experience and 6–8 without) than the previously cited wording in the rebuttal. The site says post-payments are percentages of successive salaries after employment. This file is **context only**, excluded from `run-m3.R` inputs; M3 uses lump-sum contingent payments and cannot represent these installment cash flows. A future amendment can add multi-period payment contracts and salary/collection histories without silently reinterpreting M3.

### M4 comparator evidence (2026-12-27)

m4-comparator-sources.csv registers all eight requested URLs, specialty, access, section locator, normalized public claims and limitations. m4-comparator-tariffs.csv records 27 explicit advertised formulas (some ambiguous or time-limited, explicitly flagged). No missing tariffs are invented. Upfront and monthly amounts are RUB; total_salary_multiple is total advertised multiple of one salary base, *not* a monthly percentage or collected amount. term_months_min/max refer only to specified postpayment period; NA means not stated, zero means none. Net, net base, unspecified and none are distinct. No inference about dishonesty from prices or ambiguous terms; only one page explicitly describes fabricated experience as an offered practice, not observed student conduct. Do not infer platform membership, causal effectiveness or prevalence. The Go tariff register remains the exclusive tariff input to M4; comparator runner produces conditional nominal arithmetic only.

### M4 wave 2 comparator evidence (2026-12-27)

- m4-wave2-sources.csv: all 15 requested URLs plus navigated public source locators, access and completeness status; C09–C23 extend the original C01–C08 IDs without mutating their snapshots.
- m4-wave2-tariffs.csv: 69 records, of which 66 contain full advertised nominal formulas (including cached or mixed-currency terms) and three are starting-price-only. upfront, recurring_fee and advertised_price_floor are amounts in fee_currency. Unknown is blank/NA; zero is explicit absence of the corresponding modeled fee. A partial price floor is **not** an upfront amount. recurring_months is zero for no recurring fee, unknown for variable duration, or explicit fixed schedule. salary_basis preserves distinct income definitions. total_multiple is the sum of rates on equal-salary months, or the multiple of one salary base or salary increment. rate_schedule is a semicolon-separated coefficient vector where stated; the postpay_kind differentiates a per-earned-salary sequence from installments of a fixed offer-based amount. parts_min/max are counts of specified installments, not automatically months. job_loss describes the published rule, with unknown where not established. status determines eligibility for conditional arithmetic.
- m4-wave2-claims.csv: 25 numeric claims from public promotional pages and a platform listing; labels and denominators preserved, no pooling or calibration.
- m4-wave2-observations.csv: 13 qualitative observations, with distinct source locators and restrictions. Payment terms, explicit practices, marketing and platform links are separate claims; no person is classified as honest/dishonest.

The full initial and second comparator waves contain 23 requested websites; 93 complete nominal tariff formulas (27 + 66) plus 3 incomplete starting-price entries. These are counts of advertised formulas, not distinct mentors or available contracts. The five Go tariffs in the original M4 input are additional and unchanged. Missing personal websites are an explicit sampling limitation. See docs/M4-WAVE2-EVIDENCE.md.

### M5 evidence (2026-12-27)
The six `m5-*.csv` inputs are frozen public-source transcriptions and anonymous
roster-card positions, not individual-level student records. Counts in
`m5-roster.csv` are advertised memberships, may overlap, and must not be added
as a headcount. A missing displayed link is not proof of website absence.
`m5-roster-matches.csv` distinguishes direct link matches from cross-category
labels; `m5-profile-tariffs.csv` records three recovered profile price menus.
`m5-labour.csv` and `m5-demand.csv` distinguish survey salaries and vacancy
snapshots. Refer to docs/M5-MODEL.md for permitted use; imputed menus are
simulation variables only, not evidence. All M0–M4.1 evidence retained verbatim.

### M6 methodology (2026-12-27)
`m6-method-sources.csv` registers methodological references on partial identification, not mentoring market data. The six `config/m6-*.csv` files contain explicitly synthetic assumption levels and OAT design, not observed class-specific restrictions, fees, probabilities, or penalties. M6 reads the validated M5 output and exact evidence/design snapshots, and retains the original public-source evidence unchanged. See `docs/M6-MODEL.md`.

### M7 methodology (2026-12-27)
`m7-method-sources.csv` contains methodological and conceptual literature, not new mentoring-market data or empirical calibration. Four `config/m7-*.csv` files declare synthetic dynamic assumptions, a fixed three-box policy experiment and OATs. M7 admits complete M5 and M6 results, checks M6's source/design correspondence and all paired cell bounds, then uses their common feasible parameter restrictions. It neither augments identified provider conduct nor imputes real misconduct prevalence. See `docs/M7-MODEL.md`.

### M8 methodology (2026-12-27)
The M8 method-source register covers Halton exploration, robust decision making and minimax regret as methodological motivation only; no new conduct, prevalence or financial outcome evidence is introduced. The context and search registers define synthetic structural stress and deterministic exploration. A stakeholder assertion of universal instruction in résumé fabrication is a hypothesis, not a row-level classification or public-source observation. No individual mentor is labelled. Zero and 1% initial W capacity are distinct counterfactual scenarios, not measurements.

### M9 evidence and methodology (2026-12-27)
The M9 evidence register separates Nazarov's publicly stated advocacy, the platform's self-reported survey and its stated commercial-service model from Spence's signaling framework. These are contextual evidence, not independent estimates of mentor or mentee conduct, screening, retention or causal outcomes. M9 reuses the admitted M5 domestic specialty salary/tariff/exposure scenario anchors. All M9 behavioral, competence, screening, discovery, resource cost and economic terms beyond those anchors are explicit synthetic levels; no person is labeled. See docs/M9-MODEL.md and Amendment 008.

M10: `m10-evidence.csv` records primary theoretical and international labor-market literature motivating asymmetric signals, feedback and skills-first hiring. It is not quantitative calibration; the M5 input receipts, M9 definitions and M10 explicit scenario registers remain the governing inputs.

### M11 empirical synthesis registers

- `m11-observations.csv`: public source-reported aggregates with units, locators, source class, rounding and transport restrictions. Source publication does not independently authenticate a claim. HSE attempted and classified observations are separate.
- `m11-estimands.csv`: fifteen target quantities and their logical bounds (blank for quantities without a specified finite numeric bound), all NOT_IDENTIFIED.
- `m11-hypotheses.csv`: nine original hypotheses preserved without promotion, plus three conditional mechanisms. No person-level labels.
- `config/m11-axes.csv`: frozen stress-design assumptions, including gamma=0 denoting unrestricted response-selection closure; not a probability distribution. Source-role restrictions are executable.

### M12 claim-level evidence ledger

- `m12-claims.csv`: atomic scoped hypothesis, document content, attributed account, inference, arithmetic or conditional-model proposition plus safe wording and limitation. H01–H12 keep their inherited target statuses separately.
- `m12-evidence.csv`: source producer/family, current or carried access, observation and caveat, optional exact result row, field/value and domain. Current-document verification is verification of content only. Model witnesses resolve to actual M11 artifact values and eligible counts.
- `m12-links.csv`: typed claim–evidence edge and alignment explanation. No source count compensation for missing causal or target-frame evidence. Separate contrary accounts from real-world refutations.
- The registers are private working materials; public draft projection excludes private transcript locators, historical inaccessible accounts, and factual assertions of unverified wrongdoing. The output's receipt and release gates do not establish external source authenticity or authorize publication.

### M13 adversarial review / disclosure boundary

- `m13-review.csv`: one critique, disposition, revision and residual per inherited claim. Private working register; do not publicly distribute.
- `m13-public-claims.csv`: 26 approved-for-draft-only public sentences and their limitations/source IDs; no individual commercial menu, private transcript, or historical inaccessible account excerpt. `m13-public-sources.csv`: seven public-content sources and three methodological prompts. The renderer consumes these two byte-locked registers rather than predecessor private prose. A wording update requires explicit review and updating both production and independently checked locks.
- All source identifiers are for published content, not authentication. Both M13 empirical sensitivity and draft-policy sensitivity are deterministic, not probabilities of competing stories. The receipt covers 143 files but cannot substitute for external source custody and human review.

### M14 public data boundary

The public-only `public/m14/anchors.csv` contains seven re-inspected aggregate values with units and source IDs, not underlying records. `public/m14/sources.csv` records public URL, scoped paraphrase, locator and inspection date. All model assumptions, public prose, input tables and scripts are on the strict reviewed static allowlist. M14 private admission verifies M13's actual inherited chain and compares all reconstructed fields; private receipts and earlier model outputs are excluded from public export. No new empirical calibration or person-level classification.
