# M13 local executable qualification receipt

Date: 2026-12-27. Runtime: R 4.5.3 (2026-03-11); base R only. Entry commit `9ab768bc82b58f228212caa10ff555fb9f1ddbe9`, tree `54d901d1abc86768a5ef8c1ab8e5ee0470c5a4d7`. Isolated clone of the actual clean M12 user repository; actual locally generated results M0–M12 admitted read-only. No synthetic replacement prior results. User repository not edited, committed or pushed.

## Executed gates (local)

| Gate | Actual outcome |
|---|---:|
| make check-complete, M0–M13 | PASS 47,543 assertions |
| M11 independent output verification on actual stored predecessor | PASS 2,791 |
| M12 independent output verification on actual stored predecessor | PASS 10,528 |
| M13 focused unit tests (included in complete regression) | PASS 38 |
| M13 designated semantic source mutants | 29/29 killed by their expected semantic gate |
| M13 actual input admission, tampering, recovery and no overwrite | PASS 16 |
| M13 predecessor projection and disclosure noninterference | PASS 4 |
| M13 complete C locale run | PASS |
| M13 complete en_US.UTF-8 run | PASS |
| Independently calculated emitted-output checks, C and UTF-8 separately | PASS 159,557 each |
| Locale reproducibility | PASS all 19 exact output bytes |

Run `make check-m13`, `make mutate-m13`, `make check-m13-admission`, `make check-m13-firewall`, `make model-m13`, `make verify-m13`; for locale checks see README. Outputs contain all 2,646 survey stress rows, 84 survey hulls, 14 survey witnesses, 144 employer stress rows, 8 employer hulls, 64 causal witnesses, 25,200 draft sensitivity rows and 50 claim summaries. Three paired draft comparisons compare 8,400 rows apiece; 143 exact file receipts consist of 20 M12 outputs, 120 inherited files (90 M0–M10 results, 19 M11 outputs and 11 source registers) and 3 M13 registers. Scope is strict 16 main, 10 appendix, 12 evidence gaps, 12 withheld. No empirical promotion or publication occurs.

The independent checker imports no production source; its survey inversion uses logit arithmetic and error-corner enumeration, potential outcomes use integer endpoint enumeration, and firm extrema are forward-checked using the two conditional dependence constructions. The report's 26 claim lines, source locators, calculated numerical examples and disclosure marker are checked. The public wording and sources are separately byte-locked. The M12 red-team witness is a benign injected string in memory; no actual secret or leak observed. On initial local checking, exact-bound comparisons surfaced machine-rounding at perfect specificity/coverage; the equivalent subtraction form and capped complement were used, then both full locale runs and all gates re-executed. Locale configuration warnings under the host's default unsupported C.UTF-8 locale are not numerical evidence; explicit C and en_US.UTF-8 succeeded.

## Limit of qualification

This qualifies local executable correspondence on the supplied data and frozen finite model designs only. M0–M10 full result generation was not repeated for this wave; actual stored results were verified through M11–M13 and regression. Remote GitLab CI was not executed; CI steps were extended. The SHA/MD5 byte correspondence is not authentication of web sources or the truth of claims; no archived source custody or external audit. The reviewer packet is a protocol, not a received external peer-review report. All eight blocking release gates remain pending or require external receipt, and all 15 actual estimands remain NOT_IDENTIFIED. No new participant data, independent human review, confirmation of universal conduct, or publication authorization.
