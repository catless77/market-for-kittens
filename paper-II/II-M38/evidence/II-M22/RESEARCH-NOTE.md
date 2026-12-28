# II-M22 — Structural sensitivity and strategy stability
2026-12-28 · The Market for Kittens II · Research draft

## 1. Moving from numerical to economic uncertainty

M21 completed the designated 14 conditional preference
frontiers and 182 employment-floor targets. M22 instead
varies the newcomer and the assumed path support. There
are 35 prespecified structural cases, each evaluated at five
finite preference weights and pure employment, with an
unchanged 10% maximum distress probability.

All 210 optimization queries close at the requested normalized
2e-7 tolerance (largest numerical interval approximately
1.92e-9). There are 236 candidate rounds, 27 real adverse row
admissions across new case-specific masters, 367,239,690
candidate/closure-trajectory combinations covered, of which
19,251,222 were explicitly expanded in production and
347,988,468 covered by group interval certificates. These are
coverage counts, not counts of distinct worlds or policies.
J2 required no exact group expansion in this design.
The independent verifier directly replays every fixed closure
trajectory for every J1/J3 candidate; for J2 it independently
checks the full group bounds, panel replay and global pricing.
The 175 finite-preference decisions have no unresolved
materiality classifications at the evaluated anchors.

## 2. Liquidity is valuable, but differently across scenarios

Maximum guaranteed sustained employment percentages under full
path support and the same base personal parameters:

| Scenario | Cash 2 | Cash 4 | Cash 6 |
|---|---:|---:|---:|
| J1 | 0.8829 | 0.8829 | 0.8829 |
| J2 | 4.2866 | 8.5138 | 11.2463 |
| J3 | 9.8691 | 19.5455 | 21.4185 |

Liquidity has no discernible effect on the employment endpoint
at these three J1 anchors, but it does in J2 and J3. In J3, the
increase from cash2 to cash4 is 9.6764 percentage points, while
the increase from cash4 to cash6 is 1.8730 points. This is a
finite constructed comparison rather than an estimate of
returns to savings or a proof of diminishing marginal returns
for all liquidity values.

The maximum employment endpoint and maximum utility are
separately optimized. At the base outside reward, utility
maximum equals immediate-stop utility 0.525793125 throughout
these full-support base cases.

## 3. Contraction paths and uncertainty

Holding the J3 scenario and personal parameters fixed:

| Known support | Cash2 E max (%) | Cash6 E max (%) |
|---|---:|---:|
| Full set | 9.8691 | 21.4185 |
| Mild set | 12.4021 | 24.3034 |
| Flat only | 20.6081 | 32.4437 |

Even J1 improves markedly under the flat-only assumption
(8.9216%/15.3311% at cash2/6, versus 0.8829% with full
support). The model mathematically orders these nested sets:
narrowing the adversarial set weakly improves the optimal
guarantee and weakly reduces the required employment preference.
This is simultaneously a market-path and information-set
comparison. It cannot establish that the real market has
narrow support, or that selecting the flat path is warranted.
Cross-scenario J differences also confound other market inputs.

## 4. Training resources and bridge options

Under full J3 support at base outside reward:

| Personal parameters | Cash2 E max (%) | Cash6 E max (%) |
|---|---:|---:|
| Base: training cost 2 | 9.8691 | 21.4185 |
| Training cost 1 | 10.1517 | 26.4877 |
| Training cost 3 | 9.8691 | 21.4185 |
| Weaker bridge (net 0, reward 0.03) | 6.2051 | 21.4185 |

Cheaper training improves the employment ceiling by 0.2826
points at cash2, versus 5.0692 points at cash6. The weaker
bridge option cuts the cash2 maximum by 3.6640 points, whereas
the cash6 endpoint is unchanged at numerical resolution.
The training change concerns resource tokens (not the training
reward cost or uncertain success rate); the bridge intervention
changes two linked inputs together. The results are not
evidence of causal training returns, monotonicity across all
cash states, or real bridge-work availability.

## 5. The outside option changes the decision, not employment capacity

