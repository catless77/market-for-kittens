# II-M15 — mathematical specification

## 1. Research question and custody

A fixed congested market is not a shrinking market. M15 asks whether truthful career-entry timing changes when **future vacancy demand is uncertain and nonstationary**. It preserves M13's persistent training/screening uncertainty and M14's common known-world full-menu oracle convention while adding an independent trajectory axis and a reversible bridge action. M14's prepared/installed manifests and complete payload matched at entry; selected source/data dependencies are copied under baseline and matched to the original manifest. No predecessor source changes. The model is constructed, not an actual labour-market prediction or a model of specific individuals/companies.

## 2. Observable contexts and hidden world

T=4 periods, three anchors from M13/M14 (low_heavy_J1_B20, high_heavy_J2_B26, low_heavy_J3_B26), initial cash 2,4,6 tokens in base panel (9 cells). Six cash4/6 base contexts overlap M14 central anchors exactly except for the newly available bridge action. Outside reward 0.18 and training cost 2 remain public and unchanged. Three short-runway sensitivity cells, each with cash2, have a weaker bridge (see below). Twelve public contexts total. Initial vacancy level J0 and screening budget B0 observed. No prior over hidden strategic admitted worlds, persistent training success p in {0.35,0.65,0.90}, screen pass multiplier in {0.75,1}, or trajectory.

Five trajectories defined by predeclared vacancy offsets from J0 (zero floor):

| Path | t1 | t2 | t3 | t4 |
|---|---:|---:|---:|---:|
| flat | 0 | 0 | 0 | 0 |
| early | 0 | -1 | -1 | -1 |
| late_deep | 0 | 0 | 0 | -2 |
| middle | 0 | 0 | -1 | -1 |
| pulse | 0 | -1 | 0 | -1 |

J_t=max(0,J0+offset_t). All share initial level; late_deep may reach zero. Middle and pulse have the same multiset, initial/final J, and total vacancy-periods but distinct timing. Pulse has a temporary rebound; the flat control and pulse prevent confusing all allowed paths with strictly monotone decline. No path probabilities. Path fixed at entry; not independently reselected each period. We retain all M13 admitted **initial-market** rival profiles/regimes and their structural deduplication (no-pure slices excluded as in predecessor); no new equilibrium for later vacancies. Rival counts, screening budget B0, wages, truthful application costs, and conditional job retention are constant within each world. No aggregate layoffs associated with contraction by design; job separations retain M13’s probabilities.

## 3. Exact queue at each vacancy level

For each original strategic environment, parameter pair and distinct vacancy level, reconstruct the source regime's weight/pass/flag vectors from its original primitives and perturb pass probability by the persistent screen scale. One quarter of lost pass mass becomes flagged rejection (as M12/M13). Add the focal to frozen rivals in the current truthful skill/action category. Compute the exact stochastic priority queue with current J_t and original B0, intake and evaluation costs. Divide expected focal-category hires/flags/screening by its count. The rejected outcomes include unflagged rejection remainder 1-hire-flag. Queue accounting retains original constraints. At J_t=0, no candidate is screened or hired in this queue, hence flag=0; applications still incur inherited worker cost. No mechanical multiplication of hire probability by vacancy ratio. Independent verifier uses the frozen forward-prefix queue (different from production backward recursion), compares every kernel, and checks initial-level equality with M13.

Joint world key path_id:parameter_id:source_environment within scenario. Across three anchor scenarios there are 120/240/360 joint worlds for J1/J2/J3 (720 total); 1,632 distinct context-independent vacancy-level/action/skill kernels cover used levels. Time lookup is through the world-specific J_t; path IDs are not exposed to hidden policies. No crossing worlds through time.

## 4. Search state, actions and information

Inherited public state (U/E/O/X unemployed in target sector / target job / permanent outside occupation / distress), L/H skill, evidence readiness, cash, ever-distress, recovery used, probe flag (no probes in M15). Named outcomes include truthful application hire, flag or rejection, genuine training success/failure, work stay/separate. M11/M13 reward, discount, terminal payoff, cash transitions and retention preserved. Added **bridge**: for U with cash>=1, spend one period in an accessible temporary outside occupation, earn assumed net cash increment and reward, remain U (no target employment), preserve existing skill/evidence, and may enter the target sector later. No concurrent training/search. Base bridge has net +1 cash token and utility reward +0.12; sensitivity bridge net0, reward+0.03. It is deterministically available at positive cash (strong assumption); no bridge at cash0, which follows inherited default/distress. Permanent stop consumes its inherited token and moves to absorbing O, then outside returns follow inherited model. Wait burns one cash token and receives original wait reward 0.05. Bridge is not merely a renamed wait: liquidity and utility differ, and a skill/evidence investment cannot be undertaken during that period. No bridge action for target-employed or distressed workers.

