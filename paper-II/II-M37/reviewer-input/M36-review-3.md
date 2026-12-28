Source: Pasted text (3)(1).txt (libfile_f63ebfe0d2008191b8aae058884f3595)
Selected Library text read; temporary signed attachment links removed; all substantive review text retained.

# Re-review: "Career Entry under Liquidity Constraints and Uncertain Objectives" (v0.36.0)

**Recommendation: minor-to-moderate revision.** The revision is clearly better. The title, abstract and framing now match what is computed, and the paper is much more self-contained. A few substantive problems remain. Two of them are new: the headline employment metric, and a technical gap in how the joint-criterion result extends. The response letter answers a different reviewer's items (A01–A10), so I mapped it onto my earlier points myself. 

## Status of my earlier concerns

| # | Earlier concern | Status |
|---|---|---|
| 1 | Title and framing exceed the model | **Resolved.** The new title and abstract lead with success definitions, liquidity and uncertain objectives. The strategic game is now a kernel generator, with the funnel toy moved to an appendix.   The keywords still list "information asymmetry". |
| 2 | No sensitivity to the ambiguity set or constants | **Partly resolved.** Table 11 now nests the path sets. At cash 2 the guarantee is 20.61% (flat-only), 12.40% (mild) and 9.87% (full). Cap, training cost and weak-bridge variants are added.   Discount, terminal reward and cap are varied in one context only (Table 12). |
| 3 | Runway thresholds may be integer-token artifacts | **Weakly addressed.** The margin sweep (Table 5) is useful. The half-token test is uninformative (see below). |
| 4 | Preference sets exclude λ < 6 | **Not addressed.** The paper declares the enlarged simplex untested. A scalar λ sweep shows participation counts of 4, 4, 14, 26 and 30 at λ = 0, 1, 3, 6 and 12.   That puts λ = 6 on the steepest part of the curve. |
| 5 | "Certified" is overstated | **Partly resolved.** The paper now says the certificates are floating-point. It reports the open fractions (27.6% and 54.2%) in the abstract and gives 154× headroom for the deterministic-cost bound.   The two margin conventions (.001 and 10⁻⁶) are disclosed but not unified. |
| 6 | Hybrid solution concept; randomization | **Partly resolved.** There is a one-context joint-criterion comparison and a one-context action-rectangular recursion at cap zero.   No regret or elicitation result is recomputed under either. |
| 7 | Witness-based claims | **Resolved in text.** Table 6 now shows U and the scalar score, and the identical C and T vectors are acknowledged. The H5 < H4 anomaly is explained: no nesting of horizons is implied.   |
| 8 | Not self-contained | **Substantially resolved.** Appendices A–C give the queue, payoffs, trajectory construction and pricing algorithm. Appendix B gives a worked example. A base-R checker is included, and the 51 CSVs reproduce byte-for-byte.   |

## What I verified

- **Worked example.** The conditional pass of .58 × .75 = .435 and flag of .02 + .25 × .58/4 = .05625 are correct. The stop utility .4244625 is correct. The Table 24 branch probabilities follow from .149067 × .7 × .7 = .0730, and C ≈ .1088 follows from them. 
- **Outside-flow perturbation.** Cutting .18 to .17987 lowers the H5 stop utility by about .00035. Added to .000664, this gives the reported .00101665. 
- **Joint versus coordinate criterion.** .069666 versus .071222 gives the stated .001556, and .069666 − .069403 gives the stated .0002635. 
- **Proposition 3.** The common-transcript argument is valid. With ε ≥ ½ the adversary can put mass ½ on a truthful transcript and ½ on another covering transcript. Concavity of g then gives the lower bound. 
- **Saved-mixture benchmark.** The Table 14 medians are internally consistent. For P1, single = .01827, mixture = .01493 and global = .01457. 

## Remaining and new concerns

