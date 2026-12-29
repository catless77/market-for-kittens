# The Market for Kittens V — V-M05
## Should one try? Finite-horizon occupational exploration under uncertain fit
2026-12-30 · Theoretical/computational research note

**Disposition: V-M05_H5_CONDITIONAL_DECISION_MODEL_AND_COMPUTATIONAL_QUALIFICATION_CLOSED; EMPIRICAL_CALIBRATION_NOT_ADMITTED.** The one-shot theorem and finite-horizon experiment demonstrate both a positive net value of bounded exploration and its failure under other conditions. A low-cost diagnostic can be rational even when immediate IT commitment and the best fixed no-information plan are not. A high-cost diagnostic or poor relative opportunity may be irrational even when an informative signal is available. These are conditional model results, not estimates of people's aptitude, employability, lifetime success or causal return to training.

### 1. Context and contribution

The prior V-M01–M04 evidence gates remain binding: D01 backward-span occupational tracking and D02 broad aptitude cohorts do not admit the locked H1–H3 models; the CodeBench H4 temporal holdout has only three distinct exam scores rather than the prespecified five. No working-memory effect, IQ mapping or learning-signal calibration was estimated. This milestone uses no participant data, and no fit probabilities, utilities or signal likelihoods are estimated from those datasets.

Bayesian learning about occupational match and comparative advantage is established in the labor economics literature (Miller 1984, Papageorgiou 2014, Lopes de Melo and Papageorgiou 2026). Value of sample information (EVSI) is a standard decision-theory identity. The paper does not claim novelty for a Bellman equation, these theories, or the nonnegative value of free information. Our narrower contribution here is an explicit, bounded IT exploration/assistance/role-choice decision model, paired no-information and misspecification comparators, and auditable uncertainty regions motivated by the limits of existing cognitive/occupational evidence.

The question is not "What IQ is necessary to work in IT?" but "When, given uncertain fit, time, opportunity, preferences and learning resources, does a reversible experiment have sufficient expected value relative to alternative use of the same resources?" The finite model can answer this conditionally. Without a credible joint calibration or a defensible decision maker's subjective parameters, it cannot choose for a real person.

### 2. Analytic one-shot result

Let the unknown match be H or L, prior P(H)=p. The net benefit of committing relative to remaining in the alternative is g>0 in H and -l<0 in L, with alternative trajectory utility subtracted from all choices. Thus V0=max(0, p*g-(1-p)*l). A binary diagnostic has q_H=P(+|H)>q_L=P(+|L). Its positive and negative joint expected-utility masses are

    m+ = p*g*q_H - (1-p)*l*q_L
    m- = p*g*(1-q_H) - (1-p)*l*(1-q_L).

After observing the sample, optimal expected value before diagnostic costs is max(0,m+)+max(0,m-): posterior denominators cancel against outcome probabilities. This incorporates both false positives and false negatives. The gross EVSI equals this expression minus V0 and is nonnegative, since max(0,m+)+max(0,m-) >= max(0,m++m-). If both posterior branches select the same route, gross EVSI is zero; information matters only if it can change a decision.

Given one-period discount beta and utility cost c, the trial is strictly preferred exactly when

    c < beta*EVSI - (1-beta)*V0.

The delay term cannot be ignored. This is a fixed-post-decision-payoff formulation; the dynamic model below also explicitly shortens the calendar payoff stream. For 0<q_L<q_H<1, the positive branch prefers commitment and negative branch prefers redirect for priors in the crossing interval

    p_low  = l*q_L / (g*q_H+l*q_L),
    p_high = l*(1-q_L) / (g*(1-q_H)+l*(1-q_L)).

At prior indifference p*=l/(g+l), gross EVSI = g*l/(g+l)*(q_H-q_L), the peak of the piecewise-linear gross EVSI curve. This supplies a nonempty strict positive-value neighborhood if trial cost is sufficiently small; a strict cost-dominant region likewise exists. These are not IQ cutoffs: p is subjective/context-dependent fit belief and g,l represent relative consequences.

