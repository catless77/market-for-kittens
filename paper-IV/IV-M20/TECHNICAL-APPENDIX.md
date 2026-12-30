# Paper IV — Technical appendix and exact specification index

This appendix accompanies version 0.20.0-candidate. The essential mathematical model is in §§3–5, 8–9 and Appendix A of the manuscript. This electronic appendix points to the complete numerical parameter files and exact executable definitions retained in the frozen sources. It neither proposes a new behavioral strategy nor supplies empirical parameters. The excerpts in `inputs/specification` are **not independent runnable packages**; reproduce the former model using the complete original milestone archives.

## A. Two distinct models

1. **Fixed career policy**. Single application (M01), repeated search and re-entry (M02), then physical/contractual multi-work and delegation (M03), then fixed two-worker interaction comparisons (M04). The M01 truthful anchor is the named nominal Paper II-M38 w001 low/basic kernel and its five branches. It is selected for regression correspondence, not asserted optimal. M02 replays ten archived II-M27 policy/world cases; the fixed one-off departures are specified by the policy dispatch and state counters in the code.
2. **Announced contract and conditional pure-response game**. M05 resets to truthful entry and single primary employment, with fixed interaction rules. No hidden-action or fabrication rule is added to the four-rule contract choice. The firm fixes terms before the constructed scenario and delivered payout parameters; worker-rule responses are assessed separately in each conditional game. The model requires nonempty weak pure responses; all tied profiles counted, all must pass the declared screen. It is not a Bayesian, mixed-strategy, or history-adaptive equilibrium.

All within-world expectations use discount .85. Cash tokens constrain allowed actions and are not the same units as normalized payoffs. Career flows are accrued before separation. Internal wages and bonuses cancel once only within the equal-weight included-party ledger; outside employers, uninvolved candidates, distributional welfare and unmodeled external harms are not included. Individual minima need not come from the same scenario. The evidence reports expected-person false findings, not an actual legal classification.

## B. Complete retained parameter and rule catalog

Paths below are relative to `inputs/specification`. Every copied file is checked byte-for-byte against the M19-pinned original manifest. All numerical values remain hypothetical, explicit and fixed within a world.

| Subject | Immutable specification and rule source |
|---|---|
| Initial-state, single-application transitions, outcomes, terminal proxy, fixed policy and anchor | IV-M01/MODEL.md; IV-M01/model.py; IV-M01/inputs/worlds.json; IV-M01/inputs/II-M38-worked-example.csv; IV-M01/RESEARCH-PROTOCOL.md |
| Re-entry, resources, state, observation, truthful/one-off rules, transition dispatch | IV-M02/MODEL.md; IV-M02/model.py; IV-M02/inputs/constructed-extension.json |
| Capacity and separate permission, disclosure, delegation coordinates; physical/actor ledgers | IV-M03/model.py; IV-M03/inputs/bundles.json; IV-M03/inputs/bundle-worlds.json |
| Oriented two-worker rule library, productive and harmful externalities, relative reward | IV-M04/model.py; IV-M04/experiment.py; IV-M04/inputs/interaction-worlds.json |
| Conditional weak best responses, raw and upheld signals, wrongful findings, public record, review and responsive controller | IV-M05/model.py; IV-M05/decision.py; IV-M05/experiment.py; IV-M05/inputs/institutions.json |
| Continuous pool and team coefficients, uncertainty, monitoring alternatives, finite licence tiers | IV-M06/inputs/design.json; IV-M07/inputs/catalogue.json and design.json; IV-M08/inputs/design.json |
| Continuous payout-quality guarantee and fee geometries | IV-M09–IV-M13/inputs/design.json |
| Clipped delivery-error intervals, exact/approximate tier costs, off switch and signed transfer | IV-M14–IV-M16/inputs/design.json |
| Final programme gate, verification cost, worker-floor regimes and reference comparison | IV-M17/inputs/design.json |

The original executable transitions detail all branch probabilities and legal state transitions; immutable early code is provided to resolve conditional cases not repeated in the prose. The appendix tables in the PDF list core world and monitoring parameters, and the JSON files include all remaining declared values. The inherited exact raw-ledger geometry already present in the M19 archive is reused for M20 stress (see M19/geometry19.py and recursively pinned audit17.py, audit14.py, audit13.py). The archived M19 certificates check mandatory corners, occurrence and adverse ties with rational arithmetic and closed covers; M20 does not substitute nominal floating sampling.

