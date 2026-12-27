# M12 local executable qualification — 2026-12-27

**Disposition: M12_SCOPED_EVIDENCE_ADJUDICATION_EXECUTABLE_QUALIFIED; PUBLICATION_HELD; EMPIRICAL_TARGETS_UNIDENTIFIED.**

## Actual subject and custody

- Predecessor user commit `2e3b3d8467886291cff1ab5c4cd9dd8a059ebb06`, tree `cd5365ccff4f3e346afddddef9684d8028dc6c3b`. Isolated clone of actual predecessor. User repository not edited or committed.
- R 4.5.3 (2026-03-11); base R offline. M0–M10 directory links pointed into actual user outputs, used read-only. The user had committed M11 but at initial inspection had no `results-m11/` directory, so M12 consumed the exact prior-turn qualified M11 C-run artifacts from the isolated workspace, not a fabricated replacement. Actual M11 output verifier rerun against the committed M11 implementation and actual predecessor root: 2,791 checks passed, including 90 predecessor receipts and actual source correspondence.
- 120 input file size/MD5 receipts (19 M11 files, 90 inherited prior files, 11 source registers). MD5 here checks correspondence, not adversarial integrity or authentication of external claims. Tests modify temporary source copies and detach temporary symlinks before writing; final restoration matches actual input hashes.
- Direct source pages and selected transcript windows reviewed; previously captured rebuttal/regulation not freshly retrievable and labeled historical. No underlying external data audited or source-preservation archive built. No remote GitLab execution.

## Executed gates

| Gate | Actual result |
|---|---|
| Complete regression M0–M12 | PASS 47,505 assertions (43 new M12) |
| M12 semantic mutants | PASS 25/25 rejected by designated checks |
| Admission, restoration and output guard | PASS 14 checks: 11 explicit corrupted/missing input rejections, actual admission, restoration and nonempty output protection |
| M11 independent verifier (actual earlier qualified M11 results) | PASS 2,791 independent checks |
| M12 full pipeline | PASS two independent executions in C and en_US.UTF-8 |
| Independent M12 output verifier | PASS 10,528 checks in each final run; no source of production model |
| Cross-locale result artifacts | PASS 20/20 byte-identical |

Full-design qualification: 50 claim scopes, 59 evidence records, 101 links, 168 profiles, 8,400 adjudication decisions, 1,350 matched-axis claim comparison rows, 350 baseline source-deletion rows, 18 integer-count sensitivity rows and 8 rounding witnesses; all 15 target estimands remain unidentified. 27 public-review statements, 12 evidence-gap rows, 11 hold/rewrite rows; every publication authorization false. Independent checker reconstructs each decision using independent set operations, exact witness values/denominators drawn from actual M11, independent merge-paired sensitivities and transition contingency, integer enumeration via alternative total/selected-stage parameterization, receipt correspondence and disclosure projection. Prior simulations are not all independently rerun; earlier M11 qualification and its complete output verifier are upstream evidence. Newly written source content statements and their alignment remain human-coded, so reproducible decision rules do not replace independent evidence coding/translation and scientific review.

Initial pilot fixes: pure-ASCII R source strings for C locale; integer/numeric test tolerance for exact counts; tightened T01's two-producer gate and corrected H04/H06 alternate explanation role to context before final runs. First two-locale comparison revealed only transition-table row ordering; canonical radix ordering added. Separate admission tests caught absent source identity/claim-source guard during development; both guards added and requalified. Independent check's baseline/strict projection comparison ignores row names, not values. All final gates rerun after final production changes.

## Remaining release conditions

The code supports a disclosure-review draft, not authority to publish. The gate intentionally requires an externally retained qualification receipt rather than self-attesting in the runner, plus source preservation, independent transcript and scientific review, disclosure and jurisdiction-appropriate review, factual response opportunity and owner approval; all remain pending in the runner. No real cohort sampling, causal identification, independent audit, external preregistration, publication, right-of-reply contact or peer review performed. CI extended, remote runner/image qualification still open.
