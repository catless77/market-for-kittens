# The Market for Kittens III — III-M03
## From successful cases to identifiable learner outcomes: public statistics, missing cohorts and the review funnel

**2026-12-28 · Research milestone · Source-level empirical observation; no cohort-level outcome estimate**

### Abstract

The marketplace's public statistics page displays 2,609 cases and explicitly restricts the statistical corpus to confirmed offers. A platform-channel announcement describes voluntary review participation and exclusion of older data. These are new direct observations of the source's declared selection, not evidence that any particular review is false, any specific dispute was mishandled, or any learner population has a known placement rate. The denominator and independent outcome labels required by III-M02 remain unavailable. We extend its exact finite missingness frontier to an independently capped incomplete cohort and to fixed cohort sizes with independently constrained outcome and visibility margins. A second identification result separates total review visibility from visibility among submitters. Enumerated constructed worlds show that the same public reviews are compatible with opposed post-submission patterns. We specify the minimum aggregate evidence required to narrow the bounds, without treating marketing figures as audited cohorts or attributing selection to misconduct.

## 1. Exact subject and scope

Entry repository HEAD: `79f50ef` (clean; III-M02 installed). M02 manifest SHA-256 `c4577f9ed1684915e2480e0027914ebb67c247d6d10173f31792aa58c64bcc32`; all 24 entries verified. M01, I-M20 and II-M38 remain immutable antecedents via M02. M03 copies **only** M02's exact mathematical model into evidence/; its digest is bound locally and by the predecessor manifest. No new Paper II dynamic engine or parameter calibration occurs here. Primary H1/H2 definitions, times, units and proposed 5 pp margin remain M02's, subject to independent review before outcome collection. This is a prospective supplemental method, not externally registered or ethics-approved.

Read-only, purposive web search and original-source text inspection only. No account login, submission, contact, participant recruitment, archive scraping, restricted access, collection of identifiable review-author details or case records. Source texts are paraphrased; no independent bilingual human review. M02's specific complainant transaction and attachments remain unauthenticated. No legal or causal assessment. These retrievals are not a representative survey of other independent sources or a statement that no further data exist.

## 2. New evidence from the platform's own public descriptions

### 2.1 Current statistics page (P16)

