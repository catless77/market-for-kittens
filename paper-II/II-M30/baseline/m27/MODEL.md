# II-M27 — Multidimensional career outcomes and duration dependence

Version 0.27.0-research, 2026-12-28. This is a finite constructed
decision model, not an estimate of current labour-market behaviour.

## 1. Inherited fixed world and timing

Use the M23 fixed SC23 = low_heavy_J3_B26 trajectory domain, inherited
through M24–M26. Per regime there are 1,080 finite worlds and 306,108
closure worlds (307,188 total); joint support retains all eight regime
rows, 2,457,504 fixed trajectories, nominal only r000. These counts
are enumeration sizes, not frequencies. No probability distribution
over the worlds is assigned. At the outset nature selects a single
unobserved fixed world, held throughout; the worker's randomized
policy can depend on the complete public outcome history, not on the
world. The independent dual and separator use this same support.

For H=3 use original periods 1–3; H=4 uses all original periods;
H=5 hold copies period 4's kernel for period 5 within the SAME world,
and rebound copies period 1's kernel. These are deterministic
continuations, not new demand paths or market-equilibrium solutions.
All panels enable recovery. The worker starts with low skill and no
evidence. The bridge action supplies cash and reward but is not a
career job. Stop is absorbing outside employment. Configuration
and state/action primitives retain M26 (cash tokens, training/evidence
costs, wage, discount, retention, recovery, terminal rewards);
outside reward .18, training cost 2 tokens, bridge net 1 token and
reward .12, maximum ever distress .10. No inaccurate-claim action
is added or optimized; the intervention family remains truthful.

There are six predeclared panels.

| Panel | H | tail | duration factor rho |
|---|---:|---|---:|
| prefix3 | 3 | none | 1 |
| base4 | 4 | none | 1 |
| hold5 | 5 | period 4 | 1 |
| rebound5 | 5 | period 1 | 1 |
| hold5_duration | 5 | period 4 | .85 |
| rebound5_duration | 5 | period 1 | .85 |

Joint cash 2–6 at every panel, plus a bounded nominal cash-3
control (not a full nominal liquidity comparison): 36 contexts.
M26 selected the matching cash-3 decision boundary in advance
of this milestone. No new empirical observations enter the model.

## 2. Public duration dependence

Let S_t indicate public end-of-period career status (E, or U/O/X
for noncareer states as in M26); let d_0=0 and

    d_t = 0 if S_t = E, otherwise d_(t-1)+1.

The worker knows d_(t-1) when choosing period t's action. It is the
number of consecutive completed periods outside a career job
since initialization or the last career job. It is NOT a measure
of literal unemployment: bridge work, training, outside and
distress all contribute to this counter; in outside employment
there is no reapplication. A separation at t sets d_t=1 and
successful hire or retention resets it. There is no unobserved
pre-entry spell. Dynamics are discrete, not calibrated calendar
months.

For each eligible truthful application and actual world, write
(h,f,r) for existing conditional hire, flag, and reject
probabilities AFTER the inherited screening regime. Set

    k = rho^d_(t-1)
    h' = k h
    f' = f
    r' = r + (1-k)h.

This allocates lost hire mass to ordinary rejection, not flags.
The transformation preserves mass, strict positivity and the
public tree topology. At spell 0 the application kernel is
unchanged even when rho=.85. Retention, skill acquisition,
cash evolution and screening regime definitions are unchanged.
rho is a known scenario value, NOT an additional hidden stress
axis or a fitted coefficient. The joint support does not assign
a distribution to rho or model employer strategic response.
Only rho=1 and .85 are tested, both at H5 for a matched
duration comparison; no continuous threshold in rho is implied.

## 3. Career endpoints and utility

For a path let tau be the first period ending in career
employment (H+1 if never hired); let n_E be the number of
end-of-period career-employed states. Hire counts as a career
period; separation is not a career period even though the
worker may receive a reward in that transition. The new
path features are:

    E = I(S_H = E)                        terminal employment
    J = I(tau <= H)                       ever entered
    C = n_E / H                           occupancy fraction
    T = (H+1-tau)/H                       speed-of-entry score
    L = J-E                               entered but not terminal

T codes earlier first entry as better (one for immediate hire;
zero if never hired). H+1-H*T equals a *right-censored score*
for first-hire period, imputing H+1 for nonentry, NOT a
conditional-on-hire mean or survival estimate. C measures
end-of-period occupancy, not completed months, wages or tenure
at a single employer. J-E includes any nonterminal former
entrant, not just separations by cause. Re-entry affects E and C
but does not reset tau.

For each path E<=J, 0<=C<=T<=J<=1 and L=J-E. Those
inequalities hold in each world in expectation. We optimize
guarantees of E,J,C,T separately, and for each witness report:

    G_E = min_world E[ E ]; similarly G_J, G_C, G_T, G_U
    G_D = max_world P(ever distress)
    G_X = max_world P(terminal distress)
    G_R = max_world P(ever recovery)
    G_L = max_world E[L].

