# Sources and provenance

Checked bibliographic identifiers and literature records 2026-12-28.
All numerical input and all model parameter values come from the constructed
milestone evidence, not the literature. These references motivate methods or
mechanisms; no empirical result is transported to the model's target market.

| Work | Identifier | Relevance / boundary |
|---|---|---|
| Akerlof (1970), The Market for Lemons | https://doi.org/10.2307/1879431 | Asymmetric information; not a model-specific sanction or rate |
| Spence (1973), Job Market Signaling | https://doi.org/10.2307/1882010 | Observed signal vs productive ability; not the calibration of truthful/inaccurate claims |
| McCall (1970), Economics of Information and Job Search | https://doi.org/10.2307/1879403 | Search and opportunity costs; no estimated outside option |
| Mortensen and Pissarides (1994), Job Creation and Job Destruction in the Theory of Unemployment | https://doi.org/10.2307/2297896 | Heterogeneous employment flows; tagged model does not solve general equilibrium |
| Kroft, Lange and Notowidigdo (2013), Duration Dependence and Labor Market Conditions: Evidence from a Field Experiment | https://doi.org/10.1093/qje/qjt015 | Callback duration sensitivity in a different setting; does not identify our factor .85 or bridge-work effect |
| Iyengar (2005), Robust Dynamic Programming | https://doi.org/10.1287/moor.1040.0129 | Robust transition uncertainty; no assumption of rectangular uncertainty for a fixed hidden world |
| Nilim and El Ghaoui (2005), Robust Control of Markov Decision Processes with Uncertain Transition Matrices | https://doi.org/10.1287/opre.1050.0216 | Robust decision framework; not a claim that the exact implementation is their algorithm |
| Manski (2004), Statistical Treatment Rules for Heterogeneous Populations | https://doi.org/10.1111/j.1468-0262.2004.00530.x | Decision regret under incomplete knowledge; our comparator is a world-robust benchmark |
| Vayanos et al. (2020), Robust Active Preference Elicitation | https://arxiv.org/abs/2003.01899 | Robust comparison-query motivation; cited preprint, not a claim of novelty or replication |

Original model and results: paper-II/II-M01 through II-M33 at HEAD
bd54020682f0826fe3604ecbc15de6c3af6dfa08, with 33 original manifests retained.
The original M34 selection contained 220 files matching their original manifest digest. See
EVIDENCE-SHA256SUMS, verification/repository-head.txt and
REVIEWER-GUIDE.md. The evidence manifest covers this copy's bytes; it does not
independently authenticate the original experiments as empirical observations.
No external field dataset, private transcript, platform report, or individual
case entered the numerical synthesis.

## II-M35 additions

The source evidence for II-M01–M33 remains bound to
`bd54020682f0826fe3604ecbc15de6c3af6dfa08`; II-M34 (the reviewed paper)
was admitted from clean repository HEAD
`b7b4f905b2e5036f267aec8cfd182b260ebb2562`. II-M35 extends the exact
selection by 21 files, to 241 selected and 33 original manifests. The new
experiments use the unchanged II-M27 execution engine (graph, pricer and
evaluator), plus an explicit joint-score master, controlled design variants,
and a separate rectangular scalar recursion. `verification/` and
`NEW-RESULTS-SHA256SUMS` bind the fresh receipts. The additions to the
bibliography are methodological context, not independent data for this model.

| Added work | Purpose |
|---|---|
| Wiesemann, Kuhn and Rustem (2013), Robust Markov decision processes | Coupled robust transition ambiguity |
| Goyal and Grand-Clément, Robust Markov decision processes: Beyond rectangularity | Limits of rectangular models |
| Gilboa and Schmeidler (1989), Maxmin expected utility with non-unique prior | Distinguish maxmin decision criterion from subjective expected utility |
| Boutilier et al. (2006), Constraint-based optimization and utility elicitation using the minimax decision criterion | Regret-based elicitation |
| Kahn (2010), The long-term labor market consequences of graduating from college in a bad economy | Recession entry/scarring motivation |
| Oreopoulos, von Wachter and Heisz (2012), The short- and long-term career effects of graduating in a recession | Recession entry/scarring motivation |
| Chetty (2008), Moral hazard versus liquidity and optimal unemployment insurance | Liquidity/search motivations |
| Lübbecke and Desrosiers (2005), Selected topics in column generation | Established pricing and restricted master methods |