**1. The headline metric is easy to game, and the paper now says so.**
- The deadline-target plan applies for the first time in the last period. A final-period hire counts as employed with no retention test (E = J and C = T = J/3). 
- The abstract, Table 3, Table 4 and the 2→4→6→2 runway sequence all use this terminal-employment metric (now renamed "deadline employment"). Much of the liquidity story therefore concerns when to hold cash for a last-moment application.
- I would add a retention-aware primary outcome inside the horizon, such as employed at H and hired by H−1. The paper's 90-day retention proposal is only a future-study suggestion. 

**2. The runway "sequence" is a near-tie result.**
- At H5-hold the lower advantages at cash 3, 4 and 5 are .00066, .00066 and .00088. At cash 6 the advantage is .0402, about 60 times larger. 
- The first qualifying cash level runs 3 → 5 → 6 → none as the margin goes from .0005 to .00075, .0009 and .05. 
- A .07% change in the outside flow moves the cutoff from 6 to at most 3.
- The defensible finding is "cash 6 gives a real advantage at H5". The cash 3–5 levels are near-ties. I would plot the advantage curve and drop the 2,4,6,2 framing.

**3. The half-token robustness check cannot detect the artifact.**
- Training cost 1.5 changes nothing in the focal context, but the optimum there does not train. In Table 11, training cost 3 gives exactly the baseline 9.87% and 21.42%. 
- The primitives that drive the thresholds are wait (−1), basic application (−1) and bridge (+1), and the paper keeps those at one original token.  The paper itself says the test does not settle the three-, four- and five-period thresholds at finer granularity.  My integer-accounting concern therefore remains open. 

**4. Extending to the joint criterion is not "just recomputation".**
- Proposition 2 (exact vertex reduction) relies on V_c(a) = max_π a·g(π) being convex in a, which holds because g is a vector of separate coordinate minima. 
- Under the joint criterion, V(a) = max_π min_w a·E_w(π) is a max of concave functions, so convexity, and with it the vertex reduction, can fail. The authors should check this before promising the extension.
- The coordinate criterion is, by the paper's own account, appropriate only for separate floors for different stakeholders.  A single worker is not that. Yet all of Sections 7–8 depend on it, and the joint test covers one context. 

**5. Most of the "global" regret gain comes from mixing.**
- Mixtures of saved policies recover a median of 82–83% of the improvement.  In the Table 14 medians, new policy generation takes P1 from .01493 to .01457 (about 2.5%) and P2 from .02646 to .02479 (about 6%). 
- Mixing is ex-ante randomization, and the paper agrees this is not advice. Under the rectangular model deterministic policies suffice, so the mixed-versus-deterministic gap may vanish there. That is the check the paper skipped. It only compares scalar objectives at cap zero. 

**6. "Positive" is not "material" in the half-corruption result.**
- The nine new positive contexts have gains of .000003 to .00039, tested against a 10⁻⁶ margin. The largest is below the .001 question fee used elsewhere, and the smallest is about 15 times the 2×10⁻⁷ solver tolerance. 
- Please relabel these "numerically positive" and report them next to the median regret (.0248). The same applies to the 72 deterministic-cost bounds. The minimum cost of .00003084 is positive but small. 

**7. Minor items.**
- The text reports positive deterministic-reference lower bounds in "31 P1 and 25 P2" contexts. The P1 count as I read it in Table 15 does not match, so please reconcile it. 
- Table 10 sets coordinate-minima and joint-scalar scores side by side with the rectangular score. Only the joint-versus-rectangular comparison (.071222 vs .068557) is like for like. 
- P1 versus P2 comparisons change both the preference domain and the menu, as the paper notes. 
- Author, funding and competing-interest declarations remain pending, which the response letter confirms. 

## Requested changes

1. Add a retention-aware primary outcome, or demote deadline employment to one of several metrics.
2. Report participation advantage curves in place of integer-threshold sequences. Run one genuine fine-grained ledger test on wait, apply and bridge.
3. Extend the minimax-regret and elicitation analysis to λ < 6, or state in the abstract that results hold only for λ ≥ 6.
4. Check whether vertex reduction survives the joint criterion, and report rectangular regret for mixed versus deterministic policies.
5. Replace "material gain" with "numerically positive gain" where the margin is 10⁻⁶, and unify the margin conventions.
6. Keywords: remove or justify "information asymmetry".
