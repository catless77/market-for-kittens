# II-M20 — Cross-objective robust policy trade-offs
2026-12-28 · The Market for Kittens II · Research draft

## Overview

M19 settled each of the declared 30 one-objective cells at its
stated numerical resolution (including certified infeasibilities).
That does not settle the multi-objective problem. M20 constructs
a continuous normalized employment-utility preference frontier
conditional on a distress budget, optionally with a limit on
worst-world opportunity loss relative to the omniscient oracle.
The model is deliberately unchanged, and the weights are not
estimated from real people.

## 1. Numerical results

Maximum guarantee endpoints (rounded; E in percent, U in constructed
utility units). The two columns optimize different objectives and
need not be attained together.

| Context | Cash | Distress cap | Positive regret ceiling | Maximum E (%) | Maximum U |
|---|---:|---:|---:|---:|---:|
| J1 | 2 | 10% | none | 0.8829 | 0.525793 |
| J1 | 6 | 10% | none | 0.8829 | 0.525793 |
| J3 | 2 | zero | none | 9.4338 | 0.525793 |
| J3 | 2 | 10% | none | 9.8691 | 0.525793 |
| J3 | 2 | 10% | 0.0730252 | 2.2145 | 0.500020 |
| J3 | 6 | zero | none | 21.4185 | 0.525793 |
| J3 | 6 | 10% | none | 21.4185 | 0.525793 |
| J3 | 6 | 10% | 0.1226761 | 4.5432 | 0.474592 |

The regret ceilings use the M19 upper minimax-regret solutions
plus 0.025. They substantially restrict maximum employment in
both J3 contexts. Allowing distress up to 10% improves the
employment endpoint by roughly 0.4353 percentage points at
cash 2 and not at cash 6, conditional on this model. Zero
distress here is a model event constraint, not a guarantee of
real safety or well-being.

The two objectives are different: exit can maximize U even
when employment is feasible, and suppressing worst-case regret
can substantially reduce the maximum attainable employment.
Regret-constrained U maxima are smaller than the unconstrained
ones because always-stop can itself violate the ceiling.

## 2. Preference regions: what would have to matter more?

For w in [0,1], maximize w E + (1-w) U with the stated ceilings.
Equivalently, for w < 1, optimize U + lambda E with
lambda=w/(1-w). The best observed witness first departs from
immediate exit at the following crossovers in unconstrained-regret
slices with distress cap 10%:

| Context | Cash | w crossover | lambda | Utility weight per percentage point E |
|---|---:|---:|---:|---:|
| J1 | 2 or 6 | 0.943665 | 16.7509 | 0.167509 |
| J3 | 2 | 0.763656 | 3.2311 | 0.032311 |
| J3 | 6 | 0.677340 | 2.0992 | 0.020992 |

These are best-observed-witness crossovers, not proofs of exact
unique optimal-policy change points. The all-weight certificate
bounds score suboptimality of the best observed witness, not
its action identity. In J3 cash 2, higher employment preference
produces basic-application, basic/bridge lottery and bridge-first
regions. Under J3 cash 6 the observed exit/application region
structure is simpler. The higher-cash case needs less weight on
employment to favor a non-exit witness. The underlying outside
option, horizon, reward specification, and full world support
are essential to this result. In J1 and J2, M19's oracle is
always-stop utility S in all worlds, hence R = S - U for this
model. A regret cap there would reduce to a lower utility
guarantee; M20 does not compute new J2 numerical regions.

See regions.csv for exact numerical witness coordinates, actual
first-action lottery masses and the uniform slice score bound.
These are not instruction lists; subsequent actions depend on
public histories under the inherited admissibility constraints.

## 3. A different question: required minimum employment

With distress at most 10% and no new regret restriction, the
utility achieved at selected guaranteed employment floors is:

| Employment floor (%) | J3 cash 2 | J3 cash 6 |
|---:|---:|---:|
| 2.5 | 0.445015 | 0.473312 |
| 5 | 0.364237 | 0.420831 |
| 10 | infeasible | 0.315870 |
| 15 | infeasible | 0.210908 |
| 20 | infeasible | 0.105946 |

These entries are rounded lower witnesses; the associated upper
bounds are within 5e-9 in these listed feasible cells.
The 15% cash-6 result independently corresponds to the M18/M19
mandated-utility cell. Under the illustrative regret ceiling,
cash 2 cannot guarantee 2.5% and cash 6 cannot guarantee 5%.
For cash 6 the 2.5% floor remains feasible with utility
in [0.4509894, 0.4511823] (rounded).

For all eight slices combined: 104 floors, 70 with utility
intervals at the 2e-4 resolution, 31 certified infeasible and
three bounded wider intervals. None has unresolved feasibility.
The bounded residuals are:

| Slice | Relative floor | Utility interval | Gap |
|---|---:|---:|---:|
| J3 cash 2, zero distress | 90% | [0.25096745, 0.25140243] | 0.00043498 |
| J3 cash 2, distress + regret cap | 90% | [0.45964264, 0.45989166] | 0.00024902 |
| J3 cash 6, distress + regret cap | 75% | [0.43190263, 0.43229418] | 0.00039154 |

The relative floor is a fraction of that slice's feasible
maximum employment witness. The whole preference score
frontier nevertheless meets the stated normalized tolerance.

## 4. Computational closure

| Context/slice | Queries | Candidate rounds | Maximum continuous score gap |
|---|---:|---:|---:|
| J1 cash2, d10 | 4 | 4 | 1.526e-9 |
| J1 cash6, d10 | 4 | 4 | 1.526e-9 |
| J3 cash2, d00 | 8 | 9 | 1.98938e-4 |
| J3 cash2, d10 | 12 | 12 | 7.85752e-6 |
| J3 cash2, d10 + regret | 3 | 3 | 7.23799e-5 |
| J3 cash6, d00 | 3 | 3 | 1.526e-9 |
| J3 cash6, d10 | 3 | 3 | 1.526e-9 |
| J3 cash6, d10 + regret | 5 | 5 | 1.48603e-4 |

All 42 weight queries close at numerical score tolerance 2e-7;
43 candidates are replayed over every joint trajectory and finite
world of their respective contexts. One new adverse row is
admitted for k003, beyond its warm master; its trajectory label
was already admitted in the other J3 cash context by M18.
Thirty best-witness regions and 104 floor cells are checked.
Full joint support is unchanged: a new row is disclosed
in the master, not introduced into the uncertainty set.

## 5. Interpretation and next milestone

M20 exhibits a trade-off between getting a job, protecting
discounted utility, avoiding distress, and insuring against
opportunity loss. Exit is not an unconditional prescription:
the observed witnesses change as employment is given more
weight. Conversely employment-only optimization can select
lower-utility ties. We neither calibrate the scenario/world
support nor identify real preference weights; we do not
estimate the incidence or benefit of inaccurate applications.
No ethical claim follows merely from the constructed optimum.

M21 should extend the continuous preference analysis to J2's
large trajectory support using certified pruning and exact
separation where necessary, and seek tighter bounds for the
three M20 floor residuals. Alternative regret caps and
stress-testing economic parameters then become meaningful
follow-on questions. Avoid claiming a completed global
four-objective Pareto surface from these eight slices.
