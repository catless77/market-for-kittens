# II-M15 research note — shrinking demand, career entry and reversible delay

## Executive finding

Optimizing a policy for a persistently weak but stationary market is not equivalent to robustness against an uncertain contraction path. In this constructed experiment the prior 15% terminal target employment / 10% ever-distress mandate is feasible in six of twelve public contexts under flat demand, but in only two of twelve when all five possible vacancy paths are admitted. All six available flat-market mandate-optimal policy witnesses fail if transferred unchanged, **including both contexts where a new jointly robust mandate policy exists**. Therefore the loss is not merely unavoidable contraction; inappropriate policy transfer also matters.

## 1. Design and demand effect

Twelve public contexts: three initial market anchors, cash2/4/6, base temporary bridge outside work net+1 and reward+0.12; three short-runway weak-bridge sensitivity cells net0 and reward+0.03. Persistent strategic, training and screening ambiguity identical to M13 at initial conditions. Five possible vacancy schedules: flat, early one-vacancy reduction, later two-vacancy reduction, middle reduction, pulse (decline, partial rebound, decline). Truncate vacancies at zero; fixed screening budget and rival counts, unchanged retention. Hence a finite stylized demand-path comparison, not a population sample or a model of adaptive employers.

Under the common 10% distress cap, full flex employment maxima:

| Initial market / cash | Flat only | Joint hidden paths |
|---|---:|---:|
| Low-heavy J1 / 2 | 8.9216% | 0.8829% |
| High-heavy J2 / 2 | 11.9476% | 4.2866% |
| Low-heavy J3 / 2 | 20.6081% | 10.4836% |
| Low-heavy J1 / 4 | 14.3708% | 0.8829% |
| High-heavy J2 / 4 | 18.8834% | 8.5138% |
| Low-heavy J3 / 4 | 30.7868% | 21.3070% |
| Low-heavy J1 / 6 | 15.3311% | 0.8829% |
| High-heavy J2 / 6 | 20.0212% | 11.2463% |
| Low-heavy J3 / 6 | 32.4437% | 23.8327% |

Weak-bridge cash2 cells (J1/J2/J3): flat maxima 4.3096%, 5.6253%, 11.0847%; joint maxima 0.8829%, 2.5269%, 7.1381%. Across all 12, flat 6 feasible mandate contexts; joint hidden 2 (k006/k009), current capacity observed 2, full-path disclosure regime 2. No information-based feasibility rescue; some trajectory subproblem itself blocks the mandate. Hidden full employment ceiling ranges from 0.8829% to 23.8327% at the 10% cap. Neither extra runway nor risking distress necessarily overcomes zero vacancies later in the J1 anchor. The conditional four-period target employment is not real placement probability.

## 2. Is immediate entry optimal?

At each pool all subsequent periods remain adaptive, only root category restricted. In 12 hidden full comparison contexts under 10% distress cap, best forced first category for maximizing guaranteed employment is:

- enter immediately (basic truthful application): 4 contexts;
- bridge first: 4 contexts;
- preparation first (train/build): 3 contexts;
- preparation or bridge tied within 1e-6: 1 context.

No wait-first or exit-first category reaches the best employment maximum. Pure wait first has strictly lower maximum than flexible timing in 12/12 contexts. By contrast, reversible temporary work can preserve/earn runway and later permit target search. Offering bridge (flex versus legacy) strictly improves the guaranteed employment ceiling in 6/12 contexts at cap0 and at cap0.10. It does not improve the unconstrained maximin utility or minimax-regret optimum in any of the 12 tested contexts; it does rescue one of the two robust mandates (the legacy no-bridge menu misses it). These comparisons hold the scenario, trajectory family, other parameters and benchmark fixed. They do not measure actual bridge-job availability.

Example k002, high-heavy J2 B26, cash2, base bridge, cap0.10:

| Menu | Max guaranteed target employment |
|---|---:|
| Legacy, no bridge | 1.3006% |
| Wait first | 2.3632% |
| Prepare first | 3.0090% |
| Enter now | 3.4654% |
| Bridge first | 4.2866% |
| Flexible | 4.2866% |

All values optimized across all 240 hidden worlds. The selected flexible optimum mixes first-period build (13.997%) and bridge (86.003%); the bridge-first category attains the same objective within tolerance, demonstrating nonunique optima. These percentages are decision-lottery weights, not a suggested individual allocation or empirical worker shares.

Example k003 versus k012 isolates the bridge assumptions at J3 cash2. Legacy maximum 2.8351% in both. Base net+1/reward+.12 bridge menu 10.4836%; weaker net0/reward+.03 bridge menu 7.1381%. This comparison changes both liquidity and bridge reward; no separate causal attribution to either. Without field bounds, these are structural sensitivity witnesses. In both, bridge-first category achieves the employment optimum within tolerance; under weak bridge, entry-first only 5.0494%. The choice of waiting versus temporary work is economically material.

## 3. The order of contraction matters, not just totals

