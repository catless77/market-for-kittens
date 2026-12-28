# The Market for Kittens IV — IV-M03 research note

**Multiple commitments, delegated work and the economics of contractual departure** · 2026-12-28

Status: constructed finite-model research, not an empirical estimate or policy recommendation. No legal inference or guidance on how to conceal conduct.

## 1. Main contribution

IV-M02 investigates career search, inaccurate representation at hire, hidden action during employment, verified discovery, dated records and recovery. IV-M03 separates three questions that are often conflated in discussions of multiple employment:

1. Can actual work fit within available time and provider resources?
2. Are promised outputs and personal-performance requirements fulfilled?
3. Is the arrangement compatible with the specified permission and disclosure obligations?

Neither multiple employment nor delegation is inherently a contractual departure. A second commitment that does not require disclosure is compliant without disclosure. Permission does not make an infeasible workload physically feasible. An unauthorized delegation can deliver exactly the same primary output as an authorized one, but the specified permission obligation differs. These are abstract contract parameters, **not claims about the applicable law or an individual's actual contract**.

## 2. Experiment and mechanism

There are eleven fixed bundle rules: single work; compatible authorized, no disclosure required, and disclosure required but unmet; conflicting commitments disclosed and concealed; authorized arrangements with a secondary delivery shortfall; authorized and unauthorized delegation alone; authorized and unauthorized combined delegation/multiple work. All retain IV-M02 truthful career search and report the same initial conditions within a world. A bundle rule uses its named action in employed work slots only when feasible and affordable and before any verified event; afterwards it reverts to the inherited compliant single-job rule. No optimizer or latent-world oracle is introduced.

Three intentionally constructed worlds, two information institutions (private verification and shared three-period record with reduced future hiring access), horizons 3, 6, 9. There are 198 conditional rows, each with 72 outcomes; 180 comparisons against single employment and 108 matched bundle comparisons, with 33 direct slot audits. The rows are not sampled frequencies or evidence of prevalence. Differences across constructed worlds do not identify isolated treatment effects because parameters vary together.

### Capacity and payments

Normalize worker capacity to 4, primary workload to 3, and an independent provider capacity to 2. Denote own primary time by a, own secondary time by b, provider primary time by z, primary promised delivery by P, secondary promised delivery by S, and personal minimum by M.

- a + b <= 4; z <= 2; a + z <= P; b <= S.
- Primary shortfall = P - a - z; secondary shortfall = S - b; personal shortfall = max(0, M - a).
- Permission, disclosure and delegation departures use separate requirements and realized facts. A required permission not granted, a required disclosure not made, or a provider performing without authorization are different defects. Conflict of total required time is also tracked, separately from actual shortfall.
- Primary output is the sum of own productive contribution and provider output. Secondary output reflects supplied secondary effort. Own primary contribution alone drives the worker's primary learning; the provider's competence is not credited to the worker. Ordinary primary retention depends on delivered primary quantity and total load.
- The model pays wages against commitments for the current period, even when output falls short, before any discovery consequences. Secondary commitments are renewed one-period engagements, not separately searched or dynamically retained jobs. The provider has an exogenous capacity, fee and resource cost. The worker must fund provider service out of existing cash tokens, rather than same-slot wages. Cash tokens are a separate normalized liquidity index; they are not an exchange-rate conversion of utility flows.
- Each period tracks worker utility, primary firm payoff, secondary firm payoff and provider net payoff. Compensation transfers cancel in their sum; output and effort, monitoring, provider resource costs, and modeled consequences remain. If the provider is unused there is no provider cost. Joint4 includes inherited terminal worker utility and inherited career/outside payoffs but not the payoff of outside employers, rival workers, displaced applicants or other people. It is not complete social welfare.

For a primary work slot let d0 be legacy IV-M02 verification risk, dP the new verified primary departure risk conditional on no old event, and dS the verified secondary departure risk conditional on no prior event. The disjoint masses are d0, (1-d0)dP, (1-d0)(1-dP)dS, and (1-d0)(1-dP)(1-dS). This ordering is a declared modeling choice; simultaneous discoveries and stacked sanctions are not modeled. A verified primary departure causes primary separation; a secondary-only verified departure leaves primary retention and potential learning subject to the ordinary primary work kernel. Subsequent public record impact occurs only when the institution explicitly shares verification. A binary primary departure hazard is identical for any primary contractual failure within a world; we do not separately model concealment severity or monitoring of different obligations. Generic flags remain distinct from verified discovery.

## 3. Bounded findings

All numbers below are conditional model expectations, computed exactly as rational numbers before output rounding. Payoff quantities are normalized and discounted; probabilities are evaluated over all starting search histories, not just workers who obtained or retained a job.

### W1. Compatible polyworking can create value — or destroy it through load and weak secondary productivity

H=9, private verification, matched single and compatible authorized employment:

| World | Worker U, single | Worker U, compatible | Four-party payoff, single | Four-party payoff, compatible | Deadline primary career, single → compatible |
|---|---:|---:|---:|---:|---:|
| A | 1.2093 | 1.5534 | 2.1362 | 2.6395 | 38.93% → 36.88% |
| B | 1.2093 | 1.0646 | 2.1362 | 1.5855 | 38.93% → 23.79% |
| C | 1.0228 | 1.1428 | 2.2457 | 1.8669 | 38.93% → 30.51% |

In A both worker and modeled parties gain in aggregate. In C the worker gains while the modeled four-party sum falls, although the arrangement satisfies all specified obligations. A lower primary career probability need not mean lower worker utility once secondary income matters. These results depend on the constructed differences in actual secondary productivity, fatigue, retention and other primitives. They do not measure actual polyworkers.

### W2. Is the gain from the activity, or from the deception?

