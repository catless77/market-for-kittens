# The Market for Kittens VI — Game of Mentors
## VI-M04: Delegated mentoring, placement effort and compensation triggers

2026-12-30 | Conditional methodological milestone | Not an empirical evaluation of 2R or individual mentors.

### 1. Research question and prior result

M03 showed how quality-driven referrals compete with direct acquisition in a dynamic, finite, capacity-limited market. M04 asks whether delegation changes the payoff/skill tradeoff (H4) and whether compensating providers at enrollment, offer, paid start, retention or audited skill gain changes effort and financing incentives (H5). We explicitly distinguish the founder, the person doing the actual teaching, and the marketing signal. Delegation can be productive specialization. We do not classify people based on the word “buddy”, referrals, YouTube, or a particular fee contract. Soft skills can be valuable, including placement; technical and pedagogical inputs differ.

The prospective DESIGN.json and exact physical/economic/action rosters were hashed before evaluating payoffs. Main effects, extension, matched-value and common nominal fee banks are separate. No mentor table records, identities, reviews, actual mentoring hours, salaries, contract prices or real hiring probabilities were used. All masses, parameters, prices and costs are synthetic, in model units.

### 2. Mechanism

Two symmetric providers choose a fixed policy for four cohorts. Each has a unit discretionary owner time budget. Acquisition x divides into promotion and information x/2 each. A share z of residual goes into placement, v=z(1-x). In the supervised team policy, one quarter of residual after placement is supervision h; the rest L=1-x-v-h divides into teaching L/2, hard-skill practice L/4 and guidance L/4. The inherited fixed founder capacity baseline 4 is accounted for as additional contracted teaching time 4/e; the variable time budget alone is not total contracted hours. We separately cost that infrastructure and delegated hours. Founder capacity 4+eL/2, team capacity 8 if hired. Hiring adds a fixed commitment; actual learner allocation depends on demand, so contracted and utilized hours differ.

Founder quality combines technical practice, pedagogy/guidance and information effort, q_F=1/4+theta_F*7L/16+3L/16+xL/2. Delegate baseline quality depends independently on technical level and pedagogy, q_T0=(1+2*theta_T+phi_T)/4; supervision adds sigma*theta_F*h*(1-q_T0). A high-competence team or sufficient supervision may outweigh owner effort loss. Attraction uses either founder-only signal or disclosed capacity-weighted mix; this is a stylized information channel, not an observed misrepresentation or guarantee of perfectly observed delivery. A founder-first allocation sensitivity distinguishes planned signal from realized mix. Skill mass Z is actual founder/team admissions weighted by actual skill fractions. Referral stocks update from delivered skill in the quality regime; off is a placebo. Main scenarios compare constant and shrinking contact demand, with referrals reallocating fixed market contact mass; capacity binds and the idle outside option remains available.

Placement effort affects offer and paid-start probabilities independently of taught skill. For a learner in a group with skill fraction q, unit-climate offers are 1/8+q/2+3v/8; starts conditional on offer are 3/4+v/8; retention conditional on start is 1/2+q/2. A climate multiplier 1 or 1/2 scales the hiring pipeline once, not every stage, and never changes admissions or skill directly. Deterministic fluid masses avoid simulation seeds; they are not estimated career success probabilities. The audited-skill trigger assumes a perfect timely measure of Z. Actual audits may be noisy, gameable or costly, which is outside this milestone.

Contract trigger events and lags (cohort-relative): enrollment N,+0; offer O,+1; paid start A,+2; retention R,+3; skill Z,+1. Face fees in the matched-price bank give equal expected discounted receipt per admission **at one reference policy**, q=7/8,v=0,climate=1 (rates 1,9/16,27/64,405/1024,7/8 respectively). Fees stay fixed across all other contexts including a hiring shock. This is not equal revenue across policies, actual pricing, or a claim that providers offer such contracts. The headline sensitivity holds face fee=1 across triggers, deliberately not PV-neutral. Cost 2+wage*d+h paid at start of cohort; charge 2x is an economic opportunity cost, not a second cash payment. Discount 0.9 per cohort. Full-tail payoff includes every due receipt, including after cohort 4, with no terminal referral asset. No insolvency is imposed when computing the game; minimum initial cash required before end-of-period receipts diagnoses financing separately.

