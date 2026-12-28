# II-M16 model specification
Version 0.16.0-II; 2026-12-28. Kedi Nekovič research project.

## 1. Scope and inherited design

M15, in baseline/m15/MODEL.md, is the governing specification for the tagged individual's finite-horizon career-entry problem. M16 modifies only the period-specific application kernel. All primitive wages, effort, applicant types, screening capacity and technology, transition and utility accounting, terminal rewards, cash constraints, outside and bridge options are inherited. The focal low-skill novice can become high-skill by training, invest in evidence, apply truthfully, wait, bridge, stop, work or recover as M15 allows. Background categories include abstract inaccurate claims; they are not focal actions.

The declared design uses three M15 strategic anchors, J1/B20 low-heavy, J2/B26 high-heavy, J3/B26 low-heavy, at cash 2 and 6, six contexts k001–k003 and k007–k009. It retains all five M15 paths (flat, early, late_deep, middle, pulse), all six persistent training/pass parameter combinations and all selected source rival profiles. For tractability, cash 4, weak-bridge stresses, forced first-action menus and the public-current-capacity/path observation alternatives are not re-run. Only the hidden-demand, flexible focal menu is used. Source and parameter selection are inherited, not fitted to a result.

Each source profile describes N applicants in a static predecessor pure equilibrium. One low-type candidate is removed, as in M11–M15. The remaining N−1 background competitors are a fixed-size vector n of eight category counts (two skill types × out, basic, evidence, inaccurate). The source selection is not a claim that the stressed, focal-excluded market itself is initially a stage equilibrium. In particular persistent pass stress may disturb it. Out is a stage participation category, not permanent departure. Skill counts are time-invariant in the background; hires do not deplete the background cohort. The background models a repeated cross-sectional competition state, not individual careers or entry/exit of real workers.

## 2. Stage game for the background

Let J_t be current vacancies, B be screening budget, g one of the four inherited employer regimes, and n the background profile. Let X be active category counts; for active category a let w_a be exposure weight (not wage), p_a pass probability, f_a flag probability, ell_a intake load, tau_g evaluation tokens and e_g evaluation cost. A persistent source technology stress may equalize exposures/intake or alter screening, and M15 scales pass probability by rho and adds (1-rho)p_a/4 to flags. These apply to all regimes and background/focal categories. Retention for inaccurate categories is interpolated by source lambda as in M10; truthful retention is unchanged.

Screening draws distinct candidates sequentially with probability proportional to remaining count times weight. It stops after J_t hires, available evaluations, or no candidates. Evaluation capacity is floor((B - intake_tokens * sum(X*ell))/tau_g), clipped at zero. Let S_a, H_a, F_a be expected screens, hires and flags; H_a = p_a S_a and F_a = f_a S_a. At zero vacancies no screening occurs; intake still costs resources. This is the inherited queue convention.

Write W for wage, delta for static second-flow discount, r_a retention, c_a category effort, P_a productivity, l_w and l_f separation losses, k_w worker flag loss, k_a employer true/false flag loss, k_i intake cost. An occupied active category's stage private payoff is

    u_a(n,g,J) = [H_a(W + delta*(r_a*W-(1-r_a)*l_w)) - F_a*k_w]/X_a - c_a.

Out payoff is zero. Absent active category payoffs are undefined at n; a deviation is evaluated at a new profile where the destination is occupied. Evidence effort is the inherited slice cost. Employer stage payoff is

    Pi(n,g,J) = sum_a [H_a(P_a-W+delta*(r_a*(P_a-W)-(1-r_a)*l_f)) - F_a*k_a]
                - k_i*sum_a X_a*ell_a - e_g*sum_a S_a.

These are two-flow static continuation payoffs, not the focal's four-period dynamic utility. Positive gains are model consequences, not behavioral estimates. Employers can switch without switching cost and are assumed to know these primitives; background workers use the same myopic objective.

## 3. Bounded strategic feedback

Define shock activation A_t = 1 if any vacancy level in periods 1..t differs from J_1. It is latched: a rebound does not deactivate the process. All rules share exactly M15's initial profile and regime and have identical paths before activation; the flat path never adjusts. This restriction isolates post-shock adjustment but does not assert no real adjustment in stable labour markets.

Worker operator W(n,g,J): enumerate every occupied category a and every distinct destination b of the same skill type (out included). Recompute the queue and payoffs in n' = n - e_a + e_b. Gain is u_b(n',g,J) - u_a(n,g,J). The best positive gain is max of zero and these values. If it exceeds tolerance epsilon=1e-8, choose the first candidate in category order (L_out, L_basic, L_evidence, L_inaccurate, H_out, H_basic, H_evidence, H_inaccurate), source then destination, within epsilon of the largest gain and itself strictly above epsilon. Otherwise retain n. This simultaneously enforces type conservation and at most one move.

