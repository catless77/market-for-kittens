# II-M17 — Equilibrium correspondence and adaptive best-response closure
2026-12-28 | Constructed methodological study.

## Executive finding

M16's bounded feedback conclusion does not universally survive stronger strategic adjustment. Some constructed markets have no pure equilibrium and persistent cyclic revision is possible. In the high-capacity, high-cash context, adding reachable closure states lowers the robust employment upper endpoint below the M16 optimum. Crucially, full-closure support is combinatorially large: exact stage correspondences and exact trajectory counts are available, but we distinguish panel optima from rigorous lower and upper bounds over the complete support.

## 1. Complete static games, not just selected equilibria

We retain all six M16 contexts and all of their original market primitives. The stage game is enumerated over every feasible background composition and regime at each distinct primitive/vacancy combination. There are 56 distinct graphs, 146,720 states and 565,350 best-response edges. Static pure equilibrium count across graph coordinates is 142. Forty-five graphs contain cycles; in five graphs no pure equilibrium exists and a cyclic sink component is present. The latter are:

| Initial anchor | Current J | Source technology | Lambda | Pass scale |
|---|---:|---|---:|---:|
| High-heavy J2/B26 | 1 | Equal intake | 0 | 1 |
| High-heavy J2/B26 | 1 | Faster strict | 0 | 1 |
| Low-heavy J3/B26 | 2 | Baseline | 2 | 0.75 |
| Low-heavy J3/B26 | 1 | Equal intake | 0 | 1 |
| Low-heavy J3/B26 | 1 | Faster strict | 0 | 1 |

All five are retained; there is no pure-only conditioning or synthetic pure-equilibrium substitution. These counts are not frequencies of real markets. A nontrivial strongly connected component is a possible improving-move cycle; a closed component is a sink, but we do not claim a particular scheduler converges in finite time. The background game excludes the focal, uses static skill composition and a myopic payoff. Shock activation and no movement before activation match M16.

## 2. Why a simple equilibrium-selection assumption is insufficient

The equal-intake, high-heavy J2 case at J=1/full pass scale has no pure state and a 113-state closed cyclic component. An early contraction with three active periods permits exactly 113^3 = 1,442,897 endpoint sequences for a given eligible source/path. We preserve the complete correspondence using layered integer prefix counts. The full closure contains:

| Anchor | Full endpoint trajectories | Declared selector trajectories |
|---|---:|---:|
| J1/B20 low-heavy | 132 | 132 |
| J2/B26 high-heavy | 17,881,830 | 366 |
| J3/B26 low-heavy | 306,108 | 522 |
| Total | 18,188,070 | 1,020 |

Each count includes the persistent source/parameter/path labels and distinct endpoint sequences. It is not a probability, number of observed people or count of distinct stage-level improvement paths. The original 2,160 M16 finite-speed worlds are retained as additional possible worlds. The constructed total for the full joint problem is 18,190,230 labelled trajectories. Within the declared selector panel the three selectors (least reachable state, greatest reachable state, cyclic-preferred median) sometimes coincide; exact duplicate sequences within the same base/path are merged, with the selector mapping kept. The panel is not claimed to cover every trajectory or represent realistic selection behavior.

The complete support is represented by 30,008 graph/start/end reachability rows, 2,880 layer rows and 82,080 marginal tagged kernel rows. Among 7,758 activated source/path/time/start coordinates, 4,836 have no reachable pure equilibrium. This counts reachable start-state coordinates, not trajectories or field frequencies.

## 3. Career entry: finite feedback, panel closure and full bounds

Maximum guaranteed terminal target-sector employment at an ever-distress cap of 10%, percent. All columns are model-based. M16 finite_joint and M17 joint panel are certified values at declared tolerance. The last column is an interval for the actual full joint optimum including every closure trajectory.

| Initial vacancies / cash | M16 finite joint | Closure panel only | M17 joint panel | Full joint interval |
|---|---:|---:|---:|---:|
| J1 / 2 | 0.8829 | 0.8829 | 0.8829 | [0.8829, 0.8829] |
| J2 / 2 | 4.2866 | 4.4229 | 4.2866 | [4.2866, 4.2866] |
| J3 / 2 | 10.4801 | 11.1105 | 10.2608 | [7.6918, 10.2608] |
| J1 / 6 | 0.8829 | 0.8829 | 0.8829 | [0.8829, 0.8829] |
| J2 / 6 | 11.2463 | 12.6204 | 11.2463 | [11.2463, 11.2463] |
| J3 / 6 | 23.8327 | 22.2450 | 22.2450 | [16.8525, 22.2450] |

