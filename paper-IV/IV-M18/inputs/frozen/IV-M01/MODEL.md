# IV-M01 finite model — specification and results

All numerical worlds and outcome units are constructed. Except for the selected truthful M38 verification anchor, they are not inherited empirical estimates, priors, prevalence, legal sanctions, or market forecasts.

## Actions and information

Every modeled entrant begins with low actual skill, no evidence and three cash tokens. At period 1 the worker submits a truthful/basic low-skill claim or a materially inaccurate higher-skill claim. Represented skill is fixed at hiring. Employment is the only career state; actual skill can improve under subsequent work. The initial false statement is historical and does not become truthful merely because skill subsequently improves. After a hire, the fixed policy uses compliant work or an abstract hidden contractual shortfall. No other employment, delegation, sabotage or strategy switching is executed at M01; no practical method of concealment or verification evasion is specified. The two dimensions yield four complete fixed policy rules, not worker types.

The fixed-world application kernel has unconditional hire h, flag f and ordinary reject 1-h-f; flag does not imply guilt. Period-1 cash falls by one; applicant utility loses the specified application cost and flag loss when flagged. A hire provides no period-1 wage but counts toward end-of-period career status (inherited timing). At any later period, work if employed; otherwise stop once, then use an absorbing outside alternative. No further search/hire or borrowing. Stop costs one cash token and pays utility .08; outside earns one token and .18 utility each subsequent period. Career work pays one cash token. Because this fixed menu starts with three, distress is unreachable; this is not a general liquidity result. Time/resource allocation across jobs is specifically deferred.

## Employment events and rewards

For claim m and work a, in the fixed world choose a single discipline-event hazard d(m,a), then conditional ordinary retention r(a,k) given no discipline event, conditional on actual skill k. The work action must already be a modeled violation for verified discovery to occur. In this toy, truthful compliant has d=0; later employer-policy work must add false-positive discipline separately from genuine discovery. Three mutually exclusive outcomes have mass

- verified discovery with separation: d;
- ordinary separation: (1-d)(1-r);
- stay: (1-d)r.

In low skill, the stay branch partitions into improvement with conditional probability l(a), or unchanged. High skill is absorbing; learning is recorded only on stay for simplicity. No claim is made that learning requires retention in reality. Loss of future opportunity is represented only by separation/absorbing fallback, foregone career terminal reward and the specified discovery utility loss; no actual later hiring stigma estimated or modeled as a separate employer belief. All probabilities in inputs/worlds.json are unconditional at the specified node except r and l as explicitly defined. There is no hidden-world observation by the fixed rules and no independent periodwise minimization.

Wage w is paid for each work period *before* discipline or ordinary separation. Output y(a,k) is accrued before the separation at the old skill; effort cost e(a) is an abstract disutility, and monitoring cost g is an employer resource cost. The worker's period reward is w-e less ordinary exit loss on either separation, and additional discovery disutility if discovered. The firm's period payoff is y-w-g less separation resource cost on either exit, plus an additional resource cost on discovery (deducted). Employer application cost is paid at the first event regardless of outcome. The same wage appears positively for the worker and negatively for the firm, so it cancels in the combined two-party ledger; output remains a positive contribution. Worker and firm share one constructed cardinal unit for the example; real normalized utilities and monetary profits are not comparable without a stated social valuation. Discovery disutility is not a fine transfer; no invented legal remedy. No other firm's surplus, rival welfare, victim effects, taxes or downstream contingent costs are included. Thus "joint = U + firm" means **modeled two-party combined payoff including the worker's fallback/terminal proxy**, not full social welfare. It counts no outside-employer output or surplus.

Discount beta=.85. Terminal worker proxy =1.15 in career, .10 in outside, 0 in search, plus .18 when high skill and not outside; no separate firm terminal reward. This deliberately inherits the low-skilled M38 reference timing; outside excludes the high-skill premium and imposes an absorbing fallback, a modeling limitation. No inference about full lifetime utility.

## Metrics

