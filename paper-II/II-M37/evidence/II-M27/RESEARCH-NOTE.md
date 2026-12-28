# The Market for Kittens II — milestone II-M27 research note

**Multidimensional Career Outcomes and Duration Dependence**

2026-12-28 · v0.27.0-research

## Question

Paper I could not identify the prevalence or causal contribution
of résumé inflation from incomplete sources. Paper II has instead
studied what follows from explicit modelling assumptions. M26
showed why a finite horizon and the availability of recovery
matter. This milestone asks a different question: *what is a
successful career entry, and what if delaying entry itself
weakens the next application?*

A terminal employment indicator conflates never-hired people
with former entrants who no longer hold a career job, and omits
time spent working. We distinguish robust guarantees of terminal
employment (E), any career entry (J), end-of-period career
occupancy fraction (C), and speed of first entry (T).
We also retain normalized discounted utility and the same .10
cap on worst-world ever distress. No new dishonest action or
empirical labour-market data is supplied.

## Model design

The new public state records the completed noncareer spell,
first career-hire period, and number of career-occupied slots.
The five-period sensitivity multiplies the conditional hire
probability by .85 to the power of the completed noncareer
spell, reallocating foregone hire mass to ordinary rejection.
Flags and retention stay unchanged. This is a deliberately
constructed sensitivity, not a calibrated duration effect;
noncareer spells include bridge work and training and are not
the same as unemployment. The counter starts at zero.

For every H3, H4, and H5 matched continuation, evaluate five
joint-support cash values 2–6 and one nominal cash-3 control.
There are 36 contexts and nine utility/career specifications per
context. For the finite preference weight lambda=6, compare each
of E,J,C,T and an equal-career-weight balanced specification;
for lambda=Inf compare the four pure career objectives.
The weighted sum uses separate worst-world minima, not a
within-world aggregate. All policy mixtures are public-history
contingent and face a single fixed unobserved trajectory.

## Illustrative independently verified objective divergence

At H3, joint support and cash 3, lambda=6:

| Target | E guarantee | J guarantee | C guarantee | T guarantee | First action of saved witness |
|---|---:|---:|---:|---:|---|
| terminal employment | 8.06% | 8.06% | 2.69% | 2.69% | bridge |
| ever hired | 5.28% | 10.53% | 5.38% | 7.49% | basic truthful application |
| occupation | 1.38% | 4.41% | 2.76% | 4.41% | basic truthful application |
| speed of entry | 1.38% | 4.41% | 2.76% | 4.41% | basic truthful application |
| balanced | 3.36% | 6.97% | 3.85% | 5.70% | basic truthful application |

These are five separately optimized scalar objectives retaining
utility, not five pure career maxima. C and T are normalized
scores; C*H is guaranteed expected occupied slots. J and E
are worst-world probabilities, and their minima may occur in
different worlds. All five saved witnesses satisfy the stated
distress cap (the reported upper bound is zero here).

Changing the objective from terminal employment to any entry
raises the J guarantee while reducing E, and the saved first
action changes. First actions are witnesses, not proofs of
unique policy choices. Under these five preference targets the
balanced witness has the smallest certified worst normalized
sacrifice among these five saved candidates (about 0.01560);
this is not a global preference-robust optimum.

## Full-scope numerical findings

All 324 queries closed within the prescribed numerical tolerance.
The largest final upper–lower gap is 8.962e-8; 337 rounds include
13 worst-world admissions. Across 279 joint and 58 nominal
rounds, the production separator evaluates 703,460,520
trajectory-round combinations (not distinct persons, not a
sample size). Every selected witness satisfies the .10 risk cap
up to the declared numerical tolerance. All 48 overlapping M26
terminal-objective intervals correspond: largest absolute lower
difference 4.03e-15, identical exported upper bounds.

### A matched duration sensitivity

Five periods, joint fixed-world stress, initial cash 6, pure
career objectives (lambda=Inf); each entry is a separately
optimized lower bound, rounded, not one policy:

| Tail | Duration rho | E | J | C | T |
|---|---:|---:|---:|---:|---:|
| hold | 1 | 12.09% | 22.29% | 7.70% | 12.43% |
| hold | .85 | 7.71% | 15.99% | 5.80% | 10.31% |
| rebound | 1 | 20.00% | 30.53% | 9.49% | 13.93% |
| rebound | .85 | 11.82% | 20.44% | 6.74% | 10.95% |

In the rebound panel the worst-world terminal guarantee
falls 8.18 percentage points and ever-entry 10.08 points.
All 48 matched pure career-objective contrasts have negative
certified intervals at the 1e-6 decision margin. Across all
108 duration contrasts (including finite-weight utility/career
objectives), 94 are negative and 14 within margin; none
positive or unresolved. This is a result for these settings, not
a universal comparative-statics theorem. The policies were
reoptimized under each known factor, not held fixed; the
screening factor is imposed rather than measured.

### Participation depends on the objective

First tested joint cash with certified material advantage over
always stopping at lambda=6:

| Panel | E | J | C | T | Balanced |
|---|---:|---:|---:|---:|---:|
| prefix3 | 2 | 2 | 2 | 2 | 2 |
| base4 | 4 | 2 | none | 2 | 2 |
| hold5 | 6 | 2 | none | 2 | 2 |
| rebound5 | 2 | 2 | none | 2 | 2 |
| hold5_duration | none | 2 | none | 2 | 2 |
| rebound5_duration | 2 | 2 | none | 2 | 2 |

"None" refers only to the tested cash values 2–6 and the
chosen weight and normalization. For example at H4, joint
cash 2 and lambda=6, the terminal objective's saved witness
is stop (advantage within .001); the ever-entry objective
has a positive certified unscaled model-utility advantage
(about .237, before dividing by seven) and a 9.69% ever-entry
guarantee. Changing the objective changes whether entry has
material modeled value. Occupancy divides each career slot
by H, so a fixed weight across horizons has a different
implicit value per slot; one should not interpret the C
cutoff as saying that occupation is unimportant.

### Preference ambiguity among saved candidates

Among the five finite-weight policies saved per context,
the balanced candidate is eligible in 32 of 36 contexts
and certified uniquely best (minimum worst cross-objective
sacrifice among just those five candidates) in 17. Across
all candidate labels, 21 contexts have a uniquely certified
candidate: balanced 17, J three, C one. In the remaining
contexts the comparison does not certify uniqueness within
the stated tolerance. Scalar preference changes can also
change root mixtures (see outcomes.csv). These results
justify investigating preferences, but not adopting an
equal-weight preference assumption as universally optimal.

## Interpretation

This is a methodological extension, not a new factual claim
about a shrinking market. A policy optimized for getting a job
as soon as possible may have little value to someone who cares
about sustainability, liquidity, distress risk, or total time
in career work. Conversely, prioritizing the terminal state
can postpone the first hire even when it preserves a higher
terminal guarantee. These distinctions motivate eliciting the
worker's objective explicitly, rather than taking one scalar
employment probability as a universal welfare criterion.

The next natural experiment is global robustness to preference
ambiguity: optimize a policy against a family of target
preferences, rather than rank only several saved witnesses.
It should keep the distinction between incomplete market
evidence and unknown personal preferences, test model
assumptions explicitly, and avoid treating the illustrative
duration coefficient as measured.
