# II-M13 — One strategy when the parameters themselves are unknown

**Status:** qualified executable constructed decision experiment. No real-world estimates, claim about any named company, or individual career recommendation.

M12 computed optimal policies as if training success and screening conditions were known. M13 hides both settings together with each strategic environment; the optimizer must use a single contingent policy mixture within each public context. Actual histories, such as successful training and employers' decisions, may inform subsequent actions, but the parameter IDs are never policy inputs. Public cash costs, horizon, fallback payoff and menus remain known.

## 1. Design and baseline correspondence

30 public contexts: 24 complete M12 factorial projections and six central-public configurations. Six hidden pairs cross training success .35/.65/.90 with pass scale .75/1. This yields 24, 48 and 72 joint states in the three anchors (144 distinct anchor joint states; 528 states in the complete reusable 12-market bank). The original 13 no-pure M10 slices remain excluded. All 102 overlapping parameter-informed M12 configurations, 612 objective results and 1,632 known-world oracle values match the predecessor within certified tolerances.

Parameters persist through the four periods; no shifting adversary, empirical frequencies or prior distribution. All contexts are separately optimized because their exposed public parameters differ. The exact conditional parameters are revealed in comparator groups only, not the hidden policy.

## 2. Robust career mandate: evidence is the broadest capability gain

All-world requirement: at least .15 terminal target-career employment and at most .10 ever-distress. Across the 30 **public contexts**:

| Menu | Jointly feasible contexts |
|---|---:|
| Basic truthful search | 10/30 |
| Add verifiable evidence | 20/30 |
| Add genuine training | 20/30 |
| Full but outside option unavailable | 20/30 |

On the 24 factorial-public contexts the corresponding counts are 8, 16, 16, 16; on six central-public contexts 2, 4, 4, 4. Evidence access makes ten previously infeasible robust problems feasible and increases robust mandate utility in all ten already-basic-feasible contexts (maximum certified lower gain .29695). Adding genuine training improves robust utility in five of 20 evidence-feasible contexts (maximum certified lower gain .12791), but does not expand the joint feasible set.

M12's four training-rescue cells under high success probability and inexpensive training all use high-heavy J2 B26 at cash 4. In M13 those public settings (j009/j011), with the poor training probabilities also possible, are infeasible for the joint mandate: minimum common slack about .03430. Revealing both parameters still does not make the all-world mandate feasible; a poor parameter branch remains infeasible. A formerly feasible parameter-conditioned solution is not a robust guarantee. Outside availability raises unconstrained maximin utility in every public context under the hidden no-signal regime; it does not change mandate feasibility on this grid. The objective and option matter, not simply the selected first action.

## 3. Exact parameter disclosure versus ordinary market information

Compare each refinement to hidden parameters with no market signal, using matched full or full_no_exit menus and oracle. Exact parameter disclosures do not improve maximin utility beyond eps=1e−6 in any of 30 contexts, nor mandate value in the 20 feasible contexts or rescue any of the ten infeasible ones. This is conditional on the specified bank, cost and objective — not a general theorem that knowing parameters is worthless.

For minimax regret (lower worst regret is better):

| Information compared with hidden/no-signal | With outside: strict gain cases /30 | Without outside: strict gain cases /30 | Maximum certified gain, with / without outside |
|---|---:|---:|---:|
| Reveal training success | 4 | 7 | .032157 / .059521 |
| Reveal screen scale | 4 | 10 | .007393 / .001410 |
| Reveal both parameters | 4 | 10 | .033731 / .059521 |
| Free noisy opportunity-class signal | 13 | 30 | .042479 / .012686 |
| Optional paid opportunity-class signal (.03 fee) | 0 | 0 | No gain at eps |

A free market signal about whether the basic low-skill hire probability is above a **common** joint-bank midpoint can inform the hidden strategic environment as well as parameters. It is not a refinement or garbling solely of the two exact parameter labels: these are different information structures. The gain counts are not a dominance ranking between exact disclosure and the noisy signal. The optional paid probe also costs a period and token. These are hypothetical signals, accuracy .8; no empirical accuracy claims. Regret oracle knows both strategic world and pair exactly. Parameter disclosure alone still leaves the entire rival/strategic bank possible.

## 4. Literal transfer tests: why guessing a parameter is not the same as robust optimization

