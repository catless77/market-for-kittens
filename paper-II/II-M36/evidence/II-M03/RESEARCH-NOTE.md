# The Market for Kittens II
## II-M03 — employer beliefs, costly screening and information externalities

2026-12-27 | v0.3.0 | computational research note; all inputs constructed.

### 1. A conditional decision frontier replaces arbitrary rejection probabilities

At equal entrant masses, the three observable signal cells have different actual/perceived compositions. With adaptive beliefs the employer knows these compositions:

| Observable cell | P(K=1) | P(D=1) | EVSI / max test cost | Decision at cost .12 |
|---|---:|---:|---:|---|
| Plain | 46.15% | 21.54% | .22308 | Test |
| Documented | 84.90% | 29.53% | .05524 | Accept |
| Claim | 57.18% | 70.72% | .10557 | Reject |

This illustrates why the value of more information need not increase monotonically with suspected inaccuracy. The test can have low value if the signal already induces an unambiguous decision. The continuous test-cost frontier is identified within the constructed model, not empirically. Notice that the documented cell is not a proof of accuracy, and the unknown competence and inaccuracy dimensions are separate.

### 2. Contraction and the fixed-composition candidate comparison

Equal entrant masses, correct beliefs, no refill, cost .12. Sustained employment probabilities (% of *all* strategy entrants):

| Capacity J | P | V | F |
|---:|---:|---:|---:|
| 20 | 1.69% | 4.90% | 1.90% |
| 40 | 3.37% | 9.80% | 3.81% |
| 100 | 5.58% | 13.86% | 5.25% |

At J=20 the constructed net values are .00716, .03970, and -.01039, respectively. All three are contingent on stipulated reach, skill, signal and retention probabilities, utility parameters and screening technology; they are not career advice or a causal treatment effect. The 180 canonical market configurations with positive capacity and all three packages present yield V as the unique sustained-employment and net-utility leader in 174 cases for each objective. The six other cases are no-start ties for sustained employment (P/V/F), and P/V ties for net utility. These computational counts are not samples or probabilities over worlds. They reflect the deliberately specified package advantages and do not establish robust empirical dominance.

**Counterexample to a universal theorem.** Set every reachable candidate competent (including the materially inaccurate group), preserving the other constructed parameters. At equal mass, slack J=100 and high cost .35, the adaptive employer accepts every signal, because every candidate is competent and even the inaccurate competent state has positive modeled acceptance surplus. Sustained probabilities become P=13.8%, V=22.08%, F=24.6%. Constructed net values are .1292, .21272 and .2179. This extreme noncanonical boundary case is executable in tests/test-core.R; it neither claims this market is real nor offers a tactic. Its purpose is to show that the canonical ranking is not imposed by the decision code and that genuine skill, accuracy-related losses and objective assumptions must be identified before making a general claim.

### 3. Collective information spillovers

Matched examples at J=20, cost .12, no refill (mass, not measured counts).

| F entrant mass | Beliefs | Starts | Retained | Wrongful rejection rate* | Inaccurate acceptance rate* | Employer net |
|---:|---|---:|---:|---:|---:|---:|
| 0 | Adaptive | 15.10 | 13.14 | 7.49% | n/a | 9.045 |
| 0 | Stale | 12.83 | 11.16 | 20.84% | n/a | 7.541 |
| 100 | Either | 10.11 | 8.49 | 20.84% | 30.92% | 3.635 |
| 200 | Adaptive | 5.13 | 4.30 | 35.71% | 18.31% | .471 |
| 200 | Stale | 7.94 | 6.37 | 20.84% | 30.92% | .532 |
| 300 | Adaptive | 0.00 | 0.00 | n/a | 0.00% | .000 |
| 300 | Stale | 6.18 | 4.65 | n/a | 30.92% | -1.992 |

*Rates conditional on screened qualified accurate or screened inaccurate mass respectively. A zero denominator is undefined, never silently zero.

A shift in applicant composition may change screening of individuals whose own behaviour did not change. At F=0 a stale prior rejects qualified accurate applicants more often in this constructed example. At high F the stale prior admits more inaccuracies and can yield negative net employer payoff. At F=200 the adaptive rule improves local conditional decision value in each signal cell, yet gives lower total realized employer net than stale beliefs. This is possible because changing perceived net values reweights the allocation; the local optima are not a global capacity optimum. It also produces fewer starts and fewer retained units, so a rise in accuracy of beliefs is not synonymous with a welfare or utilization improvement. Across different F values composition and signal priors both vary; one cannot interpret the rows as a pure belief intervention. The matched belief comparison within a fixed F is the relevant intervention in this model.

### 4. What to do next

The one-shot Bayesian decision supplies M02 with information-based, composition-dependent rejection and priority. But the priority map remains a declared heuristic, candidate packages differ in genuine competence, and the composition is imposed rather than solved. To address optimal *career* entry strategies, II-M04 should introduce a finite-horizon career-search process with truthful search intensity, skill acquisition, repeated applications, costs, retention/progression and a terminal continuation value; then test robust comparisons across uncertain transition and payoff sets. Candidate and employer feedback can follow after the dynamic kernel is independently verified. Consider separating genuine competence improvements from signal-only interventions, and consider employer capacity optimization rather than relying on the heuristic. There is no legitimate empirical conclusion about whether anyone should fabricate a résumé from II-M03 alone.

### Qualification

The independent canonical reference checks 50,232 output cells across five tables, anchors the eight config tables and inherited reach/utility inputs, enumerates all 16 contingent policies plus the two no-test policies, and uses a separate numerical bisection method instead of the production piecewise allocator. The production core is separately tested on 4,290 prior/cost/technology cases, with zero and perfect-information boundaries and exact cost-frontier ties. The M02 regression replays 264 markets and 792 strata. 23 diagnostic-specific output mutations are rejected. The all-competent witness and 63 matched adaptive/stale local policy comparisons have executable tests. Fresh output is byte-identical to expected CSVs in the tested environment. These are software/math qualification witnesses, not empirical observations or proof of a real market mechanism.
