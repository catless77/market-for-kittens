# II-M19 — Full-closure minimax regret
2026-12-28 · The Market for Kittens II · Research draft

## Contribution and disposition

II-M18 closed the five unresolved employment and mandated-utility
intervals. Six remaining negative-regret intervals were conservative
because bounding known-world oracle utility separately from candidate
utility could overstate the actual worst-world difference.

II-M19 attacks the oracle problem directly. It improves on the plan
to enumerate J3 and bound J2: all six regret intervals now close
numerically. The result is a computational closure of the declared
30-cell four-period robust model, not an empirical identification
of the labour market. No new stage games, empirical estimates or
focal inaccurate applications are introduced.

## 1. The stop sandwich

For the J1 and J2 scenarios, at cash 2 and 6, the inherited
always-stop utility is 0.525793125 in every possible world. An
optimistic upper oracle, allowed to pick a favorable normalized
application endpoint kernel independently at each public state and
time, cannot exceed that value in any of the 120 J1 or 240 J2
base/path groups per context. Every original finite/panel oracle
also equals stop numerically. Consequently an admissible policy
matches the omniscient benchmark for every fixed sequence; the
nonnegative minimax-regret optimum is zero within tolerance.

This analytical upper/lower sandwich eliminates the need to
enumerate 17,881,830 J2 closure sequences at each cash level.
All labels, edges, stage cycles and no-pure cases are still in
scope. Independent weighted relational joins audit the full
path relation counts. The optimistic relaxation is used ONLY
to upper-bound known-world utility. It is not a rectangular
adversary substituted into the true exact regret objective.

## 2. Full robust positive regret frontier

| Vacancies | Initial cash tokens | M18 interval | M19 interval |
|---|---:|---|---|
| J1 | 2 | [0, 0.087106095] | [0, 1e-9] |
| J2 | 2 | [0, 0.614624266] | [0, 1e-9] |
| J3 | 2 | [0.048025197, 1.138840682] | [0.0480251970272505, 0.0480251995530468] |
| J1 | 6 | [0, 0.087106095] | [0, 1e-9] |
| J2 | 6 | [0, 0.614624266] | [0, 1e-9] |
| J3 | 6 | [0.097676071, 1.139392279] | [0.0976760714739555, 0.0976760739997554] |

The positive-regret orientation is new for clarity. Negative
regret is still maximized in the executable master and appears
with the old sign in full_frontiers.csv. J3 intervals have
numerical gaps about 2.526e-9 after a 1e-9 witness margin; both
are far below the predeclared 2e-7 closure tolerance.

For J3, the exact production oracle DP evaluates 151,962 of the
306,108 closure sequences at cash2 and 152,318 at cash6.
The respective other 154,146 and 153,790 are certified at the
stop value by the optimistic bound. The independent reference
performs known-world oracle DP on **all** 306,108 sequences
for each J3 cash context (612,216 oracle evaluations), including
the groups pruned in production. Every candidate lottery is
also evaluated over all those fixed trajectories in both
implementations; the 1,080 finite worlds per context remain
in its master. The two J3 restricted-master optima already
attain the full-world optimum, so no additional adverse
trajectory needs to be admitted:

| Context | Initial/final world master | Rounds | Global pricing rounds | Policy columns |
|---|---:|---:|---:|---:|
| k003 (J3/cash2) | 1602/1602 | 1 | 3 | 5 |
| k009 (J3/cash6) | 1602/1602 | 1 | 6 | 8 |

One worst closure witness at low cash is
`closure:flat:p01:w007:1.1.1.1`, with known-world utility
0.627773095807 and candidate utility 0.579747897254, regret
0.048025198553. At high cash, one worst witness is
`closure:late_deep:p01:w007:1.1.1.1`, with oracle
0.706168582982 and candidate utility 0.608492509983,
regret 0.097676073000. These already belonged to the
restricted panel, so exact separation produces no new row.
Other worlds may tie. The result does not imply the selector
panel is universally sufficient: M18 employment did require
new rows. The selector's adequacy is objective-specific.

## 3. Objective-dependent entry policies

One selected optimal robust regret lottery has these first-action
weights (subsequent actions are the stored history-contingent
rules, not prescribed by first-action probabilities alone).

| Initial context | Basic truthful application | Train | Exit |
|---|---:|---:|---:|
| J1 / either cash | 0% | 0% | 100% |
| J2 / either cash | 0% | 0% | 100% |
| J3 / cash2 | 52.9152% | 0% | 47.0848% |
| J3 / cash6 | 91.5394% | 5.2562% | 3.2044% |

In contrast, M18's selected employment-maximizing mixture at
J3/cash2 starts by building verifiable evidence or bridge work;
the J3/cash6 employment optimizer starts with a truthful
application at probability one. Unconstrained utility maximization
chooses immediate exit regardless of context in the declared
reward model. The objective changes the chosen entry strategy:
a robust employment guarantee can be very different from
worst-case utility or opportunity loss against an omniscient oracle.
The selected mixtures are not necessarily unique. The high-cash
regret value is higher than the low-cash value; this compares
different opportunity benchmarks, and does not establish a negative
causal effect of liquidity on welfare or employment.

## 4. Declared model panel closure

The combined 30-cell report is now:
- 12 numerically closed employment optima;
- six numerically closed unconstrained utility optima;
- six numerically closed minimax regret optima;
- one numerically closed feasible mandated-utility optimum;
- five certified-infeasible mandates.

There are **25 numerically closed objective cells, five certified
infeasible cells and zero unresolved intervals** in this panel.
The 24 non-regret cells, M17 stage game definitions and all
unmodified certificates are manifest-bound and inherited,
not rerun. Arithmetic remains double precision; proof of finite
support coverage and independent computational replay do not
constitute formal verified floating-point arithmetic.

## 5. Next milestone

II-M20 — **Cross-objective robust policy trade-offs and decision regions.**
The fixed panel is now numerically characterized. The next question is
which objective (employment, utility, safety, regret or their trade-offs)
represents a newcomer with different preferences and liquidity.
Trace non-dominated policies and explicit decision boundaries in
constructed parameter ranges, e.g. employment-floor and distress
constraints, marginal value of runway and training, and opportunity
cost of exit. Distinguish identified conditional decisions from
unidentified real-world parameters. Avoid presenting a single optimal
strategy as universally desirable. We should then consolidate the
paper and separately pursue admissible empirical bounds/calibration.
