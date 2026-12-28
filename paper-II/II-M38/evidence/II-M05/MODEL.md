# II-M05 — Persistent information, liquidity and multi-objective decisions

## 1. Scope

M04 modeled career decisions with a known world or an adversary free to switch worlds at each state/action/time. Neither directly represents a persistent market whose state is unknown to the newcomer. M05 replaces that adversary with a finite Bayesian *latent-world* experiment, adds a finite cash resource and models risk of exhausting it. It is a bounded partially observable Markov decision process (POMDP): state consists of an observable career state, integer liquid tokens, time, and posterior over two possible persistent worlds. The hidden world is fixed once at the beginning of a trajectory. No world transitions or equilibrium feedback occur.

All parameters are constructed; the model does not identify current real market conditions, actual liquidity requirements, empirical priors, candidate effects, fraud prevalence or returns. It is an individual marginal candidate model, not an interacting economy.

## 2. Source kernel and observable event bridge

M04 has observable career states U0/U1 (unemployed with binary competence K=0/1), E0_KD (entry employment tier), E1_KD (progressed tier) for K,D in {0,1} with material inaccuracy D stored while employed, and state-dependent feasible actions. M05 adds X, absorbing modeled liquidity distress. The prior D marker is lost on return to U, so lasting reputation is still absent. The candidate knows the modeled career state and cash. The candidate does not directly observe the true market or a separate M03 screening signal.

Use frozen M04 expected/kernel.csv. For each search action a and state U_K, M04 supplies probabilities for four mutually exclusive observations o: none (unreached or unallocated), rejected, early_exit, and retained entry. None is not evidence that an employer rejected the candidate. A retained entry makes E0_KD next period; the other branches return U_K. For waiting, learning and work, the next state is the observation. Work separation, skill development and progression thus remain observable but only as the modeled joint next state, not hidden separate events.

M04 reports an expected search reward, so reconstruct realized branch rewards: unemployment flow .12 minus the M04 action cost, and additionally minus .15 for each realized rejection or early exit of the inaccurate-claim package, respectively. All other branch utility equals M04 row reward. A branch's utility/cash may not differ silently across the two worlds given its observation. The bridge checks both the transition distribution and the expectation of the realized branch reward match every selected M04 row. There are 400 world-time-state-action rows across the two canonical pairs (matched 2 worlds x 6 stages x 20 rows; stress 2 worlds x 4 stages x 20 rows). Pairs with different paid costs or per-observation rewards are explicitly rejected because those observations would need to enter Bayes' update too.

## 3. Persistent worlds and belief update

Two pairs, separately evaluated:
- matched: left=stable, right=contraction. Identical M04 conditions in periods 1–2, then different vacancy paths. This isolates contraction in the inherited model.
- stress: left=stable, right=distrust. The distrust world also differs in screening cost and applicant composition; this is a bundle, not an isolated causal intervention. It differs from stable from period 1 and has the same candidate-side reward/career parameters.

H=4 and 6 for matched, H=4 for stress, horizon limited to 8 in the input reader. These small horizons are chosen to make exact reachable-belief graph qualification feasible. Priors p=P(left) in {0,.25,.5,.75,1} are sensitivity values, not estimated probabilities. At p=0 or 1 the world is known. No probabilities are assigned over the two separate pairs.

Let L(o|t,s,a), R(o|t,s,a) be the conditional likelihoods of an observable branch including its next career state. Then

    q(o) = p L(o) + (1-p) R(o),
    p'(o) = p L(o) / q(o)      if q(o)>0.

An observation impossible under the planning belief has no successor; its posterior is undefined. Uninformative equal likelihood preserves p exactly; support boundaries also remain invariant. Cash and reward are determined by the observable event, so there is no distinct source of information omitted. The true world does **not** resample after this Bayesian update; p is epistemic, not the physical transition probability of switching worlds. Independent conditionals within the frozen M04 model are assumed given current state and world. Policy decisions may depend only on current time, career state, cash and posterior, with the initial prior as a declared input.

## 4. Integer resource constraint

