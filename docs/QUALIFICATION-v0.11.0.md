# M11 executable qualification receipt — 2026-12-27

**Disposition: M11_CONDITIONAL_IDENTIFICATION_SYNTHESIS_EXECUTABLE_QUALIFIED; EMPIRICAL_TARGET_IDENTIFICATION_PENDING.** This receipt qualifies actual local execution, not statistical calibration, external preregistration or publication.

## Baseline and custody

- Predecessor user Git commit `b9fc5fababebfd7aca25f270c61237e45059b846`, tree `b5865885d237cb135a9ad981a8d0e736850d2377`. Isolated staging commit `a5d086ef53fbe765e0d8852995903c1bc2a53090` has the same tree. No mutation or commit in the user's repository. Generated predecessor results consumed through read-only use of symlinked directories; qualification fixtures altered only temporary copies.
- Runtime R 4.5.3 (2026-03-11); base R, offline. C locale and en_US.UTF-8 locale both tested; outputs distinct directories. 90 actual input file size/MD5 receipts, plus inherited evidence/receipt chain admission. MD5 here detects byte correspondence to already generated input data, not malicious tampering resistance, provenance authentication or proof of authenticity of published statistics.
- M5 admission and M6–M10 predecessor M5 receipt chain, M7/M8 M6 receipt chain, M8 M7 receipt chain, original M0 source snapshots. M9 and M10 independent output verifiers rerun separately on actual predecessor results (53,963 and 11,865 checks respectively).

## Measured gates

| Gate | Actual execution |
|---|---|
| `make check-complete` | PASS 47,462 assertions across M0–M11 including 31 M11 |
| `tests/mutate-m11.R` | PASS 22/22 designated semantic mutants killed by the designated test/invariant |
| `tests/test-m11-admission.R .` | PASS 10 checks, including 8 required rejection cases and restoration |
| M11 full runs | PASS twice, actual prior root, both locales |
| `tests/verify-m11-output.R` | PASS 2,791 checks in each full run, no model code sourced |
| `tests/verify-m11-locales.R` | PASS all 19 artifacts byte-identical |

Full outputs: 441 survey rows, 15 outcome-missingness scenarios, 7 review-selection rows, 72 employer-incidence scenarios, 20 study missing-outcome allocations, 150 case-capture scenarios, 24 finite-design sensitivity rows, 82 empirical hulls, 228 model hulls, 84 facts, 44 preserved adversarial statuses, 399 separate policy rows, 4 source-exclusion rows, 15 unidentified estimands, 12 hypothesis statuses, 28 new source statements, 90 input receipts. Independent checker recomputes all empirical grids using selection-odds and corner enumeration, exhaustive integer case witnesses, forward employer inversion, marginal variance calculations, all empirical/model hull counts/statistics/extremal witnesses, raw matched M3/M4 and M5 contrasts, M9/M10 outcome contrasts from actual arrays, M10 pulse criterion, all fact counts and policy correspondence/flags. For older models it checks M11 synthesis against existing qualified summaries (not independently re-simulating every M0–M10 trajectory); M9/M10 full-output checks are additional. Qualification does not establish validity of model assumptions or independent replication of public sources.

During pilot comparison between serialized M3/M4 raw account operands and stored pre-serialization deltas, sub-micro-RUB deviation around zero was observed. The final implementation uses an operand-relative floating-point allowance with exact matched counts and a declared 0.0001 RUB sign threshold for currency hulls (extrema are not rounded). This was a numerical correction before final runs, not a substantive fitted assumption. Full independent verification passed after this correction.

No CI execution, remote GitLab job, external protocol registration, real cohort sampling, independent verification of platform outcomes or peer review was performed. CI commands added for M11 local tests, mutations, admission, execution and verification; the existing runner image requirement remains to be validated by the operator. Local two-locale comparison is an additional gate, not evidence of remote CI success.
