# II-M21 — Scaling the robust career-entry frontiers
2026-12-28 · The Market for Kittens II · Research draft

## 1. Scalable separation

The largest joint uncertainty set from M17 is J2:
17,881,830 separately labelled fixed closure trajectories per
cash context, plus 720 finite adjustment worlds. M21 verifies
all 240 base/path groups by polynomial range bounds. The
M19 stop sandwich implies exactly the structural relation
R = S - U (within numerical tolerance), where S=0.525793125.
Hence J2's regret restriction acts directly as a minimum
discounted utility guarantee.

All 33 J2 support queries close numerically in their first
round. No group requires explicit full expansion; all 7,920
group/candidate pairs are bounded and checked, covering
590,100,390 candidate/closure-trajectory combinations.
That count is coverage, not a claim that 590 million distinct
policies or trajectories were literally enumerated. The
366 closure-panel trajectories and 720 finite worlds per
context are evaluated directly for the master.
There are no new adverse admissions in J2. The exact fallback
is tested on a constructed example with a genuine separating
trajectory, not exercised by these particular J2 optima. An additional
exact audit of a real 34,465-trajectory J2 group agrees with the independent
forward replay on extrema and attaining labels.

| J2 cash | Cap/slice | Queries | Uniform normalized score gap |
|---:|---|---:|---:|
| 2 | Zero distress | 4 | 1.526e-9 |
| 2 | Distress <=10% | 7 | 8.38750e-5 |
| 2 | Distress + regret cap | 3 | 1.526e-9 |
| 6 | Zero distress | 8 | 1.71574e-4 |
| 6 | Distress <=10% | 8 | 1.71574e-4 |
| 6 | Distress + regret cap | 3 | 1.526e-9 |

All six meet M20's 2e-4 continuous preference resolution.

## 2. Employment and utility endpoints in J2

Separate maximizations, not necessarily attained by one policy:

| Initial cash | Distress cap | Regret limit | Maximum guaranteed E (%) | Maximum guaranteed U |
|---:|---:|---:|---:|---:|
| 2 | 0 | none | 3.9377 | 0.525793 |
| 2 | 10% | none | 4.2866 | 0.525793 |
| 2 | 10% | 0.025000001 | 0.2541 | 0.525793 |
| 6 | 0 | none | 11.2463 | 0.525793 |
| 6 | 10% | none | 11.2463 | 0.525793 |
| 6 | 10% | 0.025000001 | 0.4419 | 0.525793 |

All values rounded; upper and lower certificates are in
expected/endpoints.csv. Compared to the unconstrained-regret
10% distress slices, the illustrative near-minimax-regret
ceiling reduces maximum guaranteed employment by approximately
94.07% (cash2) and 96.07% (cash6). This contrasts with J3,
where the minimax regret benchmark already requires some entry
risk. Under the J2 oracle identity, the tight cap demands
U >= 0.500793124 directly, and exit itself satisfies that cap.
The difference is structural and conditional on constructed
rewards, horizons and uncertainty, not a field effect.

The observed lower-envelope preference crossovers in J2
without a regret ceiling at 10% distress:

| Cash | Normalized E weight w | lambda = w/(1-w) |
|---:|---:|---:|
| 2 | 0.907735 | 9.83835 |
| 6 | 0.849805 | 5.65802 |

The best observed exit witness gives way to bridge-first at
cash2 and a build/bridge lottery at cash6; when E dominates,
cash6's observed decisions become basic/build and build-first.
First-action identities are not unique-optimality claims.
With regret ceiling, the observed non-exit part is a lottery
with exit given large mass. The policy class is ex-ante
randomization, not simultaneous partial actions.

## 3. Employment floors in J2

For distress cap 10%, no regret ceiling, representative floor
utility lower witnesses are:

| Guaranteed employment floor | Cash 2 utility | Cash 6 utility |
|---:|---:|---:|
| 2.5% | 0.279834 | 0.384343 |
| 5% | infeasible | 0.242892 |
| 10% | infeasible | -0.040008 |
| 15% | infeasible | infeasible |

The 10% mandate at cash6 forces a negative worst-world
discounted utility despite being feasible, in contrast to
unconstrained utility maximization. It is not a financial
loss estimate. All 78 new J2 floors are either certified
at the 2e-4 utility resolution (48) or infeasible (30).

## 4. Closure of the three original M20 residuals

Re-run only the three affected J3 slices at a uniform
normalized support tolerance of 1e-5. The 26 support queries
(27 candidate rounds) all close individually; one
pre-existing full-world adverse label is admitted again for
k003 when starting from the M18 warm master. Independent
verification replays every J3 fixed trajectory for every
candidate and checks all exact oracle values. New upper bounds
are intersected with the original bounds at the original
stored target, rather than redefining relative floors.

| Slice | Original floor | Old gap | New gap |
|---|---:|---:|---:|
| k003 zero distress | 0.084904244956733 | 4.34982e-4 | 4.874e-9 |
| k003 regret cap | 0.0199308130280254 | 2.49018e-4 | 4.714e-9 |
| k009 regret cap | 0.034073681704246 | 3.91544e-4 | 3.832e-9 |

The original lower witnesses were already essentially tight;
better supporting upper bounds close all three residuals.
The refined relative floor tables are supplied separately,
and refinement/residuals.csv preserves the original exact
targets and bound intersections.

## 5. Combined designated design

M20 + M21 now comprise 14 continuous support slices,
182 original designated employment-floor targets
(121 at utility resolution, 61 certified infeasible).
There are no wider bounded or unresolved-feasibility rows in
that combined design. M19's 30 single-objective cells remain
unchanged. This is closure of a prespecified finite research
design plus continuous preference intervals, not a complete
four-objective Pareto surface or a claim that all parameter
settings have been examined.

The next useful question is economic sensitivity rather
than additional precision on these particular constructed
inputs: vary the labour-market contraction paths, initial
liquidity, training and outside-option parameters and the
value of employment; distinguish thresholds stable across
plausible structural alternatives from those sensitive to
a single reward specification. Keep parameter variations
separate from empirical evidence or calibration. Do not
interpret the truthful focal model as a model of advice
to misrepresent experience.
