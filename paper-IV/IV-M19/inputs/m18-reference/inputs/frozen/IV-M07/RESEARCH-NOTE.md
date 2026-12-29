# The Market for Kittens IV — IV-M07 research note

**Institutional robustness, contribution attribution and monitoring design** · 2026-12-29

Status: exact constructed economic model. No empirical calibration, causal estimate, workplace-conduct or disciplinary recommendation. Harm remains an abstract output-loss externality. The monitored population and payoff primitives are inherited hypothetical examples.

## 1. Research question

IV-M06 established that a nominal contribution-credit contract can simultaneously benefit workers and an employer relative to the no-program alternative, but its tested common contracts fail under combined attribution/expense/record uncertainty. Those failures do not establish which institutional dimension matters or that every underlying scenario is itself inadmissible.

We distinguish inaccurate compensation attribution, erroneous disciplinary findings, monitoring and review costs, record-sharing, and cross-environment common-contract requirements. We also evaluate a bounded catalogue of alternative monitoring/review schedules, because improvements in the evidence used for disciplinary decisions may have distinct consequences from improvements in the information used for allocating compensation.

The motivation is consistent with the economics literature on imperfect performance measurement and costly monitoring: Baker, Gibbons and Murphy (1994), *Subjective Performance Measures in Optimal Incentive Contracts*, QJE 109(4), 1125–1156 (NBER WP 4480, doi:10.3386/w4480); Allgulin and Ellingsen (2002), *Monitoring and Pay*, JLE 20(2), 201–216 (doi:10.1086/338214); and Prendergast (1999), *The Provision of Incentives in Firms*, JEL 37(1), 7–63 (doi:10.1257/jel.37.1.7). These references motivate the mechanism and limitations of measurement, not our constructed parameter choices or numerical results.

## 2. Frozen baseline and intervention

The four worker interaction rules, truthful single-job comparator, hiring, employment transitions, attribution-cost channel, output-loss externalities, relative payment allocation, and signing-transfer constraints remain the IV-M05/06 authorities. IV-M07 introduces no new worker behavioral rules or operational tactics.

The IV-M06 reviewed schedule is the baseline. For each of three alternatives the sole kernel intervention is replacement of its reviewed Monitor object. Actual false finding, review disposition, career record, retention and resulting labor-market trajectories are resimulated, not held fixed. No-program reservations are unchanged and independently re-evaluated in all ten contexts. The original catalogue and full kernel are embedded unedited and pinned to the installed IV-M06 manifest.

The hypothetical monitoring catalogue, defined before generating IV-M07 moments, is as follows. Sensitivity and false-signal rates refer to examination conditional on harm/no harm; final confirmation conditional on respective signals follows. Costs are per eligible worker-slot or triggered review/process as specified in the frozen M05 kernel. None of these is a real-world recommendation or measurement.

| Schedule | True/false signal | True/false confirmation | Monitoring / review costs | Worker process cost |
|---|---|---|---|---:|
| reviewed (M06) | .70 / .18 | .85 / .10 | .09 / .05 | .03 |
| careful_review | .70 / .18 | .85 / .04 | .09 / .075 | .03 |
| precision_review | .70 / .06 | .85 / .04 | .12 / .075 | .03 |
| low_burden | .40 / .08 | .85 / .10 | .05 / .05 | .03 |

Careful review reduces false confirmation at higher review cost. Precision review also lowers false-signal incidence at higher monitoring expense. Low burden changes three primitives at once, so its contrast is a bundle comparison, not identification of the effect of sensitivity or cost alone.

## 3. Exact solution and design

For each schedule and each context, the frozen moment evaluator yields all 16 oriented four-rule profiles. Conditional on such a profile, the relative reward p is affine, the equal team reward t is based on realized eligible pair output, and cost-only uncertainty c scales monitoring plus review expenditure. The attribution weight q is the inherited M06 mixture of raw-output and idealized contribution-credit **payout channels**: it is not a literal measurement accuracy probability, a nonlinear score mixture, a detection probability, nor a cost shock. Credit-channel expense is retained even at q=0.

Parameter domain: p continuous on [0,6/5], t in {0,.025,.05,.10,.15}, common unconditional symmetric signing utility transfer per worker k in [0,.2]. One announced schedule, p, t and k must be acceptable across all scenarios in a group. Conditional worker rule comparisons use that scenario's primitives; this is not a Bayesian learning game.

For every cell bounded by exact unilateral payoff-difference roots (including singleton ties), compute every pure fixed-rule response. Admission requires at least one such response everywhere, no harmful response, a productive response in every retained pair, the expected number of people ever wrongly disciplined per two-person career pair at or below the group cap, and both workers and the primary firm weakly above their scenario-specific no-program utility. The cap is an expected person count; it is not a probability that anyone is wrongly disciplined. Common k is obtained by intersecting all affine lower and upper bounds. The party accounts include the full charge 2k to the primary firm.

