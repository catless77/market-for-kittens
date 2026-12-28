# II-M04 — finite-horizon career decision model

## 1. Research question and information structure

How do repeated search, skill acquisition, progression and incomplete knowledge of market conditions alter the value of career-entry packages? This is a finite stochastic decision model for one marginal newcomer, not an interacting population of optimizers or an empirical labour-market forecast.

M03 supplies the conditional screening environment, treated as exogenous. The newcomer knows their own modeled binary skill K and the material-accuracy class D of their current hiring claim, as well as current employment/tenure status. A known-world policy sees the selected full market path; a robust policy sees time and its own state but not a world identity, does not update a belief about it, and has no access to the realized latent employer composition. Neither policy changes the background market, creates vacancies, learns employer responses from history, or solves for employer equilibrium.

All probabilities, wages, losses, skills, costs, and continuation values are hypothetical. A period is an abstract equal-duration decision interval, not a calibrated month or quarter. Amounts are normalized reward units per period. K=1 denotes genuine competence relative to the modeled occupation, not an objectively measured credential. D=1 denotes a material inaccuracy; it is not synonymous with K=0.

## 2. State, timing and feasible actions

Ten states:
- U0, U1: unemployed, K=0 or K=1. No previous-claim marker is stored in unemployment.
- E0_KD: new employed state, entry tier, K and D in {0,1}.
- E1_KD: progressed employment tier, same latent dimensions.

The finite horizon H is 1, 4, 8 or 12 periods (configurable). At each t the candidate chooses a feasible action, receives current expected flow utility, then transitions to the next state at the end of the period. At H+1 they receive the terminal continuation value; terminal employment is measured at that point. State transitions are Markov, not repeated independent draws conditional on unobserved lifetime characteristics. Candidate skill is persistent; there is no depreciation in this version.

In U: wait (no search or training), learn (full-period skill investment, cost .12 scaled by world), search (P reach and signal), search_more (same P signals, reach multiplier 1.6, higher cost), evidence_search (V reach and signal), inaccurate_search (abstract F reach and signal, additional modeled discrepancy losses). Search modes are stylized exogenous packages, not methods for evading verification. Genuine competence is fixed at the beginning of each search period; the V package does not independently create skill in M04. This separates genuine skill development, pure search effort, observable evidence and accuracy. Learning and search are mutually exclusive within one period. The inaccurate action is included to compare the unrestricted and truthful-only feasible sets, not to give practical deception advice.

In E: work only. There is no voluntary exit, overtime, employer switching, negotiation, job quality heterogeneity or simultaneous formal study. Separation returns the candidate to U at the end of the period; prior D and tenure do not follow the candidate through unemployment. This deliberately omits lasting reputation/legal consequences and residual work experience besides the skill state.

## 3. M03 admission kernel and exact custody bridge

The frozen M03 tables give x_s/E_s (screening fraction) and state-specific acceptance alpha(K,D,s) for every M03 market slice (F,belief,cost,mode,J). F here is background entrant mass in M03, not the newcomer's action. The M01 reach p_a and M03 signal sigma_a(s|K) are inherited for packages P,V,F, and M03 entry retention rho(K,D) is inherited. No M03 strategy-level competence proportion is imposed on the dynamic individual; those proportions are used only for the historical bridge.

For a marginal search action with p, sigma, D and known K:

    X = p sum_s sigma(s|K) (x_s/E_s)
    B = p sum_s sigma(s|K) (x_s/E_s) alpha(K,D,s)
    Y = B rho(K,D).

The mutually exclusive outcomes are none=1-X (includes nonreach/unallocated), rejected=X-B, early_exit=B-Y, and retained_entry=Y. They sum to one. A retained entry makes the next state E0_KD, otherwise U_K. M03's retained entry is an initial survival event; M04 later employment survival is separate and not a repeated application of M03 initial retention. A successful entry earns its first regular wage in the next period, not the application period.

