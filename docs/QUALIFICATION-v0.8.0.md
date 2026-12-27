# M8 executable qualification — v0.8.0 (2026-12-27)

**Disposition: M8_FINITE_ADVERSARIAL_MODEL_SOURCE_AND_EXECUTION_QUALIFIED; EMPIRICAL_AND_CONTINUOUS_CERTIFICATION_NOT_IDENTIFIED.**

Scope: exact M7 predecessor, actual M5/M6/M7 inputs, M8 finite exploratory experiment, not public-release approval, not independent peer review, not actual population inference.

## Input custody

- Baseline HEAD 483d9408da7600ebc4813eec96e467858cbd8ecf; tree 7fe610ae73bfc81c692c958dfde67fae84d030ee. Original working repository read-only in this session, clean; staged copy used.
- M5, M6 and M7 result directories checked byte-for-byte against the predecessor's qualified artifacts; production code M0–M7, their frozen evidence and assumptions unchanged. M8 records actual upstream byte receipts; no claim of origin authentication.
- R 4.5.3 (2026-03-11); Ruby 2.6.10 arm64 macOS. No package install needed for local qualification. Nix shell adds Ruby to the existing R/Git/Make development environment. CI configuration adds M8 commands and Ruby dependency if absent; remote GitLab runner and image availability not executed or verified here.

## Executed gates (actual results, not intended checks)

| Gate | Actual result |
|---|---|
| make check-complete | PASS: M0/M1 59, M2 84, M3 48, M4 69, M4 evidence 33, M5 73, M6 24,318, M7 2,093, M8 6,603 (33,380 assertions) |
| M8 tests separately in en_US.UTF-8 | PASS: 6,603 |
| Semantic mutants | PASS: 14/14 killed at designated semantic witnesses |
| Actual M7 input admission and restoration | PASS: 8 checks, including six corruptions individually rejected and restored |
| Full finite run in C | PASS |
| Full finite run in en_US.UTF-8 | PASS |
| All 99 M7 center reference summaries and M6 paired-cell correspondence | PASS in both full executions |
| Independent full-output verifier | PASS: 99,442 checks in each locale |
| Independent Ruby scalar replay | PASS: 198,069 checks on 155 actual trajectories in each locale |
| Locale artifact compare | PASS: 27 files, exact numeric RDS arrays, exact keyed tables, all remaining byte-identical |

Full runs each produced 6,296,400 reference trajectories; 5,037,120 systematic records (p16 subset reused exactly); 56,448 selected starts, 1,814,256 projected proposals, 64,618 accepted strictly adverse moves; 60,018 unique bank rows, 960,288 matched policy evaluations, 155 trace cases; 960 sensitivity rows. Every metric run uses the unchanged M7 cash, capacity, physical-flow and settlement invariants, plus M8 metric domain and feasibility checks. Model outputs are not committed; commands reproduce 27 files. All full runs used the actual local upstream artifacts rather than test fixtures. No empirical model inference is promoted by these tests.

### Adversarial semantic tests

Killed: incorrect Halton radical inverse, lost exact midpoint, removed ordered collection, removed shared cost, invalid coordinate admission, missing conditional-share guard, reversed regret, Pareto tie mistaken for dominance, initially absent classes counted as displaced, reversed paired paid contrast, favorable-direction local search, boundary contamination of preservation robustness, reversed total-order sensitivity, injected artificial zero-class seed. Tests require planned semantic failures, not simply crashes. Actual input corruptions: removed required M7 file, mismatched M5 receipt, altered policy, altered frozen constants, missing cell row, altered stored reference-center outcome. Restored source correspondence checked.

### Independent recomputation scope

The base-R verifier sources no production model. It separately checks actual input bytes, array identity and physical constraints, reference reuse, independent M6 box dominance, each anchor's raw finite minimum, all retained start/winner objective values and common bank inclusion, deterministic challenge identity, matched policy summary minima/regrets and attaining witnesses, minimax ties and Pareto membership, falsification counts and strongest recorded witness, sensitivity through group sums rather than production tensor permutation, and witness metric lookup. Ruby independently rebuilds M5 exposure from raw data, feasible joint parameters from M6 configuration and exact latent coordinates, then executes scalar financial/physical events (allocation by active-set water filling) through complete drain for all 155 prescribed/counterexample/regret/fixed challenge cases. All event fields and selected output metrics checked. No branch decision was replaced using recorded production state; the independent replay uses arithmetic in the documented event order. Neither verifier independently re-simulates every one of the millions of trajectories; full-grid M7/M8 production invariants plus independent finite summary checks and selected independent dynamic replay are the bounded qualification.

### Red-to-green findings

The first center replay rejected regime 25: mathematically equivalent floating-point expressions lo+(hi-lo)*0.5 and (lo+hi)/2 differed by 5.55e-17 in a loss term, causing a downstream M7 center served summary difference about 6.5e-8 relative. M8 now preserves exact prior endpoint/midpoint expression, rather than loosening tolerance. The pilot confirmed exact joint replay across regimes 21–35, followed by both full runs passing all 99. A separate independent scalar replay initially diverged on a zero operating-cash branch when it combined cash inflow/outflow arithmetic in a different order; using documented left-associative event operations recovered full exact-branch agreement with no tolerance expansion or use of production trace to choose branches. Semantic mutation explicitly exercises midpoint conservation.

Two CSV tables (local search ordering and combined policy grouping) have locale-dependent presentation order only. Four compressed RDS files differ at the serialization level but decode into identical arrays. Both complete independently reconstructed output verifications pass; two keyed tables compare exactly under canonical keys and all 21 other outputs byte-identical. Do not equate serialization equivalence with byte-for-byte artifact identity.

## Limitations and publication conditions

- No continuous global optimum, confidence intervals, empirical success probabilities, actual practice prevalence, platform-wide rule, welfare or causal policy effect identified. Finite false witnesses reject conditional universal claims about the mathematical model only.
- M8 uses existing institutional controls and structural contexts; it does not yet implement independent truthful newcomer entry, verified claims, reporting, sanctions, escrow or contract reform. Absorbing zero W is imposed by inherited transition rule, not discovered in observed data.
- Initial W=0, W=.01 and remaining G/B split are hypothetical. Stakeholder assertion is not evidence that every provider or mentee fabricates. No provider-level labelling or actual wrongdoing is established.
- The amendment was drafted during exploratory iteration and before substantive M8 outputs, not externally preregistered. The research owner should freeze the protocol, document any future amendments, obtain independent review and avoid presenting finite sensitivity/design frequencies as population probabilities.
- Remote GitLab/Nix shell execution on the user's actual project was not performed. The patch can be applied to the clean exact predecessor and then reviewed/qualified with README commands. Prior model sources and data preserved. The patch does not contain generated output or private source transcripts.
