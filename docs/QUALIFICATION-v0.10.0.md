# M10 executable qualification receipt

Date: 2026-12-27. Disposition: **M10_FINITE_FEEDBACK_EXPERIMENT_EXECUTABLY_QUALIFIED; EMPIRICAL_IDENTIFICATION_OPEN**.

## Identity and scope

- Predecessor v0.9.0 exact staged tree `22014d784cd2d8b426be9982bfb19623d660cefc` constructed from the M8 owner repository commit and the delivered M9 patch. Every patched M9 file was byte-compared against the owner's working M9 files. The owner repository was not edited, committed or pushed.
- Actual M5 output files copied from the owner's repo and admitted by unchanged M9/M6 logic. Byte size and MD5 receipts retained; the checks establish correspondence, not truth of empirical claims.
- R 4.5.3 (2026-03-11); Ruby 2.6.10, macOS arm64. Base R and Ruby standard library only. Existing Nix shell suffices. GitLab CI extended; remote CI and inherited container image availability not executed/qualified.
- M0–M9 model/data/test files preserved; only integration/documentation and new model, protocol, data/register and test files added.

## Executed gates

| Qualification gate | Measured result |
|---|---|
| Full M0–M10 regression suite (`make check-complete`) | PASS 47,431 assertions (47,396 incumbent, 35 M10) |
| Actual M5/config admission and restoration | PASS 9 checks including 7 independent corruptions rejected at designated admission gates |
| M10 designated semantic mutations | PASS 22/22 killed at intended semantic assertion |
| Complete C locale run | PASS 25,260 setting-worlds, 101,040 trajectory sides |
| Complete en_US.UTF-8 locale run | PASS same complete design |
| Finite sensitivity results | 2,070 rows |
| Full independent R array/summary/source verification | PASS 11,865 checks **per locale** |
| Independent scalar Ruby state, event, and Jacobian replay | PASS 259,928 checks **per locale** across 48 selected trajectory sides and 4,640 waves |
| Cross-locale comparison | PASS 22 artifact comparisons, identical decoded RDS and byte-identical other outputs |

All scenarios execute production mass, conservation, capacity, state and financial checks at every wave. Full banks: 11,520 core, 12,720 sweep, 960 stress, 60 pulse setting-worlds; four trajectories each; standard horizon 80 and extended stress/pulse 120. There are 8,246,400 wave-side events (4 × [24,240 × 80 + 1,020 × 120]); event count refers to wave transitions, not observations. Final output about 38 MiB per locale; excluded from Git and patch.

The independent R verifier sources no production model. It checks actual M5 receipts and independently reconstructs input world identities and financial exposure from raw M5 records. It rebuilds all M10 parameters from M9 frozen default registers plus M10 factor, policy and stress profiles; exact scenario coverage and array initial/terminal domains; all full and late financial/physical arrays; zero-support and forced-truth boundaries; all paired effects, active/stationary eligibility, 3,388 hull rows including signs and exact witness IDs; all nine metric sensitivity indices using grouped conditional means and inherited constant threshold; all 1,020 stress/pulse comparisons, 165 regret rows and exact selected trace ID set; state continuity, averages and drift correspondence.

The independent Ruby verifier uses a different scalar cohort construction and generic active-set water filling rather than production M9's two-category capped allocation. It replays every wave on selected cases from admitted input and frozen settings, without using recorded state for decisions. It independently computes state transitions, all event fields and financial outcomes, terminal transition residuals and numerical Jacobian spectral radii using Ruby Matrix eigensystem rather than R eigen. Forty-four active trajectory sides have local diagnostics; inactive side excluded from Jacobian because its zero-capacity discontinuity is not economically meaningful. This is bounded replay, not an independent rerun of every scenario's dynamics. Full-bank invariants and independent summary reconstruction complement the trace witnesses.

## Red-to-green findings

The first pilot used numerical stationarity alone as part of endpoint qualification and would have counted frozen zero-capacity propensity differences. A separate frozen-adoption stress also imposed different initial conditions forever. Both are now explicitly ineligible as evidence for endogenous multiplicity. These changes narrowed the classification, not the dynamic mechanism or design. Pilot artifacts are not qualified; the exact final model was fully rerun in both locales. The final distinct count is 82, deliberately excluding inactive/frozen controls. Design and parameters were not tuned to obtain this result; see amendment.

The independent sensitivity verifier initially computed tiny nonzero variances from roundoff in nearly constant propensity-gap outcomes. The inherited M6/M9 model defines such metrics as constant at range ≤1e−12 × max(1,max abs). Explicitly documented and replicated this criterion in the independent variance calculation without changing production calculations or loosening index tolerances. Both complete verification runs passed. Mutation challenge covers high-experience false signals, truth suppression, outside participation, fixed potential denominator, privileged signals in candidate feedback, pressure and deterrence, participation and employer learning, adaptive audit and testing, resource cost, reopening, contingent payment, transfers, no vacancy, temporary-policy restoration, drift, inactive/frozen/nonstationary equilibrium guards and signed loss direction.

## Limitations and reporting

- No actual population prevalence, true platform class distribution, causal labor effects, realized profit, welfare, empirical equilibrium or legal inference identified. Model is deterministic finite expected-cohort structural experiment with fixed potential enrollment; no wage or aggregate labor-market clearing.
- M10 public novice opportunity proxy and public audit flag observability, peer-response coefficients, behavioral rates and screening/economic cost profiles are transparent synthetic assumptions. Strong peer reinforcement is not public evidence about actual norms. Scenario frequencies not probabilities.
- Near-stationary criteria and finite difference spectral radii support numerical local diagnostics, not exact fixed-point proof or global stability/basin estimates. Particular pulse test not evidence about every shock or persistent hysteresis.
- Dynamic actual/truth contrast allows realized cohorts and policies to evolve separately; distinct from M9 fixed-cohort contrast. Contrary sign results and potential employer response benefits are reported. Do not equate modeled cost excess with employer surplus loss.
- Protocol owner review, external preregistration, empirical validation and independent scientific review remain outstanding. No remote GitLab execution on owner's repo.
