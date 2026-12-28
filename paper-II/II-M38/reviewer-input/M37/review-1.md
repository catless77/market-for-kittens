# Second re-review: v0.37.0

**Recommendation: minor revision.** The remaining issues are about scope and wording, not new computation. The author has chosen to narrow the claims instead of widening the model, and I think that is the right call.

## Status of my six requests

| # | My request | Status |
|---|---|---|
| 1 | Add a retention-aware primary outcome | **Partly met.** The paper adds a final-retention diagnostic K, which is 1 only if the worker is employed in both of the last two slots. The two witness plans score 0 and 3.13%. Deadline employment is demoted to "one outcome". K is evaluated by replay on the two fixed policies and is never optimized. |
| 2 | Replace the integer-threshold sequence with advantage curves | **Met.** The sequence is out of the abstract. Figure 2 shows all six panels plus an H5-hold close-up. The paper states that the cash 3–5 advantages are "near-ties on the modeled scale". |
| 3 | Run a genuine fractional-ledger test | **Met and informative.** See below. |
| 4 | Extend regret to λ < 6, or scope the claim | **Resolved by scoping.** λ ≥ 6 now appears in the abstract and in Section 7. |
| 5 | Check vertex reduction under the joint criterion, and rectangular regret | **Vertex reduction: done and correct. Rectangular: partly retracted by me.** See below. |
| 6 | Say "numerically positive", not "material", and unify margins | **Met.** Gains are reported at margins of 10⁻⁶ to .001. The text states that the .001 unscaled participation margin equals .001/(1+λ) in normalized units. |

## What I checked

- **Joint-criterion counterexample.**
  - Action A gives (1,0) in one world and (0,1) in the other. Action B gives (¼,¼) in both.
  - The joint score of an A-lottery with weight q is ¼ + q(min(t,1−t) − ¼). The ideal is max(¼, min(t,1−t)).
  - B has zero regret at t = 0 and t = 1 but ¼ at t = ½. So vertex checking misses the worst sacrifice.
  - This confirms the vertex-reduction proposition is valid only for coordinate floors, and the paper now says so.
- **Rectangular example, and a correction to my earlier point.**
  - With two actions (1,0) and (0,1), a lottery with weight q on the first has worst regret max(q, 1−q). The best lottery has regret ½ and the best deterministic choice has regret 1.
  - My earlier suggestion implied that a rectangular model might close the mixed-versus-deterministic gap. The example shows that is wrong. The gap comes from hedging preference uncertainty, not from the structure of world ambiguity. I withdraw that part of the request.
- **Fractional ledger.** The H3 advantage is unchanged at .0760. The H5-hold advantage falls from .000665 to 0, with an upper bound of 7.6×10⁻⁹, and the lower score drops from .087513 to .087418.  The difference times (1+λ) is .000665, which matches the reported advantage. The graph audit finds 145 and 3,415 fractional-cash branch occurrences, against zero in the controls.
- **Margin sweep.** Gains above 10⁻⁶, 10⁻⁵, 10⁻⁴ and .001 number 9, 7, 4 and 0. The deterministic-cost bounds are positive in 72, 72, 71 and 66 cases.  These are consistent with the stated gain range of .00000297 to .00039475 and the minimum cost of .00003084.
- **Table 1.** The ever-entry plan's deadline employment of 5.28% exceeds its K of 3.13%, as it must. The deadline plan's K is 0 by construction.

## Remaining issues

**1. K is a diagnostic, not a result.**
- The two witnesses guarantee 0% and 3.13% retention in the worst case. If worst-case retention is that low, the interesting question is what an optimizer of K would choose and what it would cost in deadline employment.
- The paper declines to optimize K.  That is defensible for scope, but then the abstract should say the liquidity results rest on deadline employment, not on retention.

**2. The fractional-ledger test covers only the near-tie cells.**
- It touches two contexts: cash 3 at H3 and cash 3 at H5-hold. The H4 and H5 thresholds at cash 2, 4 and 6, and the other panels, are untested.
- The test bundles four changes: wait cost, basic-application cost, bridge increment and bridge eligibility. So it cannot say which one removes the H5-hold advantage.  Four one-at-a-time runs would settle this cheaply.
- The text still states that the three-, four- and five-period thresholds are not determined at finer granularity.  I would soften any remaining language that treats those thresholds as structural.

**3. The headline regret result has no implementable counterpart.**
- The paper's own comparison shows that most of the "global" gain (82–83%) comes from mixing saved policies, and mixing hedges preferences by lottery.
- The decision a single worker can implement is a deterministic rule. Its regret against a deterministic ideal is open in 71 of 72 cases (only one interval closes).
- So the mixed-policy numbers describe a convexified criterion. They are not a plan anyone can run. The paper says this in places, but the abstract does not.

**4. The criterion is narrow, and the paper should say what survives.**
- Every result in Sections 7–8 holds only for separate coordinate floors, career weights λ ≥ 6 and the finite P1/P2 sets.  The participation counts of 4, 4, 14, 26 and 30 at λ = 0, 1, 3, 6 and 12 show λ = 6 sits on the steep part of the curve.
- The justification (a worker who values separate minimum standards) is stated as a modelling choice, with no claim that it is typical.
- A short statement in the conclusion of which claims are criterion-free would help. For example, the closed-form, hand-checkable results (Table 1, the worked example, the counterexamples) do not depend on the criterion.

**5. Presentation.**
- The abstract is very dense. Phrases like "mixtures of saved policies recover median lower shares of 82.3 and 83.0 of previously reported global-regret improvements" are unreadable without the body. Split it into the three or four findings a reader should take away.
- The P1 positive count in the deterministic-reference table (31) is claimed verified against all 72 rows.  I could not read it cleanly from the table layout, so check that the typeset table shows 31.

## Remaining gates

- Author identity, affiliation, funding and competing-interest declarations are still pending, and the response treats them as a hard gate for submission.
- Calibration to real data is deliberately out of scope. The paper states this plainly in Section 9.1.
