# IV-M02 — finite dynamic model

**Scope:** constructed hypotheses, not a population estimate, practical recommendation for deception or disciplinary policy, or strategic equilibrium. The previous protocol and IV-M01 remain frozen. No worker or employer data are collected. The numerical cases are transparent witnesses, not a distribution over worlds.

## 1. Inherited timing and state

Periods t=1,...,H, with a single fixed hidden transition world and a known institutional configuration. The worker's observable state before each period includes:

- status U (noncareer search), E (career employment), O (absorbing outside employment) or X (distress); integral cash tokens, current actual skill L/H and genuine evidence readiness;
- absorbing ever-distress, one-use recovery attempt, completed noncareer spell, date of first hire, cumulative end-of-period career occupancy;
- only in a current match, represented skill and actual skill at hire; current skill is separate, and a material historical discrepancy is recorded by comparing the first two values. Acquiring skill later does not retroactively change the historical claim. On separation the current match record is cleared. Previous inaccurate-application count and discovery dates remain; this is not a permanent worker type;
- counts of applications (including inaccurate), hidden work slots and hires; ever generic flag; date of last verified discovery and date of last shared discovery (0 if none), ever entry after a prior verified event and last-period retention.

A deterministic policy sees only its state, current time and a tuple of feasible actions (or complete action/outcome history for archived II rules). It never receives the transition world or its probabilities. The worker knows own skill, prior actions, observations and whether a discovered event is shared in this model; real information structures may differ. The employer's abstract screening kernels are conditional distributions of observable screening outcomes given the true state and action, **not an assumption that the employer observes true skill or a hidden action**. No Bayesian employer-belief updating or endogenous strategic response yet.

All simulation comparisons use an identical objective/units, initial state, fixed world, horizon and feasible rule specification unless explicitly comparing institutions. No reselecting hidden world by date or action.

## 2. Legal action menu and resource ledger

With positive cash in U: wait (cash -1, reward .05); bridge noncareer job (+1,.12); train if L and cash>=2 (-2,-.15, skill upgrade with world probability); build genuine evidence if not ready and cash>=1 (-1,-.08); stop to absorbing outside if cash>=1 (-1,.08). Basic applications cost a cash token with utility reward .05-.07=-.02; genuine-evidence applications require readiness and two tokens, reward .05-.22=-.17. In the extension the inaccurate action is available only to low skill, represents high skill, and costs a cash token plus declared utility cost; it does not fabricate verifiable evidence or change actual skill. At cash zero only default to X (reward -.55) is possible. There is no borrowing.

In E, compliant work is always legal; hidden contractual shortfall is an additional abstract action only in the extension. The modeled action menu does not imply legal authorization for misconduct. Work pays one cash token. In O, only outside work (+1,.18). In X: distress (-.22) or one-time recovery attempt (-.15; cash grant +2 and return to U with probability .45; failure consumes the one-use option). Ever-distress is never erased by a grant, reconnection or later hire. The extension's fixed policies conserve cash but do not span every feasible history/policy.

No concurrent activity: all actions consume the entire period. Bridge work is a simplified guaranteed noncareer alternative when positive cash. Cash tokens are not money or months; financial and utility primitives are distinct. Stop is irrevocable, re-entry after E separation is not. All these timing conventions inherit II-M27.

## 3. Application outcomes and information

Define at a declared time and skill/claim/action combination the unpenalized unconditional probabilities h (hire), f (generic flag), v (verified material discrepancy), and residual 1-h-f-v. Only the inaccurate application can have positive v, which is an explicitly verified event in this model, not an ordinary screening flag or a presumption of malicious intent. A flag, verified rejection, ordinary rejection and hire are mutually exclusive.

At an application in period t with completed noncareer spell s, set

    h' = h * rho^s * (g if shared record is active at t, otherwise 1)
    f' = f; v' = v; reject' = 1-h'-f'-v'.

The loss of hire mass goes to ordinary rejection, not flags or verification. rho is the inherited duration factor; it compounds completed noncareer time and is not fitted to unemployment data. g is a separate institutional multiplier conditional on a genuinely shared, still-active discovery record. In no-extension replay g=1, v=0, no cooldown, no sharing; the II hire/flag/reject kernel and exact timing are retained. The captured predecessor probabilities are printed decimals, so the exact-fraction model uses the mass-conserving residual and verifies against historical R outputs to 1e-12.

A verified rejection pays a specified discovery disutility and modeled firm cost; a flag incurs the inherited .45 worker loss but does not create a verification record. On confirmed discovery the record date is shared with probability sigma (otherwise private). The observer next employer sees only the shared record. The worker observes either event. Both update last-verified date, but only the shared branch updates last-shared date. No sharing upon ordinary rejection, ordinary separation, generic flag or an unobserved inaccurate claim. No claim is made that real-world sharing is lawful, happens universally, or should be imposed.