Four contexts have full intervals numerically closed at inherited tolerance. In J3/cash2, even though closure-only panel improves over M16, the joint panel decreases because its common policy must satisfy all regimes. The full optimum is at most 10.2608%, at least 7.6918%. In J3/cash6 the upper endpoint 22.2450% is already 1.5877 percentage points below the M16 optimum, and a policy witness guarantees at least 16.8525% with zero distress over **all** full closure trajectories. The true decline relative to M16 is bounded below by the upper-endpoint comparison, not identified exactly. These are robust model implications, not estimated career success probabilities.

The unconstrained utility value remains approximately 0.5257931 in all contexts and is certified also over full support by the inherited outside-stop option and the panel upper bound. Negative-regret intervals are much wider; our bound on the known-world optimum is deliberately conservative. This does not establish that outside-stop is empirically desirable.

## 4. Policy transfer and mandate feasibility

In k009 (J3/cash6), the M16 finite-joint mandated-utility optimizer guarantees 15% employment with zero distress on its own support. Literal transfer of the selected mixture to the expanded M17 panel instead gives 12.78675% employment and zero distress: a 2.21325 percentage-point shortfall. No history is patched in this transfer. This is a counterexample for the selected mixture, not every M16 optimum.

Reoptimization on the panel restores the 15% floor. M16 finite-joint utility optimum with this mandate is 0.2292113; panel joint optimum is 0.2217929. The original panel-optimized mandate witness only proves 13.09665% on full closure via the conservative bound, so it alone is insufficient to certify full feasibility. But the full-support employment-zero optimizer's bound proves 16.85252% with zero distress. Mix that already qualified policy with outside-stop (weight 0.890074656 on the employment policy, remaining weight on outside-stop) to achieve a certified 15% employment floor and zero distress. Its conservative utility lower bound is -0.6182714, versus the full upper bound 0.2217929. This proves full feasibility with a wide utility gap. Five other contexts are full-infeasible by their panel mandate upper certificates.

Thus the milestone separates "a robust career-entry mandate is feasible" from "its optimum utility is tightly characterized." In particular the 0.2217929 panel upper endpoint is not a full-closure point estimate.

## 5. Verification

The independent forward-prefix queue enumerates every graph state and best-response edge, audits SCC membership and the acyclic condensation, independently propagates exact counts and selector traces, and verifies all marginal and panel kernels. The normalized reference history trees audit all 36 pools and 180 declared objective cells: 150 certified panel optima, 30 infeasible mandates. There are 142 distinct deterministic policy witnesses globally replayed in the pool solutions, 82,962 pool history nodes and 120 predecessor endpoint checks. Independently reconstructed full-support total variation and marginal-product replay certify 30 full objective intervals or infeasibilities. Four employment-ten intervals close numerically; two remain meaningfully wide. Five mandates are full infeasible, one full feasible with a wide bound. All 34 CSV tables reproduce byte-identically.

See VERIFICATION-RESULTS.txt for actual executed checks and mutation outcomes.

The decisions to use count-quotient best responses, strict inertia, reachable sink-class closure, a deterministic selector panel, and conservative full bounds are explicit methodological choices. We have no empirical measure of the adjustment timescale, cyclic recurrence, equilibrium selection, or contracting-market parameters. The full graph's completeness is relative to each declared static primitive game; it is not proof of completeness for any real labour market. The career model remains one-way and four-period; income, background population depletion, demand feedback and focal effects are excluded. Focal résumé fabrication is outside the strategy set; nothing in this milestone identifies whether actual fabrications are prevalent or beneficial.

**Proposed next milestone II-M18 — Full-closure robust policy row generation and bound tightening.** Use the exact layered graph to generate adverse complete endpoint trajectories against candidate policy mixtures, add those trajectories to the master, and tighten the upper/lower bounds without installing millions of explicit world columns at once. Focus on the two nonclosed employment intervals and the wide mandated utility interval, retain no-pure cases, and require a certified separation or explicit residual.
