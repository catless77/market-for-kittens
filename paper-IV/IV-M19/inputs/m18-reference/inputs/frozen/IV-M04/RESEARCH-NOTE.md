# The Market for Kittens IV — IV-M04 research note

**Cooperation, relative compensation and competitive externalities** · 2026-12-29

Status: constructed finite-model economic research. No empirical calibration, observations of real workers, adverse-conduct recommendations or legal classifications. The abstract harmful action is represented exclusively by an output loss to another worker; no practical technique is modeled.

## 1. Research contribution

IV-M03 distinguishes physical work, contractual obligations, compensation, delegated output, own learning and verified departure. IV-M04 introduces two interacting workers, each with an inherited career path, who can affect one another's output and employment stability. The new comparison isolates the distribution of a fixed bonus budget, rather than confounding the degree of relative compensation with the total amount paid.

The primary distinction is between productive competition (increasing one's own output), productive cooperation (increasing another worker's output), and a negative externality (destroying some of another worker's output). A worker can lose relative standing when a colleague becomes more productive, but that is not defined as sabotage. Only the explicitly destructive action creates the harmful externality and its potential verified-misconduct event.

### Theoretical motivation

Lazear and Rosen's work on rank-order compensation studies incentives based on relative performance; Lazear's later analysis of compensation compression and uncooperative behavior motivates comparing different relative-reward intensity under a common budget. Holmström's multiagent moral-hazard analysis motivates separating productive group output and privately rewarded individual metrics. Laboratory evidence on tournaments and disruptive workplace behavior provides a reason to consider these mechanisms, not numerical input to this model.

## 2. Mechanism and experimental scope

### Career coupling

Both workers begin in the inherited M03 noncareer state and independently search under the inherited truthful fixed rule. When both are in primary-career employment at the START of a period they occupy a common abstract eligible workplace/contest pool. Otherwise there is no interaction or pair bonus, even when both get hired at the end of the current period. The assumption of pairing whenever both are employed replaces actual firms, locations, matching and team assignment; there is no binding two-worker hiring quota.

At each period the actor has their own M03 feasible action menu, own state, time, and whether a coworker is presently eligible (through the new interaction menu). Neither policy sees the other worker's latent competence, action, hidden world parameters, or future shocks. Actions are simultaneous, not contingent on the other's current-period choice. Fixed rules select a named interaction when available; after the worker's own first verified event, all such interactions are disabled for that worker. This correction convention is deliberately exogenous and is not empirically inferred behavior. The inherited M03 base rule similarly resumes single work following verified discovery. Productive and nonproductive actions are distinct from the M03 legacy hidden-effort and bundle mechanisms.

### Time and output

In an eligible pair slot each worker can choose neutral, improve, cooperate or harm. All three active actions consume one previously unused M03 worker-time unit and incur the same constructed incremental effort/resource cost in that world. A compatible authorized multi-employment commitment that has consumed the entire worker-time budget has no interaction action available. External provider effort is never treated as worker time. The primary personal-performance and provider obligations remain those of M03. There is no inferred change to personal skill or direct fatigue-retention from these new spare-time actions: their resource cost is recorded, and victim loss can alter ordinary primary retention.

If base primary outputs are y_A and y_B, an improvement adds i_A to A's output, cooperation from B adds c_B to A's output, and harm from B subtracts a realized nonnegative loss h_B capped at A's available gross output. Thus Y_A = y_A + i_A + c_B - h_B. The equivalent holds with roles reversed. Destroyed output is never a productive gain or transfer to the actor. The same actual sent/received quantities are entered once in each corresponding observation ledger.

### Equal budget and relative payoff

Conditional on simultaneous primary employment, the aggregate primary firm pays a fixed bonus pool K (1.20 normalized units in both schedules). Realized primary output is the performance score. A deterministic expected bonus share (risk-neutral interpretation, no realized lottery) is:

p_A = 1/2 + g clip((Y_A - Y_B)/(2s), -1/2, 1/2)

with p_B = 1 - p_A, score scale s > 0 and relative weight g in [0,1]. Worker A receives K p_A; worker B receives K(1-p_A). The schedules differ solely by g=0 (equal bonus shares) versus g=1 (relative bonus shares). The total paid by the firm is K each eligible pair slot regardless of scores. This is not a rank-order winner-takes-all tournament nor a claim about a real compensation contract. The score is measured productive output attributed to the recipient; cooperation is not separately rewarded for its contributor. Bonus is booked before verification; no clawback or effect on the inherited liquidity tokens, learning, arrival or participation decision is modeled.

### Verification and victim consequences

First draw the inherited local M03 outcome. A verified inherited event preempts both additional verification and the new incremental ordinary exit for that individual in the current slot. Otherwise the worker choosing the abstract destructive action has a constructed additional probability of verification. If verified, the actor separates from primary employment, incurs the specified discovery loss/cost and receives a dated private or shared record according to the preexisting institution. One ordinary primary separation charge, never two, is recorded; no learning from a stay is credited to a worker whose stay is converted to an exit. Verification applies to the actor, not the victim.

After excluding new verified events, an otherwise retained victim has incremental ordinary exit risk min(1, sensitivity × actual capped incoming output loss). The victim has no new misconduct record, penalty or discovery cost. Therefore the victim can experience career harm without misconduct, whereas the actor's adverse history is separately modeled. Verification on a harmful action is possible even if output loss is capped at zero. End-of-slot local shocks are conditionally independent given states and the simultaneously computed interaction effects. There is no modeled false accusation, appeal, mutual retaliation rule, coordinated verification, or victim compensation.

### Account boundaries

The 72 inherited M03 quantities report base ledgers along the realized coupled histories, including ordinary primary exits and M03 terminal values. Actual U adds expected bonus and subtracts incremental effort and new verification disutility; actual primary firm payoff adds net output change and subtracts the bonus and incremental verification cost. Gross secondary and provider components retain the M03 authority. Combined payoff is the sum of two adjusted worker utilities, aggregate primary firm payoff, secondary-firm payoff components and provider payoff components. The bonus cancels within this sum. The exact reconciliation is:

joint_modeled = base joint4_A + base joint4_B + own output increments + incoming cooperation - actual destroyed output - incremental effort - incremental verification worker losses - incremental verification firm costs.

Ordinary separation losses and terminal employment changes are already in the base accounts along the new histories. Counting them again would overstate losses. Bonus flows, output, effort and verification penalties use the inherited discount factor; actual interaction time, verification counts, incremental exit counts, and other physical quantities are undiscounted. Discounted eligible pair exposure is separately tracked to check the discounted payroll identity. Joint_modeled is NOT social welfare; no outside-employer surplus, other candidates, actual family consequences, provider opportunity costs beyond M03, or third-party harms are included.

### Design

Three constructed worlds inherit the three M03 base worlds and attach abstract positive/negative output externalities, time cost, verification probability, discovery loss/cost and victim-exit sensitivity. Two M03 institutions: private verification with unrestricted reapplication, and shared dated records with the inherited three-period hiring penalty. Two horizons (3, 5), two equal-budget allocation schedules (equal vs relative) and all sixteen oriented fixed-rule profiles yield 384 cases. All ten unordered profiles are actually evaluated in each symmetric context; deterministic role exchange supplies the six other orientations, and explicit asymmetric policy checks verify role-exchange symmetry. 384 matched deviation comparisons include twelve unilateral actor/counterpart contrasts against neutral and four against improvement per context; 192 matched payroll comparisons hold both fixed policies constant. 96 conditional slot audits and 24 comparisons using authorized M03 bundle rules supplement the main grid. Comparison counts are deterministic scenario counts, not sample sizes or statistical probabilities.

## 3. Bounded findings

All numbers are exact rational expectations rendered in rounded form; differences are taken before rounding. Career probabilities include the full starting search histories, not just those who find work.

### W1. Relative compensation can create a private incentive for negative externalities

Constructed A, H=5, private verification, matched neutral coworker throughout. U and joint modeled payoff are normalized discounted quantities.

| Compensation allocation | A's rule | A utility | B utility | Joint modeled payoff |
|---|---|---:|---:|---:|
| Equal bonus shares | Neutral | 1.0483 | 1.0483 | 2.6131 |
| Equal bonus shares | Harm | .9827 | .9735 | 2.2920 |
| Relative bonus shares | Neutral | 1.0483 | 1.0483 | 2.6131 |
| Relative bonus shares | Improve | 1.0736 | .9929 | 2.6732 |
| Relative bonus shares | Harm | 1.0974 | .8587 | 2.2920 |

Under the relative allocation, the harmful rule increases actor utility by .04914 (+4.69%), reduces counterpart utility by .18951 (-18.08%), and reduces modeled joint payoff by .32113 (-12.29%) compared with the matched neutral profile. The same harmful fixed rule under the equal allocation reduces actor utility. The productive improvement comparator raises actor and joint payoff, though the counterpart receives a lower relative bonus. Thus legitimate productive competition and harmful rivalry can both affect rivals' private returns, but only the latter destroys output directly. This is an existence counterexample in a declared environment, not evidence that harmful action pays in actual workplaces.

Against neutral coworkers, harmful action gives positive actor utility contrasts and negative joint contrasts in four of twelve relative allocation contexts (all four A contexts) and none of twelve equal allocation contexts. Across *all four* fixed coworker rules, there are 14 such private-versus-joint divergences out of 48 relative contexts and none out of 48 equal contexts. These counts do not measure prevalence, likelihood, robustness to untested worlds, or optimal strategies. Relative pay can reward productive improvement as well: in all twelve neutral-counterpart relative settings, improvement raises actor utility and modeled joint payoff.

### W2. Collective cooperation can be privately under-rewarded

In A/H5/private/relative, unilateral cooperation with a neutral coworker gives actor U=.9256 (versus 1.0483) and joint modeled payoff 2.7273 (versus 2.6131). Mutual cooperation produces 2.8415 joint modeled payoff (both workers obtain U=1.0182). Productive cooperation benefits the recipient's measured score but incurs a real cost for the contributor; no team incentive transfers the incremental output back to the contributor.

In all twelve neutral-counterpart contexts under either allocation, unilateral cooperation increases joint payoff yet lowers the cooperator's own utility. Relative productive improvement, by contrast, raises both the actor's utility and joint payoff in all twelve tested relative contexts. Under equal bonus shares productive improvement increases joint payoff but incurs an uncompensated marginal private cost. The two schedules trade off, in this construction, incentives for productive improvement and incentives against destruction; merely removing relative rewards is not demonstrated to be generally optimal.

### W3. Career damage can fall on a person who has committed no verified departure

A/H5/private/relative: neutral–neutral terminal primary employment is 36.12% for each. Under the harm–neutral profile the actor's terminal primary employment is 35.16%, the counterpart's 32.21%. The actor's probability of any verified event is 1.61%, and the victim's is exactly zero in this comparison. The victim's ordinary exit channel reduces stability without an invented record. These numbers reflect an explicitly posited victim-retention sensitivity, not a measured workforce effect. Both workers may re-enter through the inherited truthful search rule.

Mutual harmful interaction yields joint payoff 2.0351 in the same context and both utilities .9250 (each below 1.0483 for mutual neutral). Mutual cooperation yields joint payoff 2.8415 under fixed rules. These profiles establish a collective conflict but do not prove equilibrium, dominance, or a social optimum.

### W4. Stronger modeled verification and consequences change the private result

In B/H5/private/relative the harm–neutral actor utility is .8806 versus 1.0483 under neutral–neutral, while joint modeled payoff falls from 2.6131 to 2.0823. The B interaction world changes both verification probability and consequence magnitudes from A (and inherits its own M03 parameters). It is not an isolated causal estimate of monitoring alone. In particular there is no monitoring resource cost or erroneous-verification mechanism in M04; stronger verification is not proven to be costless or desirable in reality.

### W5. Payroll redistribution is not a productivity change when actions remain fixed

For every one of the 192 equal-vs-relative matched fixed profiles, the full pair metrics (including joint modeled payoff, output, payroll and joint career endpoints) and all individual non-pay-distribution metrics are exactly identical. Individual bonus, adjusted utility, adjusted primary firm account and adjusted wages can differ; total worker bonus stays fixed. This is an identity of the specified policy and risk-neutral transfer model, not an empirical claim that compensation never changes behavior. Behavioral adaptation and employer participation must be studied in later milestones.

The cross-bundle comparisons likewise show exactly zero differences for the fully occupied compatible authorized A-role plan: the requested harmful rule has an unavailable action and reverts to neutral. The delegation-authorized A-role rule can have residual capacity; it falls back to single employment when its provider cannot be prepaid. These are resource consistency checks, not conclusions about actual providers or recommendations for freeing time.

## 4. Qualification and limits

- Installed IV-M03 reproduced its original 12,885 assertions, 20 compiled mutants, exact reported witnesses and five CSVs. The installed IV-M03 is uncommitted in the repository at the authoring baseline, but every file is bound to the previously sealed manifest, verified byte-for-byte; no previous milestone is changed.
- Disabled-interaction kernel is a product of local inherited M03 conditional transition kernels. Both exact M03 evaluation and a new factorized projection reproduce all 198 IV-M03 rows x 72 metrics. Archive decimal parity is additionally checked. Full joint product evaluation at representative H=3 asymmetric bundle profiles independently checks both marginals and the product terminal coemployment identity. We do not enumerate the full joint H=9 state space for all predecessor rows: factorization and independent marginals suffice when no interaction is enabled.
- Independent simultaneous-slot/resource, bounded prize, output attribution, conditional cause partition, ordinary separation-charge, actor/victim record and actual payroll witnesses; explicit unmerged pair paths compared to aggregate dynamics for representative profiles; exact role reversal tests. 32,604 exact assertions, 24 compiled semantic mutants, exact reported claim signs and counts, six CSVs reproducible in a fresh directory.
- Main numerical trials concern two identical initial workers and truthful single employment, not the effect of intentional résumé misrepresentation, reprisal, or market-wide hiring competition. Limited authorized bundle interactions test compatibility with M03 resources. No endogenous hiring slots, team sorting, job-to-job match persistence, shared firm budget constraint beyond the prize, heterogeneous ability at entry, contested information about true output, payout risk, endogenous strategies, learning from teammates, retaliation/reciprocity, monitoring choice, false verification, contractual participation, wage negotiation, discrimination or market-wide welfare. No causal inference or empirical model identification.

## 5. References (mechanism motivation only)

- Lazear, E. P. & Rosen, S. (1981). Rank-Order Tournaments as Optimum Labor Contracts. *Journal of Political Economy*, 89(5), 841–864. DOI 10.1086/261010.
- Lazear, E. P. (1989). Pay Equality and Industrial Politics. *Journal of Political Economy*, 97(3). DOI 10.1086/261616.
- Holmström, B. (1982). Moral Hazard in Teams. *Bell Journal of Economics*, 13(2), 324–340.
- Carpenter, J., Matthews, P. H. & Schirm, J. (2010). Tournaments and Office Politics: Evidence from a Real Effort Experiment. *American Economic Review*, 100(1), 504–517. DOI 10.1257/aer.100.1.504.
- Harbring, C. & Irlenbusch, B. (2009). Sabotage in Tournaments: Evidence from a Laboratory Experiment. IZA Discussion Paper 4205; revised and extended version in *Management Science* (2011), 57, 611–627.

## 6. Next: IV-M05

Introduce bounded adaptive employer responses while preserving the M04 fixed-institution reduction. Begin with employer participation, objective versus attributed performance information, legitimate productive incentives, monitoring expense, verification errors, false-discipline consequences and worker responses under observable contracts. Compare cooperator reward and relative bonus mechanisms on an equal budget. Keep economic incentives and measured costs separate; do not assume increased monitoring necessarily improves overall payoff. Postpone broad policy optimization, market clearing and equilibrium until the coupled mechanism is qualified.
