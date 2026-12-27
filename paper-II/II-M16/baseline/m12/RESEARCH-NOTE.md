# II-M12 — When does the optimal truthful career strategy change?

**Status:** qualified executable sensitivity experiment on a constructed finite model. Not a real-world estimate, individual career recommendation or evidence about a named firm.

## Summary

M11's baseline conclusion that a guaranteed outside option dominates unconstrained maximin entry is conditional. M12 establishes where it persists and where it reverses on a declared parameter grid. Within the selected crossed design, genuine skills occasionally expand the robust feasible set; verifiable evidence expands it much more often. More time without more resources can make terminal-employment and distress constraints harder, not easier. Better market information sometimes pays even when it consumes resources; the result depends on the objective, fallback and additional fee.

These are results within 88 fixed-rival candidate environments, not prevalence or probability estimates across labor markets. The 13 M10 slices with no pure equilibrium remain omitted. All 249 cells are reported, including nonchanges. No cell frequencies are treated as probabilities.

## 1. Evidence and training: the conditional strategy ranking

The career mandate requires terminal target-career E≥.15 and ever-distress D≤.10 in every admitted world. Counts across the **96 factorial cells** (32 per anchor):

| Anchor | Basic | Evidence | Full incl. training | Full without outside |
|---|---:|---:|---:|---:|
| Low-heavy J1 B20 | 0 | 16 | 16 | 16 |
| High-heavy J2 B26 | 0 | 16 | 20 | 20 |
| Low-heavy J3 B26 | 32 | 32 | 32 | 32 |
| Total | 32 | 64 | 68 | 68 |

Evidence enables the mandate in 32 additional cells; among the 32 already feasible with basic search, all 32 obtain a certified utility gain from evidence access (largest certified lower gain .29695). Adding genuine training rescues four additional cells and improves mandate utility in 32 of the 64 already evidence-feasible cells (largest certified lower gain .37558). All four training rescues are the same structural/cash setting: high-heavy J2 B26 at cash 4 with upgrade probability .90 and one-token training; the rescues survive both tested screening scales and both outside-flow values. Expensive three-token or low-success .35 training does not produce those rescues. No new empirical claim about training quality follows.

In unconstrained maximin, evidence access adds no certified value in any of 96 cells at the declared epsilon; training adds value in six, maximum certified lower gain .02732. These objective differences matter: a strategy may preserve utility while failing to deliver meaningful entry into the chosen career. The strategy comparison is capability access versus restricted menus, not claims about unique first actions.

## 2. The outside option: an analytical and numerical frontier

At the M11 baseline, immediate outside exit is epsilon-optimal in every one of the 39 cases with enough cash for entry into it. In 12 cases at initial cash zero it is not immediately available. This statement is stronger and more precise than saying the particular optimizer witness eventually uses outside.

In the 96 crossed cells, at outside flow reward 0, all 48 cells have a strict certified gain over immediate exit (maximum lower gap .23579). At outside flow reward .36, immediate exit is epsilon-optimal in all 48. The maximum gap may represent waiting, search, training or later exit; it does not imply active search or unique optimality. Indeed at low flow utility some maximizing witnesses initially wait; waiting has the assumed .05 current utility. Even with zero outside flow the option retains its .08 entry utility, cash income and terminal value. Access to it is worth positive maximin utility in all 96 cells compared with no access; absence of the option produces a separate benchmark.

The finer seven-point fallback sweep, holding all other parameters at baseline, gives:

| Market | Initial cash | Largest tested strict-gain reward | First tested epsilon-optimal immediate exit reward |
|---|---:|---:|---:|
| High-heavy J2 B26 | 4 | .00 | .06 |
| High-heavy J2 B26 | 6 | .00 | .06 |
| Low-heavy J3 B26 | 4 | .06 | .12 |
| Low-heavy J3 B26 | 6 | .06 | .12 |

The gap is analytically nonincreasing in outside flow reward under fixed other parameters (MODEL §5); all sampled intervals respect the ordering. The numbers bracket an epsilon decision boundary, not the exact point of indifference, nor a real-world salary threshold.

## 3. Financial runway and horizon

Minimum integer cash satisfying the mandate with the full menu (exhaustive 0–6, original parameters except H):

| Market | H=3 | H=4 | H=5 |
|---|---:|---:|---:|
| High-heavy J2 B26 | 4 | 5 | 6 |
| Low-heavy J1 B20 | 5 | 6 | Not feasible within 0–6 |