Cash c is a nonnegative integer in synthetic tokens; starting runway c0 in {4,8,12}. One obligatory living token is due each period; unemployment cash income zero. These tokens are a separate hard resource ledger, not the utility numeraire in M04. No borrowing, external support, uncertain receipt timing, investment returns, savings interest or general-consumption utility. Work wage cash arrives before the within-period living charge and always covers it. Wage cash (K=0,1) by tier: entry (4,6), progressed (5,8). No upper cap on accumulated cash; the finite horizon bounds reachable balances.

For unemployed actions, token expenses (excluding living): wait 0, learn 2, search 1, search_more 2, evidence_search 2, inaccurate_search 1. Before action, require c + unemployment cash income >= living charge + chosen action tokens. Paying for these upfront leaves the nonnegative residual. If no action can satisfy the compulsory living charge, forced default transitions immediately to distress X. A realized rejection or early exit on the inaccurate action also charges one token at the end of the period; if this creates a negative balance, transition to X, reset cash to zero and deduct the distress-entry utility loss once. A nonnegative resulting cash balance is retained; a balance of exactly zero is not itself distress until a future charge cannot be paid. There is no event cash income from a hire in the application period; an initial retained entry begins the next period, consistent with wage timing in M04.

Distress is a deliberately pessimistic absorbing proxy for inability to finance the modeled charges; it is **not** a legal definition of bankruptcy or an empirical measure of poverty. Entry loss is 1 normalized utility unit, future distress flow -0.2 per period, no terminal continuation/competence/employment/cash value in X. Forced default carries only the entry loss in that period (not a simultaneous future distress flow). If a branch penalty makes cash negative, its original reward and entry loss both apply. In X, no action choices or further costs, and no recovery; this makes all terminal distress risk observable. End-of-horizon cash is reported but not independently rewarded in the scalarized objective. Terminal cash of zero just after the final charge can be non-distressed, and post-horizon risk is omitted.

These are explicit hypothetical choices, not a proposed personal budget, actual fees, wages or legal consequences.

## 5. Objectives and exact finite recursion

Retain M04 utility continuation g(s) for the non-X states, discount gamma=.96, and let r_t be the branch-specific M04 flow plus any distress-entry/future distress loss. For a state-contingent policy pi,

    U(pi) = E[sum_{t=1}^H gamma^(t-1) r_t + gamma^H g(s_{H+1})],
    E(pi) = P(employed at H+1),
    X(pi) = P(liquidity distress by H+1).

X is absorbing; the last probability is exactly terminal P(X). Employment and distress are disjoint, but not complements (unemployed without distress is a third possibility). Multi-objective preference weights (wU,wE,wX)>=0, not all zero, define

    J(pi) = wU U(pi) + wE E(pi) - wX X(pi).