[2R employment and salary statistics](https://2r.ru/statistics), inspected 2026-12-28, displayed update date 2026-12-28. Its introduction, methodology and FAQ give the following:

| Metric | Displayed |
|---|---:|
| Cases in the statistics | 2,609 |
| Headline average training-to-offer time | 5 months |
| Headline median offer, gross | RUB 290,000 |
| Median time from start to offer | 140 days |
| Median first-job offer | RUB 265,000 |
| Displayed case mix: no experience / experienced / stack change | 58% / 33% / 9% |

The page describes an inclusion restriction to confirmed offers and reports manual verification. The FAQ identifies the offer receipt as the verified event and defines duration from training start to first offer. The methodology also describes real employment in its inclusion wording. We cannot independently establish whether all cases are actual starts, how multiple offers/learners are deduplicated, the per-statistic sample sizes, cohort maturity, or exact filter periods. "Case" is not necessarily one unique paid first engagement. The displayed medians and mean concern the page's selected dataset; mean and median differ by definition, and no raw data or computation are authenticated. The experience mix describes the displayed corpus, not necessarily everyone buying mentoring. No calculation assumes that the 2,609 cases are H1 or H2 records, a denominator, or even a verified lower count of day-180 starts.

The site deliberately documents its inclusion condition, which is informative rather than a presumption of deception. It may be useful for summarizing offers represented in that source. It cannot alone identify placement probability for all learners, the fraction who never obtain offers, the unconditional distribution of time to offer, the effect of mentorship, or the review visibility gap. A published offer is also not synonymous with a paid work start or durable employment (Paper II distinctions).

### 2.2 Earlier platform statements (P17 and P18)

The dashboard announcement, [post 3672](https://t.me/m0rtymerr_channel/3672), was read in its [public channel context](https://t.me/s/m0rtymerr_channel?before=3683), which labels it a forward from the reviews channel. The announcement reports 1,205 cases then, explains that some learners do not submit reviews and early cases lacked salary/time data or comparable verification, and describes updates tied to newly published reviews. The exact publication date and later rule versions were not established. The named historical 1,205 and current 2,609 are not aligned cohorts; no growth, attrition, conversion or retention statistic derived from their difference.

A separate [post 3244](https://t.me/m0rtymerr_channel/3244), read in [channel context](https://t.me/s/m0rtymerr_channel?before=3250), described the linked channel as limited to offer-bearing reviews at the time of its announcement. This is a source-specific publication rule for one channel, not proof that all reviews across the marketplace were or are restricted to successful cases. It is compatible with distinct channels and the later publicly described no-offer and negative-review paths in M02. The timing relative to the individual dispute and the historical bot remain unknown.

Both sources belong to one platform-related family, not independent outcome witnesses. They support an investigation of voluntary reporting, stage selection and temporal differences in methodology, without establishing platform-wide review mistreatment.

### 2.3 Other public descriptions (P19, P20)

The [mentor recruitment page](https://2r.ru/become-mentor) repeats claims about verified outcomes and describes a dispute-resolution process for negative reviews, while displaying advertising statistics drawn from results. Its design and stated checks are not independent validation of transactions or implementation. The [platform article on career support](https://2r.ru/blog/articles/kursy-s-trudoustroystvom-v-it-kak-rabotayut-garantii-i-na-chto-smotret-pered-obucheniem) describes the statistics page as verified offers and argues that contingent pay aligns the mentor with employment. It also contains a comparative placement claim about other education providers without an independently audited comparable frame in the inspected text. Neither comparative rate nor universal incentive claim is admitted. Fixed fees, delivery costs, contingent trigger, collection risk, refunds, and publication effects all matter in Paper III's later contract analysis. This is an attributed economic hypothesis rather than measured mentor behavior.

### 2.4 Evidence table and admissibility

| Proposed inference | Disposition |
|---|---|
| Source presents a selected corpus of confirmed offers | Direct stated-method observation |
| Selected reported salaries and times are independently accurate | Not established; no data audit |
| All trainees get offers, or offer fraction exceeds a given threshold | Not identifiable |
| Displayed duration equals full-cohort time to offer or actual start | Not identifiable |
| Every official surface excludes failure or negative feedback | Not established; contradicted as a universal stated-policy claim by M02 |
| H1/H2 real-cohort direction or magnitude | Blocked: no aligned roster or authenticated cross-tab |
| Moderation specifically caused a gap or settlement was improper | Not identified; no case adjudication |

`data/public-dashboard-observations.csv` records only the displayed metrics and one announcement count. It is intentionally not an outcome table; none of those numbers enter the model or the constructed sensitivity examples. Source IDs and locators are in `data/source-register.csv`. M03 admits zero cohort tables for H1 or H2.

## 3. Identification: four distinct questions

Let T be time from enrollment to first offer, with T=∞ if no offer is ever obtained; define start, employment at a deadline, and retention separately in Paper II's terms. The distribution of T among published, validated offer cases is conditional on both a finite observed event and successful selection. Even if measurements within that selected dataset are exact, it is not the marginal distribution of T for the target cohort. Given only a finite selected list with no total cohort or capture information, adding arbitrarily many unobserved no-offer units makes cohort success arbitrarily low and the full cohort median T infinite; adding unobserved successful units can instead make success arbitrarily high. Neither construction changes selected rows. If the cohort is fixed and its members known, the bounds narrow, as in M01. This logical result is not an estimate of actual outcomes.

H1 and H2 ask different descriptive questions than offer distribution. Retain the M02 definitions:
- H1: verified target-work start by day 180 versus no such start; any linked official review visible at day 210.
- H2: unresolved versus financially resolved at initial submission of independently authenticated and content-admissible unfavorable feedback; visibility at submission day 30.

Neither is a causal treatment effect. H2 counts initial adverse submissions, not all learners and not the entire complaint funnel. Both require units, horizons, eligibility and surfaces aligned before outcome access. M02's full/partial-frame gate remains in force. M03 adds methods for *certified* external bounds; an uncertified guess about unseen units is a sensitivity assumption only, never a population result.

## 4. Contribution A: a sharp bound for an incomplete frame with certified omission cap

Write x for the M02 3×3 count table with G1/G0/GU rows and public/not-public/unknown columns. Suppose each observed unit is distinct and belongs to the target cohort and all known labels are correct; both known groups nonempty. The true but unseen count m is bounded by an external U≥0. Missing members have both labels unknown; no assumption about missing-at-random.

For a fixed m append m to x[GU,PU] and use M02's exact compatible-completion interval. Let its lower and upper endpoints be L(m), U(m) (the function U(·) is distinct from the count cap). As m increases by one, append a public G1 unit to a maximizing completion: its publication fraction cannot decrease and G0 is unchanged. For a minimizing completion append a nonpublic G1 unit, which cannot increase the gap. Thus intervals are nested in their extrema and the sharp endpoints over all integer m≤U occur at m=U. Endpoints remain attainable, though not every real intermediate value need be attainable. If no omission cap is externally supportable, the sharp closure is [-1,1]: append arbitrarily many units toward opposite group/publicity combinations to approach either endpoint. Finite endpoints need not be achievable when known contradictory labels exist. An unsupported cap is not a census.

For the synthetic verified subset of 100 units used in run.R, G1 has 40 visible and 20 not visible; G0 has 10 visible and 30 not visible. The observed subset gap is 41.67 pp. After allowing unknown omitted units:

| Omission cap | Sharp interval (pp) |
|---:|---:|
| 0 | +41.67 to +41.67 |
| 20 | +16.07 to +51.43 |
| 32 | lower +5.52; still materially positive |
| 33 | lower +4.73; practical direction unresolved |
| 50 | −7.14 to +61.14 |
| Unbounded | closure −100 to +100 |

The first cap at which a >5 pp conclusion no longer follows is 33 (model-generated finite integer breakpoint). A bounded omission cap is only one possible source of information, not a basis for asserting that 33 units are omitted in the real case.

## 5. Contribution B: sharp partial identification with separately audited margins

Sometimes a neutral custodian can release an independently reconciled total N, group-total interval [gL,gU], and total-public interval [rL,rU], without disclosing linked personal rows. These must refer to the same M02 population and cutoff; no implied full data if only one platform is reporting unlinked reviews. Let x be the correctly classified subset; append N−sum(x) to its twice-unknown cell. For each integer g in the first interval and r in the second, g is G1 total and r is total visible, with a final 2×2 table determined by z=G1 visible:

    c = (z, g−z, r−z, N−g−r+z).

These four capacities correspond to G1/public, G1/nonpublic, G0/public, G0/nonpublic. Each partly classified unit has a set A of compatible cells (one, two or four), exactly as encoded by the 3×3 input. For every nonempty subset S of the four cells, the number of records whose entire allowed set is contained in S cannot exceed the sum of capacities in S:

    d(S) = sum_A x_A * 1[A ⊆ S] ≤ sum_{j∈S} c_j.

Necessity is immediate. For sufficiency, expand each final cell into c_j seats and connect each unit to every seat in its allowed cells. For any set of units, let S be the union of their allowed cell types. All those units are counted in d(S); their available seats have exactly the capacity sum over S. The inequalities imply Hall's matching condition, and hence a matching of every unit to a compatible integer seat. The reverse implication also holds. This is an application of standard integral bipartite matching, not a novel matching theorem.

There are only 15 nonempty subsets of four cells. Each inequality is of form A*z+B≥d, with integer A ∈ {−2,−1,0,1,2}. Together with ordinary nonnegative-cell bounds, lower/upper integer restrictions constrain z to an interval; if empty, the paired margins are incompatible. If no g,r pair is feasible, report INCONSISTENT and investigate provenance; do not silently adjust the data. If a feasible completion has g=0 or g=N, the gap may be undefined; withhold classification rather than condition away the empty group.

For nonempty groups the gap is

    Δ(z;g,r) = z/g − (r−z)/(N−g) = (Nz−rg)/(g(N−g)).

At fixed g,r it is increasing in z. Evaluate each integer interval's endpoints, then take the global extrema across all feasible margin pairs; by matching sufficiency all candidate endpoint tables are attainable. This gives sharp finite bounds even when known labels and aggregate margins overlap, without treating overlapping observations as independent. Model outputs two final cell-count witnesses, not private individual assignments; the matching proof establishes existence. Exact 5 pp classification compares integer-valued cross products for *all* feasible endpoints; numerical display/endpoint selection uses ordinary double precision. Counts ≤1,000,000 maintain exact integer products below 2^53. The implementation refuses more than one million g×r pairs; this is a computational limit, not a domain constraint on true market sizes. It is not a statistical likelihood or confidence interval. Certified margin intervals must cover all true possibilities; if they are confidence sets or estimates, design separate joint coverage/uncertainty procedures.

Same 100 synthetic verified subset, N=150, with different aggregate evidence:

| Additional margins | Identified interval, pp |
|---|---:|
| Total size only | −7.14 to +61.14 |
| G1 between 85 and 95 | −6.79 to +61.14 |
| Total visible between 55 and 65 | −3.35 to +60.00 |
| Both intervals | −3.35 to +49.32 |
| Exactly G1=90 and visible=60 | +11.11 to +38.89 |

In the last scenario, each compatible completion has a materially positive gap; it still does not identify a causal mechanism or any real platform gap. As a consistency test, fewer than 50 visible units is impossible because the verified subset itself contains 50. Any release of exact marginals or suppressions must undergo privacy risk assessment and avoid differencing attacks; aggregated bounds can be used instead.

## 6. Contribution C: separating total visibility from post-submission visibility

For aligned cohort group i, N_i units, S_i distinct submitters within a specified cutoff and V_i with linked review visible at the specified time. Assume valid nesting V_i⊆S_i⊆N_i. It must be independently verified that every visible record has a corresponding submission in the declared process and scope; external/alternate routes make this assumption false unless included and linked. No assumption of independence: the identity

    V_i/N_i = (S_i/N_i)(V_i/S_i)

follows from counts when S_i>0. If only N and V are known, submission counts can vary over [V_i,N_i]. If S_i is known only in [s_iL,s_iU] with s_iL>0, the sharp gap among submitters is

    [V1/s1U − V0/s0L, V1/s1L − V0/s0U].

This follows from monotonicity of each fraction in its denominator and attainable nested integer subsets for each group. If either feasible submission group may be empty, no gap classification. Assumes independent feasible denominator ranges for each group; jointly constrained totals would need a different solver or narrowed feasible set. This statistic is visibility conditional on submission, not a direct measure of platform moderation decisions. Timing, admissibility, withdrawal, suspension, removal, alternate channels and policy versions remain competing pathways. H2 is distinct (adverse submissions and prior settlement); do not substitute the H1 submitter statistic for H2.

Construct two groups each with N=100 and V1=60, V0=20; total visibility gap +40 pp in every world. Vary only the number of submitters, with all other visible counts fixed:

| S1 | S0 | V1/S1 − V0/S0 |
|---:|---:|---:|
| 60 | 20 | 0 pp (all submitters visible) |
| 100 | 100 | +40 pp |
| 100 | 20 | −40 pp |
| 60 | 100 | +80 pp |

The sharp interval with unknown submission counts is −40 to +80 pp. Thus even a strongly established H1 difference cannot locate selection between willingness/ability to submit and what happens after submission. With hypothetical independent submission intervals S1∈[80,90], S0∈[65,75], the conditional visibility gap is +35.90 to +48.33 pp; still no causal attribution. To test a *moderation* mechanism separately collect independently authenticated submissions, reason/time/withdrawal histories and adjudicated eligibility, and avoid using the decision under study to define the eligible set.

## 7. Empirical gate and next steps

See AGGREGATE-REQUEST.md and the empty data/aggregate-request-template.csv for the minimal evidence requirements. Human review must certify cohort construction, duplication/linkage, dates, censoring, eligibility, correct known labels, independent bounds, consent and confidentiality. A public count of posts/offers, selected testimonials, claims about total students, silence or inaccessible private records cannot meet those requirements. Do not mix H1 and H2, or classify a survey without a probability sampling/uncertainty design. M03's academic motivation follows conventional partial identification and online review selection research; these are not evidence about this platform's motives.

If a complete eligible frame or independently justified margins are released and properly reviewed, run the predeclared analysis and report any direction, including a tight equivalence interval, an opposite direction, or no identification. If not, retain EMPIRICAL_IDENTIFICATION_BLOCKED. No further web counting of offer testimonials alone can repair the lack of aligned coverage data. No outreach has occurred and no responses have been received. M04 may integrate the M38 dynamic career/contract model under *hypothetical* inputs without reopening H1/H2 or treating the advertised figures as calibrated estimates.

### Methodological references

- Manski, C. F. (2005). Partial identification with missing data: concepts and findings. International Journal of Approximate Reasoning 39(2–3), 151–165. DOI 10.1016/j.ijar.2004.10.006. Publisher-index abstract inspected; full article not obtained.
- Hu, N., Pavlou, P. A., Zhang, J. (2017). On Self-Selection Biases in Online Product Reviews. MIS Quarterly 41(2), 449–471. DOI 10.25300/misq/2017/41.2.06. Journal repository abstract inspected; we distinguish acquisition and reviewing decisions from additional platform-specific publication decisions.
- University of Michigan, Lecture 8, 2020, p. 3, Hall's theorem: https://websites.umich.edu/mmustata/Slides_Lecture8_565.pdf. Classical necessary and sufficient matching condition. Proof application given above.

## 8. Qualification

Base R only. Reproduce `make qualify` and `make mutants`. Independent record-level oracle explicitly assigns allowed final cells rather than implementing the Hall solver. It enumerates 9,687 exact and interval margin comparisons over 429 observed-size instances (all observed 3×3 compositions of one to three units with zero or one extra member when N≥2, all exact margins and four interval scenarios per instance). It checks infeasibility, undefined-group rejection, witness attainability, exact margin boundaries and large integer inputs. Bounded coverage checked against all completions for every omitted count up to the test cap (216 comparisons); nested submission checked against all admissible integer denominators in small cohorts (4,761 comparisons). Seven deliberate semantic perturbations rejected. These are bounded mathematical/computational checks, not empirical or independent human validation, nor a formal machine proof.