The bridge reconstructs every one of M03's 1,008 cohort-market rows by evaluating the two conditional skill states and weighting by the original M03 competence fractions and cohort masses; all four branch masses match the frozen M03 table. It includes zero-mass cohorts, whose reconstructed masses remain zero. Probing a package absent in the background cohort requires an extrapolation of the frozen conditional signal/state policy. This is supported algebraically, not empirically, and no such zero-cohort case is among the five dynamic canonical worlds. The core includes a noncanonical support-boundary witness expressly to test that the unrestricted action is not disallowed by implementation.

Repeated individual search does not exhaust or create market capacity; the M03 capacity allocator represents the background per-period market. A single marginal candidate takes those rates as given. There is no claim that the resulting policy could be adopted by every entrant simultaneously.

## 4. Career flow and terminal rewards

In unemployment receive normalized flow b=.12, regardless of action (covers modeled value of non-employment, not measured benefits). Deduct action cost: wait 0, learn .12 times world scale, search .025, search_more .065, evidence_search .075, inaccurate_search .025. Additionally deduct .15 times the probability of screened rejection and .15 times early exit for the material-inaccuracy action; these are hypothetical incremental losses, not a full penalty model. No application-period wage is added, even for an early exit. A learning period in U0 succeeds with probability ell_w and makes U1 next period. In U1 learning does not increase K. Skill stays unchanged through a search period.

While employed, receive wage w(K,tier): entry .65/1.00 for K=0/1, progressed .85/1.30. Later-period survival probabilities for KD=00,01,10,11 are (.90,.84,.96,.90), multiplied by the world stay_scale. A K=0 worker upgrades skill with probability eta_w at period end, independently of separation conditional on current state/world. The retention probability depends on current K,D rather than the post-upgrade K. If retained, move to E1 with post-upgrade K and existing D, regardless of initial tier; if separated, move to U with post-upgrade K. This models limited learning-by-doing that can survive separation. It does not accrue tenure beyond one progression tier.

Utility objective:

    V = E[sum_{t=1}^H gamma^(t-1) r_t + gamma^H g(S_{H+1})],
    gamma=.96,
    g(s)=.25 K + .50 w(K,tier) I(employed).

The terminal reward is a hypothetical continuation proxy, not a solved infinite-horizon value function. There are no realized earnings after H included beyond this proxy. In the alternate terminal-employment objective, all stage rewards are zero, terminal value is I(employed), and the discount is one. This intentionally omits costs from that optimization; we still evaluate normalized utility ex post. Probability of employment at a terminal instant is not lifetime retention, earnings, welfare or cost effectiveness. The two objectives can disagree.

## 5. Constructed world set

| World | M03 context | Vacancy path (periods 1–2 / 3–4 / 5+) | ell | Learning cost multiplier | eta | Stay scale |
|---|---|---|---:|---:|---:|---:|
| stable | F=100, adaptive, test .12, no refill | 100 / 100 / 100 | .45 | 1 | .20 | 1 |
| contraction | Same as stable | 100 / 40 / 20 | .45 | 1 | .20 | 1 |
| weak_screen | F=100, stale, test .35, refill | 100 / 40 / 20 | .45 | 1 | .20 | 1 |
| distrust | F=200, adaptive, test .03, no refill | 40 / 20 / 20 | .45 | 1 | .20 | 1 |
| hard_learning | Same M03 context as contraction | 100 / 40 / 20 | .15 | 1.6 | .08 | .9 |

Stable versus contraction is a matched vacancy-path intervention only. Hard_learning versus contraction jointly changes learning efficacy, training cost, learning-by-doing and later employment survival; it is not an isolated treatment. Weak_screen and distrust are illustrative bundles, not estimated causal effects of screening or distrust. All worlds use the same terminal valuation and feasible action list; there is no prior distribution over them.

## 6. Bellman recursions

