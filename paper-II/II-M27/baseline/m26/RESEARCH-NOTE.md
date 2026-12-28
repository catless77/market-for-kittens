# II-M26 — Research note

## Executive finding

M25's liquidity threshold is not structurally stable across
horizons or demand paths. In the constructed J3 market, at
lambda=6 and joint hidden stress the first tested cash level
certifying material participation is **2 at H3, 4 at H4, and
6 at H5 under persistent contraction**. If the fifth period
instead returns to the original period-1 opportunity kernel,
it returns to 2. This substantially changes the interpretation
of the M25 result: a liquidity cutoff is conditional on both
career-entry horizon and the market trajectory.

By contrast, removing the personal recovery-from-distress
action at H5 under persistence yields no material change at
any of the 24 matched anchors. The selected policies already
avoid distress; more recovery capacity does not improve the
tested robust optima to numerical precision. This is not a
general statement about the value of social protection.

## 1. Joint-stress employment-only optima

Maximum guaranteed career employment at each panel's
terminal date, cap D=.10, whole hidden joint support:

| Cash | H3 prefix | H4 original | H5 hold | H5 return |
|---:|---:|---:|---:|---:|
| 2 | 8.0614% | 5.8329% | 6.8790% | 14.3438% |
| 3 | 8.0614% | 8.2338% | 9.4120% | 16.3870% |
| 4 | 9.6014% | 11.9259% | 9.4120% | 16.3870% |
| 5 | 11.9259% | 11.9259% | 10.1117% | 17.2756% |
| 6 | 11.9259% | 12.5435% | 12.0902% | 20.0016% |

Under nominal support:

| Cash | H3 prefix | H4 original | H5 hold | H5 return |
|---:|---:|---:|---:|---:|
| 2 | 12.4021% | 9.8691% | 11.5834% | 22.5829% |
| 3 | 12.4021% | 13.7461% | 17.4450% | 27.0696% |
| 4 | 16.0726% | 19.5455% | 17.4450% | 27.0696% |
| 5 | 19.5455% | 19.5455% | 18.8472% | 30.2675% |
| 6 | 19.5455% | 21.4185% | 25.2644% | 36.8783% |

H3 may exceed H4 at cash 2: the endpoint changed, and
separation after hires matters. At joint cash 4, extra time
under persistent contraction reduces the employment-only
optimum by about 2.514 percentage points relative to H4.
The H5 return raises it by about 6.975 points versus H5 hold.
These are conditional model results, not observed probabilities
or estimates of the effect of increasing real-world runway.

The return to period-1 kernels is not uniformly favorable
in each trajectory. For low-skill basic applications, 273,558
of 307,188 original matched trajectory IDs have higher hire
probability on reset, 33,342 lower, 288 equal. For high-skill
basic applications 261,090 are higher, 45,810 lower and 288
equal. Both evidence categories have 298,590 higher, 8,310
lower and 288 equal. Counts are not distributional weights.

## 2. Participation cutoff sensitivity

Smallest **tested** cash with certified material advantage
over that horizon's outside option (delta=.001):

| Panel | Nominal lambda=3 | Nominal lambda=6 | Joint lambda=3 | Joint lambda=6 |
|---|---:|---:|---:|---:|
| H3 prefix | 2 | 2 | None | 2 |
| H4 original | 3 | 2 | None | 4 |
| H5 hold | 3 | 2 | None | 6 |
| H5 return | 2 | 2 | 2 | 2 |
| H5 hold, no personal recovery (cash 2–4 only) | 3 | 2 | None | None |

At lambda=0, all 46 tested contexts are within the .001
tolerance of exit. At joint lambda=6 the new H5 hold results
at cash 3 and 4 are not exactly equal to exit: the certified
unscaled advantage is about .000664535, positive but below
the material threshold. Cash 5 gives .000881937, also below
delta, whereas cash 6 gives .04021988. Thus the finite-grid
cutoff shift from 4 to 6 is specifically a materiality result.
It is not proof that entry is strictly worse than exit at
cash 3–5.

Some joint continuous brackets:

