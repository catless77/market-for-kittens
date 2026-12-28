# II-M30 — Research note: the guaranteed value of eliciting preferences

Date: 2026-12-28. Constructed experiment; no population preference distribution or market calibration.

## Numerical scope

- 36 contexts; 72 preference-root problems; 180 predeclared question evaluations; 360 posterior problems.
- 288 inherited anchor intervals and 288 new midpoint anchor intervals; 285 of the latter closed to 2e-7.
- 648 globally priced LPs; 648 closed pricing phases, 0 bounded pricing phases.
- 357 posterior intervals closed; 3 bounded; largest posterior gap 0.00039793145.
- 511 prior source bindings; 847 distinct context-local full-value candidates, including 388 new full-support replays; 845 full-feasible candidates.
- 62 posterior upper bounds use the ignore-answer root witness instead of a tighter candidate-bank calculation.

## Question-level guarantees

| Preference | Question | Material positive / all | No material gain | Unresolved material gain | Largest certified gain lower bound | Largest certified fraction recovered (lower) | Finite pure material positive |
|---|---|---:|---:|---:|---:|---:|---:|
| p01 | q01 | 14/36 | 22 | 0 | 0.0051799452 | 31.21% | 1 |
| p01 | q02 | 4/36 | 32 | 0 | 0.0017911364 | 9.50% | 0 |
| p02 | q01 | 9/36 | 27 | 0 | 0.0016006544 | 6.60% | 0 |
| p02 | q02 | 7/36 | 29 | 0 | 0.0019308182 | 9.83% | 0 |
| p02 | q03 | 36/36 | 0 | 0 | 0.0077331335 | 31.90% | 6 |

q01: terminal employment versus ever hired; q02: career occupancy versus earlier first hire; q03: total career weight at least 13/14 (P2 only). The comparison is within the declared question menu.

## Best-question menu

| Preference | Material positive / all | Certified unique ranking | q01 selected | q02 selected | q03 selected |
|---|---:|---:|---:|---:|---:|
| p01 | 18/36 | 18 | 32 | 4 | 0 |
| p02 | 36/36 | 36 | 0 | 1 | 35 |

Largest certified question-level gain: d25 p02 q03, [0.0077331335, 0.0077331378] score units, from root [0.024241398, 0.0242414] to worst-answer regret [0.016508262, 0.016508264].

## Conditional versus guaranteed value

Of 360 answer cells, 243 have a certified material reduction compared with the root. Of the 180 questions, 70 guarantee a material reduction under **both** answers. An answer may be useful without its question guaranteeing improvement.

## Interpretation and limitations

The worst answer, not an expectation over answer probabilities, defines the value. Value is on the constructed normalized preference score, not a percentage-point employment probability, a wage increment, or a recommendation about an actual newcomer. No claim follows about résumé fabrication, current labour-market conditions, or how often candidates hold these preferences. Results concern the inherited truthful policy menu and bounded world support.

The finite pure comparator is the complete evaluated M29 candidate set in each context; it is not the global deterministic optimum. Its root can differ from M29's global deterministic bounds and narrower constituent set. No M29 residual is reopened.

Next separate step: test adaptive two-question policies and explicit elicitation cost on the same continuous preference sets, with a predeclared menu and no assumption about a preference-answer distribution.

## Substantive result and exception

The P2 total-career-weight split q03 guarantees a positive material
gain in every context, recovering between 0.67% and 31.90% of the
mixed-policy perfect-information value. It is not universally best:
in d21 (joint rebound5, initial cash 4), q02 has gain
[0.0019308182, 0.0019308228], whereas q03 gains only
[0.00028293059, 0.0002829351]. All 36 P2 best questions have uniquely
certified rankings at the declared margin. For P1, only 18/36 best
question menus guarantee a material gain; ties among zero-value
questions are not interpreted as meaningful selections.

All 180 questions have a resolved material-gain classification at
1e-6 despite three bounded new anchors and three bounded posteriors;
this is not a claim that those numerical intervals are point-closed.
The largest anchor gap is 0.0001631653 (d22:m03), and the largest
posterior gap is 0.00039793145 (d35:p02:q03:Y). The three bounded
posterior cells are d17:p02:q03:N, d22:p02:q01:N and d35:p02:q03:Y.
The 388 new replays account for 830,943,540 declared fixed-world /
policy-mixture evaluations, counting each candidate/regime separately
and not counting the independent verification or inherited replays.

A practical research implication is to elicit the **objective**, not
merely compare strategies: the candidate may value getting hired
quickly, staying employed at the horizon, time in career work, or
utility differently. A blanket recommendation that ignores this
distinction is not justified by the model. The exact 13/14 split is a
constructed midpoint, not an empirically validated interview question.
