# The Market for Kittens II — II-M04
## Dynamic career-entry optimization under uncertainty

2026-12-27 | v0.4.0 | computational research note; all inputs constructed.

### 1. A job offer is not an entire career

M01 compared a single hiring funnel; M02 introduced congestion; M03 introduced Bayesian screening. M04 adds actual skill acquisition, repeated search, work-based learning, employment separation and wage progression. We evaluate expected normalized lifetime-within-horizon utility and, separately, terminal employment probability. This is a single-candidate model against a fixed background market; general-equilibrium feedback and lasting reputation remain absent.

Consider 12 periods, initially unemployed and not yet competent (U0), with true world contraction. The first two periods have J=100, the next two J=40, and the rest J=20. M03 screening conditions and later career parameters remain otherwise fixed.

| Policy (held fixed during the run) | Normalized discounted value | P(employed at H+1) | P(competent at H+1) |
|---|---:|---:|---:|
| Fixed passive truthful search | 1.2985 | 5.85% | 5.33% |
| Fixed larger truthful search effort, same signals | 1.1566 | 9.25% | 8.38% |
| Fixed evidence-based truthful search | 1.6714 | 18.52% | 16.51% |
| Fixed inaccurate-claim package | 1.0164 | 4.02% | 4.49% |
| Learn until competent, then evidence-based search | 3.1388 | 42.77% | 99.92% |
| Known-world utility optimizer | 3.1591 | 37.48% | 99.54% |
| Known-world employment optimizer | 3.1388 | 42.77% | 99.86% |
| Rectangular robust utility optimizer | 1.1619 | 0.00% | 0.00% |
| Rectangular robust employment optimizer | 3.1388 | 42.77% | 99.86% |

Figures are conditional model outputs. In particular, competence near 100% arises from many attempts at the hypothetical binary learning probability, not actual observed training efficacy. These packages have different assumed costs and reach/progression mechanisms, not randomized treatment effects. Entry survival and later employment survival are separately modeled.

The higher pure-search effort benchmark improves the terminal-employment probability but reduces normalized utility relative to passive search under the constructed cost schedule. The utility-optimal known-world rule learns in U0 for periods 1–9, then waits in U0 for the final three; in U1 it uses evidence search in periods 1–10, passive search in period 11, wait in period 12. This is a state-contingent rule, not a fixed sequence of activities. The value of time and the stipulated terminal continuation proxy produce the end-of-horizon behavior; more realistic terminal values or liquidity constraints could change it.

### 2. A matched contraction counterfactual

Known-world utility optimization, H=12, U0, compare identical parameters with only the vacancy path changed:

| World | Initial action | Value | Terminal employment | Expected training periods |
|---|---|---:|---:|---:|
| Stable (100/100/100) | Learn | 4.6569 | 69.30% | 2.217 |
| Contraction (100/40/20) | Learn | 3.1591 | 37.48% | 2.212 |

This is a 32.16% decline in normalized utility under the fixed constructed transition technology; terminal employment falls 31.82 percentage points. For a known-world contraction, the utility optimizer initially learns from U0 but searches with evidence from U1. A different horizon can reverse whether the investment makes modeled sense: at H=1 the utility optimizer waits from U0; at H=4,8,12 it learns in the construction. With the hard-learning world, H=4/8 favor evidence search from U0 and H=12 favors learning, conditional on its jointly altered career parameters.

### 3. Information incompleteness: robust does not mean “pick the most pessimistic world once”

Rectangular robustness solves a stagewise adverse-switching game. From U0 at H=12 its utility optimizer waits throughout realized U0 paths, attaining V=1.16187 under every fixed world and under the stronger switching guarantee. This is exactly the discounted b=.12 flow with no terminal skill/employment reward; it is not a recommendation to stay unemployed. It occurs because the stated adverse-switching guarantee can punish skill investment with hard learning and then punish search with distrust, and because this objective contains a positive unemployment flow, search/training costs and no minimum employment target. From U1 the same robust optimizer starts with evidence search, showing that the skill state matters.

Under the alternative terminal-employment objective the robust policy starts with learning from U0. Its rectangular terminal-employment guarantee is 13.686%, whereas evaluating the same state-time rule in the five fixed worlds gives:

