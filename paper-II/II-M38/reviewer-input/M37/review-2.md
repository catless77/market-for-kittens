## Third review report

**Manuscript:** "The Market for Kittens II: Career Entry under Liquidity Constraints and Uncertain Objectives" (Neković, v0.37.0, review candidate), with response document

**Recommendation:** Accept, conditional on the outstanding administrative declarations. No further substantive revision requested.

### Overall assessment

This revision fully discharges the four points from my second review and, on the first of them, does more than requested. My preferred "stronger response" was a rerun of the regret battery under the joint criterion; the authors instead established with two exact counterexamples why that rerun cannot reuse the vertex machinery — and made the criterion restriction explicit everywhere a reader could encounter a regret or elicitation claim. The numerical reclassification of the half-corruption gains across four margins, the removal of the fragile 2-4-6-2 runway sequence from the abstract, and the genuinely fractional ledger test that collapses the H5-hold near-tie to zero answer the scale-honesty and near-tie concerns directly and with new computation rather than rewording.

## Disposition of prior points

| Prior point (M36 review) | Status | Assessment |
|---|---|---|
| Criterion framing for Sections 7–8 | Fully addressed, exceeded | Abstract, introduction and Sections 6–8 now state that all preference-regret/elicitation results concern separate coordinate floors at λ≥6 only, with the sentence "A single worker may care about separate guaranteed minimum standards; we do not claim these preferences are empirically typical." The new two-world, two-action example proves joint-scalar vertex reduction can fail even with mixing allowed (ideal max{1/4, min(t,1−t)} is not convex in t; vertex values 0,0 hide interior regret 1/4), and the three-checker — exact fraction identities independently verified. The second example shows scalar optimality does not imply deterministic preference-regret optimality even for singleton-kernel action-rectangular designs (mixed optimum 1/2, deterministic 1). Both are mathematically correct as stated and precisely scoped; the like-for-like Table 9 now compares only joint scores across ambiguity models |
| Gain-scale honesty | Fully addressed | Table 20 reclassifies the same half-cap intervals at 10⁻⁶/10⁻⁵/10⁻⁴/.001 (9/7/4/0 positive respectively), Section 8.5 places the gains .00000297–.00039475 next to median root regret .024785 and notes all are below .001, and "constexpr positive" replaced by "numerically positive" with the .001 unscaled ↔ .001/(1+λ) normalized conversion stated explicitly |
| λ=0 row note; Z_H relabeling | Addressed | Table 11 text now states the weight-0 score is precisely immediate-stop utility; Appendix B records Z_H (formerly S_H) and K as a non-optimized diagnostic |
| Equilibrium table spacing | Addressed per response | Columns reportedly widened with all 420 counts preserved; I could not verify final rendering from extraction — a layout check at proof stage suffices |

## New material in M37

Two additions deserve note as genuine improvements beyond the review requests. The retention diagnostic K = 1{Z_{H−1} = Z_H = career}, replayed across all 2,457,504 worlds for both opening witnesses (0 vs .031251), makes the deadline-vs-entry framing sharper and correctly refuses to treat it as optimized or as a 90-day retention measure. The fractional ledger experiment is the most decision-relevant new sensitivity in the revision: changing the wait/basic/bridge bundle to half-tokens while holding everything else fixed leaves H3 unchanged but collapses the H5-hold advantage from .000664535 to [0, 7.62×10⁻⁹] — and the paper now says plainly that the low-cash differences are near-ties, not minimum-savings recommendations. This retroactively validates removing the runway-sequence headline.

The de-milestonification cleanup also helps readability: vacancy-count labels replace J1/J2/J3, open contexts are identified descriptively (H3 cash 4; H5 hold cash 2; H5 hold with duration cash 2), the computational scope table replaces the changelog, and the Goyal–Grand-Clément bibliographic entry is now complete.

## Remaining items

Nothing blocking.

1. The two counterexamples in Section 6.1 are crisp and independently interesting; consider displaying each as a labeled example environment rather than mid-paragraph prose — they are the kind of result other citations will point to.
2. The positive half-cap results now stand entirely as numerical positivity at 10⁻⁶ with zero certificates at .001; if a venue pushes on contribution, the honest framing is that these are bound-tightening demonstrations, which Sections 8.4–8.5 already state. No change required.
3. Hard gate before any submission: actual author identity, affiliation, funding, and competing-interest declarations remain operator-pending and are correctly not fabricated.

## Final comment

The manuscript now makes a defensible, narrow, and accurately labeled contribution: a controlled comparison of success definitions, liquidity assumptions and preference-clarification value, on constructed inputs, with criterion-relativity proven rather than assumed, and with every reported number classified as closed, bounded, or open. I have no further requests.