### 3. Complete design and qualification

- Main 128 physical contexts: 2 acquisition-signal weights, 2 founder productivity levels, 2 delegate technical levels, 2 pedagogical levels, 2 disclosure rules, 2 referral channels, 2 demand trajectories.
- 96 one-factor extensions on 32 quality-referral/constant-demand contexts: reduced founder technical skill, zero supervision efficacy, founder-first assignment; 224 total.
- 14 canonical actions; 43,904 ordered physical profiles; 175,616 own-indexed cohort rows, other player exactly the transpose.
- Each physical context × 2 team wages × 2 hiring climates × 5 contract triggers = 4,480 matched cells; 320 headline-fee cells, total 4,800. 940,800 ordered payoff profiles. Main primary interpretation uses the 2,560 main matched cells, not pooled sensitivity data.
- All pure NE evaluated in solo/no-placement, solo, no-placement and full menus; 19,200 cell-menu summaries and 21,483 ordered equilibrium profiles across all banks. A profile is included if neither player has a strictly profitable unilateral deviation over that menu; ties kept, orientations kept. Full menu has no pure NE in cells 1883 and 3963 (one main and one extension), and these are missing for strict NE comparisons, not replaced by a hypothetical outcome. No mixed or adaptive strategies solved.
- Independent second implementation checks exact primitive, cohort, cash, payoff, equilibrium, summary and fixed-comparison/witness records, not just totals; 3,136, 175,616, 940,800, 21,483, 19,200, 14,400, 29,318 respective rows. Challenge suite checks 3 all-main fixed aggregates, 3,840 climate placebo menu pairs, 9,600 solo-only irrelevant-team-factor records, 16 H5 paired families ×12 metrics and five reference normalization identities. Ten targeted output mutations rejected. M03 prior limit: 16 matched contexts, 576 exact cohort profiles, 144 exact discounted profit correspondences on the inherited action subset; earlier M00–M03 bytes pinned.
- Aggregation over all fixed-rival comparisons (same x,z,rival for delegation and supervision, same x,mode,rival for placement), and all equilibrium ranges. Comparison up means every alternative NE value is above every baseline NE value (strict disjoint intervals); down is converse; equal_singleton, overlap_or_touch, and missing separately reported. All cases remain in denominators. Counts are scenario-bank counts, not sampling frequencies or estimates of real-world probabilities.

### 4. H4: Delegation is not one strategy

Fixed-rival comparisons, main matched bank (2,560 cells × 70/56/84 comparisons):

| Intervention | Comparisons | Profit increases | Profit increases, skill rate falls | Profit increases, total skill falls | Profit and total skill increase |
|---|---:|---:|---:|---:|---:|
| Add unsupervised team | 179,200 | 27,483 | 549 | 54 | 27,429 |
| Add supervision to existing team | 143,360 | 55,286 | 0 | 0 | 55,286 |
| Reallocate residual to placement | 215,040 | 89,050 | 89,050 | 89,050 | 0 |

Counterexamples coexist even at identical enrollment compensation, acquisition, rival and market. Cell 0001 (low delegate technical/pedagogical levels 1/4,1/4) versus cell 0321 (technical level 1, same pedagogy): founder proxy, eta=0, e=8, no referrals, constant contacts, team wage=1, climate 1/2. Own action 6→7 (x=1/2, z=0, solo→unsupervised team), rival 0, four cohorts.

| Own outcome (rounded for readability) | Solo | Low-tech team | High-tech team |
|---|---:|---:|---:|
| Admissions N | 24.00 | 29.66 | 29.66 |
| Skill rate | 0.6875 | 0.5446 | 0.7589 |
| Total skill Z | 16.50 | 16.16 | 22.51 |
| Discounted economic profit | 10.317 | 11.746 | 11.746 |
| Required initial cash | 2 | 3 | 3 |