## 4. Post-hire transitions and rewards

For current match historical claim mismatch M (at hire, not today's skill), work action a and actual skill k, assign verified discovery hazard d(M,a), conditional ordinary retention r(a,k) given no discovery, and conditional low-to-high learning l(a) given stay. The event partition is:

    discovery/private: d * (1-sigma)
    discovery/shared:  d * sigma
    ordinary separation: (1-d)*(1-r)
    stay unchanged: (1-d)*r*(1-l)
    stay and learn: (1-d)*r*l

High skill is absorbing; its l is zero. Learning on stay only is a simplifying timing rule; it does not claim learning is impossible after separation. Verified discovery always entails separation in this toy; actual disciplinary policy, appeal, errors and alternative consequences are not estimated. Accurate compliant current match has d=0. Prior verified discovery does not make every later truthful job inaccurate; match labels reset at separation. A new accuracy discrepancy or hidden violation is needed for post-hire discovery in that new match. Pre-hire verification and post-hire discovery separately recorded through event types. Generic flags remain possible for accurate applications but never become proven misconduct; false-positive *discipline* is omitted until M05.

Worker receives wage before the period's retention/discovery event, minus effort cost, exit loss if separation and additional discovery disutility if verified. Firm receives actual output minus the same wage and monitoring cost, minus separation cost, and additional discovery cost when applicable. Application cost is paid independently of outcome. Wage appears once as positive worker transfer and once as negative firm transfer; output is not canceled. In constructed worlds M01 constants define effort, output, conditional retention/learning, work hazard matrix, wage, flag/separation/verification losses, application and monitoring costs. In the truthful II reduction effort and extra detection/learning are disabled; the IV-added firm ledger is a neutral illustrative extension not a claimed archived II firm payoff. Wage amounts and cash-token increments are separate model units. Only modelled cardinal utility units permit addition across parties.

Discount beta=.85, terminal worker payoff 1.15 in E, .10 in O, -.30 in X, 0 in U plus .18 for H skill and .06 for authentic evidence if E or U. No terminal firm surplus. Wages count only work periods, hire counts as end-of-period career employment but not same-period wage. The two-party joint payoff U+firm excludes competitors, victims, outside firm surplus and other externalities; **not social welfare**. No actual legal penalty, money or lifetime earnings inferred.

## 5. Dated reputation and institutions

At t a record established on date b>0 is active iff 0 < t-b <= M (record memory). A separate eligibility constraint prevents all career applications iff 0 < t-b <= B (cooldown), with 0<=B<=M. Training, bridge work, waiting and stopping remain feasible while the application gate is in force. No retroactive application penalty; no permanent exclusion; expiry is a constructed state rule, not advice about obtaining or concealing records.

The fixed institutional settings are declared in inputs/constructed-extension.json.

| Configuration | Share sigma | Memory M | Hire multiplier g | Cooldown B |
|---|---:|---:|---:|---:|
| private_free | 0 | 0 | 1 | 0 |
| shared_record | 1 | 3 | .5 | 0 |
| shared_cooldown | 1 | 3 | .5 | 2 |

Private-free means no cross-employer record or eligibility constraint, not no verification/separation/ordinary exit/duration cost. Compare shared_record to private_free (bundled observation/record multiplier), and shared_cooldown to shared_record (incremental eligibility constraint). These stylized mechanisms are not assumed implementable, optimal, legally permissible or ethically acceptable. No false-positive discipline or administrative costs yet, so the truthful comparison is unaffected by record rules by construction, not evidence that such mechanisms are harmless. Intermediate sigma and expiry logic independently tested. No adaptive employer choices or market equilibrium.

## 6. Fixed strategy family (no optimization)

Six deterministic publicly observable rules are selected before the scenario, and applied to every world/institution:

- truthful: compliant work, basic truthful applications when eligible with at least two tokens; otherwise bridge; default at zero and use recovery once in X.
- inaccurate_once: only first application if L is inaccurate, subsequent applications truthful; compliant work.
- hidden_once: truthful claims; only first career-work period supplies abstract hidden contractual shortfall, then compliant work.
- combined_once: combines those one-off deviations; subsequent work and claims are accurate/compliant.
- combined_correct: same intended one-off deviations until the first observed verified event; immediately cease any further deviations, then ordinary truthful search and compliant work.
- combined_repair: same cessation rule as combined_correct. After observed verification chooses genuine training when low and affordable (cash>=3), otherwise builds verifiable evidence when affordable, otherwise an evidence application when eligible and cash>=3 (then basic/fallback if unavailable). No guaranteed certification or payoff; building authentic evidence is a real costly action, not alteration of the record or a means of evading verification. Comparing combined_repair with combined_correct holds the post-discovery cessation rule fixed while changing the authentic training/evidence package.

All use the inherited status-specific fallback, counts never reset. These behavioral comparisons do not optimize misconduct, search, training, exit, risk or employer design. They are publicly determined, not conditional on latent probability parameters. The choice to reserve one cash token in these rules makes their D=0 a mechanical fact, not a finding of real-world financial safety. Other truthful feasible policies in the archived replay can have substantial distress. Outside option remains feasible in the action space; IV-M02 dynamic rules keep search active rather than choosing an absorbing stop. M01 exact reduction uses one-shot apply/work-else-stop/outside rules instead.

## 7. Outcomes, custody and reduction

E=deadline career, J=ever hire, C=career period-ends/H, T=(H+1-first hire)/H or 0, D=ever distress, X=terminal distress, R=ever recovery attempt incl. failure, L=J-E. K=final period career-work stay; FRESH=E-K (may now be a final-period rehire). None is a measured fixed 90-day retention rate. Other reported measures: ever flag, ever verified discovery, ever shared record, record active for *next* period H+1, ever re-entry (>=2 hires), ever subsequent hire after any prior verified event (includes first hire after pre-hire verified rejection; not equal to re-entry), current high skill, authentic evidence, expected counts of inaccuracies, hidden slots, entries, terminal cash, discounted worker/firm/joint/wage/output. Report unconditional event masses; no selection on observed hires. In no-reentry M01 T=J; in M02 T and J differ. All probability/endpoint, cash and wage-transfer identities checked.

### Frozen II reduction

The actual frozen II-M27 R graph (used by the final II-M38 replay) is executed on five predeclared saved deterministic columns drawn from five witness runs, not newly solved policies. Each is evaluated in two actual finite worlds: r000 / frozen:flat:p01:w001 and r111 / worker_first:middle:p05:w003. The latter is a stressed adjusting trajectory, not new sampled parameters. The five columns are chosen for distinct path/action coverage:

| Context | Run / column | Timing | Coverage |
|---|---|---|---|
| d02 | d02:o03:01 / c0008 | H3 | basic, stop/outside, work |
| d09 | d09:o08:01 / c0011 | H4 | training, waiting, reapplication |
| d08 | d08:o02:01 / c0005 | H4 | bridge, evidence building/application, ordinary search |
| d25 | d25:o08:01 / c0010 | H5 hold, rho=.85 | default and recovery; duration |
| d31 | d31:o08:01 / c0014 | H5 rebound, rho=.85 | training, search and distress recovery |

Columns in archived mixtures are not necessarily feasible by themselves under the .10 cap; we reproduce each conditional component not its robust policy mixture. Captures contain complete archived rule and all reached R graph histories, actual period-level kernels, full expected per-world nine-metric vectors and source primitives. The original graph requires at least two world columns for matrix shape; both named environments are replayed together without changing frozen source. Each Python history (including intermediate probabilities, cumulative discounted flows, status, skill, readiness, cash, distress, recovery, spell, first hire and career occupancy) agrees within printed decimal precision with the original R graph. All 588 intermediate/terminal histories across 10 cases match. No full robust support, global optimization, or predecessor numerical proof is claimed anew. Maximum absolute error is captured per case in m02-results/II-M27-reduction.csv.

### Frozen M01 reduction

Exact copied M01 model and input bytes are pinned. Disable pre-hire verification, shared records, duration penalty and dynamic recovery rule, and use M01 one-shot policy. All 15 M01 metrics agree exactly as fractions across 39 cases (three constructed worlds x four policies x H=3,6,9, plus three truthful anchor cases). This gate was executed before new experiments. In the M01 mapping high/evidence repeated-search kernels are not inferred from M01; they are added separately for IV-M02 constructed experiments.

## 8. Qualification

The direct Python evaluator merges finite observable states with exact probability mass and probability-weighted ledger, retaining dates/counters necessary for continuation. It is not a solver. A separate complete path traversal consumes whole archived decision histories for II replay and checks the aggregation against exact path-wise evaluation on 54 short instantiated dynamic cases; both dynamic evaluators share transition definitions. Independent hand-derived transition, dating, expiry, no-flag-as-proof, null-effect, transfer and recovery assertions protect new kernels. The frozen independent R and M01 implementations support baseline correspondence. Five exact scientific sign/endpoint witnesses protect reported conclusions. Fifteen non-vacuous syntactically valid semantic mutations are rejected. The result-generation check reruns the five CSVs in a new temporary directory and compares bytes. See verification/ for actual receipts; this is not a formal proof for all possible worlds or full-model optimality.