At horizon H: J is ever hired; E is career at deadline; C is fraction of period-ends in career; T is J (only period-1 hire possible); K is a stay after a work action in the final period, FRESH=E-K (positive only at H=1 in this restricted model); D is ever distress (zero by fixed feasible ledger). Flags, verified discovery, high skill, discounted worker U, employer firm payoff, joint, wages and output are separate metrics. Period rewards and terminal proxies are discounted consistently. The CSVs display 12 decimal places but the implementation calculates exact fractions; signs and reference comparisons are evaluated before formatting.

## Custody and reduction

The baseline archive II-M38 has SHA-256 8c9b764290dd5994f89a06c244a19f49c21af9910c53852008edf7160077945e. The matched reference is H=3, flat w001, frozen light-neutral queue with four low/inaccurate and three high/inaccurate rivals, one truthful low/basic focal worker, 3 vacancies, 26 tokens, intake 15, assessment budget 5; .75 pass factor. The independently labeled rival recursion and aggregated count recursion give focal assessment probability .3426819394572095, hire .1490666436638861, flag .0192758590944680.

After applying, the reference works if employed, otherwise stops then takes outside. It reproduces all five archived branch rows and their probabilities and E,J,C,T,D,U to 1e-14 against published decimals (not against exact archived fractions). Aggregate E=.073042655, J=.149066644, C=.108818650, T=.149066644, K=.073042655, D=0, U=.440212119. No skill gain, effort cost, work discovery or monitoring in the anchor; no extrapolation of anchor to the new strategies. Employer payoff in IV is a constructed added ledger, not an inherited dynamic firm result. The full II policy tree, world support and optimization have not been ported/replayed; the anchor is an exact selected reduction only.

## Constructed demonstrations

Within each scenario and horizon compare a changed policy against the truthful/compliant rule, holding world, horizon, timing and initial state fixed. Worlds A, B and C are deliberately constructed witnesses, **not a random sample**. Scenario A shows an inaccurate representation can increase private and two-party payoffs in this restricted model, while a hidden shortfall can increase private payoff and reduce joint payoff. In B changed policies have negative private contrasts. C demonstrates positive combined-strategy private advantage at H=3 and H=6 but negative at H=9. No parameters estimate the real likelihood of any of these cases.

| Fixed case and change | H | Delta U | Delta firm | Delta joint |
|---|---:|---:|---:|---:|
| A, inaccurate + compliant | 3 | +.256045 | +.176695 | +.432740 |
| A, truthful + hidden | 3 | +.058456 | -.340070 | -.281613 |
| B, inaccurate + compliant | 3 | -.360388 | -.024449 | -.384838 |
| C, inaccurate + hidden | 3 | +.040132 | -.662595 | -.622462 |
| C, inaccurate + hidden | 6 | +.004455 | -1.043810 | -1.039355 |
| C, inaccurate + hidden | 9 | -.014825 | -1.205148 | -1.219972 |

These are comparisons of expected discounted constructed payoffs, not actual salaries or recommendations. The C reversal is at the selected horizons only; no universal timing threshold claimed. Report complete scenario outcomes in m01-results/conditional-comparisons.csv. Factorial interactions compare the actual claim effect under the two posthire modes, rather than assuming additive effects. m01-results/factorial-contrasts.csv contains within-world difference-in-differences for five metrics. m01-results/paired-world-envelopes.csv reports min/max of *paired* policy contrasts over the three constructed worlds (not difference of separate minima; not a calibrated ambiguity set or statistical confidence interval). No optimizer, no equilibrium, no full market welfare verdict.

## Verification

The main evaluator walks complete event paths using fractions. An independent forward reference merges occupation/skill/cash/entry/flag/detection states, calculates marginal rewards and uses a distinct labeled-person queue. All metrics agree exactly in every admitted policy/world at H=1,3,6,9; archived decimal comparisons use the only numeric tolerance. Null-effect equivalence, event identities, cash feasibility, wage-transfer cancellation, matched witness signs and invalid probability rejection are tested. Seven valid semantic mutants are rejected; output byte-for-byte regeneration is checked in temporary scratch. This is executable qualification of a finite model, not verification of the full planned dynamic game or empirical validation.
