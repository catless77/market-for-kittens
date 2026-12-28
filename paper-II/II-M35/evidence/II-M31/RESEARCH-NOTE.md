# II-M31 research note — information has a price

2026-12-28 · v0.31.0-research

## Result in brief

The principal M30 finding survives positive information costs:
eliciting preferences can improve guaranteed decision quality, but
not every additional question pays for itself. The P2 variable
career-weight set supports stronger gains than P1. Adaptivity matters
in specific contexts when the question has a positive cost, rather
than uniformly.

This is a numerical partial-identification study of the inherited
truthful strategy model. All values are dimensionless normalized
preference-regret units. They measure a reduction of worst-answer
regret **net of the specified acquisition penalty**, not an increase
in employment probability or wages.

## 36-context experiment

The experiment includes 648 globally priced LPs, 72 new benchmark
anchors, 576 two-answer cells, 1,332 deterministic query trees and
17,316 costed tree evaluations. The three nested menus yield 2,808
menu evaluations and 936 three-way gain comparisons. All 648 relaxed
global pricing phases close. Of 72 new anchors, 43 close numerically;
29 are bounded. Of 576 two-answer posteriors, 356 close numerically
and 220 remain bounded. Largest new anchor gap 0.001728472 (d27:m09);
largest posterior gap 0.002037534 (d15:p02:q01:N:q03:Y). The wide
intervals are not suppressed. All 576 uppers use certified feasible
M30 candidates directly or mixtures thereof; one finite-hull pricing
degeneracy is handled by the explicitly bounded pair-witness fallback.
No new full-world replays are claimed.

The following entries are **certified positive / unresolved** out of
36 constructed contexts; the remainder is certified no material
gain. A material improvement exceeds 1e-6.

| Preference | Cost | Any questioning vs stop | Second vs up to one | Adaptive vs static up to two |
|---|---:|---:|---:|---:|
| P1 | 0 | 18 / 0 | 0 / 0 | 0 / 0 |
| P1 | .001 | 11 / 0 | 0 / 0 | 0 / 0 |
| P1 | .002 | 7 / 0 | 0 / 0 | 0 / 0 |
| P1 | .004 | 3 / 0 | 0 / 0 | 0 / 0 |
| P1 | .006 | 0 / 0 | 0 / 0 | 0 / 0 |
| P1 | .008 | 0 / 0 | 0 / 0 | 0 / 0 |
| P2 | 0 | 36 / 0 | 17 / 1 | 0 / 13 |
| P2 | .001 | 30 / 0 | 5 / 1 | 2 / 4 |
| P2 | .002 | 26 / 0 | 5 / 1 | 2 / 4 |
| P2 | .004 | 14 / 0 | 2 / 0 | 1 / 1 |
| P2 | .006 | 4 / 0 | 0 / 0 | 0 / 0 |
| P2 | .008 | 0 / 0 | 0 / 0 | 0 / 0 |

All 936 net gain comparisons resolve: 373 positive and 563 no
material gain. Incremental second-query comparisons: 79 positive,
846 no material gain, 11 unresolved. Adaptive improvement: 15
positive, 856 no material gain, 65 unresolved. These are aggregate
counts over constructed contexts, preference sets and costs, not
estimated frequencies. At zero cost, upper-bound-minimizing trees
with extra questions can tie simpler trees and must not be interpreted
as evidence of extra information value.

## Cost frontiers

The continuous menu bounds contain 683 affine segments over
[0,.05]. Unlike a grid count, a threshold states where the answer
changes. Table gives the maximum across the 36 contexts of the
material-cost cutoffs (strict improvement above 1e-6).

| Preference | Comparison | Positive cutoff lower / 36 | Maximum cutoff lower | Maximum cutoff upper |
|---|---|---:|---:|---:|
| P1 | Any question vs stop | 18 | .005178945 | .005178950 |
| P1 | Second vs up to one | 0 | 0 | 0 |
| P2 | Any question vs stop | 36 | .007732134 | .007732138 |
| P2 | Second vs up to one | 17 | .005249922 | .005249926 |

A positive cutoff lower guarantees a material gain at any cost
strictly below it for that context. At or above its cutoff upper a
material gain is ruled out. For P1 a second question cannot offer
material improvement even at zero cost under this menu. For P2
there are 17 contexts with a positive lower second-question cutoff
and 18 with a positive upper cutoff. The one unresolved zero-cost
classification remains unresolved, not counted as either.

## A concrete adaptive mechanism

For d25 and d26 (joint five-period hold, last-tail duration panel,
rho=.85, initial cash 2 and 3 respectively), c=.002 and P2, the
upper-bound-minimizing adaptive questionnaire is q03 first:
if Y, stop; if N, ask q01. Here q03 asks whether the career-total
weight is at least 13/14; q01 compares terminal employment with ever
hired. This isolates the case in which the follow-up matters and
avoids paying for it on the other branch. All three menu values
below are numerical intervals, rounded to six decimals in the
display; consult CSV for complete precision.

| Context | Up to one | Static up to two | Adaptive up to two | Certified adaptive gain vs static (interval) |
|---|---:|---:|---:|---:|
| d25 | .018508 | .015861 | .015257 | [.0006039314, .0006039357] |
| d26 | .021568 | .021568 | .020476 | [.0010915428, .0010916323] |

In d25 the worst upper path of the selected adaptive tree is NN
(two questions); in d26 it is Y (one question). This is why cost
must attach to realized leaf depth rather than multiplying maximum
regret by maximum tree depth. The actual gain is against the best
static menu including stop and one question, not an arbitrary fixed
pair. This is a genuine modeled advantage of adaptive information
acquisition where its cost is positive; not an empirical statement
about job seekers or an instruction to ask literal numeric-weight
questions.

## What we have learned, and what remains

M30–M31 show that the optimal strategy can depend on the objective
as well as market and initial conditions. Under P2, preference
clarification has a guaranteed modeled value in all 36 contexts at
zero cost, and it remains worth some positive cost in all 36.
The additional value of a second question is narrower than the
initial value of eliciting a preference: P1 never benefits materially,
and P2 benefits materially in 17 contexts at zero cost. Adaptivity
rather than committing to a fixed questionnaire can reduce net
worst-case regret even if the maximum number of questions is the
same.

This does not prove that the declared questions constitute the best
possible preference-elicitation scheme, that real candidates have
these preferences or face these costs, or that the original
incomplete evidence about the market can be resolved by simulation.
It does not evaluate the private return to fabricated credentials.
The model's existing truthful strategy restrictions remain fixed.

Next distinct research milestone: stress-test the value-of-information
findings against heterogeneous question costs and potentially
imperfect preference answers. Preserve the perfect-answer M31
frontier as the benchmark, and distinguish costs or uncertainty
about the preference from changes to the underlying market.