| Actual fixed world | Terminal employment probability | Normalized utility (evaluated, not optimized) |
|---|---:|---:|
| Stable | 71.56% | 4.6539 |
| Contraction | 42.77% | 3.1388 |
| Weak screening bundle | 63.49% | 4.0968 |
| Distrust bundle | 28.07% | 1.9378 |
| Hard learning bundle | 20.02% | 1.0571 |

The gap between 13.69% and 20.02% is informative about the extra conservatism of arbitrary stagewise switching. The terminal-employment optimizer ignores costs when choosing actions, so the worst-fixed-world utility is only 1.0571. Neither optimizer alone settles practical priorities.

The separate restricted menu (30 predeclared policies, no re-optimization once chosen) yields, for H=12,U0:

| Criterion | Winning menu policy (unrestricted and truthful tie) | Criterion value |
|---|---|---:|
| Maximize minimum fixed-world utility | Hard-learning-world utility policy | 1.43446 |
| Minimize maximum fixed-world utility regret | Contraction-world utility policy | .30222 |
| Maximize minimum fixed-world terminal employment | Hard-learning-world employment policy | 20.364% |
| Minimize maximum fixed-world employment regret | Hard-learning-world employment policy | .02644 percentage points |

These are best in the evaluated menu, **not global solutions to a fixed but unobserved world problem**. The first can exceed the rectangular utility value because it need not withstand arbitrary switching. The hard-learning-world utility policy trades away benefit in stable worlds (maximum utility regret 1.2854); the contraction-world utility policy achieves a much smaller maximum regret (.3022) but a lower minimum fixed-world utility (1.1322). This is a meaningful decision distinction under incomplete information, not identified empirical preferences.

### 4. Does extending the feasible set to inaccurate claims help?

Both objectives, four horizons, five known-world and one robust decision problem per objective. There are 3,000 matched unrestricted/truthful state-time decisions, including 600 unemployed state-time decisions and 2,400 forced work decisions. In the canonical construction:
- Unrestricted and truthful values coincide in all 3,000 matched decisions.
- The inaccurate-claim action is never an optimal action or an optimal tie in any of the 600 unemployed comparisons.
- The fixed inaccurate-claim benchmark is inferior to learning-plus-evidence search in the matched contraction example.

This is conditional evidence from the computational model, not a verdict about the actual labour market. In particular the M03 signal and admission rates and all career parameters are synthetic; lasting reputational losses are absent. An executable noncanonical support-boundary witness uses a marginal probe where the background F cohort is absent and shows the unrestricted feasible set can strictly improve terminal employment in that alternative model. That extrapolation has no empirical support, and is only a software/theory counterexample to universal dominance. We do not optimize the degree or methods of résumé inaccuracy.

### 5. What we should do next

II-M05 should develop a constrained, risk-aware decision frontier: minimum acceptable employment probability, liquidity/ability to finance learning, switching/continuation costs, and sequential posterior learning when the unknown market is persistent rather than freely switching. The immediate methodological priority is a time-correlated ambiguity model or belief-state formulation and sensitivity analysis over credible ranges for human-capital efficacy, search effort, post-hire outcomes and losses. Separately, use external evidence only to inform parameter sets with clear construct, transportability and provenance checks. An equilibrium feedback model should follow rather than pretending the background applicant mix is unaffected by widespread adoption.

### Qualification

The independent reference anchors the five config files, reconstructs all 1,008 M03 strata and 2,688 individual conditional funnels, checks 1,200 transition rows, and uses dense arrays with separate backward policy valuation and forward probability propagation. Across ten expected tables, 447,682 cells are independently checked. A two-state, two-action, two-world, three-stage game exhausts 4,096 player/nature state-time policy pairs and verifies the rectangular recursion; a distinct example confirms why fixed-world and switching-world guarantees differ. Boundary tests exercise zero capacity, wage timing, learning/separation, feasible action enlargement, probability conservation and 3,000 matched action-set decisions. Thirty diagnostic-specific output mutations reject. All canonical output files reproduce byte-identically on the tested R environment; these are model/software checks, not observations. No claim of production source-mutation coverage or formal proof of every program path is made.