Middle decline and pulse share initial/final vacancy level and aggregate vacancies; compare exact path-known optima under all remaining strategic/parameter ambiguity. At the 10% distress cap, pulse has greater certified maximum employment in 11/12 contexts; one difference within tolerance. The largest certified gain is 3.5471 percentage points in k007: J1, cash6, paths [1,1,0,0] versus [1,0,1,0], max guaranteed employment 4.3716% vs 7.9187%. A later opening can be used after building evidence or reduce exposure to separations before the terminal measurement; the result does not isolate a single mechanism. Comparing equal total capacity is a model timing contrast, not an assertion that irregular real markets are beneficial.

Concrete path-known maxima in k007 for cap0.10: flat 15.3311%, early 0.8829%, late_deep 10.0596%, middle 4.3716%, pulse 7.9187%. Same initial J/B, fixed source rivals, and persistent training/screening uncertainty. The joint hidden ceiling 0.8829% is limited by admitted path structure independent of available cash increases. No prediction of trajectory prevalence.

## 4. Why reusing a stationary policy can be unsafe

There are 60 source objective attempts (12 contexts × five objectives). Fifty-four flat-policy mixtures have a source value and replay literally across the hidden all-path bank; six flat mandates have no source value. No off-support continuation needed in these cases. No source rule or weight changed. All six available stationary-market mandate witnesses violate the 15% employment floor after transfer (distress remains zero). Even in k006 and k009, where viable robust mandates exist, the transferred witness guarantees only 10.3812% employment. Robust mandate is exactly 15%. Four other flat-feasible contexts are jointly infeasible even with reoptimization. The failure count is a count of selected witnesses, not a theorem about every stationary optimum.

For the other objectives: flat transferred policies lose guaranteed employment by >1e-6 in 8/12 zero-distress employment objectives and 11/12 10%-distress employment objectives; no transferred objective cap violated for these E optimizers. Max certified lower employment loss at cap0.10 is 4.2866 percentage points (k002, flat-selected employment optimizer guarantees zero after transfer). Worst regret strictly worse in 4/12; utility maximizer unchanged in all 12. All unconstrained utility-optimal selected policies in hidden flex stop immediately, receiving the inherited outside flow. This is a consequence of the assumed outside option and current finite reward horizon, not advice to quit, and why mandate or other preferences matter.

## 5. Information and randomized timing

Free observation of current vacancies at each period is nested information relative to hidden paths. Strict gains (1e-6 tolerance) from hidden to current observation across 12 contexts: cap0 E in 2, cap.1 E in 7, U in 0, minimax regret in 4, mandated utility in both feasible contexts. Full path revelation improves beyond current observation for one context each of E0/E.1, regret and mandate; no utility gain and no feasibility rescue. In k008, high-heavy J2 cash6, cap.1 max E: hidden 11.2463%, current 12.3173%, exact path 12.3925%. Certifiable partial information value need not establish reliable forecasts or calibration of training/screening.

Both feasible hidden mandates benefit strictly from flexible root mixing compared with the best forced category. Example k009 (J3 cash6): bridge-first best forced mandate utility 0.213301; flexible 0.230080, gain 0.016780 utility units. With current J observation 0.256089; full path revelation 0.267878 (minimum over informed path optima). Mandate 15%/10% remains satisfied; selected witnesses have zero distress. The selected hidden-flex root lottery mixes build 32.07%, stop 30.96%, bridge 36.98% (rounding), preserving the target at population-of-lotteries probability rather than promising each deterministic column satisfies it individually. Ex ante randomization is a mathematical convexification; worker-specific ethical/preference constraints may prohibit a lottery that includes abandonment. For unconstrained regret, flexible root mixing strictly improves the best forced category in four contexts (k003/k006/k009/k012), largest gain 0.0408785 utility units. No strict root mixing gain for pure E/U objectives in tested cells.

## 6. Qualification and limits

180 pools ×5 declared objectives =900 cells: 755 optimal certified values, 145 infeasible mandates. No unresolved classifications. 221,766 unique-context/mode graph nodes independently reconstructed; 563 deterministic policy witnesses globally replayed; 755 certificates, 18 M14 endpoint checks and 288 legacy oracle rows verified. All 21 CSV tables reproduced byte-identically. Analytic 111 assertions and 34 semantic mutation kills. Numerical certificates at declared tolerances.

No empirical labour data, no probabilities over demand paths, no calibration of bridge opportunity, or evidence that these exact trajectories occur; values depend on assumptions and excluded world set. Short four-period horizon; no aggregate cuts to retention, changing employer screening adaptation, rival exit/entry, candidate welfare feedback or general equilibrium between periods. Temporary employment is assumed available at positive cash, deterministic, occupies the entire period, and remains outside target-sector employment. Financial distress is inherited ever-event, not every form of debt/income loss. Some paths include rebound/stasis; we model an ambiguity set of possible shrinking/flat trajectories, not a claim that every market contracts monotonically. Focal résumé fabrication remains outside action set; no conclusion about its optimality or actual individual advice.

**Proposed next milestone II-M16 — Endogenous market adjustment and strategic feedback.** Instead of assuming rival composition and screening remain unchanged as J contracts, allow participation and screening regimes to respond to observable demand and past market outcomes. Start with bounded response correspondences, distinguish individual adaptive best response from equilibrium, and compare frozen-rival counterfactuals. This would test whether timing and truthful investment advantages survive feedback, without treating constructed equilibria as empirical facts.
