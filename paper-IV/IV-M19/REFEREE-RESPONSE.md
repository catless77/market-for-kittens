# The Market for Kittens IV — IV-M19 response to the M18 referee

**2026-12-30 · v0.19.0-revision · Kedi Neković (project pseudonym)**

Disposition: author-side bounded major-revision response; final independent review and author declarations remain pending. No new dynamic market, action library, calibration, or general equilibrium was introduced. The entire sealed IV-M18, and therefore its frozen predecessors, is embedded unchanged.

We thank the referee for distinguishing an admissible contract from an objective-preserving contract, and an unavailable institution from an available but privately inferior institution. We reproduced the five major findings using the frozen local research archive and the mathematical and numerical descriptions in the supplied report. The referee ZIP and Python checker could not be materialized in this session; the following is a separate author-side reconstruction, not a claim to have replayed that archive. The report itself is retained as `inputs/referee-report.pdf`.

| Referee requirement | Author-side response | Evidence |
|---|---|---|
| 1. Correct delivery-error survival | §7.1 and Table 7 now distinguish the basic screen from retention of the original secondary floor. At each positive radius, 134/165 pass the former, 84/165 both; positive-floor survivors 54/120. All 60 joint-maximizing positive-firm-floor contracts lose that floor or the basic screen; 50 still pass the basic screen. | `survival-by-contract.csv` (660 rows, including exact delivery); C14 |
| 2. Archive all radius-by-case simultaneous tests | Independently generate full closed covers at radii 0, .001, .0025 and .005 using the respective attained lower benchmark for each objective. Each radius excludes 15/15 cases. Exact geometry replay checks schedule, clipped rate-piece, quality-cap and closed endpoint coverage and every exclusion. The fresh covers total 643 leaves; their partition need not match the referee's. | `simultaneous99.csv`, `simultaneous99-cover.csv`; C13–C14 |
| 3. Separate feasibility and private selection | §8.3 and Table 8 now show 594 adoption, 660 welfare-only infeasibility and six eligible-but-privately-inferior decisions. At the first excluded reservation cost in each of 90 contexts the relaxed welfare-only test excludes all five tiers: 450 tier cases, 3960 exact closed leaves, no open cells; higher verification expenses only tighten the gate. The six other cases have actual qualifying adjusted reservation witnesses, together with the original M17 exclusion of even a tie. | `physical.csv`, `physical-cover.csv`, `exclusion-mechanisms.csv`, `eligible-inferior.csv`; C19 |
| 4. Funding necessity and worker floors | §8.2 Proposition 2 establishes h < 0 and -2h ≥ v + ε for a strong program witness, by comparing the same physical terms at zero transfer to the unchanged legacy menu. Both scenario-relative worker floors bind in all 594 saved witnesses. This is not a theorem that every possible strong witness has binding floors: all saved witnesses have positive firm slack and can be perturbed slightly toward workers. Both workers' absolute conditional minima rise in 103 of 294 selected incumbent offers and never decline in that roster. | `adoption-diagnostics.csv`, `incumbent-utility.csv`; C20 |
| 5. Separate entry, actual skill and lifetime utility | §3.2 and Table 2 show the full 2×2 factorial. Fabrication alone increases entry in 27/27 and utility in 9/27, decreases utility in 18/27. In the featured constructed scenario it increases actual high skill while lowering discounted worker utility. Explicitly identify stipulated initial hiring probabilities and verified-rejection mass. The M01 horizon reversal depends on the terminal occupation base (H9 crossing ~.48019); the perturbation holds the path law fixed. §3.3 reports 12/18 private and 6/18 joint gains from authorized compatible work. | `career-factorial.csv`, `career-contrasts.csv`, `initial-hire-inputs.csv`, `terminal-sensitivity.csv`, `multiple-work.csv`; C01–C03 |

## Further interpretation

The manuscript explicitly separates fixed career-rule comparisons from the later two-worker contract game: the latter resets to truthful entry and single primary employment and evaluates weak pure response sets of four fixed interaction rules. The timing convention, informational assumption, nonempty-response requirement, adverse ties, and equal-weight common cardinal accounting are stated. Worker guarantees are reservation-relative scenario-conditional expected margins, not pathwise guarantees. No empirical rates or equilibrium over the full original strategy space are asserted.

The welfare-only test in item 3 is an exclusion over a deliberately enlarged necessary set: it retains physical productivity/safety, weak response, and the net welfare gate but removes worker and firm financial participation. Empty necessary sets warrant exclusion; nonempty sets alone do not witness feasible contracts. Thus the 660 exclusions are not evidence of deliberate employer refusal. At verification costs .003 and .005, all tested contexts fail even that relaxed test. The six eligible-but-inferior cases are under the incumbent guarantee and steep attribution fees.

The proof of funding necessity compares like physical terms against an unchanged legacy option: the program pays an additional real verification cost, not a subsidy. Negative common transfers are therefore necessary for strict employer dominance in this particular menu. This does not justify worker-paid employment, nor establish real-world affordability, consent, or legality.

## Editorial response

- Retitled the subtitle **Strategic Work Rules and Robust Contract Choice**, following the referee; main series title unchanged. The abstract now emphasizes distinct mechanisms and the limited modeled scope.
- Added positioning against Coniglio, Gatti & Marchesi (2017), Carroll (2015), Harbring & Irlenbusch (2011), and Akerlof & Katz (1988 working paper), distinguishing uncertainty over known versus unknown actions, adverse equilibrium selection, laboratory evidence, and unconditional signing transfers. Corrected Paxson & Sicherman's DOI to 10.1086/209815.
- Standardized current manuscript and notes to the project pseudonym **Kedi Neković**; frozen historical files remain byte-identical.
- The organization remains traceable to milestone evidence but the abstract, introduction, section headings and discussion emphasize economic mechanisms; the complete evidence index remains in Appendix A.
- Funding, affiliation, conflicts and other submission-specific declarations are **pending explicit author confirmation**. No invented declarations are included.

## Reproducibility

`make qualify` checks the sealed inventory, independently replays the new geometry, validates the exact claim register and all retained scalar values, rejects 18 semantic mutants, regenerates the new result files and register, rebuilds the PDF, and invokes the full IV-M18 qualification chain. `make source-check REPO=/path/to/market-for-kittens` verifies the 20 predecessor manifest pins and complete original source directories against the installed worktree.

The additional certificates and data used here are new M19 outputs; the previous evidence remains immutable. The reviewer's final independent judgment is not predetermined by these author-side tests.