Same acquired capacity, price and immediate revenue; radically different learning results. This is an existence counterexample, not a claim that this profile is an equilibrium or that the low-competence state corresponds to any real mentor. Under enrollment compensation a low-competence team can increase profit while *both* skill intensity and total skill deteriorate; competent delegation can increase profit and both learning measures. Adding a team does not automatically pay: 151,717 of the 179,200 fixed-rival comparisons reduce profit. Supervision is similarly not always profitable; in 88,074 comparisons it reduces profit. Its favourable observed tradeoffs depend on the assumed supervision technology, so zero-efficacy extension matters. A profit increase under supervision need not mean positive profit.

The full vs solo menu comparison gives stricter market evidence: among 2,560 main matched cells, total-skill ranges strictly rise in 58, strictly fall in 12, are an equal singleton in 2,288, overlap/touch in 201, and one lacks pure NE. Skill rate rises strictly in 35 and falls in 28, with 208 overlaps, 2,288 equal, one missing. Thus delegation frequently does not enter the equilibrium under this menu/cost bank; it is not predicted to dominate. Higher delegate technical competence (1/4→1) strictly raises equilibrium total skill in 60 of 1,280 paired cases but lowers it in 12: endogenous effort/selection can overturn a direct technological improvement. Higher pedagogy, different visibility and higher wages have both signs in some equilibrium comparisons. All axes and extensions are reported in summary.json; solo-only menus are unchanged by team-specific parameters. The shape of disclosure response is model dependent, not a policy verdict.

### 5. H5: Compensation triggers change what providers optimize

Compare enrollment compensation to the four alternatives while holding physical context, wage, climate and price rule fixed. At matched reference value, there are 256 pairs for each trigger and climate in the main bank. Strict joint counts (all alternative pure NE have higher mean actual placement v AND lower Z than all baseline pure NE):

| Compensation transition | Climate 1 | Climate 1/2 |
|---|---:|---:|
| Enrollment → offer | 40 / 256 | 120 / 256 |
| Enrollment → paid start | 122 / 256 | 183 / 256 |
| Enrollment → retention | 10 / 256 | 0 / 256 |
| Enrollment → skill | 0 / 256 | 0 / 256 |

This is a non-universal effect: paying upon getting a job offer or paid start *can* reward placement at the expense of skill. A paid-start contract is not inherently bad; there are also gains, ties and overlapping ranges. Under full hiring climate the paid-start trigger has 22 strict total-skill gains and 123 losses; under half hiring climate 16 gains and 183 losses (one missing pure NE). Retention has strict skill-rate gains in 94/256 at climate 1 and 120/256 at climate 1/2, but strict total-skill losses in 39 and 65 respectively; it is not guaranteed to maximize total human capital. Skill payment has strict total-skill gains in 56/256 and losses in 4/256 at either climate, with 145 equal and 51 overlap/touch. These counts are not comparisons of individual learner welfare. Skill rate and skill mass can move in opposite directions. The event equations embed a skill/placement tradeoff; placement could instead increase durable skill in a different technology (e.g. realistic workplace learning) and we have not modeled that case.

A transparent fixed-rival witness: offer-payment cell 0002, own action 0→3 and rival 0, no acquisition change, no team, same 16 admissions. Reallocating half discretionary effort to placement changes Z 14→9, unit-climate skill rate 7/8→9/16, actual offers 4.5→4.75 and actual paid starts 3.375→3.859375, while discounted economic payoff rises 0→3439/9000. Retained mass actually falls. The example is not an equilibrium claim. A full-menu NE witness is 0001→0003 (same physical/wage/climate, enrollment→paid start): unique pure equilibrium mean placement 0→1/2, total skill 11583/376→18; total admissions 2106/47→32, skill rate 11/16→9/16; retained mass also falls. This even shows that an incentive to seek events does not guarantee more total events at market equilibrium.

