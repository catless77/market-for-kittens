# The Market for Kittens IV — IV-M05 research note

**Costly imperfect monitoring, contribution attribution and bounded employer choice** · 2026-12-29

Status: exact constructed economic model, no empirical calibration or causal estimate, workplace-conduct advice, recommendation for discipline, or legal classification. The negative action remains an abstract output-loss externality without an operational representation.

## 1. Research contribution

IV-M04 established that a fixed relative compensation budget can produce a private incentive for an action that destroys another worker's output, and that cooperation may increase joint payoff while remaining privately under-rewarded. IV-M05 adds the employer as an institutional designer with a **bounded announced menu**, imperfect observed evidence, explicit monitoring and review costs, and conditional worker responses. It begins to answer a different question:

> Can a contract make productive and cooperative behaviour individually preferable, and will an employer actually choose it after accounting for its costs and outside opportunity?

The theoretical motivation is the multidimensional principal–agent problem and the distinction between performance metrics and the principal's objective. Holmström and Milgrom (1991) and Baker (1992) motivate separating observed score attribution from productive contribution. Prendergast (1999) reviews the limits of existing evidence and incentive theory; Allgulin and Ellingsen (2002) analyze the nontrivial relationship between monitoring and compensation. These are mechanism references, not calibration sources or proof of the results below.

## 2. Mechanism

### 2.1 Announced institution and observed feedback

Both workers retain the IV-M04 career-search dynamics, initially nonemployed with the same constructed world, truthful application rule and single-work comparator. Interaction is possible only when both are already primary-career employed at the start of a period. Employer program conditions apply to that eligible pair slot, not to all employment periods. The employer announces a schedule at the start of the horizon; workers compare complete fixed strategies conditional on that schedule. The primary firm is the aggregate of the two inherited primary-firm accounts with the common pair bonus and monitoring expense allocated between them. There is no actual firm sorting, matching quota or dynamic employer hiring choice in this version.

The contract catalogue contains seven schedules:

| Schedule | Bonus allocation | Added signal/review mechanism |
|---|---|---|
| legacy_equal | Equal shares | Frozen M04 true verification; no added M05 costs |
| legacy_relative | Relative realized output | Frozen M04 true verification; no added M05 costs |
| relative_light | Relative realized output | Light screening with preliminary review |
| relative_intense | Relative realized output | Higher raw signal rates, immediate finding |
| relative_reviewed | Relative realized output | Same higher raw signal rates, pre-discipline review |
| credited_reviewed | Relative attributed contribution | Same review, costly attribution channel |
| responsive | Light relative output initially | After any previous raw flag, switch to credited reviewed for the current eligible slot |

The last schedule is an actual state-contingent response. Its controller receives only its public announced schedule, the public catalogue and a boolean indicating whether either member received a raw signal in the previous slot. It does not receive actual actions, true/false labels, latent skills, or world parameters. A dismissed signal can trigger escalation; if neither or only one worker is employed, no additional pair signal occurs and this one-period feedback resets. An enhanced tier that is activated has the same specified terms as the fixed credited-reviewed schedule. The feedback rule changes both monitoring and attribution, so its contrast with fixed light screening is not an isolated change in monitoring intensity.

All schedules retain the same inherited total bonus pool per eligible pair slot. An expected payment share is a risk-neutral deterministic transfer, not a prize lottery or change to the inherited cash-token balance. Realized expected payroll over the entire horizon can differ if careers or eligibility differ.

### 2.2 Attributed contribution versus observed output

The inherited M04 physical kernel remains authoritative for time and actual output. The new scoring channel is an explicit stylized measurement assumption. Let Y_i be a worker's realized output after externalities, y_i the inherited primary output, i_i the worker's own productive improvement and c_i the productive cooperation sent to a coworker. The score for bonus allocation is

score_i = (1 - alpha) Y_i + alpha (y_i + i_i + c_i).

For alpha=0 the score uses recipient output, as in M04. For alpha=1 the assumed attribution channel correctly credits the worker for their own productive contribution, including sent cooperation, excludes the incoming coworker contribution and does not credit output destroyed elsewhere. The channel does not erase actual physical destruction or increase physical output; its fixed real per-worker measurement cost is charged in every eligible pair slot using it. The bounded M04 relative-share formula allocates the same pool from these scores. This is an idealized attribution signal, not a claim that real systems can measure contributions perfectly, nor an observer of actual misconduct. Attributed-output measurement errors and incentive-compatible acquisition of attribution information remain outside M05.

### 2.3 Imperfect monitoring and review

The new monitoring channel replaces the M04 extra harmful-action verification hazard rather than stacking a second one on top. In each eligible pair slot the per-worker monitoring expense is paid. Draw the inherited M03 outcome first; if that outcome already contains verified discovery, it preempts the M05 signal and additional ordinary victim event, while the monitoring expense is still paid.