The maximization/minimization order matters: G_L is NOT
G_J-G_E. Each coordinate may have a different worst world.
The worst expected censored first-hire score equals
H+1-H*G_T, and guaranteed occupation slots equal H*G_C.
Utility U is the existing discounted normalized reward with
terminal reward from M26; it is not monetary income, and the
weight of career outcomes is illustrative. Distress is a
constraint under all objectives, including pure career ones.

## 4. Preference specifications

Let a vector of nonnegative weights sum to one on E,J,C,T,U.
For a public-history randomized policy pi, solve

    V(a) = max_pi sum_k a_k G_k(pi)
    subject to G_D(pi) <= .10.

For each E,J,C,T, two weights lambda=6 and lambda=Inf:
lambda finite gives a_k=lambda/(1+lambda), a_U=1/(1+lambda);
the career-only limit gives a_k=1,a_U=0. One additional
balanced specification at lambda=6 divides the career weight
equally across all four endpoints (each 6/28, U weight 1/7).
It is a weighted sum of separate worst-world minima,
not the minimum over worlds of a weighted within-world score
(the former is conservative). Equal weights across the career
scores are not an empirical preference estimate, and correlated
endpoints are not independent benefits.

The LP uses probability weights over deterministic public-history
policies. On a restricted master, separate hypograph auxiliaries
for each positive target weight and each world's appropriate
inequality; utility shifted by -20 for nonnegative auxiliary.
The distress constraints bind all admitted worlds. Dual multipliers
price the full public tree, not a sampled list of policies. A
restricted-master optimum upper-bounds the full-support optimum.
Full-support replay of the policy mixture yields a feasible lower
bound when the distress limit holds. The separator examines every
fixed world and each of the nine metrics; admit a worst violated
world for each positively weighted outcome and D (deduplicated,
deterministic order E,J,C,T,D,U). X,R,L diagnostic only.
Seeds are the exact union of prior M24, M25 and M26 master
membership by support; not selected anew to favour results.

The primary solver is the inherited base-R revised simplex. Degenerate
multi-auxiliary restricted masters can expose a singular pivot. A
diagnosed numerical basis failure invokes a deterministic checked-pivot
retry of the same row-generation LP; each candidate pivot must have a
nonsingular primal-feasible replacement basis. The unmodified primal/dual
certificate and independent global pricing remain mandatory. No objective
coefficient, constraint, cap, or fixed-world support is perturbed.

Bound calculation uses tolerance 1e-8 for feasibility/violation,
restricted master termination tolerance 1e-7, and outer
width 2e-7, 30 rounds at most. Distinguish numeric closure
from theorem of exact arithmetic. Neither alternate-optimum
witnesses nor first-action mixtures need be unique.

## 5. Reporting and cross-objective comparisons

For each lambda=6 objective, compare unnormalized score with
the guaranteed always-stop value S_H. Advantage is bracketed
by [7*lower-S_H,7*upper-S_H]. Call *material* if the lower
exceeds .001; *within tolerance* if the upper is <=.001;
otherwise unresolved. These are model-scale choices (not a
currency threshold). For lambda=Inf there is no utility
comparison. Cash cutoff is only first tested cash with possible
or certified material advantage and does not imply continuity
or monotonicity.

Pure career maxima have different witnesses. Per context,
compare the five saved lambda=6 policies against each of the five
lambda=6 objective systems; candidate's score computed from its
own full-support guarantees. If best value under target weights
is [l,u], candidate score s gives sacrifice [max(0,l-s),
max(0,u-s)]. Taking max across the five targets gives a bounded
worst sacrifice for that candidate. Eligible candidates have
lower bound <= minimum upper plus 1e-6; a uniquely best
candidate requires its upper +1e-6 below every other lower.
This is ONLY the finite set of saved candidates; it is neither
global preference minimax nor within-world regret. No universal
best strategy or optimal fabrication fraction follows.

Contrast two independently solved objective intervals by
subtracting opposite endpoints. At lambda=6 use unnormalized
advantage over each panel's own S_H; at lambda=Inf use normalized
endpoint maxima. Same-H duration and rebound contrasts measure
modeled sensitivity; cross-H comparisons use endpoints with
different horizon/denominator and must not be read as a common
calendar event. Positive/negative/within-margin decisions use
1e-6. All overlapping rho=1 E objectives at lambda=6 and Inf
are independently recomputed and compared with M26 intervals.

## 6. Verification and limits

A separate normalized-probability reference builds the public
tree, derives terminal career measures directly from complete
path labels, replays saved policies and root mixtures, scatters
the saved dual rows and independently prices all admissible
public-history policies. It replays every actual fixed
trajectory forward (rather than the grouped polynomial
coefficient evaluator) and checks extrema, selected
extremizers, admissions, incumbent intervals and termination.
Report replay has its own arithmetic and key coverage.
A finite scenario sensitivity is not empirical identification.
The extra state and objective dimensions do not fix underlying
source incompleteness, market feedback, real calendar duration,
risk preferences, household liquidity measurement, or
institutional constraints. No inference about the prevalence
or benefit of fabricating resumes, specific workers or firms
is made here.