| Cash | H3 prefix | H4 original | H5 hold | H5 return |
|---:|---:|---:|---:|---:|
| 2 | 4.5935–5.0694 | 6.9124–7.1153 | 6.4361–6.7290 | 2.0378–2.6466 |
| 3 | 4.5935–5.0694 | 6.01885–6.06753 | 6.003564–6.003564 | 2.0378–2.6466 |
| 4 | 4.4901–4.9441 | 4.662789–4.662789 | 6.003564–6.003564 | 2.0378–2.6466 |
| 5 | 4.4341–4.8736 | 4.662789–4.662789 | 6.001168–6.001251 | 2.0378–2.6466 |
| 6 | 4.4341–4.8736 | 4.662789–4.662789 | 5.0649–5.6696 | 2.0378–2.6466 |

Rounded display only; full CSV brackets are authoritative.
Despite some very narrow brackets, the two-query refinement
budget does not close most new continuous intervals. The
discrete anchor conclusions above are obtained directly
from the support certificates, rather than interpolating
the coarse brackets.

## 3. Are first-action conclusions stable?

M26 predeclared two boundary cases and solved all six pure
root classes at their designated preference in each new
horizon/tail panel. The best-pure eligibility results are:

| Focus | H3 prefix | H4 original | H5 hold | H5 return |
|---|---|---|---|---|
| Cash 3 nominal, lambda=3 | Basic | Exit | Bridge | Bridge |
| Cash 4 joint, lambda=6 | Basic | Bridge | Bridge | Bridge |

Each winning pure-root eligibility set is singleton at
these tested preferences, using the inherited 1e-6 margin.
A singleton pure winner need not attain the flexible optimum.

At cash 3 nominal lambda=3, a strict flexible-minus-best-pure
normalized gap of .002636761 is certified at H3 (M25's H4 gap
.002624414 is retained). At H5 hold and H5 return, the upper
gap is approximately 1e-9: the best pure bridge root attains
the flexible value to numerical precision. At cash 4 joint
lambda=6, the gap is within numerical tolerance in all four
panels. These are complete class optimizations at two
predeclared points, not a universal conclusion about mixing.
No policy lottery or strategy is claimed to be unique.

## 4. Personal recovery and risk

At H5 hold, removing the one-use distress recovery action at
cash 2,3,4 in both supports changes none of the 24 anchor
objectives beyond the declared 1e-6 contrast margin. All
gain lower bounds are zero by nesting, and the maximum
gain upper is 8.18e-9 (finite-lambda unscaled margin or
employment-only probability according to the anchor).
All 24 selected enabled/disabled witnesses have worst
ever-distress, terminal distress and recovery use equal to
zero. This is a result about these optimized points, not
the entire policy space. The executable core exercises a
separate deliberately nonoptimal recovery rule with R=D=1,
then shows that the disabled graph cannot execute recovery.
Training first at cash 2 still forces distress under the
tested extended horizon, even if recovery later occurs:
the ever-distressed indicator is irreversible.

## 5. Qualification and residuals

144 newly optimized anchors, 62 threshold-directed queries
and 30 focused numerical pure-root queries = 236 support
queries, 240 rounds and four new-world admissions. Six
focused stop rows are analytic. All new support queries
CLOSED_NUMERIC with maximum gap ~7.22e-8 (target 2e-7).
The reference forward-replay and dual-price verifier
checks the actual original fixed-world union for every round.

Of 36 newly optimized flexible contexts, only five attain
the threshold bracket-width target .10 and 31 exhaust
the two-query budget. The maximum final threshold bracket
width is ~.6326; the maximum continuous normalized envelope
gap is ~.04368. The ten H4 contexts retain M25's prior
certificates. No new uniform continuous-envelope width
target is declared. The unrounded results and honest
status for every context are in expected/.

### Implication for the paper

The robust direction of a **specific** liquidity comparison
depends on how the terminal employment metric and market
continuation are defined. A single terminal horizon cannot
justify a general optimal career-entry rule. The next step
should separate cumulative job-entry, expected time in a
career job, and terminal employment, and test the resulting
multidimensional objective under duration-dependent
opportunity and a bounded longer horizon. This safeguards
against mistaking a terminal-condition artifact for an
economic result. No causal inference or actual-world
fabrication recommendation follows from M26.
