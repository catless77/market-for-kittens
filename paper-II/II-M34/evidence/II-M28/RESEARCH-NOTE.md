# The Market for Kittens II — milestone 28
## Global preference-robust career entry strategies

2026-12-28 · v0.28.0-research

### Question

Suppose a newcomer does not yet know how much they value terminal
career employment, ever obtaining a career job, time in career work,
early entry, and discounted utility. M27 compared several fixed
weight profiles but selected candidate witnesses only. Can we instead
find a genuinely preference-robust policy with a global optimality
certificate, while keeping the same uncertain market?

**Yes, conditional on the constructed model.** M28 solves minimax
preference sacrifice over every admissible ex-ante mixture of public
history strategies. It uses two continuous, nested preference sets
whose exact maxima reduce to four or eight vertices. This is not a
claim that an individual's preferences are unknown to themselves in
this particular way; the restriction is an analytical stress test.

### Main results

All 72 queries (36 contexts × 2 preference sets) closed numerically,
with the largest certified interval width 8.94e-8 score units.
The 73 total rounds include one second round in d23 (H5 rebound,
joint support, cash 6, expanded preferences); four adverse environments
were added. Every reported witness has zero modeled ever-distress
probability on the full declared support (the admissibility cap is 10%).
These are outcomes under constructed uncertainty, not statistical
estimates or real-world risk guarantees.

| Quantity | p01 (fixed career weight 6/7) | p02 (career weight 6/7–1) |
|---|---:|---:|
| Contexts | 36 | 36 |
| Global minimum worst sacrifice, range | 0.005551–0.029009 | 0.014467–0.035505 |
| Median global witness upper bound | 0.014566 | 0.024785 |
| Certified gain over best saved M27 candidate, range | 0.001212–0.019991 | 0.000334–0.021113 |
| Median certified gain (lower endpoint) | 0.004957 | 0.006528 |
| Contexts with gain > 1e-6 | 36/36 | 36/36 |
| Median certified gain over M27 balanced witness | 0.004957 | 0.030933 |
| Contexts with mixed initial actions | 30/36 | 31/36 |

All values of sacrifice and gains are in normalized weighted-score
units; they cannot be interpreted as percentage points of employment.
The finite comparator under p01 has five M27 witnesses; under p02 it
has all nine. Thus the comparison is meaningful within each family,
not a matched change in the comparator across families.

For p01, the globally optimal criterion is strictly better than
the saved balanced witness in every context, even when that witness
is best among saved candidates. Under p02, merely allowing greater
emphasis on career endpoints can substantially degrade the balanced
witness; optimizing preference uncertainty is not equivalent to
averaging preferences.

### A matched example: starting cash 3 under joint uncertainty

| Panel | Global p01 | Best saved p01 | Global p02 | Best saved p02 |
|---|---:|---:|---:|---:|
| H3 | .011346 | .015605 | .018588 | .027781 |
| H4 | .010020 | .018876 | .022789 | .027341 |
| H5 hold | .012155 | .013928 | .027295 | .043589 |
| H5 rebound | .019298 | .028857 | .020607 | .026897 |
| H5 hold + duration | .010872 | .015879 | .027126 | .035793 |
| H5 rebound + duration | .015302 | .020644 | .032637 | .053750 |

Displayed rounded witness upper bounds (the exact intervals are in
expected/outcomes.csv). For the duration-dependent rebound panel,
p02 improves on the best saved candidate by at least 0.021113 score
units (about 39.3% of the finite comparator upper bound). Its
p01 analogue improves by at least 0.005342. The expanded-preference
witness is a mixture whose first-action marginal is 0.483 basic
application and 0.517 bridge work. Subsequent choices depend on
public outcomes; these are not fixed proportions at every period.

### Preference uncertainty has a cost

Expanding the admissible preference set from p01 to p02 increases the
minimized worst sacrifice in every one of the 36 contexts. The
certified lower premiums range from 0.000468 to 0.020646; the median is
0.010427 score units. The p01-optimal witness, when evaluated under
p02, has a strictly positive excess over the p02 optimum in all
36 contexts (median certified excess 0.026538; maximum 0.065454).
The reverse cross-evaluation also finds a positive excess in every
context (median 0.010427; maximum 0.020646). Thus the optimum depends
materially on the preference *set*, not just the market and cash.
A stricter ambiguity set is not interchangeable with the broad one.
These comparisons are among achieved and certified witnesses, not
claims about uniqueness of the global policy.

### What strategies appear in the model?

All 72 chosen minimax witnesses assign positive initial probability
to a basic truthful application. Additional initial actions include
bridge employment (20 p01 and 24 p02 contexts), building verifiable
evidence (7 and 7), and exit/stop (10 and 5). In 61/72 cases the
initial marginal mixes at least two actions; every witness uses two to
four deterministic history-contingent columns. A mixture at the start
may still have a degenerate first action when the columns diverge later.
No training-first, waiting-first or other initial action appears in
these selected witnesses. That does not prove that no alternative
optimal witness could use such actions. Nor is the initial marginal
a complete strategy. Inspect the support and rules tables for exact,
cash-feasible contingent decisions.

The optimal policy is balanced against worst-case loss relative to
the preference-specific optimum; it is not necessarily best for
terminal employment, utility or any one goal alone. Its desirability
is conditional on choosing this loss criterion. A user with a known
preference vector need not minimize worst-preference sacrifice.

### Implications and limits

1. Even without point-identifying the labour market, the declared model
   supports rigorous *conditional* preference-uncertainty analysis.
2. A generic balanced score is not equivalent to robust preference
   optimization. In this experiment a carefully chosen mixture of
   truthful contingent strategies reduces the worst scoring sacrifice
   against all admissible career priorities.
3. No empirical conclusion about actual market conditions, resume
   fabrication, screening efficacy or prevalence follows. M28 has not
   admitted any new deception action, estimated payoffs to falsehoods,
   or endogenized entry and employer beliefs. A contextual model of
   preference ambiguity is not a recommendation to randomize one's
   actual career decisions, and the constructed utility scale and
   lambda >= 6 assumption matter.
4. The worlds and duration dependence are inherited from M27. The
   model's career endpoint definitions, nominal cash restriction,
   finite-support limitation, fixed hidden world and public history
   information assumptions all remain operative. The mathematical
   numerical closure is not empirical validation.

A natural next experiment is **policy implementability and preference
elicitation**: compare the full mixed-policy certificate with policies
that do not require ex-ante randomization, and measure how much a small
amount of preference information could reduce sacrifice. Deterministic
policy minimax is a different optimization problem; selecting the best
saved column is only a comparator, not a global deterministic solution.