For each remaining local outcome, a raw signal arrives with sensitivity s conditional on the abstract harmful act, or false-signal probability f conditional on a nonharmful act. These are abstract conditional probabilities in the transition kernel. The employer observes only the raw signal. A positive signal triggers a final decision, with conditional confirmation probabilities q_T and q_F for a true and false signal respectively. Thus conditional on examination:

- true signal dismissed = s(1-q_T), true finding upheld = s q_T for a harmful act;
- false signal dismissed = f(1-q_F), false finding upheld = f q_F for a nonharmful act;
- no signal = 1-s or 1-f as appropriate.

The raw/confirmed branches are exclusive. Every raw signal incurs the declared process burden for the worker and any applicable review expense for the firm, including dismissed signals. Immediate-confirmation screening is a comparator with q_T=q_F=1 and no extra review expense. The pre-discipline review stage is exogenous, not a strategic appeal game or post-dismissal remedy. Review can dismiss true as well as false signals; it is not assumed perfect. If a finding is upheld, the actor/accused worker undergoes primary separation and the same specified worker loss and discovery expense whether the finding is factually correct or not. The ordinary separation charge is taken exactly once. An otherwise surviving victim of actual incoming damage still faces the independent inherited ordinary-exit channel after excluding upheld findings and earlier inherited verification. This victim event is neither a signal nor a finding.

True findings retain M04's dated actual verified history. False upheld findings are separate dated mistaken ruling histories (private or shared according to the same inherited sharing rule). A shared mistaken ruling can affect reapplication through the same observable-record hiring access penalty; the temporary record projection is used only for the availability and hire-mass kernel. It is then restored so the inherited true-verification, after-verified-entry and public-true-record metrics cannot be polluted. The actor chooses from a menu that treats an observed upheld ruling as a correction event regardless of underlying truth. Dismissed raw flags and ordinary victim exits create no such record. No false-label mechanism is added retrospectively to Paper II through IV-M04.

New signal/monitor/review counts pertain to M05 channels only. The legacy schedules still report their actual inherited M04 verified events through the original metrics, with zero new M05 inspection or error counts.

### 2.4 Cost and payoff accounts

The M04 ledgers are preserved along actual coupled M05 career histories, not as counterfactual unchanged trajectories. Use the adjusted metrics:

- net_U = M04 actual_U - new procedure burden - false-finding worker loss;
- net_firm = M04 actual_firm - monitoring expense - review expense - attribution expense - false-finding firm discovery cost;
- net_joint = net_U + net_firm + secondary-firm payoff + provider payoff per role.

True harmful-action discovery losses already appear in the M04 actual ledger; ordinary separation charges and terminal career utility already appear in inherited rewards and endpoints. They are never added a second time. Pair net_joint equals the sum over both roles and combines worker, primary, secondary-firm and provider accounts; it is not complete social welfare. The bonus cancels as an internal transfer. Monitoring, review and attribution expenses are real firm costs, process burden and discipline losses are normalized disutility/resource losses, and output damage reduces productive value directly. Each payoff-like flow uses the inherited discount factor. Signal counts, time and false-finding counts are not discounted. Pair expected_false_victims is the sum of individual probabilities of ever a mistaken upheld finding (range 0–2), not a probability that either was wrongly disciplined.

## 3. Bounded worker response and employer participation

Every context compares all 16 oriented combinations of the four fixed interaction rules (neutral, improve, cooperate, abstract harm). They select the named interaction when available under the announced contract and residual time; as in M04, a worker switches to neutral after an observed upheld finding. The rule does not condition on other hidden actions or actual truth and does not optimize future behaviour. For each contract the pure response correspondence consists of all pairs (a,b) satisfying

