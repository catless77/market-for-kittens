# The Market for Kittens II
## II-M01 — first results from the static employment funnel

2026-12-27 | v0.1.0 | computational research note, constructed scenarios only

**Research question.** Can a person-level strategy comparison distinguish opportunity, screening, and longer-run job retention, while exposing which assumptions determine the decision? M01 establishes the arithmetic and decision rules, not a conclusion about an observed contracting market. See MODEL.md for the precise event definition and SOURCES.md for literature context.

## 1. Conditional comparison, full scale

P = passive truthful; V = active truthful and verifiable skills; F = materially inaccurate claim as an abstract package. W1 and W2 are constructed alternative worlds with different rates for F. These are assumptions, not estimated weak/strong screening environments.

| World | Action | Opportunity | Conditional rejection | Conditional retention | Sustained employment |
|---|---|---:|---:|---:|---:|
| W1 | P | 15% | 5% | 85% | 12.1125% |
| W1 | V | 24% | 5% | 90% | 20.5200% |
| W1 | F | 30% | 5% | 90% | 25.6500% |
| W2 | P | 15% | 5% | 85% | 12.1125% |
| W2 | V | 24% | 5% | 90% | 20.5200% |
| W2 | F | 30% | 25% | 70% | 15.7500% |

These six rows reproduce the four screenshot scenarios with common P and V. F's advantage over V in W1 is +5.13 percentage points, and the difference is -4.77 points in W2. Separate factorial perturbations, holding F's opportunity constant:

| q level | r level | F sustained | F minus V (percentage points) |
|---|---|---:|---:|
| W1 | W1 | 25.65% | +5.13 |
| W1 | W2 | 19.95% | -0.57 |
| W2 | W1 | 20.25% | -0.27 |
| W2 | W2 | 15.75% | -4.77 |

This isolates arithmetic dependence on both conditional rates, not actual screening effects or feasible ways of changing them. Opportunity and retention need separate data; being offered or starting a job does not measure sustained employment.

## 2. Decision criteria and specified preferences

For the sustained-employment objective and the two-world finite uncertainty set:

| Action | Worst S | Best S | Maximum regret |
|---|---:|---:|---:|
| P | 12.1125% | 12.1125% | 13.5375 pp |
| V | 20.52% | 20.52% | 5.13 pp |
| F | 15.75% | 25.65% | 4.77 pp |

The maximum worst-case probability is attached to V; the minimum worst-case regret among these three pure actions is attached to F. **This is a criterion-dependent ranking in two invented worlds.** The world's actual probability and uncertainty set are unknown, and the action set is incomplete. No general optimality or advice to misrepresent experience follows. The common P/V rates and comparative F rates are imposed, not tested.

For a separate illustration, the constructed_net utility uses the following normalized quantities (none payoff = 0 and sustained = 1 for every action). Cost C and skill benefit K are incurred/obtained independently of branch completion.

| Action | C | K | Rejection payoff | Early exit payoff |
|---|---:|---:|---:|---:|
| P | .01 | 0 | 0 | .10 |
| V | .07 | .06 | 0 | .10 |
| F | .02 | 0 | -.15 | -.15 |

These are purposely uncalibrated utility values, not actual fees, wages or sanctions.

| Action | W1 utility | W2 utility | Max regret |
|---|---:|---:|---:|
| P | .1132625 | .1132625 | .1167125 |
| V | .1974800 | .1974800 | .0324950 |
| F | .2299750 | .1161250 | .0813550 |

Here both criteria select V. The change is conditional on the extra valuations. There is no unique real-world recommendation from this sensitivity: using S as if it were the full utility is itself an assumption. Weight-frontier CSVs characterize affine crossings rather than assigning probabilities to worlds. The displayed crossings are not measurements of the frequency or controllability of regimes.

## 3. Contraction mechanism: a negative result that matters

With a common multiplier m > 0 on all three p values in a world, S_m(a) = m S(a). Consequently, employment-only rankings are invariant to all positive m, not merely the five plotted grid points; at m = 0 all sustained-employment probabilities are zero. An affine utility can instead have pairwise crossings since fixed cost and skill benefit are not multiplied. The exact scale frontier records those crossings under the assumed values.

This result diagnoses the weakness of modelling contraction as a common downward shift to opportunities. It cannot answer how contraction changes *relative* access, market composition, or employer behaviour. II-M02 must place strategies in a shared capacity-constrained market and make aggregate placement opportunities satisfy conservation.

## 4. Qualification and limits

Seven CSV tables; 78 canonical input cells and 952 output cells checked by independent reference using artificial integer path lattices and a separate payoff evaluation. The 1,331 core parameter triples are exhaustive only on the chosen denominator-10 grid; the conservation and positive-scale order results hold algebraically on the continuous domain. 28 targeted malformed-input/output mutations rejected. Fresh generation reproduces the seven frozen CSVs byte-for-byte in the tested environment. See VERIFICATION-RESULTS.txt. No generated number is empirically identified.

The real decision depends on credible person-level multi-stage outcome data, utility and horizon, unobserved skill and strategy selection, learning and belief changes, competing strategies, market demand and the uncertainty set. The model does not advise misrepresentation or specify deception techniques. We should develop legitimate skill, credential and search pathways as actual candidate actions in later waves.
