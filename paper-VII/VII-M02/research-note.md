# The Market for Kittens — Paper VII, M02

## British Cohort Study feasibility qualification: constructional childhood play and later core computing occupations

**Disposition: DOCUMENTATION_QUALIFIED; EMPIRICAL_NOT_ADMITTED — AUTHORIZED ACCESS AND LINKAGE PENDING.** The British route is promising and now materially better specified. It is not a second empirical rejection equivalent to M01, nor a positive association finding. No BCS70 respondent data were obtained; no linked sample, occupation counts, individual prediction, or effect was estimated.

### 1. Evidence about prior life rather than taking a test

BCS70's maternal self-completion questionnaire of 1980 records children's spare-time activities at about age ten, long before the adult outcome. Its B1(a–n) grid maps to M84–M97 in file bcs_80_msc. Primary item M97 concerns constructional toys (the instrument gives examples including Lego and Meccano). This is a credible language- and programming-independent activity observable. The mother reports a single frequency category; it neither tests skill nor establishes motivation, aptitude, persistence over years, unsupervised initiative, or access to toys. There is no identified dinosaur-interest item.

The public [CLOSER data-file metadata](https://www.discovery.closer.ac.uk/item/uk.cls.bcs70/fe8438c4-1342-4f4a-a1a0-cf85a0d1731f) describe 14,870 cases, 316 fields and research case identifier BCSID. The [instrument](https://discovery.closer.ac.uk/item/uk.cls.bcs70/ef6d80b2-a79c-4530-a21c-16d7bb56b846/1) and variable linkage support the complete fourteen-item roster. The public margins reconcile three valid values (coded 1, 2, 3) and negative values (-3 not stated, -7 blank). Each row is a separate published item distribution; no person-level intersection is implied.

| Activity | Never/hardly ever | Sometimes | Often | Valid total | Valid share of file |
|---|---:|---:|---:|---:|---:|
| Constructional toys M97 | 3,573 | 5,453 | 4,566 | 13,592 | 91.41% |
| Books M86 | 947 | 5,094 | 7,552 | 13,593 | 91.41% |
| Museum M93 | 5,861 | 7,125 | 542 | 13,528 | 90.98% |
| Library M95 | 3,281 | 5,559 | 4,704 | 13,544 | 91.08% |
| Musical instrument M96 | 7,305 | 2,709 | 3,533 | 13,547 | 91.10% |

For M97, 26.29%, 40.12% and 33.59% of valid answers fall in the three categories. The exposure is nondegenerate overall, though not necessarily in a linked or stratified sample. The 1,278 invalid cases include 87 not stated, 190 blank and an arithmetic residual of 1,001 not shown in the category frequencies; its cause is not established. Do not relabel residuals as never playing or assume a routing category. Source URLs for each marginal are in source/published-margins.tsv. The latest [CLS response table](https://cls.ucl.ac.uk/cls-studies/1970-british-cohort-study/bcs70-response-and-missingness/) lists 14,870 age-10 and 11,261 age-30 participants; earlier sweep descriptions gave slightly different childhood totals. Here the exact 14,870 denominator comes from the item file itself. Neither sweep total is the linked sample.

### 2. New safeguarded route

M00/M01 noted that the contemporary activity-histories files suppress detailed occupational codes under safeguarded access and the detailed version is controlled. New reconnaissance identifies [SN7023](https://datacatalogue.ukdataservice.ac.uk/studies/study/7023), DOI 10.5255/UKDA-SN-7023-1, a separate historical occupational recoding deposit catalogued as safeguarded. Its [coding report](https://doc.ukdataservice.ac.uk/doc/7023/mrdoc/pdf/ncds_bcs_occupation_coding.pdf), pp.5–8 and 20–22, describes BCS70 cohort-member files at ages 30, 34 and 38 nominally.

| Age (year) | Reported coding input lines | Missing text lines | Difference: lines with text |
|---|---:|---:|---:|
| 30 (2000) | 19,084 | 9,943 | 9,141 |
| 34 (2004) | 12,211 | 4,203 | 8,008 |
| 38 (2008) | 12,211 | 4,714 | 7,497 |

The differences are arithmetic on the report's counts, not counts of unique participants, valid occupations, current work or linked baseline records. They cannot be combined across waves. Candidate file bcs6_occupation_coding_cm: B6SSOCC supplies semi-automatic SOC2000, B6SSOCS its score, B6VSOCC/B6VSOCS the counterpart from verification, B6ASOCC/B6ASOCS the fully automatic counterpart. The report describes lower-confidence suggestions going to manual coding and a 10% verification sample, not universal independent verification. Missing, invalid and conflicting codes remain unresolved. B6EMPSTA is used in socio-economic class coding; current employment and job identity require additional affirmative evidence. An inconsistent age statement in the report's input description also warrants checking provenance; its table labels alone cannot prove current main-job identity.

The fixed historical adult anchor is the [1999–2000 age 29–30 sweep SN5558](https://datacatalogue.ukdataservice.ac.uk/studies/study/5558), with SN7023 used only if its occupation represents a uniquely matched current main paid/self-employed job. Later age-34/38 occupations are separate possible longitudinal outcomes. No substitution for missing age-30 outcomes. Safeguarded is not open access: authorization, correct release, and link permissions must be obtained. In particular, SN5558's 2016 fourth edition changed some BCSID values; SN7023 was deposited in 2012. Current research-ID compatibility cannot be assumed and historical identifier linkage must not be reconstructed. Provider confirmation is a hard gate. A further possibility is the controlled SN9115 route with eligible authorization; safeguarded SN6943 v5 histories and their documented SOC2000 coding for later sweeps do not independently establish a suitable age-30 code.

### 3. Narrow occupation definition, kept separate from career success

Under the [official SOC2000 hierarchy](https://www.ons.gov.uk/file?uri=%2Fmethodology%2Fclassificationsandstandards%2Fstandardoccupationalclassificationsoc%2Fsocarchive%2Fsoc2000tcm771813161.pdf), freeze the candidate core definition as the union:

| Code | Occupational area |
|---|---|
| 2131 | IT strategy/planning |
| 2132 | Software |
| 3131 | IT operations |
| 3132 | IT user support |

These are all the units of minor groups 213 and 313. If a delivered variable genuinely preserves those exact SOC2000 minor-group codes and supports known missing/residual semantics, three-digit precision identifies the union (not individual roles) without broadening. Two-digit groups 21 or 31 do not. This mathematical mapping does not certify the actual delivered field. A noncore code must also belong to a verified complete code frame. Industry, managerial job titles, neighboring engineering occupations, unrecognized codes and generic aggregates cannot create core detections.

The proposed association endpoint is documented current main occupation at age 30, not lifetime entry, verified work quality, persistence, compensation, satisfaction, or career success. Explicit no paid work and recognized noncore current work are separate comparator states; unknown or absent anchor stays unresolved. D4 is a new exposure question, not a replication of D1's repeated reading. No aggregate measurement of career success or inference to a post-AGI market is possible here.

### 4. Feasibility planning, not power or observed prevalence

Retain M01's conservative safeguards: at least 100 ready core detections, 75 development, 25 validation; same comparator floors; at least 50 distinct core/comparator development clusters and 93 validation clusters each, and at most 20% unresolved in either partition. Cluster definition and completeness must be verified before an actual census. The 93-cluster requirement is a planning proxy from M01, not a power calculation. At a 25% holdout fraction, 372 independent core clusters produce 93 validation clusters in expectation, not as a guarantee.

For scale alone, under the deliberately optimistic scenario that all 9,141 nonempty age-30 text inputs are distinct, fully linked, ready persons representing independent clusters:

| Assumed core rate (not estimated) | Expected core cases | Expected 25% validation core cases |
|---|---:|---:|
| 1% | 91.41 | 22.85 |
| 2% | 182.82 | 45.70 |
| 3% | 274.23 | 68.56 |
| 4% | 365.64 | 91.41 |
| 5% | 457.05 | 114.26 |

This scenario is not a forecast and does not establish an empirical prevalence. At that hypothetical base, 372 cases correspond to 4.07%; actual linked coverage may make the required core prevalence much larger. The inherited floor of 25 is also necessary even if the stricter proxy were reconsidered in an independent design review. No relaxing either after observing support. Do not equate lines with people or infer nonemployment from missing text.

### 5. Disposition and next milestone

Documented candidate fields, official code-frame boundary, public-marginal variation and coding-input arithmetic qualify reconnaissance. Eight pre-count witnesses are still pending: legal authorization, pinned delivered release/headers, compatible identifier, unique link/cluster design, current-main-job semantics, exact full code frame including missing states, baseline context/denominator, and independent pre-count review with compliant private execution. The pre-access plan is locked locally after public margins became known; not an external preregistration. No individual row or linked aggregate was accessed.

M03 should obtain authorized releases SN3723, SN5558 and SN7023 and secure UKDS/CLS confirmation of linkage/semantics; exact raw fields and hashes must be mapped and frozen before reading respondent values. Then run the private coverage census and independently reproduce permissible aggregates. If there is no lawful and technically valid age-30 link, stop this route or approach an eligible controlled-access collaborator rather than widen the job outcome. If all guards pass, this qualifies feasibility only; a separately reviewed analysis/power/attrition plan must precede any association test. If real data cannot be obtained, pursue a prospective voluntary study with independently defined outcomes instead.

### 6. Reproducibility

This bundle contains transcribed public item marginals and coding-report facts (not archives or respondent rows), a source register, frozen candidate design, Python metadata audit, independent base-R arithmetic replay, paired numerical and readiness boundary checks, generated public aggregates, and hashes. The Python and R implementations share the same manually transcribed published inputs; the comparison is arithmetic correspondence, not independent data acquisition or empirical validation. The synthetic gate cannot certify genuine access, code quality or identity. Proof of source documentation is distinct from a data-dependent feasibility census. Raw microdata must never be put in Git or the Library; any screened output must comply with provider terms.

**Public recommendation today:** liking Lego or other construction toys as a child is interesting personal history, not evidence that someone will succeed or fail in IT. This milestone shows that a credible historical question may be testable without asking candidates to undertake an aptitude test. We have not shown that any such history predicts a particular career, let alone one in a hypothetical post-AGI economy.
