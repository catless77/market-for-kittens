# II-M18 — Full-closure robust policy row generation and bound tightening
2026-12-28 · Research draft · The Market for Kittens II

## Contribution

II-M17 proved a complete layered closure for its constructed stage
games, including cyclic sinks and five graphs lacking a pure equilibrium.
It used a small selector panel and conservative full-world bounds.
That left two employment-at-10%-distress intervals, their corresponding
zero-distress intervals, and the feasible mandated-utility interval wide.
M18 replaces the conservative witness evaluation in these five cells
with exact finite-support separation and adaptive world-row admission,
retaining the original finite adjustment rules and all closure endpoints.

The reopened J3 scenario contains **306,108 distinct labelled endpoint
sequences plus 1,080 finite adjustment worlds**. We evaluate each candidate
over every sequence; the J1 and J2 results remain separately certified
by M17, not newly solved. No scenario receives probability weights.
Eight restricted-master certificates sufficed. Three row insertions
(two distinct fixed trajectories) expanded the two context masters
from 1,602 worlds to 1,603 and 1,604 respectively. All five intervals
closed to less than 1.53e-9 in objective units, far below the declared
2e-7 closure tolerance. Across both implementations each of the eight
candidate mixtures was evaluated on 306,108 closure trajectories;
2,448,864 candidate/closure evaluations per implementation.

## 1. Full employment frontier

Maximum guaranteed period-four target-sector employment (percent), at
each cap on probability of ever entering distress. The five refined
cells' lower endpoints round to the same displayed digits as their upper
endpoints; all other closed employment results are inherited, not
independently reoptimized by M18.

| Initial vacancies | Initial cash tokens | Zero distress | At most 10% distress | Provenance |
|---|---:|---:|---:|---|
| J1 | 2 | 0.8829% | 0.8829% | M17 |
| J2 | 2 | 3.9377% | 4.2866% | M17 |
| J3 | 2 | 9.4338% | 9.8691% | M18 |
| J1 | 6 | 0.8829% | 0.8829% | M17 |
| J2 | 6 | 11.2463% | 11.2463% | M17 |
| J3 | 6 | 21.4185% | 21.4185% | M18 |

At J3/cash2, the selected optimal zero-distress policy starts with
evidence-building with lottery weight 0.404137 and bridge work otherwise.
Under the 10% cap an optimal selected mixture starts with building
at weight 0.576784 and bridge at weight 0.423216. In J3/cash6 the two
selected employment optima start with a truthful basic application
with probability one, then follow the stored public-history-contingent
rules. These are one selected optimal mixture per objective, not proofs
of uniqueness or standalone first-action advice.

The J3/cash6 frontier improves the certified lower point at the 10%
cap from 16.8525% to 21.4185%, while reducing the old selector-panel
upper point of 22.2450%. The full robust optimum is 2.4142 percentage
points below the M16 finite-speed-only optimum (23.8327%). For cash2
the M16 10.4801% optimum becomes 9.8691%, a reduction of 0.6110 points
using the printed M16 value. The effect of raising liquidity from two
to six tokens in J3 is about 11.5494 percentage points at the 10% cap;
this is a constructed context contrast, not an estimated effect of
money or causal effect of real labour-market contraction. Neither J1
nor J2 is a clean causal comparator to J3 (background composition and
screening budget differ).

## 2. Mandate and utility

Maximize worst-case utility subject to at least 15% terminal employment
and at most 10% ever-distress probability. In the J3/cash6 cell, the
utility interval tightens from [-0.618271446, 0.221792855] to
[0.210907868738, 0.210907870263]. Its selected policy is an ex-ante
lottery over a basic-application-first history rule (weight 0.700328796)
and the always-stop rule (weight 0.299671204). It guarantees employment
0.15 and zero distress, with nonnegative worst-case utility in the
chosen reward units. M16's finite-only mandated value was 0.2292113
(printed), so the estimated-in-model difference is 0.0183034 units.
The five other mandates remain infeasible by their inherited M17
certificates (k003 additionally has the refined employment upper bound
0.098691145, below 0.15).

Unconstrained utility remains numerically closed at 0.525793125 for
all six contexts from M17 (exit-only can attain it). A utility objective
therefore says something different from maximizing target employment.
These are different objectives, not a contradictory recommendation.
The six minimax-regret cells are unchanged and wide; the known-world
utility oracle was not used or recomputed in M18.

## 3. Actual row generation

| Context/objective | Round(s) | Initial master | Final master | Final gap |
|---|---:|---:|---:|---:|
| k003 employment-zero | 2 | 1602 | 1603 | 1.09434e-9 |
| k003 employment-ten | 1 | 1603 | 1603 | 1.09434e-9 |
| k009 employment-zero | 3 | 1602 | 1604 | 1.21419e-9 |
| k009 employment-ten | 1 | 1604 | 1604 | 1.21419e-9 |
| k009 mandate | 1 | 1604 | 1604 | 1.52579e-9 |

M17's least/greatest/cyclic-preferred selector panel missed two adverse
fixed trajectories in the early contraction path, labelled
`closure:early:p01:w005:84.2184.2184.2184`
and `closure:early:p01:w006:784.2184.2184.2184`.
The first was added in each context, the second only in k009.
State IDs refer to the inherited primitive stage games, not real
firms or people. A single adverse trajectory can invalidate a universal
guarantee; its prevalence is irrelevant to maximin optimization over
the stated ambiguity set.

The full combined report now has 19 numerically closed cells (12
employment objectives, six unconstrained utility objectives and one
mandate), five infeasibilities, and six unresolved bounded regret
cells. The M17 full staged support and its five non-pure graphs are
retained. J1/J2 and all unmodified objective certificates are carried
forward by manifest-bound correspondence. This does not turn model
assumptions into empirically verified claims.

## 4. Next milestone

II-M19 should target **full-closure minimax regret**. It needs a valid
upper/lower separation of the maximum difference between the
world-specific optimal utility and the policy's utility, not only a
worst-employment or worst-utility world. Start with J3's 306,108 fixed
trajectories and exploit admissible bounds on known-world oracle values
to prune or certify; carry honest residual intervals when separation
cannot close numerically. J2's 17.88 million sequences make an explicit
per-world oracle impractical as a default. In later work we can
address empirical parameter bounds, longer horizons and richer market
feedback; do not infer actual optimal newcomer conduct from M18.