## C. Reference selection and sensitivity

In each of the 90 physical-price cases, the original M16 evaluator reprices each of the five frozen tier-specific firm and joint benchmark witnesses under the off-switch and exact-tier charges. For each objective the largest feasible lower value is the selected witness (deterministic tier order on ties); the largest certified tier upper value is the bound. The incumbent worker margins come from that selected firm witness. Thus the legacy anchors are conservative bounds and feasible witnesses, not a purported unique or attained optimizer.

M20 uses the fixed M19.1 planner ceilings, M19 all-tier physical covers and original M17 tie-inclusive choice exclusions. The 594 saved strong contracts plus six eligible inferior contracts constitute a bank. The numerical source selector is its type and one-based source CSV data-row number (header excluded). Preserved worker floors and cost-independent response are prerequisites for any repricing.

- $F_0,J_0$ include original monitoring, attribution and reliability expense, not verification. At price $v$, net margins are $F_0-v,J_0-v$.
- Use $F_U+\varepsilon$ for a strong guarantee; $F_L+\varepsilon$ alone only beats a particular feasible legacy witness.
- For each $\alpha,\varepsilon$ and context/floor, the maximum bank endpoint lower-bounds the theoretical continuous threshold. Negative endpoints mean no bank witness at nonnegative prices. The planner ceiling bounds the same threshold from above; inherited closed infeasibility and tie-inclusive exclusion propagate with monotone pre-verification floors.
- The upper endpoint can be strictly excluded (cover or legacy-exclusion endpoint) or a closed upper bound (planner). The equality case requires explicit attainment. Unresolved intervals are retained.
- For gate/margin decisions, `CERTIFIED_ADOPT` means the statement at the specified separation is guaranteed, `WELFARE_EXCLUDED` means impossible even under the welfare relaxation, `EMPLOYER_EXCLUDED` means no program can tie an available legacy option (possibly also no eligible option). The additional eligible-offer field distinguishes actual inferior alternatives. `OPEN` does not mean impossible or unprofitable. A separate strong-certificate exclusion flag can hold even when actual adoption at smaller positive margin is open.
- Radii $0,10^{-5},10^{-4},.001,.0025,.005$ retest **all** 165 original exact-delivery contracts, not only surviving cases. Secondary floors are the prior absolute floors, not the original optimized objective. Smaller radii are not a new optimum. The observed drop does not prove a mathematical discontinuity at zero; all 60 original positive firm-floor rows had strict slack at zero. No additional adverse tied pure profiles appeared in this particular fixed bank.

## D. Replay, custody and traceability

M20 qualification requires the exact installed IV-M19 source (manifest pin 5e51ca5e99a35be52abb1af77dea838eb3819c54a3e735899af791efa1b9d6f8). M19.1 confirmed release is embedded and pinned as an unchanged snapshot. The companion source archive is **additive**, not a copy of the complete predecessor history or private review texts. Supply the previous sealed M19 archive separately to a reviewer who does not have it. The source check matches the exact file rosters and SHA-256 contents before replay. Do not remove private content from an original archive while retaining the same manifest identity; public redaction/deposit requires a separate authorized version and clear provenance.

- `make qualify`: exact M20 replay, direct audit, six evidence mutants, LaTeX replay, predecessor and M20 custody.
- `make predecessor`: optional full previous qualification; not rerun as part of this bounded revision.
- `results/cost-bounds.csv`: 5,400 context/gate/separation rows; exact rational endpoints, comparators and source locator.
- `results/gate-margin-decisions.csv`: 37,800 decisions incl. open cases; `gate-margin-summary.csv` aggregates the 30 gate/separation pairs.
- `results/same-witness-margin.csv`: six separations for the fixed 594 original witnesses (not repriced).
- `results/delivery-survival.csv`: 990 exact contract/radius rows; `delivery-summary.csv` aggregates them.
- `generated/claim-addendum20.csv`: exact values, selectors, display and source for the new manuscript metrics; the earlier registers are unchanged.

The independent direct-inequality audit in this package is a separately implemented internal check, not an independent human referee. The original source and base trajectories were not regenerated or reoptimized at M20. Public archive deposition, external review, alternative social objectives, empirical calibration, and full equilibrium extensions are separate tasks.
