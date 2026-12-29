# The Market for Kittens IV — IV-M02 research note

**Dynamic representation, verified discovery, reputation and career recovery** · 2026-12-28  
Status: constructed finite-model research; no empirical calibration and no recommendation for deception or discipline.

## Main advance

IV-M01 posed a one-application factorial comparison. IV-M02 allows repeat searches, ordinary separation and re-entry, genuine skill acquisition, evidence building, bridge work, an absorbing outside alternative, distress and one-use recovery. It also distinguishes what a worker claimed at a particular hire date, current actual skill, unverified screening flags, verified discrepancy events, private versus shared records, and future access.

The most important distinction is between **getting a job, keeping a job, and recovering after loss of a job**. Neither an inaccurate claim nor a verified adverse event permanently labels the person; the active match and dated observed event history are separate. Employer information affects subsequent opportunities only through a specifically declared observable record; current employee actions do not directly update a market-wide hidden blacklist.

## Bounded numerical findings

Three intentionally constructed worlds inherit IV-M01 work parameters and add explicit high-skill/evidence application kernels, a pre-hire verified-discrepancy event and a known .85 noncareer-duration factor. Three institutions, six fixed rules and horizons 3, 6, 9 generate 162 exact expected-outcome rows, 135 paired strategy contrasts and 108 paired institution contrasts. Do not equate these worlds with empirical scenarios or frequencies. All changes below compare outcomes within a world before computing differences.

### W1. More entry can mean less durable career success

Constructed C, private verification (no shared record), H=9:

| Endpoint | Truthful/compliant rule | Combined one-off deviation |
|---|---:|---:|
| Ever entered career J | 59.11% | 67.29% |
| In career at deadline E | 38.94% | 33.51% |
| High actual skill at deadline | 30.39% | 24.36% |
| Discounted worker payoff U | 1.02285 | .91638 |
| Modeled combined worker/firm payoff | 2.24573 | 1.27617 |

Higher entry (+8.18 percentage points) can coexist with lower deadline career status (-5.42 pp), lower high skill (-6.03 pp) and lower worker utility (-.10647). Re-entry is explicitly allowed, so this is not an artifact of forbidding subsequent search in IV-M01. The comparison is of particular fixed behavior rules in a synthetic world; not a universal conclusion about fabricating résumés.

### W2. A private gain can still harm the modeled counterparties

Constructed A, private_free, H=9: the one-off hidden-action rule relative to truthful/compliant improves worker payoff by +.04859 but reduces modeled joint payoff by -.44686. In the same world the inaccurate-once and combined-once rules have positive private and positive combined payoff contrasts; do not generalize the divergence across strategies. In constructed B the changed rules have negative private contrasts. Repeating hidden effort every period (M01) and a one-off shortfall with later compliant effort (M02) are different policies, so cross-milestone changes do not identify a causal effect of re-entry alone.

### W3. Discovery and subsequent access are distinct

Constructed C, combined-once rule, H=9:

| Institution | Ever verified discovery | Ever hire after a prior verified event | Deadline career | Worker payoff |
|---|---:|---:|---:|---:|
| Private / unrestricted re-entry | 29.37% | 14.02% | 33.51% | .91638 |
| Shared record / unrestricted application | 29.37% | 9.61% | 30.45% | .86604 |
| Shared record / temporary cooldown | 29.37% | 8.61% | 29.94% | .86244 |

The unconditioned mass of any later hire after a prior verified event is not the fraction of detected people who regain a job; the latter would use a common precisely stated denominator and followup. A first hire after pre-hire verified rejection also counts. The model separately measures multiple hires and does not infer a future employer's actual beliefs. This is a fixed-policy difference in modeled access; no inferred real-world record-sharing system or policy endorsement.

### W4. Genuine recovery costs time

In the same C/private/H9 world, compare two rules that immediately cease deviations after observed discovery. The combined_correct comparator resumes basic truthful search; combined_repair additionally invests in genuine skill and evidence. The latter has 31.75% high skill rather than 24.88%, but utility .82635 rather than .91633, and deadline career 30.82% rather than 33.92%. This is a matched fixed-rule capacity-building contrast, not an isolated causal effect of training alone, an empirical estimate or a globally optimal recovery policy.

### W5. A stricter access constraint is not equivalent to a monotonic utility penalty

In C/H3/combined_once, the temporary cooldown gives lower deadline employment (27.23% versus 28.73%) but slightly higher worker payoff (.48747 versus .48321) than shared-record-only. The legal action menu changes, so the fixed decision rule takes bridge work when application is unavailable; liquidity and outside rewards matter. No general monotonicity result or recommendation for restrictions follows. We have not modeled false-positive discipline, appeal, administrative cost, real legal constraints, worker displacement, other firms or welfare of rivals. In the present construction truthful workers cannot encounter verified discipline; null effect on them is an assumption and regression check, not an empirical finding.

All reported examples have exact sign checks and full result rows. The reported joint payoff omits outside-employer surplus, other candidates and victims; it is not aggregate social welfare.

## Qualification and interpretation

- Two frozen fixed historical worlds replayed with each of five saved II-M27 deterministic column witnesses: 10 conditional cases, 588 complete intermediate/terminal histories. Every archived path/state, mass, accumulated flow and nine metrics checked with 1e-12 tolerance for printed predecessor floats. Columns can belong to a feasible mixture while individually exceeding the distress cap. No global M38 optimization or unsupported equilibrium claim.
- Exact IV-M01 correspondence, 39 policy/world/horizon cases, 15 metrics. New mechanisms disabled first.
- Exact rational dynamic evaluation, independent event and record-date identities, 54 path/aggregate comparisons, 15 semantic mutants, byte-identical result regeneration.
- Fixed policy interface receives observable state, time, legal action names only. Full hidden-world parameters remain in transition kernel. No policy optimizer was introduced.

## Next milestone: IV-M03

Add simultaneous authorized employment and delegated work **without treating either as inherently deceptive**. The first new primitive is an explicit capacity/permission/commitment ledger:

1. Finite shared time/resource capacity, genuine outside/bridge and career jobs, contractual obligation and permission as distinct coordinates.
2. Authorized simultaneous jobs as equal-footing comparison to materially undisclosed conflicting commitments (not all multiple employment).
3. Actual work by worker and authorized/unauthorized provider, output and worker/provider compensation, personal learning, duties and real costs counted once.
4. Null-second-job/null-delegation reduction to qualified IV-M02 state/action paths. Validate conservation, permissions, outcome partition and observations before comparative experiments.

Do not add sabotage, adaptive employer best response, latent prevalence or broad optimization until the separate M03 mechanism and reduction gates are established. The research remains conditional unless credible empirical identification is secured.
