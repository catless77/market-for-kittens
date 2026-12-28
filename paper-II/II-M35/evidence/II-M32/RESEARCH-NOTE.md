# II-M32 research note — the value of questioning depends on answer reliability

2026-12-28 · v0.32.0-research

## Result in brief

The perfect-answer model's gains survive heterogeneous question costs,
but collapse when even one strategically placed incorrect response is
possible. This is a genuine robustness result for the specified
pathwise worst case, not an estimate of actual preference-answer error
frequencies. One context retains a small **certified adaptive gain**:
the second question differs according to the answer to the first.

This extends M31 without reopening the labour-market transition
model or introducing résumé fabrication. Information quality,
information cost, and preferences are distinct sources of uncertainty.

## Design and verification

All 36 contexts, 72 context/preference combinations, three error
budgets and seven cost profiles over 13 scales. The uniform perfect
case reproduces M31. We independently certify 288 newly priced
unions (all global pricing phases close) and 288 exact root-convex-hull
equivalences. 560/576 E1 posterior intervals close numerically;
16 remain bounded (largest width 0.0007309922, d13:p02:q01:N:q03:N).
All 288 finite-hull LP certificates passed; 262 selected their
conservative hull witness, 26 the inherited root witness. No new
full-world policy replays.

There are 363,636 tree/cost/error evaluations, 58,968 menu evaluations,
19,656 gain comparisons, 12,384 per-tree continuous material-region
rows and 6,552 ambiguity-penalty rows. Continuous regions cover
[0,.05] along each declared cost ray. Questions are limited to the
original menu and two queries; no probability distribution over
preferences, contexts or answer errors is assumed.

## 1. Answer reliability

Uniform cost, contexts with a certified material gain (out of 36).
Parenthetic question marks give the unresolved counts.

| Preference | Error budget | Cost | Any questioning | Second question | Adaptive vs static |
|---|---|---:|---:|---:|---:|
| P1 | E0 perfect | 0 | 18 | 0 | 0 |
| P1 | E0 perfect | .001 | 11 | 0 | 0 |
| P1 | E0 perfect | .002 | 7 | 0 | 0 |
| P1 | E1 at most one error | 0 | 0 | 0 | 0 |
| P2 | E0 perfect | 0 | 36 | 17 (1?) | 0 (13?) |
| P2 | E0 perfect | .001 | 30 | 5 (1?) | 2 (4?) |
| P2 | E0 perfect | .002 | 26 | 5 (1?) | 2 (4?) |
| P2 | E1 at most one error | 0 | 1 | 1 | 1 |
| P2 | E1 at most one error | .000025 | 1 | 1 | 1 |
| P2 | E1 at most one error | .001 | 0 | 0 | 0 |

For P1 under E1, neither of the original queries alone constrains
the robust posterior, and every two-query posterior has the same
convex hull as the root. This is an analytical identity, not merely
a numerical failure to find gains. For P2 under E1, a two-answer
transcript involving q03 can exclude one extreme preference.
Nevertheless, in 35 of 36 contexts no material querying gain
is possible across *all seven* tested cost rays, including zero.
E2 makes every posterior the entire root set, so nonnegative
question costs imply stopping dominates materially.

All 19,656 net gain comparisons resolve at the material margin.
E0: 2,685 positive, 3,867 no material gain; E1: 16 positive, 6,536
no material gain; E2: zero positive, 6,552 no material gain. The 16
E1 positives are different cost/profile rows of the same single
context, not 16 separate contexts. Second-query and adaptive
comparisons retain 86 and 469 unresolved E0 classifications,
respectively; none under E1 or E2. Repeating zero cost under seven
profiles is by design, not additional independent evidence.

## 2. Unequal question costs

At scale .002 in the perfect-answer regime, P2 benefits materially
from asking in 21–29 contexts depending on question cost profile
(26 for equal costs). P1 benefits in 5–10 (7 for equal costs).

| Cost profile | q01 | q02 | q03 | P1 positive | P2 positive |
|---|---:|---:|---:|---:|---:|
| k01 uniform | .002 | .002 | .002 | 7 | 26 |
| k02 | .001 | .002 | .003 | 10 | 21 |
| k03 | .001 | .003 | .002 | 10 | 26 |
| k04 | .002 | .001 | .003 | 8 | 22 |
| k05 | .002 | .003 | .001 | 7 | 29 |
| k06 | .003 | .001 | .002 | 6 | 27 |
| k07 | .003 | .002 | .001 | 5 | 29 |

The cheaper q03 profiles increase the number of P2 contexts where
elicitation is worthwhile, consistent with M30's dominant first
question. P1 does not have q03 available. The average multiplier is
held fixed across three question types, not across the actually
asked questions or the two available to P1.

The exact continuous certified/possible material-improvement
regions are reported for each candidate and cost ray. It is not
generally valid to assume that the value of an additional question
or of adaptation monotonically decreases with the cost scale:
different fixed pairs and adaptive branches have different slopes.
The report and independent reference handle both lower and upper
cutoffs, including interior-only material regions.

## 3. The exceptional adaptive solution

d32: joint support, five-period rebound/duration panel, first-tail,
rho=.85, initial cash 3. P2. Under E1 at zero cost:

| Menu | Regret (rounded to eight decimal places) |
|---|---:|
| Up to one | .03263696 |
| Static up to two | .03263696 |
| Adaptive up to two | .03244214 |

Certified improvement against either comparator:
[0.0001948180, 0.0001948223] normalized score units. The tree
p02:q03:q02:q01 is uniquely certified at the 1e-6 material margin.
It asks q03 first. After Y ask q02; after N ask q01. These are
questions about preference weights, not about résumé claims.

The choice of *different follow-ups* is crucial. A fixed pair
involving q03 has at least one reported cell whose regret is
effectively the root regret in this context; the adaptive tree
combines the two favorable halves of different partitions.
The four observed leaves are bounded by the following regimes:

| Observed reports | Second question | E1 regret (rounded) |
|---|---|---:|
| YY | q02 | .03214129 |
| YN | q02 | .03144215 |
| NY | q01 | .03244214 |
| NN | q01 | .03185605 |

All four leaves remain possible when at most one reported answer
can be wrong. The highest-cost branch need not be the binding path:
the worst upper path at k03 scale .0001 is NY, with q03+q01 cost
.00015 rather than q03+q02 cost .00025.

The uniform per-question material-cost cutoff lies between
0.00009690899 and 0.00009691117 (strictly below the lower cutoff is
certified gain; at or above the upper rules it out). Across profiles
the highest certified scale cutoff varies from .00007752719 to
.0001292120. This is a tiny conditional improvement, not evidence
that two noisy questions usually suffice.

## 4. What changed in our interpretation?

When answers are perfect, learning what a newcomer values helps in
many constructed contexts. If one arbitrary answer may be
inconsistent, asking one question supplies no guaranteed
information and the value of asking two generally vanishes. An
adaptive question tree can still provide a small guarantee in an
exceptional case, even when neither fixed questionnaire does.
This is a robustness property rather than a prediction of behavior.

We should not read E1 as "people sometimes make a mistake." It means
an adversary can make one strategically chosen answer inconsistent
on each realized transcript. A stochastic error model or a bounded
magnitude of answer imprecision is a genuinely different model,
and could preserve more information. M32 measures a worst-case
limit without assuming a rate we do not observe.

Next bounded research step, if needed: distinguish modest bounded
preference imprecision or a capped probability of transcript
corruption from E1's adversarial allowance, then consolidate the
model and its sensitivity conclusions into Paper II rather than
adding unrestricted research dimensions.