The feasible subintervals are merged only where no excluded endpoint or positive gap intervenes. Report their total length, number of connected components, exact endpoints, singleton/interval status and complete response sets. A zero width cannot by itself rule out an admitted singleton; admission is determined by nonempty sets. The count of cells is not a probability, sample size or comparable economic measure. Selection, separately for each schedule/group, ranks finite deterministic cell representatives by worst firm margin, exactly as M06. It is not continuous global payoff maximization.

There are 22 scenario groups and 46 schedule/group families over five team rates. Each schedule is tested against all six original M06 groups and two additional groups (H3 all strict error cap and H5 private nominal). The remaining one-factor and record-context diagnostic groups are evaluated with the baseline reviewed schedule. Full definitions and catalogue are in inputs/design.json and inputs/catalogue.json. Attribution uncertainty is {1/2,3/4,1} at H3 and {3/4,1} at H5; expense uncertainty is {1,3/2}. Nominal q=c=1. The error caps are .02 and .01. These are finite scenarios and chosen bounds, not continuous uncertainty sets or confidence intervals.

Individual scenario analysis repeats the same admission screens with no requirement of a common contract across other scenarios. At each schedule/team-rate, a common-admission status distinguishes: COMMON_FEASIBLE; SOME_SCENARIO_NOT_ADMITTED (one or more individual scenarios lack an admitted region); COMMON_ONLY_NONADMISSION (all individually admitted but no common region). Non-admission includes explicitly unresolved no-pure cells; the model does not declare that a mixed or larger dynamic strategy game is infeasible.

## 4. Results

### W1. Attribution uncertainty is sufficient to destroy common admission in these contrasts; cost uncertainty alone is not.

The following widths are exact union lengths at t=0, shown as rounded decimals. A width of zero in these rows also corresponds to an empty admitted region at all five tested rates.

| Context set, baseline reviewed | Nominal | Attribution uncertain only | Cost uncertain only |
|---|---:|---:|---:|
| A5 private record | .285782 | none | .186782 |
| A5 both record institutions | .285334 | none | .186334 |
| H3 all six world/record contexts | .345239 | none | .246239 |
| H5 all three private contexts | .282182 | none | .183182 |

For the H3 all-context cost-only case at zero team rate, the admissible relative pool interval is approximately (.344392,.590631]. For A5 private cost only it is (.387848,.574630]. Cost increases narrow the range while allowing a simultaneous gain; attribution uncertainty alone eliminates every feasible cell at the tested team rates. The addition of shared records by itself does not destroy nominal feasibility in A5 or H3. This is a one-factor comparison under frozen scenario primitives, not a general causal attribution of institutional failures.

### W2. The problem is not only the need for one common contract.

At t=0, cap .02, the H3 individual-scenario table is identical across the four schedules, and across both considered expense scales:

| Attribution payout weight | Individual scenarios admitted (out of six) |
|---|---:|
| 1 | 6 |
| .75 | 2 (both C record institutions) |
| .50 | 2 (both C record institutions) |

For H5 private contexts the corresponding counts are 3 of 3 at q=1 and 1 of 3 (C) at q=.75. Across all five tested team rates, both expense scales and all four schedules, no A/B scenario at the tested degraded attribution weights (H3 .50 or .75; H5 .75) has **any** admitted individual pure-response budget. C retains admitted regions at t=0 for these weights and costs. Thus observing the environment and choosing a separate contract from this catalogue cannot rescue those A/B cases within the tested domain.

For H3 A/B and each schedule separately, the first-failure screen counts across all four A/B world-record contexts, two expense scales and five team rates (40 individual scenario/rate rows per attribution weight) are:

| Attribution weight | Nonproductive-response cells | Participation-failure cells | Other failures | Admitted |
|---|---:|---:|---:|---:|
| .50 | 392 | 240 | 0 | 0 |
| .75 | 488 | 240 | 0 | 0 |

All these individual cells have pure responses; the failure is not caused by unresolved pure-response search or the error cap. Nonproductive-response incidence includes tied responses. The participation screen applies after the other screens pass. H5 includes some unresolved no-pure cells, which must not be interpreted as a complete infeasibility proof in a larger game. None of the three inherited joint-uncertainty groups has any common admitted region in any schedule/rate. Every rejected rate in these groups has at least one unadmitted individual scenario; no rate in the entire designed grid has COMMON_ONLY_NONADMISSION. Cell counts are a census of exact partitions, not probability weights.

### W3. Better disciplinary institutions can restore admission under a stricter error cap.

In A5 private nominal at cap .01 expected persons ever falsely disciplined, IV-M06 reviewed had no feasible budget. All three alternatives restore admission, with mutual cooperation in every admitted pure response.