## II-M36 additions (Astra response)

The M35 source selection is preserved and eleven new exact predecessor files
are added: M27 rules/support and M28 queries, dual, rounds, rules, support,
anchors, master, first_actions and separation. All come from the original
milestone SHA-256 manifests. No model parameters changed. Local original review
script/report hashes are recorded; byte identity with the newly attached copies
was not established after the attachment transfer failed. The plain numeric
plan is extracted and checked against the admitted local script.

Four verified additional references:
- Raskin and Sankur (2014), Multiple-Environment Markov Decision Processes,
  doi:10.4230/LIPIcs.FSTTCS.2014.531. Fixed environment, one shared controller.
- Regan and Boutilier (2009), Regret-based Reward Elicitation for Markov
  Decision Processes, UAI 2009, PMLR R7, 452–459.
- Card, Chetty and Weber (2007), Cash-on-hand and competing models of
  intertemporal behavior, doi:10.1162/qjec.2007.122.4.1511.
- Autor and Houseman (2010), Do temporary-help jobs improve labor market
  outcomes for low-skilled workers?, doi:10.1257/app.2.3.96.

These references motivate robustness, query design, search timing and
retention. None is used to calibrate the constructed kernels or rewards.

## II-M37 additions (three M36 re-reviews)

Entry repository HEAD observed: 319801a4d735ecdbf68bc3caaebcef27a4cd0a10 (main, clean; M36 installed and committed independently by the operator). Inherited source bytes remain the original selected and manifest-bound evidence, not newly scraped data. Reviewer files M36-review-1 through M36-review-3 preserve the three Library text reads with temporary signed attachment references removed. Respect the order of the user-supplied reviews; the underlying text has no verified reviewer identity field.

New experiment inputs: existing M27 engine, unchanged central design d02 (H3, cash 3, joint) and d14 (H5 hold, cash 3, joint). ledger37.R constructs a two-design controlled cash-bundle modification, verifies exact eligibility and deltas for wait/basic/bridge across all public histories, preserves all other experiment constants, globally prices and evaluates feasible policies on the entire persistent support. retention37.R replays d02:o01 and d02:o02 with the supplementary final-work-stay indicator (not optimized). Exact new receipts in m37-results, M37-RESULTS-SHA256SUMS. scope37.R independently verifies report arithmetic and applies exact finite illustrative formulas.

Reference correction: V. Goyal and J. Grand-Clément (2023), "Robust Markov Decision Processes: Beyond Rectangularity," Mathematics of Operations Research 48(1), 203–226, doi:10.1287/moor.2022.1259. Cross-checked publication metadata in RePEc (https://econpapers.repec.org/article/inmormoor/v_3a48_3ay_3a2023_3ai_3a1_3ap_3a203-226.htm) and DBLP (https://dblp.dagstuhl.de/db/journals/mor/mor48.html). No external empirical inputs were added.

No file in the actual Git repository was modified or committed by the M37 work.

## II-M38 additions (M37 re-reviews)

Entry repository HEAD observed: 273824159db8105034ec8b1c32e9ad41d105299a (main, clean; operator committed M37). The base is the exact M37 prepared payload with the same manifest as the target repository's M37. The current review files were read directly from the user-selected Library items; both textual critiques are preserved with temporary signed URLs excised, patch and R listing and the PDF extraction are saved as retrieved text rather than claims of byte-identical original attachments. The reported fourth endorsement (Neon) is operator-provided, not an independently read report.

The Astra editorial patch was applied to an isolated local copy. Additional M38 work: ledger38.R computes shared-history two-world upper bounds using three named admitted trajectory inputs from the unchanged engine, checks retained feasible full-support witness action histories and compares to stop; no new global search, numeric interval outward allowance 1e-10 per bound. fresh38.R uses the same M27 engine to evaluate a new indicator for the two stored opening witnesses, with exact path/state and per-world identities checked. Results in m38-results and M38-RESULTS-SHA256SUMS; independent reproduction of the two targeted numerical claims but not of every optional reviewer result. Source labels and correspondence checks strengthened. No new empirical material was admitted and no target Git repository changes made.
