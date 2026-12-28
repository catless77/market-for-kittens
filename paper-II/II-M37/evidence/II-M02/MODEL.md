# II-M02 — model specification

## 1. Units and relationship to M01

Three candidate packages indexed by a = P (passive truthful), V (active truthful and verifiable skills), F (inaccurate employer-facing claim as an abstract class); the action mix is fixed in each constructed scenario. World W1 or W2 fixes group conditional rejection q_a and retention r_a and the preliminary pool fraction p0_a. With N_a >= 0 candidates as a deterministic divisible mass, E_a = N_a p0_a is the reachable pool (NOT a verified skill, applicant-selection or callback measure). Each mass element has at most one screening opportunity; at most one job start; the H0/H1 endpoint definitions of M01 remain. In the baseline fixture N_P=N_V=N_F=100 and total reachable mass is 69. Neither the 300 hypothetical entrants nor fractional allocations are actual individuals observed or an integer-market stochastic expectation.

Opportunity eligibility, group priority, actual accuracy, skill and retention are distinct. No individual applicant score, plausible deception tactic, employer policy or real group composition is estimated. Holding q,r fixed within each stratum under changes in weights and reach suppresses selection within strata; a substantive empirical model would need to justify or change this restriction.

## 2. Capacity allocation

Let J >= 0 be finite available vacancy capacity in mass units, w_a > 0 a relative priority parameter. Define a cumulative capped screening schedule

    x_a(lambda) = E_a min(1, w_a lambda), lambda >= 0.

Each x_a is nonnegative and at most E_a. The weights are arbitrary scenario values. A common positive scaling of all weights merely rescales lambda, not outcomes. This deterministic weighted rationing is a modelling choice, not a market equilibrium, employer utility maximum or an empirical matching function.

Two different allocation and screening protocols:

- **No refill.** gamma_a = 1. One opportunity reserves one slot; rejection leaves that reserved slot unfilled. Cumulative capacity charged C(lambda) = sum_a gamma_a x_a(lambda), target min(J, sum E_a). Hence screening mass is at most J and realized starts can be smaller.
- **Refill.** gamma_a = 1-q_a. Rejected mass releases capacity and other reachable mass can be screened, without repeat screening of the same candidate. C(lambda) = sum_a gamma_a x_a(lambda); charged mass equals realized starts. It is a frictionless deterministic fluid limit, not a stochastic queue, and may entail more than J screening attempts. Screening time/cost, recruitment budget constraints, non-instantaneous refill, recruiter mistakes and uncertainty about eventual realization are not optimized.

Policy convention at J=0: screen nobody even if certain rejects impose zero charge. For J>0, when J strictly exceeds total charge available, exhaust all reachable mass. Otherwise take the first lambda attaining J (including equality, so a remaining zero-charge tail need not be screened). If all available charges are zero and J>0, the pool is exhausted; no vacancies are filled. This rule resolves plateaus of C(lambda).

Existence: C(lambda) is continuous and nondecreasing from zero to sum gamma E; on each segment partitioned by 1/w_a it is affine. The production implementation computes exact-in-real-arithmetic interpolation between successive knots. Independent reference in tests/oracle.R inverts the cumulative charge using bisection. The implementation uses double arithmetic and relative tolerance for conservation. Tiny negative residual unfilled or unused capacity from rounding is set to zero **after** conservation checks.

## 3. Outcome masses and payoffs

For each action class:

    no opportunity = N_a - x_a
    rejected       = x_a q_a
    starts H_a     = x_a (1-q_a)
    not sustained  = H_a (1-r_a)
    sustained R_a  = H_a r_a

The four terminal classes sum to N_a. H_a <= x_a and R_a <= H_a. Starts sum to at most J in either protocol. Aggregate unused charged capacity is J - C; aggregate unfilled vacancies are J - sum H; these differ under no refill. With refill, charged capacity is actual screened-and-started mass.

For N_a>0, allocated opportunity probability is x_a/N_a; sustained probability is R_a/N_a. Pass these into the preserved M01 objective function. Zero cohort yields zero masses and undefined per-capita utility (NA) in the core. The canonical fixtures use positive cohorts and report constructed_net utility with inherited M01 branch valuations and fixed costs/skill terms. All intervention costs are held unchanged in these mechanistic comparisons, so differences are NOT complete welfare or cost-benefit effects. No refill cost enters employer welfare; the optional average candidate net utility is not total social welfare.

## 4. Analytical propositions

