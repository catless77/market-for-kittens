# II-M23 — Research note

## Executive finding

The all-adverse corner's conditional optimal value is also attainable
against the full hidden eight-regime support at all six tested
cash/preference combinations (gap upper <=1.14e-9 in normalized score).
However, nominal policy transfer is not generally robust. At cash 2
the nominal employment endpoint violates the distress cap under
joint stress. At finite preferences, a strategy optimal in the
nominal model can fall below the immediate-exit utility.

This is conditional evidence inside a fixed, constructed J3 model,
not an empirical conclusion about a particular real labour market.

## 1. Maximum guaranteed terminal career employment

Four-period horizon, full path set, 10% distress cap.

| Initial cash | Nominal | All-adverse known | Joint hidden |
|---:|---:|---:|---:|
| 2 | 9.8691% | 5.8329% | 5.8329% |
| 6 | 21.4185% | 12.5435% | 12.5435% |

Relative reductions are approximately 41% in each context. Additional
liquidity still materially improves career employment conditional on the
joint support, but does not restore the nominal employment frontier.
These are separately optimized endpoints; they are not unconditional
expected employment rates or causal treatment effects.

For cash 2 the nominal employment-only witness is a lottery with
initial build probability 57.6784% and bridge 42.3216%. Its performance
on the full eight-regime union is E=5.6822%, D=10.4955%, U=.03630.
The witness fails D<=10%, despite satisfying the nominal cap.
The joint employment-only witness has E=5.8329%, D=10.0000% and
U=.01462. Its initial build probability is 98.9562%, bridge 1.0438%.
The initial probabilities do not prescribe exact later actions or
establish uniqueness; the complete rules are recorded.

For cash 6 the nominal and joint employment-only witnesses have
equivalent E,D,U in every tested world to tolerance: the same
nominal witness remains feasible and optimal for the hidden joint
employment-only objective. That does not hold for all preferences.

## 2. Preferences determine whether stress changes the action

At finite lambda=3 and 6 (unscaled score U+lambda E):

| Cash | Preference | Nominal first action | Joint first action | Joint optimal advantage over immediate stop |
|---:|---:|---|---|---:|
| 2 | 3 | stop | stop | 0 |
| 2 | 6 | basic 94.81%, bridge 5.19% | stop | 0 |
| 6 | 3 | basic | stop | 0 |
| 6 | 6 | basic | bridge | +.16047 |

Stop is optimal to numerical tolerance in the indicated queries,
rather than claimed uniquely optimal. Bridge-first is temporary
work in the model, not preparation exclusively through training.
At cash 6, lambda=6, the joint optimum sacrifices some terminal
employment relative to the joint employment-only endpoint
(11.9259% vs 12.5435%) for more utility. No distress occurs.

In contrast, fixed nominal witness transfer gives:

| Cash | lambda | Worst-case U+lambda E minus immediate stop |
|---:|---:|---:|
| 2 | 3 | 0 |
| 2 | 6 | -.09170 |
| 6 | 3 | -.22633 |
| 6 | 6 | +.14998 |

Under the hidden joint support, nominal search at cash 2/lambda 6
and cash 6/lambda 3 is materially inferior to exit. In the cash
6/lambda 6 context it still outperforms exit, yet the joint
optimised first bridge strategy has a normalized worst-case
score shortfall improvement about .001500 (unscaled .01050).

## 3. Robust optimality is not pointwise dominance

The three witness policies at each of six preference/cash combinations
yield 18 paired comparisons. Ten are equivalent in E,D,U across
the entire union to tolerance; eight have no pointwise Pareto
dominance, and all eight exhibit rank reversal for the corresponding
worldwise weighted score. No pair has strict pointwise Pareto
dominance. A robust policy can have a better worst-case objective
and still lose in some individual fixed worlds.

For example, cash 2/lambda 6 joint versus nominal has
pointwise normalized weighted differences from -.29517 to +.01291
across the same fixed worlds (joint chooses stop, nominal searches).
A wins in some worlds and loses in others; there is no universal
dominance. The paired metric differences are not differences of
worst-case extrema. Most differences between the corner and joint
witnesses are only floating-point roundoff. Equivalence concerns
the metrics, not identity of code or uniqueness of policies.

The all-adverse conditional optimum and joint optimum coincide
to numerical tolerance at the tested anchors. This does NOT
prove the all-adverse point dominates the other regimes for
arbitrary policies, that it is always worst for all preference
weights, or that more severe/out-of-grid stresses are irrelevant.
No probability weights or expected value of shock information are
specified. The difference between nominal and joint support
optima measures conditional ambiguity cost, not a welfare estimate
for real newcomers.

## 4. Material continuation thresholds

The infimum preference required for optimal participation to beat
immediate exit by more than .001 utility units is bracketed as follows:

| Cash | Earlier M22 nominal (tighter) | M23 joint (three anchors) |
|---:|---:|---:|
| 2 | 3.24355514–3.24355520 | 6.01714–8.78073 |
| 6 | 2.10390388–2.10390390 | 3.00797–4.66279 |

Both altered brackets are wider; they are not precise switch points.
The lower bound follows from the immediate-exit comparison and
the Emax Lipschitz bound, and the upper from actual policy witnesses.
The M23 raw (three-anchor) nominal brackets are separately retained.
A larger initial liquidity lowers the threshold in these two cases;
nothing here proves global monotonicity of the liquidity effect.

The exercise highlights a practical research distinction: a strong
employment preference can justify continuing even under stress,
while a low preference makes the outside option attractive. Liquidity
changes both feasible choices and the utility tradeoff. The best
strategy depends jointly on preferences, resources, and market
transition uncertainty.

## 5. Qualification and residuals

18 support queries, 40 sparse-master rounds, 24 actual adverse row
admissions, and a maximum normalized numerical gap 1.215e-9 (rounded
up). Each joint context comprises 2,457,504 fixed worlds, with no
rectangular independence over time. 42,391,944 candidate-world
combinations evaluated in the optimisation rounds; another 44,235,072
policy-world evaluations in 144 regime-policy transfers, and 144
paired regime comparisons. These are deterministic computational
counts, not sample sizes. The independently implemented exact replay
checks all of them at the declared numerical tolerance. See
VERIFICATION-RESULTS.txt for actual executed checks.

All stress magnitudes and preferences are chosen illustrative design
points; there is no calibration. Only J3 and two cash values are
covered. The eight-point set has not been extended to a continuous
box. The original population/firm adjustment paths are held fixed;
the tagged transition shock is not an equilibrium effect. No updated
regret oracle, full continuous frontier, or full policy-class dominance
proof is claimed. No focal deception strategy is introduced.
