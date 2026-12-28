# II-M25 — Research note

## Executive finding

Liquidity has a nonlinear role in the constructed shrinking
J3 market: it opens actions, changes the most valuable first
action and reduces the employment preference needed to make
entry materially better than the outside option. Joint hidden
stress shifts this preference boundary upward substantially.

The M24 endpoint comparison masked a critical **intermediate**
case: cash 3, nominal, lambda=3. Immediate exit is the unique
certified best pure root, but an optimized lottery mixing
basic application and bridge work beats exit materially.
Thus even the best deterministic first-action decision can
misclassify participation in this finite ambiguity model.

## 1. Liquidity panel

All rows: four periods, cap D=.10, five vacancy paths;
percentages are constructed worst-world terminal career
employment maximized over flexible truthful policy. Best pure
root attains the same employment-only value to numerical
precision, but may have a different utility value.

| Cash | Nominal E max | Joint E max | Nominal material threshold lambda | Joint material threshold lambda |
|---:|---:|---:|---:|---:|
| 2 | 9.8691% | 5.8329% | 3.24355514–3.24355520 | 6.91244–7.11533 |
| 3 | 13.7461% | 8.2338% | 2.69554–2.92903 | 6.01885–6.06753 |
| 4 | 19.5455% | 11.9259% | 2.14865–2.25455 | 4.66278906–4.66278912 |
| 5 | 19.5455% | 11.9259% | 2.17119–2.25455 | 4.66278906–4.66278912 |
| 6 | 21.4185% | 12.5435% | 2.10390388–2.10390391 | 4.66278906–4.66278912 |

The bracket numbers above are rounded for display;
use the full CSV bounds for decisions near edges. The joint
employment maximum rises by 3.6921 percentage points from
cash 3 to 4, remains the same within numerical tolerance
from 4 to 5, and rises .6176 points from 5 to 6. In nominal
support, the cash 3-to-4 increase is 5.7994 points. The
overlapping threshold intervals at cash 4 and 5 nominal
do not establish their order. The near-identical cash 4–6
joint threshold brackets locate a common boundary to numeric
precision; they do not prove exact equality.

At lambda=3, nominal flex first certifies material
participation at cash 3. Joint flex never certifies it over
the five tested cash levels and instead is within the .001
tolerance of exit at all five. At lambda=6, nominal flex
certifies material participation at every tested level.
Joint flex first certifies it at cash 4: cash 2 and 3 are
both within tolerance of exit. At lambda=0 both supports
are within tolerance at every tested level. These are first
tested levels, not estimates of real runway.

Training first's minimum guaranteed distress is exactly 1
at cash 2 and exactly 0 at cash 3–6. This is a feasibility
boundary specific to the constructed cash ledger, not proof
of a treatment effect from training. Bridge-first recourse
may allow training after liquidity is restored.

## 2. Pure roots and genuine flexibility

| Cash | Nominal lambda=3 | Nominal lambda=6 | Joint lambda=3 | Joint lambda=6 | Employment-only (both supports) |
|---:|---|---|---|---|---|
| 2 | exit | basic | exit | exit | bridge |
| 3 | exit | bridge | exit | exit | build / bridge |
| 4 | bridge | bridge | exit | bridge | build / bridge |
| 5 | bridge | bridge | exit | bridge | build / bridge |
| 6 | basic | basic | exit | bridge | basic |

These are best-pure-root eligibility sets, allowing optimized
continuation. At lambda=0 exit is the unique eligible pure
root in all ten contexts. Slash denotes non-exclusion of
both classes at the 1e-6 margin, not exact equality.
The flex optimum can strictly beat even the best pure root.

At cash 3 nominal and lambda=3, the best pure interval is
[.131448281250,.131448281250], attained by exit. Flex is
[.134072695462,.134072696597]. The normalized advantage is
[.002624414212,.002624415347], equivalent to ~.01049766
unscaled, above delta=.001. The verified flex witness
mixes ~51.4270% basic and ~48.5730% bridge at the root,
with E=.1338255, D=0 and U=.1348144 (minimum metrics may
come from different worlds). This is a robust lottery under
the specified ambiguity set, not behavioral advice or a
claim of uniqueness. At cash 3 nominal lambda=6, a larger
normalized strict gap [.005945787905,.005945790167] appears.
The M24 cash 2 nominal lambda=6 gap is retained.

Continuous preference rankings now certify some strict
flexibility advantage in nominal cash 2,3,4,5 (length of
certified open w-cells ~.10144,.20407,.05372,.03683).
None is certified for cash 6 nominal or any joint support.
Failure to certify a strict advantage is not proof of no
advantage in all continuous preferences.

## 3. Adaptive refinement is consequential

144 new base solves plus 22 threshold-directed and 20
width-directed queries = 186 numerical support queries.
All close numerically (191 rounds, 6 new world admissions;
maximum achieved support gap about 1.53e-9).
The result preserves 104 endpoint supports and 24
analytic stops; total final supports 314.

The target maximum normalized width .003 for both
pure/flex family envelopes is met in 9/10 contexts.
Cash 5 nominal is bounded at .003289552 for flex
(pure gap below 2e-9) after all four frontier-directed
queries. No claim of full uniform class-level closure.

Threshold-phase target width .05 is met in 3/10 contexts;
seven use their threshold budget. Subsequent
frontier queries yield final brackets <=.05 in six
contexts (cash 2 nominal, cash 3 joint, cash 4 joint,
cash 5 joint, cash 6 nominal, cash 6 joint). Four final
brackets remain wider than .05: cash 2 joint, cash 3
nominal, cash 4 nominal and cash 5 nominal. These
are numeric bound residuals, not confidence intervals.

The share of normalized preference length with strictly
certified best pure root rises from 74.17% to 99.995%
at cash 4 and 5 nominal; at cash 6 nominal from 75.56%
to 99.999%. At cash 2 joint it rises from 96.96% to
99.74%. The unresolved measure is not a probability
or an estimate of people holding particular preferences.
This is the continuous-domain analogue of more refined
strategy-frontier information.

## 4. Implications and next experiment

Within the constructed support, low liquidity can make the
outside option robustly optimal or force a bridge-first
option before career-specific investment. Additional liquidity
can change the preferred first action rather than simply
scale a fixed employment probability. Preference, ambiguity,
and feasible recourse must be analyzed jointly. An important
next question is whether these finite-horizon liquidity
boundaries survive a longer horizon and recovery paths, or
are primarily generated by the four-period terminal criterion.

None of this establishes actual newcomer employment
probabilities, actual liquidity requirements, the benefit
of résumé fabrication, or the causal effect of any real
training program. The assumptions and model scope are in
MODEL.md and SOURCES.md; the complete unrounded tables are
in expected/.