| Schedule | At t=0, feasible relative-pool interval (rounded) | Admitted cells over five rates |
|---|---|---:|
| reviewed | none | 0 |
| careful_review | (.388659,.687692] | 17 |
| precision_review | (.389021,.655903] | 15 |
| low_burden | (.388598,.784988] | 26 |

Selected deterministic representatives, not global optima (all t=0 and k=0):

| Schedule | Relative pool | Worst worker gain | Worst firm gain | Joint gain | Expected false victims |
|---|---:|---:|---:|---:|---:|
| careful_review | .402040 | .024863 | .085025 | .134752 | .006611 |
| precision_review | .402496 | .028579 | .075898 | .133057 | .002220 |
| low_burden | .401965 | .025319 | .113891 | .164529 | .007336 |

These are normalized utility units, not financial returns. Precision has smaller erroneous discipline at this representative, whereas the low-burden bundle yields a larger primary-firm gain and broader feasible pool interval. This is a tradeoff conditional on the constructed schedule parameters and available rules; it is not a recommendation to reduce scrutiny, a statement about actual monitoring requirements or a global Pareto ranking.

### W4. The distinction between reward attribution and disciplinary monitoring matters.

The alternative monitoring schedules alter actual career histories and discipline, and improve nominal or stricter-cap feasibility at several contexts, but do not repair the tested degraded attribution channel in A/B. Across all common designs there are 8,736 arrangement cells, 783 admitted cells, and all 783 support mutual cooperation throughout their retained pure response sets. The low-burden bundle gives the widest zero-team-rate admitted region of the four schedules in the three nominal groups shown above. Stronger signal quality is not automatically more economically attractive once costs and participation are included. Compare lengths, not cell counts. These results distinguish institutional design margins: accurate credit for contribution may require its own investment, separate from monitoring and disciplinary review.

## 5. Custody and qualification

The installed predecessor chain is checked with SHA-256 pins and every complete predecessor manifest. Embedded IV-M06 model, solver, checks, inputs, all six result CSVs and manifest are compared byte-for-byte. The prior sealed IV-M06 qualification evidence is carried separately.

This milestone uses 160 frozen IV-M06 moment rows and 480 newly simulated alternate-schedule oriented rows (640 total). Re-evaluates all ten baseline no-program floors and ten asymmetric exact moments against the archived reference. Independently runs frozen IV-M05 direct evaluation of one asymmetric profile for each of the 30 alternative schedule/context combinations and compares the entire exact output. The new moment-to-payoff conversion is matched to the original IV-M06 profile for every alternative oriented row; additional semantic tests cover attribution and cost perturbations. The original 1,204 IV-M06 response arrangement cells, 30 summaries and six selections reproduce exactly from archived moments. This does not claim that all 1,120 M05 profiles were newly rerun or that all 160 baseline moments were newly recomputed.

The independent output audit uses rational CSV moments only, without importing the simulator, Aff, regions, or experiment. It reconstructs best-response roots and ties, exact admission intervals and individual and common counts, failure-reason counts, merged widths, and all representative selections. The final gate executes 70 new semantic assertions and 21 compiled semantic mutants (all rejected by behavioral witnesses), 161,799 independent audit assertions, reconstructs all five CSVs in fresh scratch, audits claim witnesses, and compares the regenerated CSVs byte-for-byte against the sealed payload.

Artifacts:
- profile-moments.csv: 640 oriented rows, rational payoff coefficients, outside utilities, and physical response flags.
- budget-regions.csv: 8,736 exact cells, complete pure responses, admission intervals and witness margins.
- group-summary.csv: 230 schedule/group/rate summary rows including region measure and individual-vs-common classification.
- scenario-admission.csv: 1,340 distinct schedule/scenario/rate/cap exact individual unions and failure-reason counts.
- selected-representatives.csv: 46 schedule/group rows, preserving every tied selected deterministic representative if any.

Run make source-check REPO=/path/to/market-for-kittens and make qualify. The installer uses both gates and refuses overwrite or ignored destinations. All results are deterministic rational arithmetic with CSV fractions rather than floating-point approximations; displayed decimals in this note are rounded. No inference beyond the declared constructed domains is warranted.

## 6. Next milestone

IV-M08 should investigate the contribution-attribution frontier itself: compute exact conditional feasibility as the mixture weight varies, separate response switches from participation failures, and attach an explicit cost of improving attribution rather than assuming an ideal credit channel. It should test whether a feasible common contract can buy enough measurement quality while preserving worker, employer and false-discipline constraints. The present finite q grid does not establish a continuous threshold or optimal investment. A later model can allow genuinely observable context-dependent menus, but merely tailoring these four schedules does not repair individually unadmitted A/B scenarios.