Headline nominal-fee sensitivity (32 pairs/trigger/climate, main quality-referral constant-demand wage 1 subset): joint placement↑/Z↓ in 16/32 for offer and 32/32 for paid start in each climate; zero for retention and skill. No matched-value interpretation; alternative payoffs strictly fall in all 32 cells for each trigger and climate. Important ambiguity: low prices and deferred payment do not isolate incentive alignment from reduced revenue. No empirical inference.

### 6. Cash financing cannot be inferred from discounted profits

Full-menu main matched bank, 512 cells per trigger; retain entire discount tail but require cash to pay start-of-cohort costs before receipts; per-provider reserves in model currency. “All funded” counts cells whose every pure NE is funded by both providers, “any funded” counts cells with at least one such NE.

| Trigger | Pure-NE cells | All funded at reserve 8 | Any funded at reserve 8 | Largest reserve required |
|---|---:|---:|---:|---:|
| Enrollment | 512 | 512 | 512 | 3 |
| Offer | 512 | 512 | 512 | 49/8 |
| Paid start | 511 | 489 | 490 | 75/8 |
| Retention | 512 | 489 | 492 | 25/2 |
| Audited skill | 512 | 512 | 512 | 6 |

At reserve 24 all existing pure NE are funded in the main bank. This does not constitute a solved liquidity-constrained game. Entry, defaults, credit, revised pricing, financing interest, risk, actual repayment, and learners' cash constraints are absent. A hiring shock holds contracted nominal prices fixed; replacing enrollment with offer/start/retention under half climate yields lower equilibrium payoff ranges in all comparable main matched cells (256/255/256 respectively). Skill and enrollment outcomes have exact climate-placebo equilibrium/payoff correspondence with scaled hiring outcomes. Cash financing may favour large operators with capital, but the next model must solve constraints before claiming selection or survival.

### 7. Position relative to research and limitations

This model is an application of established ideas, not a claim of novel incentive economics. Knowledge-based hierarchies combine specialization, communication and problem-solving allocation (Garicano 2000, JPE, doi:10.1086/317671). Multitask principal-agent theory explains why rewarding measurable outputs can displace effort toward them (Holmström and Milgrom 1991, JLEO 7 special issue, 24–52). Courty and Marschke (2004, Journal of Labor Economics, doi:10.1086/380402) examine strategic performance reporting in job training; unlike their subject, M04 introduces no cheating or reporting choice. Nickow, Oreopoulos and Quan (2024, American Educational Research Journal, doi:10.3102/00028312231208687) synthesize pre-K–12 tutoring experiments; that is context for varying competence/delivery, not evidence on the IT mentoring market or a parameter estimate.

The central limitations are imposed quality and placement response functions, stylized capacities and costs, fluid deterministic cohorts, two symmetric firms, fixed four-period commitment, incomplete but not strategic signal, one delegate type per policy, no reviews mechanism/auction in this milestone, no price choice, no causal estimate, no learner welfare, no employer feedback on delayed outcomes. No mixed NE or individualized matching. Future work should test substitute/complement placement technology, audited-skill imperfection and truthful disclosure vs strategic reports, different horizon and team sizes, and explicit funding-constrained entry/exit. M05 should compare explicit counterfactual auction/ranking and no-promotion mechanisms, with finite spend; actual 2R allocation/payment rules remain undocumented. M06 addresses heterogeneous candidate goals, selection and outside options, M07 Paper III review publication/observability, M08 hiring and demand shocks, entry/exit. Keep proposed stages separate from qualification of M04.

### 8. Public-facing conditional conclusions

1. A mentor business can earn more money while teaching less effectively, even without fraud.
2. That does not make delegation bad: a competent team can increase both learning and earnings.
3. Being paid when mentees get jobs can shift effort toward placement rather than education; this is possible even if all reported outcomes are true.
4. Waiting for durable outcomes can encourage skill, but creates a cash-flow problem for providers, and neither retention nor audited-skill contracts guarantees maximal learning.
5. The incentive and the actual delivery process matter more than calling a person a “mentor” or “buddy”. None of the modeled numbers proves these outcomes occur on 2R.