Illustration (arbitrary units): g=4,l=2,q_H=.8,q_L=.2,beta=.97. The crossing interval is [.1111,.6667], p*=1/3 and EVSI=.8 at p*. Cost ceiling at p* = .776. A trial costing .10 has value advantage +.676. At cost 1.00, advantage is -.224. The full 630-node one-shot grid (21 priors, six discriminations, five costs) yields 158 strict try, 449 strict stop, and 23 ties; counts are grid descriptions, not population frequencies. Figure: one-shot-boundary.png.

### 3. Finite-horizon model

The sealed MODEL-CONTRACT.md (SHA-256 02947028d2e3cc94f273dabe18da85688fce41e0bc211ab16b97f2325063ce7a) defines two roles, a specialist technical route T and an adjacent IT route S, and a distinct outside trajectory. Fit theta=(f_T,f_S) lies in {00,01,10,11}. The bits index lower/higher match under a specified context, not a hierarchy of personal value or immutable intelligence. The joint prior uses a Frechet-valid mixture of independence and extreme dependence with stated marginals p_T,p_S; dependence parameter w is not a Pearson correlation. Only role-specific match beliefs are updated. Skill k=(k_T,k_S) is acquired separately and capped at four stylized units. Each action can affect skills, remaining resources, and signal information; gains here are deterministic and identical across fit states, a strong simplifying assumption and an unestimated transition law.

The common state is (t,b,k,B), where t is the number of preparatory periods, posterior b four probabilities, B remaining resource tokens. REDIRECT preserves the alternative; DIRECT_TECH and DIRECT_ADJ abstract immediate commitment/job search with uncertain acceptance; TRIAL, TRAIN, MENTOR, ADJ_TRAIN use time and tokens, yield deterministic skill increments and an imperfect binary diagnostic related to one role. Mentorship adds skill and may alter signal discrimination; these mechanisms are separate hypotheses, not empirical effects of AI or mentoring. Signals are conditionally independent given fixed fit and action, a restrictive short-horizon assumption that may overstate repeated evidence. No observation of future outcomes or true theta is available to the policy.

The opportunity flow o explicitly enters both training cost and accepted role's relative flow. Define A(t) = sum from j=0 to C-t-1 of beta^j, with C=12 calendar slots and training decision horizon H<C (reference H=3). The absolute alternative value at t=0 is o*A(0). For a commitment, payout relative to outside is the expected accepted-role flow differential over remaining calendar slots, minus always-paid search cost and failure loss on failure. Failure immediately returns to outside minus this loss. The probability of job success is a clipped affine function of match, acquired skill and a market shift. Utility units are dimensionless, risk-neutral and additive. No wages are forecast; market probabilities not fitted to NLS entry rates. Token constraints are separate from utility costs. Stopping is irreversible in this short model, no repeated search or changing demand during preparation.

Bayes: for binary observation y, probability Z_y=sum_theta b(theta)L_a(y|theta) and posterior b_y(theta)=b(theta)L_a(y|theta)/Z_y. Skip zero-probability branches. Stop values are expected terminal relative utilities; continuation values are

    Q_a(t,b,k,B) = -c_a + beta * sum_y Z_y * V(t+1,b_y,k+g_a,B-b_a).
    V = max over feasible Q.

The calendar annuity reduces as time passes; direct utility costs and opportunity losses are counted once. Resource limits include one token to commit/search, zero to redirect. Finite backward recursion is exact apart from floating-point arithmetic: the production solver uses success/failure counts per action (fixed independent likelihoods, order exchangeable), constructs likelihood-product posteriors and derives skills, budget and time. The independent R solver explicitly recurses on belief, skill, time and budget without count-state memoization.