Across all 18 world/horizon/institution contexts, the compatible no-disclosure-duty arrangement and the compatible authorized/disclosed arrangement have exactly identical outcomes, including all 72 metrics. An otherwise physically identical arrangement with a disclosure duty unmet has strictly lower worker utility and four-party payoff than its authorized comparator in all 18 cases. The unauthorized delegation-only and unauthorized combined arrangements also have strictly lower worker utility and four-party payoff than their respective authorized counterparts in all 18 cases.

But an unauthorized arrangement may still be better for the individual than single employment. A/H9/private: combined authorization yields U=1.8320, unauthorized combined activity U=1.7305, and single U=1.2093. Thus there is a private gain from the bundle in this world, **not a gain from its unauthorized status**. This controlled label contrast isolates the consequences of obligations in the specified kernel; permission is exogenous, costs of obtaining permission are zero, and authorized access is assumed available for the comparator. It cannot be generalized to situations where authorization is impossible, changes compensation, or requires different work.

### W3. Promising more work than can be supplied can generate a private gain and impose losses elsewhere

A/H9/private:

| Rule | Worker U | Primary firm | Secondary firm | Provider | Four-party payoff | Primary career deadline |
|---|---:|---:|---:|---:|---:|---:|
| Single | 1.2093 | .9269 | 0 | 0 | 2.1362 | 38.93% |
| Conflicting, concealed | 1.6458 | -.1676 | -.0880 | 0 | 1.3902 | 18.19% |
| Secondary shortfall | 2.5433 | .8641 | -.8254 | 0 | 2.5820 | 37.53% |

Conflicting concealed commitments increase worker U but decrease joint4 relative to single employment in 12 of 18 contexts. The disclosed conflicting bundle has identical payoff and career outcomes: actual shortfalls already activate the same binary primary verification risk, so concealment adds defect-count differences but no independent economic penalty under this assumption. For secondary-only shortfall the worker gains relative to single in all 18 contexts; joint4 falls in 12. The second firm's modeled losses matter even in A where the four-party aggregate rises. Payoff against promised rather than realized secondary work, and incomplete enforcement, are the mechanism. An employer might reject such a contract ex ante or change its wage terms; this module does not allow strategic employer response, so the comparisons are conditional rather than equilibrium predictions.

### W4. Delivered output and personal human capital can diverge

In A/H9/private, authorized delegation combined with authorized secondary work produces total output 4.6042 and worker U=1.8320, versus 3.2908 and U=1.5534 for compatible authorized multiple employment without a provider. Yet the probability of high actual primary skill at the deadline is 16.31% versus 28.94%. Delegated delivery is output, not own learning. These bundles differ in time allocation and provider cost, not only delegation permission. This comparison does not imply that actual delegators cannot learn via supervision or collaboration; those pathways are absent.

## 4. Qualification and limitations

- Frozen IV-M02 passed its original source qualification, including inherited II/IV-M01 correspondence, original 15 mutants and exact result regeneration.
- With the extension disabled, 10 archived II-M27 policy-world cases (588 intermediate and terminal histories) replay exactly against the frozen M02 transitions for path support, core state, mass and inherited four-flow ledger. All 27 inherited IV-M02 metrics match exactly on all 162 dynamic rows, including the archived formatted CSVs. The installed predecessor's full qualification independently covers archive-to-II and M01 source correspondence. No Paper II/III files were modified.
- Exact independent unit witnesses for capacity, explicit obligations, affordability, wage transfers, resource consumption, output, learning, competing verification events, primary and secondary responsibility, dated shared records, and post-verification correction; explicit unmerged paths versus aggregate expectations.
- 20 compiled semantic mutants rejected; reported paired claims and divergence counts checked on exact fractions; five result CSVs reproducible in a fresh directory. No empirical calibration and no current-market data.
- No second-job search, employer participation constraint, wage bargaining, endogenous detection, verification mistakes, appeal, legal liability, provider learning dynamics, provider displacement, sabotage, market-wide welfare, equilibrium or optimal worker policy. Individual rules do not adapt bundles to hidden world identity. Separate cash tokens do not claim a monetary balance-sheet model.
- The current model makes truthful/compliant discovery impossible, apart from legacy inaccurate/hidden mechanisms. That is a constructed property, not evidence that real monitoring has no false positives. Different thresholds, permissions and sanctions may reverse these findings.

## 5. Related theoretical foundations

These works motivate primitives, not parameter values or proof of the numerical results.

- Becker, G. S. (1965), *A Theory of the Allocation of Time*, Economic Journal, DOI 10.2307/2228949.
- Paxson, C. H. & Sicherman, N. (1996), *The Dynamics of Dual Job Holding and Job Mobility*, Journal of Labor Economics, DOI 10.1086/209815.
- Holmström, B. & Milgrom, P. (1991), *Multitask Principal-Agent Analyses: Incentive Contracts, Asset Ownership, and Job Design*, Journal of Law, Economics, & Organization, DOI 10.1093/jleo/7.special_issue.24.
- Aghion, P. & Tirole, J. (1997), *Formal and Real Authority in Organizations*, Journal of Political Economy, DOI 10.1086/262063. The distinction between formal/real authority motivates treating authorization separately from actual execution; this is not a study of undisclosed subcontracting.

## 6. Next: IV-M04

Introduce cooperation, competitive rewards and sabotage as distinct externalities across interacting workers and candidates. Preserve the full M03 no-interaction reduction; construct productive cooperation as the legitimate comparator. Keep the mechanism abstract, with actual output losses, harm to coworkers, relative reward incentives and detection separated. Do not equate any rival's lost opportunity with sabotage by definition. First establish fixed-policy paired externality witnesses and conservation; postpone strategic employer participation, monitoring/wage responses, conditional profitability boundaries and equilibrium analysis to later milestones.