Employer operator G(n,g,J): evaluate Pi(n,g',J)-Pi(n,g,J) for every inherited regime, including incumbent. If the best gain exceeds epsilon, choose the first regime in inherited config order within epsilon of it and strictly above epsilon; otherwise keep g. Apply at most one change.

At each activated period apply one of:

- frozen: no adjustment ever;
- worker_first: W under incumbent g, then G at updated n;
- firm_first: G at incumbent n, then W under updated g.

The final profile and regime carry into the next period. Nonactivated periods and frozen control preserve the state. Both actors respond to current J and carryover state, not future vacancies or realized focal outcomes. No realized aggregate random outcome updates the background either. The rule is persistent within each world.

Post-update compute maximum nonnegative unilateral worker gain and nonnegative employer gain, recomputing counterfactual queue where needed. A stage is locally stationary when both are <= epsilon. This is a local pure-stationarity test for the *background-only static game*, not an equilibrium for the repeated game, an optimization equilibrium including the focal, or a proof of convergence. One operator can undo the other's optimality; update order may matter. Even a stationary stage can cease to be stationary upon a new shock.

## 4. Focal application and information

After background adjustment, insert one tagged applicant into the chosen truthful active category (low/high × basic/evidence), and recompute the finite queue with N people. Tagged hire, flag, and screen probabilities equal the aggregate category counts divided by post-insertion category size; reject is 1-hire-flag. Focal possession of verifiable evidence and liquidity gate actions exactly as M15. Retention is the inherited truthful skill-specific transition. Background does not observe or react to the focal action, application outcome, skill change, or separation. This one-way coupling is not a Nash solution of both sides including the focal.

A world is (source rival environment, persistent parameter pair, demand path, feedback rule). 720 M15 worlds are replicated under three labels (2,160 world rows across scenarios); pre-shock and flat coordinates intentionally coincide. Within a context (360/720/1080 joint worlds depending on anchor), the focal knows only public context and their own action/outcome history, not demand path, rule, training probability, or source regime. Conditional-rule pools reveal just the feedback rule; the joint pool reveals none. No priors or frequencies over worlds and no independent redrawing between periods. The conditional rule oracle for utility regret is still the known-world optimum with the common flexible menu.

## 5. Robust optimization

Over randomized mixtures of deterministic four-period history policies, retain M15's two terminal events E (target-sector employment at horizon) and D (ever financial distress). Let U be discounted utility and R worst regret relative to known-world utility optimum. Objectives are max min E with max D <=0 or <=0.10, max min U, min max regret, and max min U subject to min E>=0.15 and max D<=0.10. Utility/regret unconstrained cases use D<=1. All robust inequalities are world-wise. Mixture weights are ex ante policy lotteries, not observed population fractions or guarantees for individual deterministic columns.

Use predecessor sparse master LP with global deterministic pricing by backward recursion on public-history tree. Production stores terminal features and likelihood separately, applying a factored terminal weighted sum rather than expanding the world-metric tensor. Independent reference reconstructs a normalized history tree, forward-prefix screening queue, all transition paths, optimal pricing and policy replay without importing M16 production. Global dual price and support certify each interval to inherited tolerance 1e-7. Mandates are attempted only if the employment-ten phase witnesses feasibility, and rejected only if its upper bound falls below the mandate by inherited margin.

Nested information claim: joint admissible policy is constrained over a superset of every conditional rule pool; its value cannot exceed the minimum conditional rule optimum (using negative regret for maximization). A free rule disclosure at entry permits separate rule-specific policies. Feasible disclosure requires all conditional pools feasible; the guaranteed disclosed-rule objective is their minimum. The paired difference between one responsive-rule optimum and frozen optimum is a conditional model contrast, not an identified causal effect. Transfer replays selected frozen-support rules literally over joint histories; if a reached history has no rule or any mismatch, report off-support unresolved, do not invent continuation. Transfer floor/cap violations describe that selected mixture, not every frozen optimizer.

## 6. Output tables

World keys always include scenario. Trace and application kernels use (scenario, environment, t); kernels additionally use (skill, action). Environment is feedback:path:parameter:source_environment. Demand has (scenario,path_id,t). Trace stores initial regime, final regime, before and after category vectors, activation, worker from/to, strict selected gains for each move, post-update residuals and stationarity. Gains for an inactive/no-move operator are zero, while residuals measure the available deviations even in inactive states.

Oracle uses context and environment. Pools/solutions/certificates/dual/support/columns/rules/first_actions follow M15 format with group=feedback rule or joint, information=hidden, menu=flex. Path and rule metrics reduce the feasible support mixture over each corresponding subgroup. Transfer tables reproduce source policies and path metrics; the inherited mandate_violation field always measures shortfall against 15%/10% as in M15. The report's transfer_cap_excess and transfer_floor_shortfall instead use each actual objective's cap/floor. feedback_comparison is a keyed contrast, adjustment_summary counts stage changes and residual classification, order_comparison pairs the two responsive states by base world/path/period. These counts are not sampling frequencies.

All source tables and gates use local, manifest-bound inputs. No field estimates are imported. Empirical calibration, income heterogeneity, dynamic beliefs, switching costs, simultaneous moves, market entry, hiring depletion, persistent realized background outcomes, endogenous labour demand and feedback from the focal remain open.
