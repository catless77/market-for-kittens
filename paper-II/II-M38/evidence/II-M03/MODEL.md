# II-M03 — a Bayesian employer information mechanism

## 1. Scope and state

Single-period, deterministic divisible-mass model. All numbers are constructed. Employer beliefs are a scenario input, not a learning equilibrium. P = passive truthful; V = active truthful with genuine skill/evidence investment; F = stylized materially inaccurate claim. Packages combine different pre-entry conditions, not randomized assignments or a menu with known causal effects. Competence K and material claim inaccuracy D are distinct binary variables: K=1 denotes competence, D=1 material inaccuracy; a competent candidate can be inaccurate and an accurate candidate can lack competence.

Let a denote package, s observable signal, and t=(K,D) joint latent state (00,01,10,11). The signal labels plain, documented, claim denote stylized observable categories, not an assertion that any real candidate type has an identified distribution. Documentation is not proof of claim accuracy. Employers observe signals, not packages or latent states. Conditional probabilities are exogenously specified in config/; there is no deception design/optimization procedure.

Total entrant mass N=300, with F mass f in {0,60,100,150,200,240,300}; P and V each have (300-f)/2. M01 W1 opportunity p=(.15,.24,.30) is retained solely as the fraction reaching the pool. Reaching the pool is not a hire or a screening decision. No prior M01 rejection/retention assumptions or M02 strategy priorities are reused in the new mechanism.

Within reachable packages, P(K=1|a, reach)=(.50,.75,.60) and D=0 for P,V, D=1 for F. Signal probabilities P(s|a,K,reach) are in config/signals.csv. Thus

    m[a,s,t] = N[a] p[a] P(t|a,reach) P(s|a,K,reach)
    E[s] = sum[a,t] m[a,s,t]
    pi[t|s] = sum[a] m[a,s,t] / E[s].

These are population mass ratios in the constructed world, not estimators with sample error. All canonical signals have positive support. In the adaptive scenario the employer uses the actual mixture; in the stale scenario it uses f=100 regardless of the actual f. The employer knows all other parameters. Denote the perceived posterior by pi_hat. Both are recomputed by Bayes' rule on the reachable pool (not unconditional entrants).

## 2. Screening outcomes and utility

For a single screened unit of mass, the employer may accept, reject, or buy a joint test. Utility of acceptance u_A(t) is +1 for competent, -1 otherwise, minus .9 for an inaccurate claim. Rejection u_R(t) is -.15 only for a competent accurate candidate, zero otherwise; this is a stipulated additional loss rather than the forgone acceptance surplus. These utilities are normalized, not monetary. There is no separate vacancy shadow price or employer payoff from unscreened candidates.

The joint test produces competence pass/fail and inaccuracy flag/clear. Conditional on (K,D), the two noisy results are independent; their marginal probabilities are

    P(pass|K=1)=.8; P(pass|K=0)=.2
    P(flag|D=1)=.8; P(flag|D=0)=.1.

The likelihood matrix L[t,z] has rows summing to one, with z=(pass_clear, pass_flag, fail_clear, fail_flag). This is a joint diagnostic of two distinct latent variables, not a perfect verifier. It arrives only if the employer pays c in {.03,.12,.35}. All costs and losses are hypothetical and in the same units; test error and retention do not change with market contraction in this version.

## 3. Exact conditional decision and continuous test-cost frontier

For signal s and perceived prior, define

    A = sum_t pi_hat(t|s) u_A(t)
    R = sum_t pi_hat(t|s) u_R(t)
    A_z = sum_t pi_hat(t|s) L[t,z] u_A(t)
    R_z = sum_t pi_hat(t|s) L[t,z] u_R(t)
    G = sum_z max(A_z,R_z)
    c* = G - max(A,R) >= 0.

A_z and R_z are *joint-probability-weighted* branch payoffs, not normalized posterior payoffs. Multiplying by the probability of the observation allows a zero-probability branch to contribute zero without division. The post-test choice accepts iff A_z>R_z (within numerical tolerance); otherwise rejects. A branch under perceived zero likelihood is marked unreachable; in the executable its default rule is reject. Nonzero mass may arise under model misspecification, though all canonical test branches have support. If the test is purchased, the actual state-specific acceptance probability alpha(t,s)=sum_{z:accept} L[t,z]; otherwise alpha is one for unconditional acceptance or zero for unconditional rejection.

Choose test iff G-c>max(A,R); otherwise choose accept iff A>R, else reject. Analytic frontier c*=EVSI is a per-signal value-of-information threshold (strict inequality). Ties favor no test and then rejection. Numerical implementation uses absolute tolerance 1e-12; the reported policy utility evaluates the actual tie-broken policy, which can differ from the mathematical maximum at that tolerance.