Comparator construction matters: best immediate action; exactly one trial then optimal terminal choice; fully adaptive policy; best no-information deterministic plan under identical skill transitions, costs, calendar, budget (signals independent of true type); policies without trial and without mentorship. The no-information plan can be implemented in the informative environment simply by ignoring signals, so the optimum cannot be worse; its expected utility was independently evaluated. Adaptive-minus-no-information is a dynamic information/contingent-choice premium, not synonymous with gross one-shot EVSI. Expansion of feasible actions, resource and learning horizon (fixed calendar horizon) cannot lower optimum. Root strict TRY means any continuing action beats every immediate action; it does not mean TRIAL itself is best. COMMIT means both redirect and any continued learning are strictly inferior to some immediate role commitment. Mixed includes ties across classes. Strict REDIRECT is relative to this menu and preferences, never an eligibility ban.

### 4. Reference and contrasting witnesses

The reference was fixed before execution: p_T=.35,p_S=.45,w=.2, H=3,B=5,o=1.18,beta=.97, market shift 0, cost scale 1, signal reliability 1, mentor discrimination multiplier 1. Its absolute outside value is 12.0422; all below are surplus relative to that trajectory.

| Reference root action | Expected surplus |
|---|---:|
| Redirection | 0.0000 |
| Direct technical | -0.2803 |
| Direct adjacent | **0.1483** |
| Trial then optimal continuation | 0.1278 |
| Structured train | -0.3873 |
| Mentor | -0.2005 |
| Adjacent training | -0.2303 |

Immediate adjacent search is optimal at reference; both no-info and adaptive values equal .1483. Forced one-trial-then-stop gives .1123. A positive diagnostic would shift p_T to .6176 (probability .425); a negative diagnostic would shift it to .1522 (probability .575). Under a forced trial, the positive branch would try again and the negative branch commit adjacent. Despite this information, its expected value net of cost is insufficient at reference. This reference was not adjusted to obtain a favorable trial result.

Strict positive example, automatically selected as the first strict TRIAL root in the complete grid with strictly positive adaptive premium: p_T=.15,p_S=.05,o=.95, market=-.15, cost scale=.5, reliability=1 (all other parameters as reference). Both immediate route commitments are negative (-.6978 technical, -.3350 adjacent); redirect and best no-information plan yield 0. A forced trial followed by immediate terminal decision is also negative (-.0972). Optimal adaptive value is **+.05272**. The first TRIAL costs .1075. With probability .675 it yields a negative signal and the model redirects; posterior technical higher-match probability .05556. With probability .325 it yields positive signal, posterior .34615, and MENTOR is optimal. With remaining budget one token after mentor, the policy then commits technically or redirects. Total terminal action masses: .1325 technical commitment, .8675 redirection. These are simulated decision-path probabilities conditional on model inputs, not probabilities of employment or career success. Discounted expected terminal surplus .29578 minus action costs .24306 equals .05272. Removing the trial reduces optimum to zero; removing mentorship reduces value by .00891; these are option-menu effects under assumed transitions. This illustrates both why a first trial alone can be insufficient and why conditional assistance plus another observation can alter the decision.

Contrasting strict redirect example: p_T=.05,p_S=.05, o=.95, market=-.15, cost scale=.5, reliability=.5. All immediate commitments and all continuations have negative expected surplus; optimum 0, trial -.1075. At reference priors, changing only cost scale from 1 to .5 changes optimum from DIRECT_ADJ to TRIAL (value .3771, information premium .2288). Changing only outside flow .95/1.18/1.40 leads to TRIAL/DIRECT_ADJ/REDIRECT. Changing only market shift -.15/0/+.15 leads to REDIRECT/DIRECT_ADJ/TRIAL. Changing dependence w from -.6 to .6 can change TRIAL to direct adjacent commitment. These are one-at-a-time conditional sensitivity tests, not marginal treatment effects. The largest gain over immediate across the whole grid is 1.56184 (adaptive 2.97021, best immediate 1.40837) but in that witness no-information plan is equally valuable: a training return is not evidence of information value. All 32 one-at-a-time and 35 horizon/budget rows are in the bundle.

### 5. Robust regions, not a universal prior cutoff