For base training cost, changing outside reward from 0 to
0.18 or 0.36 does not change maximum guaranteed E, by theorem:
outside reward affects utility alone, not action availability,
transitions, or the distress constraint. But it substantially
changes the value of immediate stopping.

At J3 r=0, the utility-maximizing observed first action is
bridge, with guaranteed career employment zero. Its utility
is 0.410030625, above immediate stop 0.132200625 by 0.27783.
Hence "material continuation" at zero employment preference
does not necessarily mean pursuing a career-entry job.

For lambda=3, where higher means more weight on employment,
the continuous Lipschitz/monotonicity certificates bracket
the outside reward at which immediate exit becomes within the
chosen 0.001 utility materiality tolerance:

| Cash | Threshold r lower | Threshold r upper |
|---:|---:|---:|
| 2 | 0.16946 | 0.17954 |
| 6 | 0.26777 | 0.35954 |

At lambda=6, the cash2 threshold is [0.29379,0.35954].
Cash6 has a material advantage over immediate stop throughout
the studied [0,0.36] domain at lambda=6. At lambda=12 both cash
contexts do. These bounds use monotonicity and discounted
outside occupancy, not interpolated point estimates.

## 6. Preference thresholds and strategy stability

For the unnormalized objective U+lambda E, define the
materiality threshold as the infimum employment weight at
which the optimal advantage over immediate stop exceeds
0.001 constructed utility units. With the earlier support
certificates at identical inputs, six full-support baseline
thresholds are tightly bracketed:

| Scenario | Cash2 | Cash6 |
|---|---:|---:|
| J1 | 16.86418 | 16.86418 |
| J2 | 9.86375 | 5.66777 |
| J3 | 3.24356 | 2.10390 |

Values are rounded; each of these six certified intervals is
no wider than 2.1e-6 (in lambda units). These differ from
M20/M21's zero-advantage observed witness crossovers because
M22 uses explicit materiality delta=0.001. They are bounds
on objective improvement, not unique first-action identities.
In all, 10 of the 35 tightened brackets are no wider than
0.05; 25 are wider but finite. Those residual widths are
reported rather than silently interpreted as exact thresholds.
M22 has not computed continuous full frontiers for every
perturbed case; only the anchors and materiality brackets.

Across the prespecified 35 cases (not a probability measure),
the counts of material improvement over immediate stop are:

| Employment weight | Material cases | Exit within tolerance |
|---:|---:|---:|
| 0 | 4 | 31 |
| 1 | 4 | 31 |
| 3 | 14 | 21 |
| 6 | 26 | 9 |
| 12 | 30 | 5 |

At lambda=3, all full-support J1/J2 base contexts and J3
cash2 are within tolerance of immediate stop, whereas J3
cash4 and cash6 have materially better policies under the
constructed reward assumptions. The observed first strategy
at those two J3 points is respectively bridge-first and
basic-application-first. The four outside/training corners
in J3 cash2 give interaction intervals containing zero at
each of the five finite preference anchors; no claim of
global absence of interaction follows.

## 7. Implications and limitations

The central research result is conditional: a "best" strategy
depends on market path support, individual resource constraints,
the outside option and the weight assigned to sustained employment.
The identity of a first action is especially sensitive to
changes in these inputs; the certified object is an objective
bound, not a unique recommendation. The hypothetical full-world
uncertainty, welfare reward and token resource system are not
validated estimates of real people, costs or market outcomes.

We do not recompute the perturbed known-world oracle or regret
ceiling in this milestone; the prior M20/M21 results remain
valid only at their original coordinates. We also do not alter
screening or retention probabilities, rebuild market equilibria
for novel contraction paths, change the horizon, or introduce
inaccurate focal applications.

The next milestone should investigate joint uncertainty in
transition parameters (e.g. training success, screening,
retention and market-path support) and identify robust
strategy dominance or bounded reversals across defensible
parameter sets. Keep the distinction between known personal
parameters and latent market uncertainty, and be explicit
about empirical calibration gaps.
