# II-M24 — Research note

## Executive finding

Optimizing over *all* continuation rules in each pure first-action
class confirms that career-entry strategy rankings depend strongly on
financial runway, employment preference, and transition ambiguity.
Most strikingly, in the nominal low-liquidity context at lambda=6,
the optimal flexible lottery is strictly better than every
pure first-action class, even with optimal adaptive recourse.
The result follows from certified bounds, not a comparison of
hand-selected examples.

Under hidden joint transition stress, the corresponding optimum
is immediate exit. Training first is provably infeasible at cash 2
because the model's two-token training cost leaves no liquidity,
forcing distress next period. Training later or with more cash is
not ruled out.

## 1. Feasibility and employment capacity of entire classes

Maximum guaranteed terminal career employment, D<=.10, full path
support and **hidden joint stress** (independent class optimum):

| Pure first action | Cash 2 | Cash 6 |
|---|---:|---:|
| Basic truthful application | 4.5428% | 12.5435% |
| Training | Infeasible | 10.4745% |
| Portfolio construction | 5.8163% | 12.4521% |
| Bridge work | 5.8329% | 11.9259% |
| Wait | 3.5193% | 11.9259% |
| Exit | 0% | 0% |

Cash 2 training-first risk floor is exactly 100% in both nominal
and hidden joint supports. The other five root classes have a
safe continuation with distress 0. At cash 6 all six classes have
risk floor 0. This feasibility result is not the risk of each
class's employment-maximising policy: some of the latter attain
the entire .10 allowance.

For cash 2 under nominal transitions class maxima are basic
8.8794%, build 9.3248%, bridge 9.8691%, wait 5.8639%, exit 0.
At cash 6 nominal, basic attains 21.4185%, training 19.1179%,
build 20.7140%, bridge and wait 19.5455%. These are constructed
probabilities, not observed labour-market rates or direct
training treatment effects.

## 2. Best pure root at the tested preferences

| Cash | Support | lambda=0 | lambda=3 | lambda=6 | Employment only |
|---:|---|---|---|---|---|
| 2 | nominal | exit | exit | basic | bridge |
| 2 | joint | exit | exit | exit | bridge |
| 6 | nominal | exit | basic | basic | basic |
| 6 | joint | exit | exit | bridge | basic |

At each of the 16 anchors a single class remains eligible after
excluding inferior feasible classes by the 1e-6 normalized margin.
This is uniqueness among pure **root classes** at the anchors, not
uniqueness among policies or necessarily optimality when root mixing
is allowed.

For example, cash 6 and lambda=6 under hidden joint stress:

| Pure first action | Guaranteed E | Guaranteed U | Normalized class optimum |
|---|---:|---:|---:|
| basic | 12.5435% | -.07684 | .09653846 |
| train | 10.2009% | -.18443 | .06108945 |
| build | 11.9259% | -.05929 | .09375250 |
| bridge | 11.9259% | -.02929 | .09803821 |
| wait | 11.9259% | -.09929 | .08803821 |
| exit | 0% | .52579 | .07511330 |

Bridge first has strictly better robust objective than all other
pure root classes at lambda=6, while basic first wins the
employment-only objective. The improvement is not simply a
higher hire probability but a different payoff/liquidity tradeoff.
All these witnesses have zero worst-case distress.

## 3. A genuine flexibility advantage

At cash 2, nominal, lambda=6:

- Best pure class (basic): value interval
  [.109634101024, .109634102134].
- Unrestricted M23 flexible optimum: [.110800861304, .110800862415].
- Strict mixing advantage: [.001166759170, .001166761390] in
  normalized objective, or approximately .0081673 unscaled U+6E.

The feasible unrestricted witness assigns about 94.81% probability
to immediate truthful basic application and 5.19% to bridge work
at the root. Every pure root class has a certified upper below
its value. Thus a deterministic initial action cannot attain
that flexible optimum even with arbitrary history-contingent
later decisions. This is not a claim that the observed lottery
is unique or a real-world recommendation to randomize.