There are exactly 16 deterministic contingent post-test rules and two no-test rules; maximizing each observation's contribution separately yields the optimal local policy. Randomized policies cannot improve the linear expected utility over deterministic rules. G>=max(A,R) because both constant actions are among contingent rules; c* is therefore nonnegative. Correct beliefs maximize actual conditional employer payoff within each signal, subject to the same utility and test technology. This property does not imply a globally optimal allocation or that aggregate value increases.

## 4. Bridge to M02: capacity

We retain the exact M02 weighted capped allocation function, operating now on signal strata rather than latent strategy groups. The perceived net local decision value is

    v_s = sum_t pi_hat(t|s)[alpha(t,s)u_A(t)+(1-alpha(t,s))u_R(t)] - c I(test)
    w_s = 1 + max(0, v_s - R_s).

The strictly positive w is an explicit assumed *heuristic priority map*, not the necessary result of global optimization. It retains a nonzero screening allocation even for signals assigned rejection; screening here includes reaching/considering the observable signal decision. This can waste reserved slots. Altering this heuristic is a future model task.

Use actual posterior to calculate conditional pass probability g_s and retention among starts rho_s:

    g_s = sum_t pi(t|s) alpha(t,s)
    rho_s = sum_t pi(t|s) alpha(t,s) rho(t) / g_s, if g_s>0, else 0.

State retention rho(t)=(.60,.45,.92,.82); zero-pass retention is a computational convention. Feed E_s, p=1, q=1-g_s, r=rho_s, w_s and J into M02. J in {0,20,40,100}. Weighted screening x_s=E_s min(1,w_s lambda). With no_refill each screened unit reserves one slot; with refill it charges only g_s expected starts. For positive J, choose M02's minimum attaining lambda if capacity can be attained, otherwise screen all reachable mass; at J=0 screen nothing. These are fluid, capacity-accounting rules, not a sequential stochastic hiring process. Refill has no explicit timing, throughput limit or capacity cost for a failed test. Even if all pass probabilities are zero, positive J and the slack rule can screen all eligible mass. Employers do not optimize the capacity resource or the cost of obtaining signal s; they decide only once it is allocated.

Within s all underlying groups receive the same screening fraction x_s/E_s. Actual screening mass x[a,s,t] = m[a,s,t] x_s/E_s, starts H=x alpha, retention Y=H rho(t), rejections x-H. Employer net sums H u_A+(x-H)u_R-c x I(test) over all screened cells. No hiring action is based directly on actual D, actual lifecycle group or latent competence; actual pass/retention masses enter M02 only for aggregate capacity accounting. The refill rule uses actual pass mass, an idealized realized-resource convention, not a claim that employers know true latent composition. Priority, by contrast, uses only perceived values.

## 5. Outputs and objective boundaries

For each strategy use total entrants N_a as the denominator, not screened candidates. None = N_a - screened (contains unreached and unallocated); rejected = screened - started; early exit = started - retained; sustained = retained. Sum these four mutually exclusive masses to N_a. Candidate sustained probability = sustained/N_a. Constructed utility uses the exact M01 arbitrary payoff table on these four normalized masses minus the fixed package cost plus skill value. It is not expected wages or a Pareto welfare evaluation. For absent entrant packages, mass totals are zero and per-entrant probability and utility are undefined (CSV NA). Zero capacity creates no screening or starts but retains the fixed candidate cost/skill valuation.

Wrongful rejection is rejection of K=1,D=0 conditional on screened qualified accurate mass. Missed inaccuracy is acceptance/start of D=1 conditional on screened inaccurate mass. Low-competence starts measure a separate dimension (may overlap missed inaccuracy). Never classify lack of opportunity as employer rejection or infer inaccuracy from low competence. Conditional rates undefined when their denominator is zero. These are operational model labels, not legal or ethical adjudications.

Check actual market mass conservation, started <= J, consumed <= J, and consistency of aggregate start/retention with allocations. M02 historical outputs are replayed unchanged in tests. No real-world estimates, market contraction prevalence, endogenous entry, wage determination, job-search dynamics, employer heterogeneity, learning over time, utility calibration, candidate causal effects, or equilibrium are established. The model's fixed weights, binary state assumptions, test and signal likelihoods, candidate payoffs and retention functions are precisely the main sensitivities. In particular P/V/F are not an exhaustive action space, and current rankings are conditional and possibly driven by the assumed skill/evidence advantage of V. A next wave must consider repeated search, skill accumulation and feedback, not infer a real labour-market strategy from today's constructed point estimates.