Three information conditions:

1. hidden: initial J0/B0 known, path and strategic/transition parameters hidden; all observed individual action outcomes inform later decisions.
2. current: in addition, before each decision actual current J_t is visible for free. Root current vacancy is same in all worlds. The next-period observation is appended to the preceding action outcome label (@J#), and its likelihood zeros inconsistent worlds. At t=4 no observation of t=5. No direct future path ID, no other hidden labels, no future information at earlier decisions.
3. revealed: complete trajectory known from entry, but original strategic environment and training/screening parameters remain hidden; solve separately for each path. This is a counterfactual upper information partition, not a realistic forecast. A single fully known-world oracle (all hidden quantities known) per world uses flex menu, common across every policy regime/menu.

Public-history trees retain all possible events with positive likelihood in at least one world. Production stores products of conditional likelihoods and vectorizes event expansion; reference independently uses normalized posterior vectors and predictive probabilities. Conditional mass of each action's child edges equals parent mass separately in every world. Outcome labels only reveal allowed current quantities (history states are not posterior beliefs). Pure columns choose an available action at each reachable public history; ex ante lottery independent of hidden state. An initial mixed action can strictly improve robust objective compared with every constrained root category; not a claim that actual workers should literally randomize.

## 5. Timing menus and objectives

Each of 12 contexts solves 8 hidden menus:
- legacy (M14 full truthful menu, no bridge); flex (legacy plus bridge);
- enter_now (root basic application); prepare_first (root train OR build);
- bridge_first, wait_first, exit_first (root corresponding action);
- no_exit (flex except permanent stop).

After first period all five root-restricted menus permit flexible adaptive actions. At the initial U,L,not-ready state and cash>=2, the five categories exhaust all flex root actions. Prepare category can itself randomize between training and evidence building. Thus comparison against best forced category allows adaptation and within-category lotteries, not a static four-period commitment. No_exit is not legacy; it permits bridge. Each context additionally solves flex with current demand observation, flex on each of five revealed paths, and legacy flat-only (counterfactual predecessor control). Total 15 pools/context, 180 pools.

Same robust guarantees as M14: e=min_w E_w, d=max_w D_w (ever-distress), u=min_w U_w, r=max_w (O_w-U_w) using common **flex** known-world oracle (including bridge); E terminal target employment; utility normalized four-period payoff, not lifetime salary. Objectives: maximize e under d<=0 (employment_zero) and d<=.10 (employment_ten), max u and min r with cap1 and E floor0, and max u with E>=.15,d<=.10 (mandate). All constraints hold in every world. Five decision cells/pool. A zero-distress witness always exists in this design: even legacy can exit; at cash2 root preparation can build then use bridge. A seed policy minimizing expected ever-distress must have zero D in every world because all worlds equally positively weighted only as a **column-generating weight**, not a decision prior. Verify existence numerically in every pool before solving.

Employment_ten's certified maximum lower/upper gives mandate viability (feasible if lower>=.15-1e-10, infeasible if upper<.15-1e-6, otherwise unresolved). No value LP for nonfeasible mandates. All other objectives have declared seed and solved. Numerical tolerance from M14; practical paired comparison epsilon=1e-6.

## 6. Sparse restricted master and global pricing certificate

M15's larger hidden banks require an efficient equivalent LP. For deterministic column pi, vector v_pi stores all per-world metrics (M11's nine and eight timing indicators below). With lottery lambda, v=sum lambda*v_pi. Each problem maximizes one hypograph z + shift under sum lambda=1, lambda>=0, z>=0:

D_w(v) <= cap,
-E_w(v) <= -floor,
for employment: z - E_w(v) <= 0, shift=0,
for utility: z - U_w(v) <= 20, shift=-20,
for negative regret: z - U_w(v) <= 40 - O_w, shift=-40.

Shifts valid by frozen finite utility range (-20,20). Every inequality references exactly one world-metric column. Rather than materialize enormous constraint-by-metric dense A, store its metric index and +/- sign; build restricted A*V^T by indexed gather. Scatter dual sums into pricing weights independently by index. The test suite compares the sparse operator, RHS, aux, shift and dual-scatter vector against M14 dense specification across 18 analytic cases. Master row constraint generation from M13 unchanged; lift omitted row duals as zero and check full relaxed master.

After restricted LP, ensure all non-equality duals nonnegative and total target auxiliary multiplier >=1; construct full metric pricing weight w=-A^T y. Use Bellman pricing over *all* available deterministic history policies with mask depending on t and menu. Set free equality multiplier to price + 1e-9(1+|price|); bound y·b+shift holds globally. Replay support mixture for lower bound, require gap <=1e-7. Independent verifier reconstructs each inequality row individually, scatters dual to metric weight by explicit iteration, checks primal feasibility and full global price using separate normalized-reference tree. This certifies the finite policy optimum within numerical tolerances, regardless of omitted generated columns. Sparse correspondence does not justify a general solver speed/scaling claim beyond executed cases.