Weights are sensitivity assumptions, not estimated preferences. Employment and risk probabilities are *not discounted*, while U is discounted. Pure employment and pure survival objectives ignore other objectives at choice time. We evaluate the same policy on all three dimensions and on expected training/search/inaccuracy periods, cash and terminal competence. Absolute-time Bellman recursion, with V_{H+1}=wU gamma^H g(s)+ wE I(employed)-wX I(X):

    V_t(s,c,p) = max over feasible a of
        sum_{o:q(o)>0} q(o) [
          wU gamma^(t-1) r(t,s,c,a,o) +
          V_{t+1}(s'(s,c,a,o), c'(s,c,a,o), p'(p,o)) ].

Action costs and resource feasibility are branch/state-specific as defined above. Tie-break in fixed order wait, learn, search, search_more, evidence_search, inaccurate_search, work, default, distress and absolute tolerance 1e-12; evaluation records the achieved objective of the selected action. This finite tree recursion is exact for the declared model up to floating arithmetic/tie tolerance: finite action and observable-event sets, terminal values defined, and induction over successive stages. No posterior discretization, Monte Carlo or approximate search is used. Cache keys use 17 significant digits of the computed double (roundtrip representation, not a belief grid). Equal likelihood short-circuits the update. Complexity increases rapidly with horizon, action space and observable-event history; exact computation here is intentionally bounded, not a scalable POMDP solver.

The solver runs the same graph over thirteen weight combinations in both unrestricted and truthful action sets. In the truthful set inaccurate_search is never admissible. Already employed states have only work; X only distress; liquidity-constrained states may have a forced default. If the set is enlarged, the optimum cannot decline in exact arithmetic. Equality in canonical results is not universal dominance of truthful action. A toy noncanonical control demonstrates strict feasible-set value improvement is possible.

## 6. Frozen-belief and perfect-information comparisons

For each mixed initial prior, the adaptive policy updates p from every observed event and computes exact conditional values under the persistent experiment. As a reference, the frozen-belief **heuristic** optimizes using constant initial p at every future node as though the world were resampled independently each period for planning. It still responds to time, cash and career state; it simply does not carry posterior information from history. When evaluating the resulting fixed rule, we keep the actual world persistent throughout; the heuristic's planning score and actual achieved mixture score can differ.

For any selected adaptive or frozen rule, compute conditional expected outcomes in the two fixed worlds without re-optimizing when the actual world differs from what the agent expects. Prior-mixture achieved metrics are exactly p*left+(1-p)*right. Point priors report NA for the unsupported world, since its policy at impossible histories is not defined. For adaptive rules the Bellman planning expectation agrees with the actual prior-mixture evaluation. This invariant is checked for all metrics. The frozen planner is not the optimum among all nonlearning/partial-history policies; the adaptive minus frozen achieved score is a benchmark gain, not an identified pure value of learning.

The perfect-information upper bound is the prior-weighted combination of the two known-world optimal objective values under the same liquidity constraints and objective. For each mixed prior/weight/set, adaptive score >= frozen actual score, and perfect-information score >= adaptive score (numerical tolerance). The upper bound is not a feasible strategy in the mixed prior problem.

Six fixed benchmarks are included: wait, search, search_more, evidence_search, inaccurate_search, learn_until_V (learn in U0, evidence search in U1). If their preferred action is unaffordable, wait if feasible, else default. Work and distress transitions follow the forced actions. A fixed rule thus does not borrow to maintain its search schedule.

## 7. Candidate-menu frontiers and explicit mandates

For each pair,H,initial state,runway,prior and action set, collect adaptive and frozen scalarized policies and fixed benchmark policies, evaluated under the same persistent-world mixture. (For point priors only adaptive is included.) The unrestricted candidate menu permits all entries; truthful menu admits policies declared truthful, including truthful benchmark rules. A policy is nondominated in this menu if no other has weakly higher U and E and weakly lower X, with strict improvement in at least one (absolute tolerance 1e-10). Retain equivalent aliases. This is the deterministic, evaluated-menu nondominated set. Even exact scalarized solutions need not recover unsupported Pareto points from the entire policy space; a sparse weight grid misses others. No randomization between policies, full multi-objective dynamic frontier, or global constrained-POMDP optimization is claimed.

The four constructed mandates are

| Mandate | Minimum P(employed) | Maximum P(distress) |
|---|---:|---:|
| safety_only | 0 | 0 |
| safe_entry | .05 | 0 |
| balanced_entry | .10 | .10 |
| employment_push | .20 | .50 |

Within the same explicit menu, choose the utility-maximizing policy meeting both constraints; report all utility ties and one deterministic selected alias. A feasible menu policy is an actually evaluated solution to those constraints in the declared model, and its utility is a lower bound on the global constrained optimum. NO_MENU_POLICY means only that the menu supplies no witness. It neither proves global infeasibility nor relaxes a constraint. Constraints use the prior-mixture probabilities; they are not worst-case guarantees conditional on each world or across an unknown prior interval.

## 8. Limitations and proposed extension

No quantitative data are transported from the literature. Prior sensitivity can be studied, but no robust prior choice, persistent-world learning from external real observations, world transition dynamics, capital-market access, actual budget, legal liability, recovery from distress, endogenous skill process, strategic candidate/employer interaction, long-term reputational cost, job switching/continuation costs, or calibrated terminal continuation is supplied. The utility of training and the affordability of training are different dimensions. A next wave should address robust prior intervals and constrained policy mixtures/complete small exact frontiers; then introduce empirical bounds and alternative realistic cash-flow/learning structures with separate provenance. A solution conditional on this toy market is not a claim about a real person's optimal career strategy.
