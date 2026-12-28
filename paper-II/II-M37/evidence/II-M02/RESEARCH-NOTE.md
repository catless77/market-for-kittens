# The Market for Kittens II
## II-M02 — capacity, displacement and sustained employment

2026-12-27 | v0.2.0 | computational research note; all inputs constructed

**Question.** Can a shrinking vacancy pool change the relative attractiveness of career entry packages rather than simply reduce every placement probability? Can private opportunity gains be separated from aggregate hiring, retention and utilization? II-M02 supplies a bounded constructive model. It is not a labour-market estimate.

## 1. Capacity can reverse a ranking

The equal-priority, no-refill reference with 300 constructed entrant mass and 69 reachable mass reduces to the positive common-scale M01 stress. It cannot change the ordering of sustained employment probabilities.

Introduce the hypothetical V-priority scenario: only w_V changes from 1 to 2; pool fractions, rejection and retention remain fixed. In W1 no-refill, with 30 slots, V has sustained probability 13.2387%, F 8.2742%, P 3.9073%. At J=60, V and F both attain 20.52%. With slack capacity they attain the original M01 values, 20.52% and 25.65%. The continuous positive crossing J=60 follows from the actual piecewise model, not the sampled capacities. Under the frictionless refill rule the same constructed crossing is J=57, because W1 pass probability is .95 for all groups. This shows that relative priorities and saturation can create ranking changes as capacity contracts. The stipulated relative priorities are not facts about truthful candidates or deception; neither their prevalence nor whether an individual can affect them is established.

## 2. Opportunity displacement versus starts

At J=30 in constructed W2, no refill, compare interventions with the matched equal-priority reference. Values are changes in divisible candidate mass, not observed counts.

| Intervention | Focal screening | Other screening | Market screening | Market starts | Market sustained |
|---|---:|---:|---:|---:|---:|
| V priority | +5.049 | -5.049 | 0 | +0.673 | +1.191 |
| F priority | +5.138 | -5.138 | 0 | -1.028 | -1.602 |
| V reach | +2.477 | -2.477 | 0 | +0.330 | +0.584 |
| V retention | 0 | 0 | 0 | 0 | +0.496 |

The no-refill priority changes redistribute opportunities exactly. In W2, group-specific rejection and retention differ by assumption, so composition changes filled vacancies and sustained employment even though screening mass is fixed.

With homogeneous rejection in W1, priority alone leaves total starts unchanged, while retention may change through group composition. This is utilization of existing capacity, not job creation.

## 3. Separate reach and retention

In the slack J=100 scenario, improving V reach increases aggregate screening by 10, starts by 9.5 and sustained by 8.55. A pure +5-point conditional retention change increases retained mass by 1.14 without changing screening or starts. Combining those constructed changes increases retained mass by 10.165; this exceeds the sum of the two separate gains (9.69) by 0.475, the product interaction 10 * .95 * .05. At binding capacity, increasing reachable mass instead may displace other candidates.

These are isolated behavioural parameter perturbations. They do not measure actual human-capital formation, feasible efficacy or full intervention cost. No parameter change is caused by a training intervention within this model.

## 4. Screening with and without refill

Reference W2, J=30:

| Policy | Screened | Started | Sustained | Unfilled |
|---|---:|---:|---:|---:|
| No refill | 30.000 | 25.891 | 21.036 | 4.109 |
| Refill | 34.761 | 30.000 | 24.374 | 0 |

All other inputs remain fixed. Refill can recover otherwise wasted vacancy capacity by screening additional reachable candidate mass. This is an idealized fluid mechanism, not a practical claim that additional screening is free, instantaneous or always desirable. Employer costs, uncertainty, candidate preferences, rejection error and within-group sorting are absent. The candidate utility calculation carries the M01 arbitrary valuations unchanged, not an actual cost-benefit comparison or social welfare measure.

## 5. Main theoretical conclusions and qualification

- Equal weights produce the common scale special case; slack capacity returns identical M01 opportunity, sustained and constructed-utility results.
- Unequal priority and saturation suffice to produce a conditional ranking reversal.
- Fixed-pool no-refill priority changes conserve aggregate screening while redistributing it. Actual starts and retained mass may change via composition.
- Under fixed group rates and frictionless refill, screened, started and retained mass weakly improve stratum by stratum. A real welfare ranking does not follow.

The independently computed reference verifies 137 input cells and 26,144 output cells; six tables contain 792 stratum rows, 264 markets, 220 matched decomposition rows, 132 refill comparisons, 168 capacity-frontier segments and 12 M01 bridge rows. The core verifier matches 1,620 allocation grid cases against a numerical bisection oracle and evaluates 5,184 paired policy grid cases (10,368 individual market evaluations). Twenty-six diagnostic-specific mutations are rejected. Numeric checks use tolerance; fresh execution reproduced the six canonical CSV tables byte-identically in the tested environment. Artificial grid cases are qualification checks, not observations.

No empirical recommendation about using inaccurate claims follows. Neither the priority weights nor the assumed q,r are measured or endogenous. Fixed vacancy mass, perfect divisibility, known class probabilities, fixed composition, no re-entry and no screening/learning equilibrium make this a deliberately restricted model. The proper next step is II-M03, to give priority and rejection probabilities an information-based employer decision mechanism with the cost of mistaken rejection, missed inaccuracies and screening explicitly represented.