U_A(a,b) >= U_A(a',b) for every fixed rule a', and
U_B(a,b) >= U_B(a,b') for every fixed rule b',

using adjusted expected utility. These are pure Nash responses **only in this finite ex-ante fixed-rule game**. No profitable deviation *within that rule class* is different from a dynamically optimal strategy. Ties are retained, asymmetric roles remain distinct, and disagreement among multiple pure responses is not resolved by assigning arbitrary weights. A missing pure response set is marked unresolved, not treated as rejection by the workers or a solved mixed equilibrium.

The no-program reservation reference is the same inherited truthful career opportunity with the M04 interaction and bonus program disabled, and no new M05 cost. The worker reservation value is the individual net utility from this reference. Two firm floors are considered: zero aggregate primary firm payoff and the reference primary firm payoff without the program (opportunity-cost comparison). The employer admits a contract only if ALL pure responses meet both workers' reservation and the respective firm floor. An additional harm-free screen at the zero-profit floor requires no expected harmful interactivity in any such response. This is an explicitly chosen constraint, not a derived moral prescription.

Among admitted determined contracts the employer selects the largest **lower envelope** (worst payoff across pure responses) of net primary firm payoff. Return all tied maxima. If no pure response is admitted, report no admitted contract; the model does not silently optimize an unknown mixed response, simulate exit, or declare that such a firm necessarily closes. The no-program reference is the opportunity-cost comparator rather than one of the seven paid programs. Contract evaluation assumes the scenario primitives are common for the ex-ante conditional analysis; it is not inference over unobserved market environments or a strategic mechanism for discovering true employee behaviour.

## 4. Experiments and bounded findings

The grid comprises three constructed worlds × two record institutions at H=3 (six contexts), extended to H=5 for all three private-record worlds and for shared-record A (four more contexts). Each uses seven declared schedules and all 16 oriented profiles: 1,120 rows (700 actual unordered symmetric evaluations and role exchanges), 70 complete pure-response envelopes, 210 contract screen decisions, 30 employer selection rows, 640 matched fixed-profile contract contrasts and 36 direct conditional slot signal audits. All calculations, comparisons and payoff envelopes are exact fractions. Printed decimals are rounded. The grid is a deterministic scenario set, not statistical sampling.

### W1. Productive cooperation becomes a pure fixed-rule response when contribution is credited

All ten contexts have a unique mutual-cooperation pure response under credited-reviewed compensation. Under the raw-output relative-reviewed and relative-intense schedules the unique response is mutual productive improvement in all ten. Under the legacy equal bonus split the unique response is mutual neutrality. The selected response differs because attribution changes the privately rewarded contribution; holding the same workers' rules fixed, every underlying non-pay-distribution and non-attribution-cost metric is exactly unchanged in the 160 relative-reviewed vs credited-reviewed paired profiles. Net joint payoff falls by precisely the attribution expense within any matched fixed profile; any net joint improvement from credited compensation comes from the changed behavioural response.

The result is conditional on the assumed accurate attribution channel, the relative magnitude of productive contributions in these constructed worlds, the available interaction menu and the fixed-rule response concept. It is not a general theorem that contribution scoring implements cooperation or an actual calibrated measurement method.

### W2. Review can materially mitigate wrongful discipline without increasing raw monitoring intensity

A/H5/shared record, **both workers neutral**, so there is no actual harmful action. The intense and reviewed schedules have the same raw sensitivity, false-signal probability and basic monitoring expense per eligible worker-slot; they differ in confirmation and review cost.

| Outcome | Immediate-confirmation screen | Review before discipline |
|---|---:|---:|
| Individual ever wrongly disciplined | 6.4561% | 0.8120% |
| Individual true verified event | 0% | 0% |
| Individual primary career at deadline | 31.6756% | 35.5504% |
| Adjusted individual utility | .931944 | 1.032748 |
| Adjusted aggregate primary firm payoff | .449832 | .456274 |
| Adjusted joint modeled payoff | 2.313720 | 2.521769 |

A raw signal and an upheld ruling are different events. In this example review reduces wrongful discipline, raises employment stability and net modeled payoff after its cost. Total exposure to monitoring changes when careers change, so the two schedules' *actual cumulative* raw signal counts need not match. Review also dismisses some true signals; the design therefore does not imply review is perfect, costless or universally beneficial. The false finding's record penalty is in the model's information institution, not a statement about reporting law.

In all ten neutral-neutral context pairs, intense immediate confirmation produces strictly more expected persons ever wrongly disciplined than reviewed confirmation, while actual true verification remains zero. The observation-based responsive contract can also incur escalation in the absence of actual harm: false preliminary signals trigger the public rule even after dismissal. This demonstrates why more adaptive monitoring is not automatically more accurate.

### W3. Adaptive feedback need not remove harmful responses

The responsive schedule has at least one harmful pure fixed-rule response in seven of ten contexts. In three it has two pure responses (mutual productive improvement and mutual harm). In A/H5/private, the worst pure-response primary firm payoff is .177890, whereas the fixed credited-reviewed schedule has a unique mutual-cooperation response with firm payoff .722639. The employer cannot assume the favourable response will be selected; it must retain the whole response correspondence. This comparison varies both monitoring and attribution schedules and is bounded to the declared feedback rule. It is not a claim that adaptive monitoring generally fails.

### W4. A mutually attractive institution can fail employer participation

Under the zero-profit firm floor and the no-program worker reservation, the firm's robust best admitted contract is credited-reviewed in seven of ten contexts (all A and B contexts) and legacy-relative in the three C contexts. The additional harm-free screen gives the same selections. All 70 contract games in this grid have a nonempty pure fixed-rule response set; this need not hold in future grids. The selection rule still marks absent pure responses unresolved in its general implementation and tests.

However, when the employer requires the payoff it could obtain without the program, **none of the seven contracts is admitted in any of the ten contexts**. All 70 contract-context cases fail the firm opportunity-cost floor itself. This does not mean all firms are unprofitable. Their opportunity cost matters, and the same fixed bonus budget was held across all seven candidates.

Example A/H5/private (no-program reference versus the credited-reviewed pure response):

| Endpoint | No interaction/bonus program | Credited-reviewed |
|---|---:|---:|
| Individual worker utility | .867981 | 1.004298 |
| Aggregate primary firm payoff | .877160 | .722639 |
| Joint modeled payoff | 2.613122 | 2.731234 |

There is a modeled joint gain of .118112 and higher payoffs for both workers; the primary employer nevertheless obtains .154521 less than its no-program alternative. The contract is profitable relative to zero, but not relative to the firm's alternative. The joint surplus is not automatically transferable under the fixed budget. This is a material obstacle to institutional adoption, not a reason to reinterpret harm-free rule selection as welfare optimality.

## 5. Qualification and limits

- Installed IV-M04 independently reproduced its 32,604 exact assertions, 24 compiled semantic mutants, reported claims and six CSVs. Source pins and full manifests bind the entire II-M27, II-M38, IV-M01–M04 chain; no predecessor has been edited.
- Disabled IV-M05 retains active IV-M04 pair interactions, compensation and conditional career dynamics. Exact independent aggregate re-evaluation on all 384 oriented M04 rows × 210 metrics and archived decimal parity. Actual unordered profiles evaluated once under symmetric identical initial conditions; explicit asymmetric path and role exchange witnesses cover coupling. The enabled legacy schedules separately reproduce the corresponding archived M04 rows in the new trial contexts.
- Independent local tests of raw and final signal mass, direct monitoring/review expense, false-record truth preservation and subsequent observable-record hire penalty, actual cost accounting, separation/learning, victim versus actor channels, delayed public feedback, bonus conservation, attribution, unmerged paths versus aggregates, and employer/worker reservation and complete tie/no-pure decisions. 176,197 exact assertions and 29 compiled semantic mutants; reported numerical witness signs/counts are checked on exact fractions; seven result CSVs reproducible in a fresh directory.
- Main grid uses truthful entry and single primary employment; other M03 strategies are preserved in the base kernel but not endogenously compared in the response menu. Two representative workers, no market clearing, no full dynamic or mixed-strategy equilibrium, no bargaining or variable bonus pool, no real-time learning of hidden worker type, no endogenous employer hiring or identity-specific matching, no worker risk aversion, no costly strategic acquisition of evidence, no noisy contribution attribution, no appeals after the final disposition, no compensation to a wrongfully disciplined worker, and no full social welfare.
- Monitoring applies only to M04 coemployment slots; inherited M03 verification is preserved, and raw signal sensitivity is not empirically identified. Review costs and sanction consequences are constructed. Employer choice is a scenario-conditional lower-envelope comparison of announced fixed schedules, not a prediction of how a real employer will choose contracts or observe hidden conduct. Outcome counts are scenario comparisons, not population frequencies or estimates.

## 6. Related literature

- Holmström, B. & Milgrom, P. (1991). Multitask Principal-Agent Analyses: Incentive Contracts, Asset Ownership, and Job Design. *Journal of Law, Economics, & Organization*, 7 (Special Issue), 24–52. DOI 10.1093/jleo/7.special_issue.24.
- Baker, G. P. (1992). Incentive Contracts and Performance Measurement. *Journal of Political Economy*, 100(3), 598–614. DOI 10.1086/261831.
- Prendergast, C. (1999). The Provision of Incentives in Firms. *Journal of Economic Literature*, 37(1), 7–63. DOI 10.1257/jel.37.1.7.
- Allgulin, M. & Ellingsen, T. (2002). Monitoring and Pay. *Journal of Labor Economics*, 20(2). DOI 10.1086/338214.
- See M04 for the antecedent rank-order tournament, workplace competition and team moral-hazard references.

## 7. Next: IV-M06

The next scientific obligation is robust institutional feasibility, not another single favorable scenario. Preserve M05 as a frozen reduction; extend the explicitly public contract menu to variable total incentive budget, shared/team productive rewards and bounded transfer/participation flexibility, with imperfect attribution and monitoring-cost variation. Compare robust admission across constructed uncertainty sets and quantify the tradeoff between worker reservation, employer opportunity cost, harm-free responses and wrongful-discipline exposure. Separate existence of mutual-gain contracts from selection and implementation. Establish conditional feasibility regions before larger dynamic worker-policy games, multi-firm competition and equilibrium. Do not frame the analysis as tactical advice for deception or harm.
