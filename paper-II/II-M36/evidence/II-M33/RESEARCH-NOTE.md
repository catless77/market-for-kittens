# II-M33 research note — how imperfect can useful preference answers be?

2026-12-28 · v0.33.0-research

## Question and answer

M32 asked whether an elicitation strategy survives a pathwise adversary
allowed to get one or two binary reports wrong. It found little guaranteed
value under one arbitrary wrong answer. M33 distinguishes this deliberately
harsh regime from two different plausible sensitivity *models*, without
assigning field values to them. It asks whether information is still useful
when a person's priorities are vague near a comparison boundary, or when an
otherwise precise questionnaire can sometimes produce a wholly wrong
transcript. It is not a survey or a finding about actual error rates.

Within the 36 constructed career scenarios, information can still have
positive guaranteed value despite fairly wide bounded answer ambiguity.
Under a bounded chance of completely corrupt reports, positive gains also
survive for sufficiently small error caps. Most value is from asking
*something*, not from sophisticated sequencing; claims about the superiority
of an adaptive second question remain much weaker.

## Key experiments

P1 fixes the total weight on career outcomes at 6/7; P2 allows it to vary
from 6/7 to 1. In both, weights on employment, ever hired, career employment
time and earlier first hire vary freely within the permitted simplex, with
the balance on discounted utility. The root policy is chosen robustly
without elicitation; the comparison is to the best admissible policy tree
with up to two questions. Gain is STOP minus the optimal cost-inclusive
minimax regret in preference-score units. The authority of a question
comes from changing what can be known about the person's criterion, not
from changing outcomes or making the job seeker better qualified.

**Counts of contexts with certified material net gain**, out of 36.
The last column reports open cases, not a negative result. At zero cost:

| Regime / parameter | P1 positive | P2 positive | P2 unresolved |
|---|---:|---:|---:|
| Exact replies | 18 | 36 | 0 |
| Magnitude delta .10 | 18 | 36 | 0 |
| Magnitude delta .25 | 18 | 36 | 0 |
| Magnitude delta .50 | 18 | 36 | 0 |
| Probability epsilon .025 | 15 | 36 | 0 |
| Probability epsilon .05 | 15 | 36 | 0 |
| Probability epsilon .10 | 13 | 35 | 1 |
| Probability epsilon .25 | 6 | 30 | 6 |
| Probability epsilon .50 | 0 | 0 | 36 |
| Fully uninformative delta=1 or epsilon=1 | 0 | 0 | 0 |
| M32 one arbitrary wrong answer (separate regime) | 0 | 1 | 0 |

At uniform cost .001 per question:

| Regime / parameter | P1 positive | P2 positive | P2 no material | P2 unresolved |
|---|---:|---:|---:|---:|
| Exact | 11 | 30 | 6 | 0 |
| Magnitude delta .10 | 11 | 30 | 6 | 0 |
| Magnitude delta .25 | 9 | 29 | 7 | 0 |
| Magnitude delta .50 | 8 | 26 | 10 | 0 |
| Probability epsilon .05 | 8 | 29 | 6 | 1 |
| Probability epsilon .10 | 7 | 28 | 6 | 2 |
| Probability epsilon .25 | 0 | 14 | 6 | 16 |
| Probability epsilon .50 | 0 | 0 | 6 | 30 |
| M32 one arbitrary wrong answer | 0 | 0 | 36 | 0 |

The arbitrary one-error guarantee and the expected conditional-loss
guarantee do not have the same estimand; this is a juxtaposition, not a
conversion of one model's error tolerance into another's.

At zero cost with P2, allowing a second question over the best of up to
one has a certified material gain in 17 contexts with exact answers,
13 at delta=.5, and 3 at epsilon=.1. At .001 uniform cost these counts are
5, 1 and 2. At these selected noisy values no extra material gain from
adaptive rather than static questioning is certified at zero cost.
Absence of such a certificate can reflect open intervals rather than
actual equivalence. With P1, the selected examples give no certified
second-question gain. Full tables include both cost profiles, all
tested levels, and explicit unresolved classes.

At delta=.5 the best certified P2 net gain at zero cost is 0.00508832
score units; at epsilon=.25 it is 0.00625552. These are not changes in
employment probability or wages. Context counts are not frequencies in
a real population.

## Model and certification limits

- No new real-world data, preference distribution, calibration or hiring
  policy is introduced. Use the same frozen M32 fixed-world contexts and
  full-support M30 candidate witnesses; no new full-world replays.
- 202 anchor directions (18 old, 184 new) per context; 2,808 new posterior
  cells, 7,956 newly priced master LPs (5,785 anchor and 2,171 cell).
  Each emitted priced solve is globally priced and closed at its inherited
  master tolerance. This does not imply the anchor or posterior interval
  against the *full-world* problem is closed.
- The full-world anchor interval remains bounded in 2,007 cases and
  closes numerically in 5,265 (including inherited anchors). 1,521 new
  posterior intervals remain bounded, 1,287 close numerically. Their
  upper is a feasible candidate-mixture guarantee, not an extrapolation.
- One attempted anchor price, d15:n105, reports M27_RETRY_NO_STABLE_PIVOT
  even after retry. Its interval [0.1050279, 0.1118191] is kept,
  using the certified candidate lower and convex anchor upper; the
  unresolved width is about 0.00679124. No fake optimum or price row.
- The largest new posterior gap is 0.00204036 (d35, I01,
  p02:q01:N:q03:Y). The probability experiment uses globally valid analytic
  lower bounds and optimized feasible guard families for the upper;
  this does not globally solve the coupled leaf optimization.
- Across the two profiles and tested costs there are 9,360
  imprecision and 6,048 corruption context/preference/parameter/cost
  comparisons. Net gain is certified in 2,932 and 1,771 respectively;
  no material gain is certified in 6,413 and 3,504; 15 and 773 are
  unresolved. Do not treat these heterogeneous grid-cell counts as
  empirical frequencies or as votes for a particular career action.
- Delta is a signed-contrast magnitude, not an answer error probability.
  Epsilon applies to an entire arbitrary transcript, conditional on the
  true preference; no iid or per-question corruption assumption. The
  expectation averages robust *conditional* regret, not a single joint
  world/transcript regret. The 1e-6 threshold is numerical.
- Certified-through and ruled-out-from are grid brackets; monotonicity of
  the true net gain permits these bounds, not a continuous cutoff estimate.

## Interpretation for Paper II

The resulting lesson is practical but conditional: when picking a career
strategy, it is valuable to distinguish whether someone values a quick first
hire, continuous work, future employment, or utility. A person need not
state weights with artificial precision before an interview about priorities
can be useful. More unreliable answers weaken the guarantee, and repeated
or elaborate questioning is not automatically justified.

The results do not tell us how frequently such contexts or preferences occur,
or what any individual should do in an observed contracting labor market.
In particular, they are not evidence for résumé fabrication, nor are they
a justification for recommending it. The model's value is making explicit
which assumptions or preference information could change a choice.

Recommendation: stop adding constructed model dimensions by default. Freeze
the II-M33 model line, consolidate the model and results into the Paper II
manuscript, distinguish theorem/bound/constructed scenario from empirical
claim, and start external review. A further computational milestone should
be driven by a specific review-observed defect or an identified empirical
calibration opportunity rather than another arbitrary sensitivity axis.