The locked broad grid has 100 prior pairs and 24 external parameter combinations per pair (three outside flows, two costs, two market states, two signal reliabilities). Local envelope has 16 combinations at each pair, totaling 4,000 scenarios. In each cell, report a robust strict action class only if it is the same at every listed node. The figures draw cells at tested prior centers; nothing establishes behavior at intervening values. Priors, parameter bounds, exact model and equal enumeration are not empirically calibrated; grid cells do not count people. Taking separate model-optimal decisions at each node is a robustness diagnostic, not an implementable policy when model parameters are unknown.

| Envelope or outside flow fixed | Robust try | Robust commit | Robust redirect | Sensitive |
|---|---:|---:|---:|---:|
| Broad, all outside values | 0 | 0 | 0 | 100 |
| Local (reference-centered narrower) | 0 | 18 | 4 | 78 |
| Broad, outside .95 | 27 | 0 | 0 | 73 |
| Broad, outside 1.18 | 0 | 12 | 3 | 85 |
| Broad, outside 1.40 | 0 | 0 | 24 | 76 |

A strong result inside this chosen model and grid: no single prior-fit pair has an invariant first-action class across the full broad uncertainty envelope. At lower outside opportunity, 27 cells consistently favor a continuing action across the eight remaining settings. At higher outside opportunity, 24 cells consistently favor redirect. Even local uncertainty leaves 78% of prior-grid cells sensitive (not 78% of a population). Across individual broad nodes there are 1,045 continuing choices (513 trial, 409 mentor, 123 adjacent train), 785 direct commitments, 570 redirects; local 664 continuing (338 trial, 326 mentor), 693 direct commitments, 243 redirects. No tie at the listed dynamic-grid roots. Results are not universal, and TRY aggregates training/assistance with exploration. The robust try region at lower outside value lies toward higher technical-fit priors; some continuing actions are economical skill acquisition rather than information seeking. Figure: policy-regions.png.

No single value of W or an IQ threshold appears in this model or is derivable from those figures. Fit priors themselves are uncalibrated. A plausible empirical link between W, practice and eventual productivity would change priors or transition/likelihoods but cannot be inferred merely from occupation frequencies.

### 6. Policy misspecification and regret

Predeclared reference stress holds priors constant and evaluates six fixed decision policies in 24 actual parameter settings. Policy uses the reference assumed model to pick actions after observed history; evaluation uses actual model signal probabilities and payoffs. Regret = true-node optimal value minus fixed policy value, with true-node optimal policy an oracle not available to the misspecified decision maker. Mean regrets are uniform grid summaries, not expected population or subjective loss. Reference adaptive policy, reference no-info plan and direct adjacent all happen to be identical. This is a material limitation of reference stress (not an adaptive policy victory).

| Fixed policy | Maximum regret | Uniform-grid mean regret | Worst surplus |
|---|---:|---:|---:|
| Reference adaptive / no-info / direct adjacent | .9324 | .3251 | -.8343 |
| Reference one trial then stop | 1.0815 | .4669 | -1.0815 |
| Redirect | 2.0890 | .4870 | 0 |
| Direct technical | 1.2227 | .7582 | -1.0510 |

To make the contingent policy failure explicit, a **secondary, post-grid illustrative stress** uses the deterministically selected strict-trial witness above as the assumed policy and its own fixed priors, repeating the full 24 broad actual external parameter settings. It is not a replacement reference or a fresh confirmatory test; this follows the same preregistered scenario roster and evaluator. The witness adaptive policy is actually contingent. It has max regret 1.2266, mean regret .5301 and worst surplus -1.2266. Redirect/witness no-info plan (identical) has max regret .50225, mean .06858 and worst surplus 0. Forced one-trial-then-stop: 1.0698/.4856/-1.0698. Thus the positive witness is fragile to misspecification; redirect has lower maximum and mean regret among these policies at these priors and settings. This does **not** solve minimax regret or maximin over all possible contingent policies under ambiguous model parameters. It compares specific executable policies. Choosing robust policy when parameter values are unknown is a separate minimax/POMDP-with-model-uncertainty extension.