1. **Slack M01 bridge.** If capacity is greater than sum E, both protocols exhaust the pool, x_a=E_a. Then H_a/N_a=p0_a(1-q_a) and R_a/N_a=p0_a(1-q_a)r_a, exactly M01. The canonical J=100 is slack for all baseline cohorts. m01_bridge.csv verifies opportunity, sustained probability and constructed net utility against exact M01 outputs for both worlds and policies.

2. **Uniform opportunity stress as special case.** If all w equal, every x_a/E_a has the same multiplier (min(1,J/sum E) without refill; min(1,J/sum gamma E) with refill when total charge is positive). This is M01's common positive scale; relative sustained probabilities do not change under positive scaling. Unequal weights and different cap-saturation points are sufficient for relative rankings to change, even while q and r are held fixed. This is a conditional existence illustration, not an observed ranking shift.

3. **Fixed-pool priority displacement.** With no refill, sum x=min(J,sum E) is independent of the weights. Under matched priority changes, Delta x_focal + Delta x_others = 0. If every group has the same q, total starts are also unchanged. Heterogeneous q and r mean aggregate starts and retention can change due to the composition of screening mass, despite unchanged total opportunities. This is vacancy utilization, NOT creation or destruction of the exogenous J job slots.

4. **Fixed-input refill comparison.** For every lambda, cumulative refill charge <= non-refill charge. For the same J, the refill schedule therefore weakly extends screening mass in every stratum (including boundary conventions above). As 1-q and r are nonnegative, starts and sustained mass weakly increase in each stratum. This is by construction with unchanged q,r,w,E and costless frictionless additional screening, not an unconditional recommendation for real employers. In particular candidate utility need not always increase under arbitrary branch valuations, and employer/aggregate social cost is omitted.

5. **Reach versus retention.** Increasing E_V without reducing other E increases sum E and possible starts at slack capacity, but at binding no-refill capacity total screening mass cannot increase. Expansion of reachable pool is not by itself actual skill improvement. Increasing r_V at fixed p0,q,w leaves screening and starts exactly unchanged and changes only V sustained mass. The joint reach-retention condition may be nonadditive. The scenario constants are artificial and no intervention's feasibility or efficacy is inferred.

## 5. Continuous ranking frontiers

For every canonical world/intervention/policy, all E and gamma positive. Each knot in lambda corresponds to a charged capacity J_k. On each closed nonempty interval [J_k,J_{k+1}], x_a(J) and thus pairwise participant sustained-probability difference D_ab(J) = R_a/N_a - R_b/N_b are affine. Given endpoint values d_l,d_h, when signs differ, the tie is

    J_tie = J_l + (J_h - J_l) * (-d_l)/(d_h-d_l).

Also record left/right ties, all ties, no ties, and the constant slack tail. Shared segment-boundary ties may be represented in both adjacent rows; they are not independent events. ALL_TIE has NA tie_J because no unique value exists; SLACK_ALL_TIE similarly. No grid frequency is an estimate. A tie is pairwise, not necessarily an all-strategy maximizer. The pure core handles zero pools or certain rejection, but generator restricts its analytical frontier table to positive E and gamma to avoid silent treatment of zero-charge segments.

## 6. Interventions and measurement

Exactly matched constructed interventions: reference weights all 1; priority-V doubles w_V only; priority-F doubles w_F only; V_reach adds 10 percentage points to p0_V; V_retention adds 5 points to r_V; V_reach_retention combines the last two. F and other class probabilities are unchanged in each. The labels describe exogenous parameter changes, not actual behavioural effects. These constants were selected to demonstrate distinct composition and capacity mechanisms, not calibrated or optimized. Two worlds are retained from M01. Capacity points are 0,10,20,30,40,50,57,60,70,80,100, merely grid displays (including two analytic crossing witnesses), with continuous roots separately checked.

No paper-I survey, employer report, mentoring count or private data anchors any number. Real-world calibration would require aligned person-level reach and screening funnel, unique vacancies and job slots, chronological offers/rejections/replacements/starts, within-stratum sorting, common job-duration horizon, independently measured skills and claims accuracy, recruiter workload and costs, and intervention or credible counterfactual design. Actual selection and equilibrium require employer beliefs, screening and applicant strategy response; candidate availability and total J are exogenous here. No fabricated résumé experiment with real unsuspecting employers is proposed. Ethical design must account for affected participants and rights.

II-M03: define truthful verifiable signals separately from underlying skill and from inaccurate claims. Model employers' information, updating and optimal screening choice with both missed inaccuracies and false rejection losses. Establish what induced differences (if any) warrant changing priority and screening inputs. Do not equate group membership with deceit or actual enforcement. Subsequent model stages must maintain the capacity and M01 slack bridges.
