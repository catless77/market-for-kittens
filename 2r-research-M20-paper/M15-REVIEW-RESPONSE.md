# M15 review response — first AI-assisted review

**Date:** 2026-12-27  
**Baseline:** M14 paper source at repository commit `a60308e452fb731e89fd366dadc9ba9d865504db`.  
**Disposition:** substantive review revision, **not an approved release**. The revision is a sibling manuscript package; the M14 repository checkout and frozen public companion were not modified.

## Editorial positioning

We accept the principal diagnosis: the original manuscript's algebra is established partial identification and the available public aggregates do not identify the fifteen actual empirical targets. We do not defend the paper as a new general econometric method, nor treat mathematical reproducibility as external validity. The revised manuscript is positioned as an applied identification-frontier case study. A stronger empirical venue would still require new, aligned data.

| Finding | Disposition | Concrete change / remaining gap |
|---|---|---|
| Textbook/Manski bounds without narrowing restrictions | Addressed analytically; empirical calibration open | Sections 3.1–3.3 derive strict majority, exposure-threshold and ATT-sign frontiers. Explicit bounded untreated outcomes, comparison-transport sensitivity, MTR and directional MTS distinguish mathematical narrowing from empirical justification. No transferable baseline located. |
| Arbitrary policy grid-cell mass | Addressed | Removed the “12 of 72” abstract and main-text claim. Robust deterrence is the continuous boundary `(q-f)L > Amax`; comparative statics and counterexamples replace grid mass. |
| Inflated source-deletion combinatorics | Addressed | Main text gives minimum source dependencies and explains source loss as evidence availability, not robustness to sampling. Enumeration remains only in the frozen audit companion. No “10,420 rows” or private mutation counts are invoked as evidence of substantive contribution. |
| Thin incentive model | Addressed at a conditional modeling level; equilibrium open | Joint delivery/credential packages, placement-conditioned fees, booking exposure/visibility, promotion spend, true and erroneous employer rejection and learner remedies. Four-action strict-best-response condition and joint-deviation witness; employer screening comparison with separate miss/false-rejection costs. Not a solved signaling equilibrium or actual policy ranking. |
| Sparse literature | Addressed for bounded draft | Established partial identification, contaminated data, selection sensitivity, monotone response/selection, experimental credentials and skill signals, direct résumé-deception research and enforcement-error theory. References expanded from 12 to 27; targeted, not systematic review. |
| P06 secondary provenance | Partially addressed, open | Corroboration in Kommersant; both reports are of the same HH survey, not two samples. HH's 2019 source is distinct and excluded as an anchor. Exact 2025 official questionnaire/release not located. |
| Claims about private qualification | Addressed | Removed claims about private modeling/semantic mutants from paper. M14 public-only package retained unchanged. New M15 calculator and separate independent checker, fresh output comparisons and an executable six-mutant negative-control suite distributed in the source package. |
| Repetitive caveats | Addressed editorially, not by weakening scope | Shared scope in Methods and Limitations; cut repeated grid-count and private-work disclaimers. Locally necessary event/denominator distinctions and controlled-release status retained. |

## Principal new analytical results

- Survey: with perfect reporting, full coverage requires response-risk ratio bound below approximately 1.9543; equal response risks require coverage above approximately 75.58%. These are strict conditions for a majority within the assumed model, not claims about actual bias.
- Employer: at the weakest compatible count, 129 of 200, under arbitrary dependence and unknown total volume, a maximum exposure cap of 64 or 12 per firm suffices to force flagged-exposure prevalence above 1% or 5%, respectively. With 20,000 total exposures and a cap of seven flags per positive firm, the largest compatible count (130) yields an upper bound of 4.55%. Unique-applicant verified discrepancy prevalence remains unidentified.
- ATT: for N=5,000 and K=2,602 aligned captured successes, the untreated upper count must be below K for strictly positive sign. With full capture a lower baseline of 55% gives a negative upper bound, but capture floor 80% allows a positive upper bound. MTR alone supplies weak non-negativity; positive MTS supplies a lower, not upper, counterfactual bound.
- Joint incentive witness: compared with the reference package, the two distinct unilateral deviations have incremental contribution -0.177 and -0.134, but the joint deviation has +0.148. The interaction is +0.459. This illustrates the failure of marginal deterrence tests within a deliberately constructed four-package comparison.

## External evidence search

Search conducted 2026-12-27:
- Exact HH survey terms in Russian, including 65%, 200 employers, 2–15 September 2025, and October 2025 publication, using domains hh.ru and broader search. CNews: https://www.cnews.ru/news/line/2025-10-15_nakruchennyj_opyt_v_it . Secondary corroboration: https://www.kommersant.ru/doc/8121289 . A direct HH source found for 2019 (https://hh.ru/article/25757) is a different survey with 232 respondents and cannot replace P06.
- A potentially relevant 2025 Yandex Practicum–HH report uses 2024 junior resume/vacancy records and interview invitations: https://practicum.yandex.ru/promo/work-guide/konkurenciya-v-it/ . It is not a six-month employment-start counterfactual for comparable untreated 2R entrants. No defensible transport bound is adopted.
- Literature sources include DOI records, publisher abstracts, and institutional bibliographic records. A full systematic search or full-text quality appraisal was not performed. No external empirical rate is transferred into our calculations.

## Reproduction and release state

Run from the extracted source package:
```sh
make verify
make reproduce
make frontier-reproduce
make frontier-mutants
make paper
```

The independent public M14 checker verifies its frozen baseline, the M15 checker verifies new generated outputs and manuscript-value bindings, and all six executable M15 semantic mutants must be rejected. Review and source packages remain controlled candidates. Public disclosure authorization, human peer review, source authenticity, primary questionnaire, comparator evidence, author/funding/conflict declarations, factual-response opportunity and reuse rights are still open.

## Next empirical milestone (not claimed complete)

1. Establish exact definitions and dates of P03/P05 cohorts, item denominators, coverage and response mechanisms; obtain an independent aggregate audit.
2. Seek the HH survey instrument, fieldwork details and raw aggregate count tables. Collect exposure and flag caps with deduplication and adjudication protocols.
3. Obtain mature comparable junior employment-start cohorts, outcome capture and follow-up. Declare acceptable transport uncertainty before outcome inspection.
4. Obtain aggregate realized fee/booking/ranking and verification-error evidence if lawful and available; do not infer platform or learner behavior from the hypothetical model.
5. Freeze the resulting evidence register and determine whether any frontier can actually be crossed. If not, report the exact unresolved constraints and retain nonidentification.