### 7. Verification and limitations

Executed 630 analytic scenarios, 4,000 dynamic-grid scenarios, 32 one-at-a-time and 35 horizon/budget comparisons; 144 reference policy evaluations and 144 secondary witness policy evaluations. Independent R direct-state recursion compares every 4,000 dynamic row, all 630 one-shot calculations, 248 boundary/reference/witness cases including degenerate and zero likelihood branches, all robust-map group extrema/counts (200+300 cells), all supplementary contrasts, and both misspecified policy comparisons without sharing the count-state algorithm. All 24 Python unit tests pass; 11/11 source semantic mutants killed in isolated copies (calendar horizon, discount omission, budget, likelihood reversal, outside cost, failure loss, transfer, zero-probability branch, policy-cost/actual-belief errors and no-info semantics). R oracle uses absolute tolerance 2e-9; no Monte Carlo approximation needed. The numerical results are deterministic finite sums, not statistical probability estimates or inferential confidence intervals.

The model has two constructed fit levels per role, constant market state per scenario, deterministic small skill increments (even lower-fit learns), conditional independence of repeated signals, fixed/known likelihood conditional on parameter, immediate fallback, hard budget, risk-neutral utility and finite narrow action menu. It does NOT fit individual or population preferences. It does not account for all career-specific education/credential requirements, time-varying demand, repeated job applications, discrimination/family duties, nonpecuniary utility variation, stochastic progress, reskilling or assistance effects in a realistic model. Outside flow is held constant within each scenario rather than its own full life-cycle model. No empirical causal inference from self-selection, no mapping from WM set size to match type. Free information theorem is known and positive/negative scenarios follow from structural assumptions; the evidence is methodological, not an empirical H5 test or a model-identified real-world region.

### 8. Next research milestone

H5 conditional model is now qualified. V-M06 should build a truly decision-relevant uncertainty/calibration contract: distinguish measured early task performance from transfer to unassisted novel tasks, ability/motivation/time confounds, selected vs missing outcomes, and employment under alternative choices. Seek the direct cognitive/learning data D03/D04 and a fresh H4 early-learning cohort/endpoint (e.g. distinct later exams in untouched semesters). Do not turn the existing educational scores into occupational probability. Construct externally defensible **ranges**, not point estimates, for costs, returns, learning gains and diagnostic validity; separate subjective preferences from data-informed parameters. Extend model uncertainty to a genuinely executable robust policy and asymmetric false-positive/negative error/loss, or explicitly leave policy set-valued if evidence inadequate.

### 9. Literature and source positioning

- Miller, R. A. (1984). Job Matching and Occupational Choice. Journal of Political Economy 92(6). https://doi.org/10.1086/261276
- Papageorgiou, T. (2014). Learning Your Comparative Advantages. Review of Economic Studies 81(3), 1263–1295. https://doi.org/10.1093/restud/rdt048
- Lopes de Melo, R., & Papageorgiou, T. (2026). Occupational choice, human capital and learning: A multi-armed bandit approach. Labour Economics 100, 102886. https://doi.org/10.1016/j.labeco.2026.102886
- General decision-theory EVSI computation, independent of domain: https://pmc.ncbi.nlm.nih.gov/articles/PMC4471064/ ; value-of-information analytical guidance https://pmc.ncbi.nlm.nih.gov/articles/PMC7373630/ . These methods motivate the benchmark identities, not the numerical parameter assumptions.
- Prior Paper V empirical scope: V-M00 RESEARCH-PROTOCOL.md; V-M02, V-M03, V-M04 research notes. No participant-level source imported at M05.

Repository entry HEAD bff09228e16fdaac72eca6322d6976ac2f2a1575; V-M04 predecessor manifest digest 14ca745bb0be17590264dfa6d30780e7742f456f0da9dcdc161c3da8ca0e3e31. No existing paper modified, no git stage, commit or push.
