# The Market for Kittens II — milestone 29
## Policy implementability and the cost of randomization

2026-12-28 · v0.29.0-research

### Question

M28 globally optimized minimax preference sacrifice using mixtures
of deterministic public-history plans. How much does it cost to
require the newcomer to select a single deterministic plan, and
is it adequate to choose one of the plans already in the M28
mixture?

M29 holds fixed the market uncertainty, constructed preferences,
mixed-policy reference benchmarks and distress cap. It computes
a global lower bound on deterministic sacrifice using bounded
branch-and-price, and a feasible upper bound using exact full-world
replay of single deterministic policies. The finite comparator is
the best pure constituent of the corresponding saved M28 witness.
The cost of randomization restriction is the difference of the
deterministic and mixed optimal sacrifices.

### Main result: the cost is strictly positive in every context

| Quantity | P1: fixed career weight | P2: expanded career weight |
|---|---:|---:|
| Contexts | 36 | 36 |
| Numerically closed global deterministic optimum | 16 | 19 |
| Certified but nonclosed deterministic interval | 20 | 17 |
| Strictly positive certified randomization cost (>1e-6) | 36 | 36 |
| Median certified cost interval | [.004873, .006481] | [.005329, .007808] |
| Range of certified lower cost bounds | .000817–.026741 | .000031–.020535 |
| Improvement over best pure M28 constituent (>1e-6) | 32 | 29 |
| Numerically closed finite constituent comparator | 36 | 36 |

The medians of interval endpoints bound the median of the 36
true modeled costs. All costs are weighted-score units, not
percentage points of employment and not monetary losses. One
cannot infer that every realized trajectory benefits from
randomization; the criterion is evaluated in expectation under
the declared uncertainty.

For the strongest certified lower bound in P1, H5 hold with
cash 3 and nominal support, deterministic sacrifice is approximately
.051872 versus .025131 for the M28 mixed optimum, a strictly
positive cost of .026741. Under P2 the largest certified lower
cost is .020535 in H4 cash 3 nominal. The smallest certified
lower cost anywhere is 3.0838e-5, still above the predeclared
1e-6 materiality margin. These results establish a strict
mathematical separation within the model **even for queries whose
deterministic optimum does not numerically close**.

### Example: joint uncertainty and starting cash 3

All numbers rounded; exact bounds in expected/outcomes.csv.

| Panel | P1 mixed upper | P1 det interval | P2 mixed upper | P2 det interval |
|---|---:|---:|---:|---:|
| H3 | .011346 | [.015817,.015817] | .018588 | [.027143,.027143] |
| H4 | .010020 | [.014665,.016765] | .022789 | [.028157,.035070] |
| H5 hold | .012155 | [.022961,.026232] | .027295 | [.045514,.047834] |
| H5 rebound | .019298 | [.026451,.026451] | .020607 | [.026451,.026451] |
| H5 hold + duration | .010872 | [.015879,.015879] | .027126 | [.034590,.040242] |
| H5 rebound + duration | .015302 | [.019467,.019871] | .032637 | [.035209,.038127] |

In the H5 hold example for P2, requiring deterministic execution
costs between .018219 and .020539; the selected full feasible
deterministic witness begins with bridge employment. In the corresponding
H5 rebound panel the same cash and preference family yields a much
smaller cost of about .005844, with a numerically closed deterministic
optimum. The effect of forbidding randomization depends on the
worlds, time horizon and preferences rather than being a constant
tax on all policies.

### Naive de-randomization versus optimized pure policies

All 72 finite constituent comparators close numerically. A newly
found deterministic witness strictly improves on the best constituent
by more than 1e-6 in 61 of 72 queries (32/36 and 29/36 by preference
family). The largest certified gains are .019093 (P1) and .020647
(P2). Their median certified gains are .000410 and .000591.
Thus taking the best pure component of the optimal mixed policy
is not generally an optimal pure solution. This is separate from
the loss of convexification itself.

### Implementation structure

Among the 72 selected full feasible deterministic witness policies,
61 start with a truthful basic application, seven with bridge
employment, and four with building verifiable evidence. In P1 the
counts are 32, 3 and 1; in P2 they are 29, 4 and 3. None starts
with stop, wait or training. These counts describe the selected
witnesses, not every possible optimal policy or observed behaviour.

The median deterministic rule table contains 19 reached histories
in both families. The corresponding M28 mixed policies contain a
median of 49 (P1) and 54.5 (P2) component rule entries, or 36 distinct
histories in each family. In 69/72 contexts the deterministic
witness has fewer rule entries than even the distinct history count
of M28's mixture. In 71/72 the chosen deterministic initial action
appears with positive probability in that M28 mixture. Less
representation is not a measured reduction in cognitive burden:
contingent deterministic histories may still be hard to implement.

Every one of 115 full deterministic candidate replays has zero
modeled ever-distress probability, as do the selected mixed M28
witnesses. Thus the strict separation observed here is not explained
by the selected mixed witnesses pooling positive expected distress
across dangerous constituents. A cap of .10 is still enforced in
the optimization; zero realized modeled probability is not a
real-world guarantee.

### Numerical qualification and bounded residuals

A total of 1,000 masked LP nodes were processed with 2,424 pricing
iterations. There are 827 branch nodes, 173 integral-support leaves
and 726 explicitly open-budget leaves in 1,726 retained tree nodes.
All solved node LPs close on the original .10 cap; no cap-one
relaxation or numerical-open case was needed. Lower bounds from
unprocessed children remain in the global minimum. In 35 queries
the full deterministic interval closes within 2e-7 (maximum
closed gap 2.380e-9); in 37 it remains bounded, with maximum gap
.01304949. The finite witness upper bounds are not claimed exact
for these 37 contexts. Their unresolved intervals can reflect
the fixed-world relaxation, branch budget, or finite replay budget.
Independent verification checks every processed restricted node,
every branch partition and frontier, all 1,759 distinct catalog
rules on their master worlds, and 115 single-policy full-world
replays. Both search and report reproduce byte-for-byte.

### Implications and limitations

1. Even with the same uncertain market and preference sets, the
   implementation class changes the conditional optimal value.
   A pure policy cannot always attain the mixed optimum.
2. A constrained deterministic optimization is materially more
   useful than merely choosing a component of a mixed solution.
3. M28 and M29 measure a robust expected-score criterion; they
   do not establish that an individual should use a random draw,
   that rejected actions are irrational in real life, or that
   observed market and preference uncertainty have the declared
   sizes. No real-world payoffs to false résumés are identified
   and false credentials remain outside the modeled strategy set.
4. The preference-specific benchmark stays mixed; changing it
   would answer a different question. Preference weighting,
   duration sensitivity and the finite support remain constructed.

A natural next milestone is **preference information and decision
rules**: quantify how learning more about the newcomer's priorities
changes the regret guarantee, and compare more compact,
state-based policy descriptions to these full history plans.
The 37 nonclosed deterministic intervals remain explicit if tighter
deterministic identification becomes necessary.