## 7. Additional timing witnesses

Terminal path indicators apply1..apply4 and never_apply partition sample paths by first actual target-sector application (basic/evidence), and sum to 1 in every world. bridge_ever means a bridge action occurred at least once. train_before and build_before mean genuine training/evidence-building occurred *before first actual application and an application did occur*, respectively; neither counts preparation followed by never applying. They are probabilities over each policy/environment, not time-independent assumed rates. Existing O/H/V (terminal outside, high skill, evidence ready) retained. Public root action mixture is identical across worlds because root observations coincide. Path-specific min/max metrics over original strategic/parameter ambiguity; joint objective still worst across all paths. Selected witnesses can be nonunique; timing distributions should not be read as uniquely optimal behaviour.

## 8. Information and counterfactual transfer

Full path disclosure scalar regime optimum = min of per-path optimal scalar bounds, objective being E, U, or negative regret, under same all-world constraints. Feasible only when all paths meet mandate. Current observation is nested between hidden and full path revelation. Do not equate exact current capacity with knowing hiring chances or trajectory. Nested menus and information yield paired interval [new lower - old upper, new upper - old lower]; strict gain if lower>1e-6, no material gain if upper<=1e-6, unresolved otherwise; feasibility rescue only if previously certified infeasible and new policy certified. Best root category comparisons take max of individually optimized lower and upper among feasible categories (no unresolved categories in canonical results). Flat path alone is a smaller uncertainty counterfactual, not a nested information condition on the complete bank.

Replay each selected flat-revealed flex mixture unchanged into the hidden-all-path graph, preserving all action rules and lottery weights, no world-conditioned switching or off-support completion. Transfer fails closed if a reached history has no rule or source rule coverage differs; no invented fallback. Compare flat subgroup metrics exactly to original. Then evaluate actual guarantee, cap/floor and value loss against full robust optimum; constraint-violating witnesses not compared as admissible. All 54 available flat objective witnesses replayed; 6 flat mandates unavailable, no support-blocked transfers. A failed transfer does not prove all static-optimized policies fail, because optimal witnesses can be nonunique. Compare middle vs pulse conditional optima at equal aggregate capacities, not claim causal effects in actual markets.

## 9. Tables and independent verification

15 core CSVs:
- demand: scenario/path_id/t, J and budget; kernels: scenario/base_environment/vacancies/skill/action with queue masses/slots/applications/intake; worlds: scenario/environment + demand/key/source parameters;
- oracle: context_id/environment, path_id/full-flex oracle, legacy_flat_optimum for flat only (used for M14 correspondence);
- pools: context_id/information/group/menu, history nodes/actions/edges/worlds;
- solutions: pool keys + objective/cap/floor; status, lower/upper/gap, actual E,D,U,R (positive distress/regret);
- certificates: solution key, global price/iterations/master columns; dual: solution key/row RHS and multiplier; support: solution key/column lambda;
- columns: pool keys + column/environment, all 17 metrics and initial action probabilities; rules: pool keys + column/t/path, public state/action;
- path_metrics: solution key/path_id, worst E,D,U,R and timing min/max; first_actions: solution key/action, probability;
- transfers: context_id/objective, status, transferred guarantees and violation of original 15%/10% mandate diagnostic for every replay (actual optimization constraints classified separately); transfer_path_metrics: context_id/objective/path_id, same path metrics.

Six derived tables:
- timing_comparison (hidden constrained menu→flex); best_first_category (root partition→flex); information_comparison (hidden→current→fully path-revealed scalar optima); path_order (middle/pulse revealed comparisons); transfer_comparison (score, feasibility, certified loss of flat witnesses against flexible hidden benchmark); timing_summary (min/max timing metrics across paths for hidden/current flex).
No value rows for infeasible mandate; status rows always present. Core verifier reconstructs demand design, bank, kernels, initial queue M13, graph counts, fully known-world oracle using independent Bellman prices, columns/support/value/gap/dual, timing metrics, transfer literal policies and all required domain coverage. M14 correspondence checks six central cash4/6 flat legacy cases: 0/10% distress-cap employment optimum and 15/10 mandate status/value, and legacy known-world oracle per world; regret convention changed to flex oracle so not compared to M14's legacy regret. Reports independently reconstructed; analytic tests and semantic corruptions test distinct seams; clean full execution compares all 21 CSVs byte-for-byte. Numerical certificates, not formal real-arithmetic proofs.