The robust-value result above is compatible with substantial misspecification losses. For each of six parameter-conditioned optimum witnesses, fix its actual policy columns, weights and public history rules; replay it unchanged across all joint worlds. No new history-rule completion allowed; verification checks whole replay and the source-group restriction.

1,080 attempts: 976 fully replayed, 104 no conditional mandate value. Selected witnesses can be nonunique, so the results are for **actual chosen optimal policies**, not fractions of all possible optimizers or empirical applicants.

| Objective / menu | Attempts | Strict joint value losses | Joint mandate violations | Conditional value unavailable |
|---|---:|---:|---:|---:|
| Maximin / full | 180 | 6 | Not imposed | 0 |
| Maximin / no exit | 180 | 37 | Not imposed | 0 |
| Mandate / full | 180 | 3 | 91 | 52 |
| Mandate / no exit | 180 | 37 | 52 | 52 |
| Minimax regret / full | 180 | 51 | Not imposed | 0 |
| Minimax regret / no exit | 180 | 120 | Not imposed | 0 |

All residual value-comparable attempts fall within eps of robust optimum. Mandate utility loss is not reported for a violating/infeasible transfer. Strict regret loss max .078163 with exit, .106001 without exit, in normalized utility units.

Most decision-relevant: **restrict to contexts where the joint career mandate actually is feasible**. There are 20 such contexts per full menu, six informed witnesses each = 120 attempts per menu. All sources are feasible in their own parameter group. The transferred policy violates the mandate in 83/120 with outside access and 44/120 without. With outside access at least one parameter-specific witness fails in every one of these 20 contexts; without exit, in ten of 20. This does not imply the outside option harms feasibility: adding it expands the legal policy set, so both robust feasible counts are 20. The richer menu permits particular conditional policies to exploit the outside option and stop earlier, which can fail an all-world career-entry requirement when transported. Counts characterize selected solutions, potentially affected by ties.

Example j030 (high-heavy J2 B26, cash 6, training cost 2, outside flow .18), full mandate. The policy optimized for the optimistic p_train=.90, k_screen=1 source group is feasible in its own group. Literal joint replay yields minimum target employment **.049404** and max ever-distress 0, missing the .15 target by **.100596**. The jointly optimized policy achieves minimum employment .15, max ever-distress 0 and worst utility .091670. The optimistic policy's larger worst-world utility .278795 is not an admissible alternative under the mandate: it buys utility by failing the career target. This illustrates the difference between optimizing a particular plausible environment and guaranteeing performance across an admitted set.

## 5. What follows, and what does not

The model now supplies a single policy under two dimensions of persistent parameter ambiguity *and* strategic uncertainty. This supports an actual decision-theoretic distinction:
- Choosing a conservative robust strategy can preserve the worst-case utility achieved even when the unknown parameters were disclosed.
- Parameter disclosure and other useful market information can improve regret even if they do not improve the maximin floor.
- Plug-in optimal policies may violate robust requirements even if the global value of disclosure is zero. This is not a contradiction: worst-branch optimal values and the performance of other branch policies under misspecification are different quantities.
- Genuinely verifiable evidence is the strongest broad feasibility expansion in this finite design; training can improve utility but cannot meet a robust entry target just because an optimistic success assumption says it can.

Limitations: six discrete hidden parameter points, no guarantee over continuous ranges or novel worlds; M10 omitted no-pure and mixed-equilibrium slices remain absent, screen stress does not re-solve strategic behavior, no evolving labor demand or longer horizon; cash, returns, learning efficacy, waiting utility, target floor, downside cap and outside option are hypothetical. Public costs/rewards are known by assumption. Outside is a guaranteed absorbing fallback after entry, not actual observed employment. Signal may reveal class only, not world, and no market calibration exists. The comparison class remains truthful, so this does not establish optimal résumé fabrication intensity or compare dishonest dynamic actions. No empirical recommendation follows automatically from the certificates.

**Next II-M14:** map a robust employment–distress–utility Pareto frontier by varying the mandate itself, rather than imposing .15 and .10 everywhere. Use the same joint ambiguity to distinguish feasibility, utility cost of additional career-entry probability, and robustness of evidence/training/fallback. Include a constructive non-dominance check and joint-vs-informed frontier gaps, preserving the distinction between conditional and jointly feasible policies. A later model can address explicitly inaccurate action mechanisms and societal effects without claiming a personal recipe for misrepresentation.