At the other 15 anchors the gap intervals include zero and have
upper endpoints near numerical tolerance; no material mixing
advantage is proved there. In particular at the employment-only cash
2 endpoints the pure bridge class attains the flexible maximum,
despite M23 having another optimal witness that mixes build and
bridge initially. Equality of optimum values is not proof every
optimal policy has the same root.

The continuous certificate finds strict flexibility advantage in
eight open ranking cells with total normalized-weight width
.1014381, spanning approximately w=.81595–.91739
(lambda endpoints about 4.43 and 11.10) in the nominal cash 2
context. Internal breakpoint values are not claimed from adjacent
open cells; lambda=6 is separately certified. No such open cell was
proved in the other three cash/support contexts with these anchors.
Absence of a proved gap outside the bands is not proof of equality.

## 4. Continuous class superiority certificates

Across the full normalized preference interval [0,1], the fraction
of interval length where a pure first-action class is certified
strictly better than all other feasible pure classes:

| Cash | Support | Certified unique pure class (open-cell width) | Unresolved width |
|---:|---|---:|---:|
| 2 | nominal | .975857 | .024143 |
| 2 | joint | .969611 | .030389 |
| 6 | nominal | .755619 | .244381 |
| 6 | joint | .935325 | .064675 |

These are lengths of certified open cells, not population fractions,
probabilities, or measured preference frequencies. The underlying
certificates are 256 open pair intervals and 102 ranking cells.
In joint cash 2, the exit region extends to w roughly .87132,
and the bridge region begins around .90171, leaving a gap between
the certified regions. In joint cash 6, exit, bridge, and basic
are respectively certified in low, middle, and high preference
regions. The widest envelope residual across classes and contexts
is .0618241 normalized score (nominal cash 6); do not infer
a uniformly tight continuous frontier from accurate anchors.
Unresolved cells and breakpoint caveats remain explicit.

## 5. Participation thresholds by class

Infimum lambda above which the best policy of that class beats
exit by more than .001 utility units. Representative cash 6
bounds:

| Forced first action | Nominal | Hidden joint stress |
|---|---:|---:|
| Basic | .9570–2.1039 | 4.3106–4.8123 |
| Train | 3.2692–3.2817 | 6.9467–6.9721 |
| Build | 2.2831–2.6048 | 4.9036–4.9143 |
| Bridge | .9005–2.4513 | 3.6716–4.6628 |
| Wait | 2.2708–2.8094 | 4.6936–5.2497 |

Training-first, while feasible at cash 6, requires materially
greater employment preference than under nominal transitions to
outperform exit in the constructed scenario. In the joint
support it is also inferior to the optimal bridge class at
lambda=6 and inferior to basic on the employment endpoint.
This does not prove that training is never valuable within a
multi-stage policy. The thresholds are certified brackets, not
instantaneous class switches; M22's tighter full-flex nominal
thresholds remain valid and separate from the raw M24 bounds.

## 6. Qualification and limits

24 class contexts, 96 designated anchors: 72 numerically closed,
16 analytic stop values and 8 explicitly infeasible queries
(two train-first class contexts times four anchors). 81 sparse
master rounds, 12 actual adverse-world admissions, maximum
normalized gap below 1.481e-9, 117,345,816 candidate-world
combinations evaluated during optimisation. Each complete joint
query replay covers 2,457,504 fixed worlds. Independent executable
checks verify the class-constrained dual, exact world replay,
terminal risk proof and analytic stop. The independent report
checker verifies every ordered pair, interval and ranking cell.

The eight stress regimes and model preferences are illustrative
choices, with no external empirical calibration. J3, cash 2/6,
four periods and the original market feedback are fixed scope.
M24 makes no continuous-shock-box or full uniformly precise
preference-frontier claim. Its comparisons concern robust
class-optimal objective values, not pointwise worldwise Pareto
dominance or a universal ban on an action appearing within a
flexible lottery. Focal applications remain truthful; no model
result establishes that real résumé fabrication is beneficial.