Evidence-only and full_no_exit have the same first feasible grid points here. Basic alone is infeasible at every tested horizon/cash point in the two anchor markets. These are endpoint-employment and ever-distress mandates: extending horizon also adds periods of resource needs and changes the evaluation time. It is therefore not a paradox that more time can require more initial runway. No threshold beyond the tested six tokens is inferred.

## 4. Screening stress and interactions

The .75 pass-scale counterfactual recomputes all queues. In 278 of 352 stressed tagged kernels, the new hire probability differs by more than 1e−8 from simply multiplying the old hire probability by .75; largest absolute discrepancy .09975. Harsher/noisier screening changes when capacity is exhausted and therefore the exposure of subsequent candidates. Do not interpret it as a 25% reduction in final hiring probability.

The full mandate's feasible/infeasible status is unchanged in all 48 matched pass-scale pairs of the factorial panel. That is a conditional margin result, not a claim that screening does not matter. In two matched pairs the training contribution label changes; across the factorial analysis, ten out of 315 main/interaction summary rows have both certified positive and certified negative context effects. For example, the pass-scale effect on evidence's slack-reduction value in low-heavy J1 B20 has eight positive and eight negative contexts; reporting only its average would hide them.

Across 240 matched pairs, 126 change at least one of the five reported decision classifications. Cash changes full-mandate feasibility in 28 matched pairs; upgrade probability and training cost each in four; the outside-flow and pass-scale factors in none under this particular mandate. The complete pair table includes all nonchanges. These are directional, controlled within-anchor model contrasts, not importance probabilities or significance tests.

## 5. Market diagnostic: accuracy and cost matter

All information comparisons use the same known-world regret oracle within each case and outside menu. With an outside option, neither paid nor free relative signals improve maximin, mandate or minimax regret at eps under the targeted information grid. Without an outside option:

| Accuracy | Zero additional utility fee: paid probe wins / 4 | .10 additional utility fee: paid probe wins / 4 | Free early signal wins / 4 |
|---|---:|---:|---:|
| .50 (uninformative) | 0 | 0 | 0 |
| .65 | 0 | 0 | 4 |
| .80 | 2 | 0 | 4 |
| 1.00 (perfect class) | 4 | 0 | 4 |

The objective here is lower worst-case regret; four contexts = two markets × two cash values. Free signal is insensitive to the fee because it never incurs it; counting 24/32 free-signal gains includes duplicated fee settings (12/16 distinct market/cash/accuracy combinations). Paid probe yields six gains among 16 zero-fee cells, none among 16 positive-fee cells; maximum certified lower improvement .002076. Free relative signal maximum certified lower gain .013111 without outside. The zero-fee probe still consumes one whole period and one cash token. There are no maximin or mandate value gains or mandate rescues in this targeted information panel. M11's original .03 fee and larger benchmark showed no paid-probe gain; this is a conditional reversal at new fee/accuracy combinations, not a correction of those certified results. Signal accuracy 1 reveals a class, not the full strategic state.

## 6. What this contributes to the second paper

The important question is not “Is training, waiting, information or fallback always beneficial?” It is **which quantities must be measured to distinguish relevant decision regions**. M12 supplies certified conditional boundaries and interactions, identifying where assumptions about a fallback, liquidity, verifiability, training efficacy or signal cost change the answer. It demonstrates that useful formal results are possible in the absence of a prevalence estimate, while refusing to turn assumed input values into actual forecasts.

Limitations: neither M11 nor M12 considers dynamic fabricated focal claims; we cannot determine the optimal fabrication intensity or compare truthful strategies against a dishonest dynamic policy class from these results. New screen parameters do not recompute competitor behavior/equilibria; no economic transition across market scenarios, actual prices, measured hiring, candidate wealth or empirically credible parameter bounds. Training efficacy, positive utility of waiting, costs and guaranteed fallback are hypothetical; they drive some reversals. The five-panel design is finite and uneven, selected anchors not random; repeated parameter settings across panels and fee-independent free signals do not form independent samples. Conditional optima assume all intervention parameters known; real entrants may lack even that knowledge. The model's optimizer certificates do not establish external validity.

**Next II-M13:** construct a joint ambiguity set over strategic worlds and multiple transition parameters, distinguishing what applicants observe from what is unknown. Qualify a *single* contingent policy across parameter uncertainty instead of reoptimizing as if parameters were known. Compare conditional oracle/parameter-specific optimizers with jointly robust and minimax-regret policies, quantify value of parameter information; explicitly address observable cash costs and utility rewards versus hidden transition probabilities. This is the natural bridge from sensitivity to actionable robust strategies without pretending to have calibrated field data.