Let P_{w,t}(s'|s,a) be a row of the transition kernel and r_{w,t}(s,a) its expected current reward. For employment objective use r=0 and gamma=1. Known-world recursion:

    V^w_{H+1}(s)=g(s)
    V^w_t(s)=max_{a in A(s)} [r_{w,t}(s,a)+gamma sum_{s'} P_{w,t}(s'|s,a) V^w_{t+1}(s')].

The policy may differ by horizon, state and time; it requires the hypothetical world to be known, including its future path, and is an oracle benchmark.

For the conservative rectangular ambiguity set the world can be chosen by an adversary *after* observing the current state and action, independently each period/state/action:

    V^R_{H+1}(s)=g(s)
    V^R_t(s)=max_{a in A(s)} min_{w in W}
        [r_{w,t}(s,a)+gamma sum_{s'} P_{w,t}(s'|s,a) V^R_{t+1}(s')].

Minimize each *joint* reward-plus-continuation value, not separate components. The same row's world supplies both reward and transition. Nature does not choose terminal values; they are fixed. Finite actions/worlds and backward induction yield an exact deterministic Markov solution under this specified order of play; randomization observed before nature's choice cannot improve the max-min value. The optimizer uses action order wait, learn, search, search_more, evidence_search, inaccurate_search, work to break numerical ties within 1e-12; the value recorded for a selected action is its actually achieved local extremum. Store all tie actions, best/second-best value margin (undefined for single feasible action) and all world minimizers of each local action. This exactness is conditional on the supplied reward and transition tables.

The robust guarantee is stronger than robustness to one fixed unknown world, because it allows nature to switch and combine e.g. hard learning with adverse market screening at different stages. It is not the maximin solution to a one-time hidden choice of world with learning or a set of unknown time-correlated paths. A static latent-world POMDP/Bayesian search model or a globally optimized commitment policy is not solved here.

Both known-world and rectangular recursions are run with (all feasible actions) and (truthful feasible actions, excluding inaccurate_search). Enlarging the feasible set cannot reduce the mathematically optimized objective. Equality is a conditional result, not a theorem that inaccuracy can never yield private gain.

## 7. Forward evaluation, fixed-world stress and restricted menu

For each H, there are 24 optimized policies (2 objectives x 2 action sets x [5 known worlds + 1 robust]) and six predeclared benchmark policies: wait, search, search_more, evidence_search, inaccurate_search, and learn_until_V (learn in U0, evidence_search in U1). All work in employed states. Each of the 30 policies is stress-tested in every one of five *fixed* actual worlds from both U0 and U1. If a policy was optimized in another world, its action table is held fixed; the candidate does not clairvoyantly switch policies.

Propagate the marginal state distribution by x_{t+1} = x_t P_{w,t}^{pi}. Stage event expectations and discounted flows use x_t. Check probability conservation and E_{t+1}=E_t+retained_entries-separations. Search counts are action-period expectations, not applications within a period. Early exits refer to M03 entry failures; later separations are distinct. Terminal competence includes employed and unemployed K=1. Expected event counts can exceed one because of re-entry. Regret for utility or employment is the difference relative to its own known-world unrestricted oracle, not the difference relative to a different objective. A signed gap against the truthful utility optimum is also supplied. A rectangular bound is expressed in the optimizing objective's own units and applies only to the corresponding robust policy.

The restricted candidate menu reports the best worst-fixed-world utility, smallest maximum utility regret, best worst-fixed-world terminal employment, and smallest maximum employment regret among exactly these 30 precomputed policies, preserving ties. It is not an optimizer over all policies for the fixed-world problem; no probabilistic averaging over scenarios is done. Comparing policy extreme values and worst regrets reveals the distinction between absolute guarantees and opportunity cost. A policy selected for best fixed-world worst case may be inferior if nature can switch. Candidate menu policies include known-world-optimized rules but once chosen do not require observing the actual world to execute.

## 8. Boundaries

Canonical assumptions do not establish causal skill returns, actual job-search rates, actual screening mechanisms, feasible deception benefits, current market contraction measurements, legal consequences, savings/liquidity constraints, heterogeneity, repeated employer learning, equilibrium or a real person's optimal strategy. A safety floor for costs/living expenses and an employment constraint are absent; waiting can maximize stylized utility when costs dominate discounted gains under severe ambiguity. Conversely maximizing terminal employment can prescribe training costs with no utility constraint. Time-correlated uncertainty, observed labour information, resource budgets and a risk-aware frontier require further work. The modeled action set is not exhaustive and packages are hypothetical. A standalone counterexample for an absent F cohort checks the code permits a difference between the feasible sets, but cannot justify inference about real behavior.
