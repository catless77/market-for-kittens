# The Market for Kittens VI — Game of Mentors
## VI-M03: Endogenous word-of-mouth, finite reach, and dynamic competition

**2026-12-30 — PASS_CONDITIONAL_DYNAMIC_REFERRAL_GAME**  
Synthetic, theoretical, no claims about real mentors or prevalence. M00–M02 remain unchanged. This gate investigates H2 conditional on a bounded dynamic commitment game, not adaptive policy equilibria, actual review signals, auction effects, delegated service, observed hiring, or infinite-horizon survival.

### 1. Decision

Quality-conditioned referrals can enable a practitioner-oriented provider to overcome a substantial initial enrollment disadvantage, even with equal fixed costs. But the advantage can be transient when its reachable audience is finite or demand shrinks. High customer volume can compensate for a lower per-learner recommendation rate. Competition can also change the selected acquisition effort in either direction: an increase in recommendation rates is not an unconditional quality or profit intervention.

M03 extends M01's two-period referral kernel and M02's resource technology. Exact equality with both predecessor kernels is verified below. It distinguishes paid visibility, nonpaid generic attention, and referral enrollment; positive and negative word-of-mouth are stocks, not reviews or inferred public ratings.

### 2. Game and state

Two providers simultaneously commit for all H periods to one effort allocation x in {0,1/4,1/2,3/4,1}. P=x=0, M=x=1, others hybrids. This is a five-action slice of M02's continuous decision, not a proof of continuous best responses. Providers know the stipulated environment and horizon. Strategies cannot switch after observing history; the deterministic state follows chosen commitments. Horizons H=1,4,8 are prefixes of the same eight-period trajectories, discount 9/10. No terminal stock payoff.

M02 service schedule is fixed at delivery-oriented: p=(1-rho)x, i=rho*x, t=(1-x)/2, u=g=(1-x)/4. Hence quality q=7/8-5x/8+rho*x*(1-x) and q(P)=7/8, q(M)=1/4. The M02 nonpaid attention a0=1+3p+(eta+4i)*q, conversion c=1/2+p/4, capacity C=4+e*t, opportunity/fixed cost K=2+2x. These are stipulated effort technologies from M02, not estimates of actual mentor skills. All five allocations are discretionary; x=1 retains baseline curriculum and capacity. rho, eta, e vary over a nested eight-context slice, beta=4 and lambda=1 held fixed.

For each provider at the start of period t:

- S is pending positive unique referral lead mass.
- B is a pending negative-deterrence stock (units of cancellations, not public reviews).
- F is uncommitted finite reachable lead mass or open/unbounded (sentinel, not a literal numerical infinity in computations).
- Seeds are S=(0,0) or (0,4); B=(0,0). In finite reach F_i=12-S_i initially. The seed belongs to player j regardless of its chosen strategy, not intrinsically to marketing or practitioner types.

Cancel=min(S,B) consumes both stocks. Eligible referral dispatch E=min(4,S-cancel). If fixed total, allocate E proportionally when sum E exceeds D, then G=D-sum R (R actually dispatched unique referral contacts). If additional, R=E, G=D. In the central roster D>=12 and dispatch total <=8, so proportional oversubscription cannot bind; the predecessor/challenge banks exercise it. Generic prospects split by attention weights between two providers and an outside sink of fixed weight 1. Set paid weight w=b*x for an exogenous promotion intensity b; each provider's nonpaid contacts=G*a0/(1+sum(a0+w)), paid contacts=G*w/(1+sum(a0+w)). This includes persuasive time in nonpaid attention; paid promotion is separately priced in the extension bank, not an actual 2R bid rule. Generic conversion c applies to both, referral conversion c_R=3/4. Pool all converted contacts, cap at C, and prorate admitted mass over the three prospective channels. No retry/reallocation. Each dispatched recommendation is spent regardless of conversion or enrollment.

Profit U_t=N-K-w/2; skill-ready mass Z=q*N. Generated gross positive contacts Rgross=r_ready*Z+r_nonready*(N-Z); new negative events Bnew=negative*(N-Z). These are independent stipulated coefficients, not observed recommendation probability, complaints or real satisfaction; an unready learner is not necessarily a dissatisfied one. Gross generation uses admitted completed cohorts only (ready/nonready fluid masses). Novelty gamma discounts repeat/overlapping contacts; novel=gamma*Rgross. In finite reach accept new=min(F,novel); else new=novel. The allocation of remaining contacts to providers is assumed disjoint after this exogenous dedup factor; no network topology or named referrals are inferred.

    S' = carry*(S-cancel-R)+new
    B' = carry*(B-cancel)+Bnew
    F' = F-new (finite case only)

Carry is a survival fraction of unresolved stocks, not fractional conversion. New accepted leads and negative events enter only the next period. Expired residuals and globally spent seed/reach are explicit. If a positive prospect was cancelled, expired, contacted or converted, it is not restored to F. No human testimony, job placement, cash borrowing, exit, review publication, dynamic price or auction mechanics.

**Lifetime bound:** for finite reach L, sum over H of all dispatched referrals + cancelled positives + expired positives + final pending stock = initial S + sum new <= L. Thus each provider's lifetime dispatched contacts are bounded by L (12 in main), and average dispatched leads <=L/H, absent replenishment. This is an analytical bound, not a guarantee of finite-time exhaustion in every context. For open reach no such lifetime bound follows, but central dispatch limits referral conversion to <=3 per period before any service cap. The model cannot show indefinite exponential enrollment growth. Recommendation volume scales with cohort size: if per-learner rate rP>rM>0, M generates more gross requests whenever N_M/N_P>rP/rM. These identities explain why finite reach and lower initial volume matter.

### 3. Frozen support and qualification design

Main grid 1,024 cells: eight M02 service contexts (rho=0,1/2; eta=0,4; e=8,24), four recommendation technologies, negative=0,1/2, fixed/additional total demand, constant/shrink (D24 first, then D12 under shrink), open/finite-12 reach, zero/j4 seed. Recommendation rates (ready,nonready) are off=(0,0), volume=(1,1), quality=(2,0), ready_gain=(2,1). Rates are gross contacts per completed enrollee, may exceed one, not Bernoulli probabilities. Main novelty=1, carry=3/4, paid=0. All parameters prospective.

Extension bank 768 cells: for every main open/zero-seed parent (256), separately change novelty to 1/2, carry to zero, or paid intensity to 2 with paid charge w/2. Isolated bank 32 cells: for main volume/zero-negative/open/zero-seed contexts, raise the ready rate from 1 to 2 only for action P, keeping nonready rate and all other policies' rates fixed; this action technology applies to either label. Against rival M its rate remains fixed, but against rival P both P holders get the policy improvement; do not describe the latter as holding the rival rate fixed.

Full frozen roster=1,824 cells, 45,600 eight-period ordered profiles, 364,800 market-period rows, 136,800 horizon payoff profiles. Exact pure Nash correspondence over endpoint and full five-action menus, both player labels checked separately because of seed asymmetry. Compare whole equilibrium ranges, never a selected member. No probability weight, no inference from grid frequencies.

**Explicit post-analysis sensitivity** (EXPLORATORY.json): the main k=2 makes M's capacity ceiling 4 equal to its K=4 in the absence of paid promotion, so M cannot have positive period profit and relative profit rankings may be mechanically favorable to P. This restriction was identified after inspecting corrected main outputs. Before computing the sensitivity, a separate cost-only intervention was recorded: k=0 for all 1,024 main cells at all horizons, leaving trajectories unchanged. Each payoff increases by 2x times discount sum and all best responses/equilibria are recomputed. Now both endpoint fixed costs equal 2 and M can earn positive profit. This is exploratory robustness, not a preregistered primary result or observed cost estimate; no modification to main roster or outputs. No rate/cost behavioral response within a committed trajectory is assumed.

### 4. The long-term referral catch-up question (H2)

Canonical P/M trajectory means player i chooses x=0 and player j chooses x=1, not necessarily a Nash equilibrium. Other orientation retained in the raw catchup file. Starting from a strict first-period enrollment disadvantage, a crossing means strictly more enrolled in at least one later period; sustained means strictly more in each of periods 6–8. Here are all 256 main contexts for each technology, of which 128 have the strict initial disadvantage in each (rates do not act until after the first cohort):

| Recommendation technology | Initially behind | Later crosses | Sustained last three periods | Higher cumulative enrollment | Higher discounted profit (cost0 exploratory) |
|---|---:|---:|---:|---:|---:|
| Off (no new referrals) | 128 | 0 | 0 | 0 | 0 |
| Volume (1,1) | 128 | 68 | 36 | 24 | 20 |
| Quality (2,0) | 128 | 88 | 44 | 36 | 32 |
| Ready gain (2,1) | 128 | 84 | 40 | 28 | 24 |

All last four columns condition on initial deficit. Off with seed can still have initial pending referral contacts; it is no-new rather than guaranteed zero stock. Cost0 even counts a positive cumulative discounted M profit in the example below, making that ranking meaningful. All four columns are design counts only. The main cost slice also produces relative profit advantage in 32 of the 128 initially disadvantaged off cases, underscoring why profit alone would be a misleading catch-up test.

**Quality technology, separated by network and demand:** among 64 initially disadvantaged open-reach contexts, 44 cross and all 44 sustain; 36 lead in cumulative enrollment, 32 in cost0 discounted profit. Among 64 initially disadvantaged finite-12 contexts, 44 cross but **none sustain** or lead in cumulative enrollment or cost0 discounted profit. This is not a generally optimal network size threshold; finite reach L=12 and horizon8 are the stipulated slice. Among 64 initially disadvantaged constant-demand quality contexts, 64 cross, 32 sustain, 28 lead in cost0 discounted profit; with shrink the corresponding counts are 24,12,4. These counts are matched on all other factors within this quality family. Both open and finite networks occur in each demand stratum. A shrinking mentee demand is not the same as a shrinking job market.

**Exact witness 0065 (open reach, constant D):** rho=eta=0, e=8, no negative or seed, quality rates, fixed total. P enrolls 2 in t1 versus M's 4; in t2 P enrolls 25/6 versus 4, then 9/2 every t3–8 versus 4. Cumulative P mass 199/6>32. At equal costs, first period P profit=0, M=2; discounted cumulative P=45753279/4000000 ≈11.43832 and M=56953279/5000000 ≈11.39066. The reversal is real but small, conditioned on parameters and only at horizon8. Under matched off cell 0001, P remains at 2 in every period, M at 4. Under matched finite-12 cell 0067, P still overtakes temporarily, exhausts reach at period3's end, and ends back at 2 versus M at 4; equal-cost P discounted profit=167007/31250 ≈5.34422 versus M≈11.39066. No terminal value was added.

| Period | Open quality P | Finite quality P | No-new P | M (all three) |
|---|---:|---:|---:|---:|
| 1 | 2 | 2 | 2 | 4 |
| 2 | 25/6 | 25/6 | 2 | 4 |
| 3 | 9/2 | 9/2 | 2 | 4 |
| 4 | 9/2 | 617/144 | 2 | 4 |
| 5–7 | 9/2 | 11/6 | 2 | 4 |
| 8 | 9/2 | 2 | 2 | 4 |

For the open witness, discounted profit at H=4 is still lower for P under cost0; horizon matters. We do not extrapolate to an infinite public marketplace or claim an exact continuum equilibrium.

**Volume reversal:** 20/256 quality contexts and 144/256 ready_gain contexts exhibit at least one period of a canonical PM profile in which P has the strictly higher stipulated gross rate per completed enrollee, yet M generates strictly more gross recommendations. Witness 0071: quality rate per P enrollee=7/4, M=1/2. After shrink and finite reach depletion, in period5 P enrolls 57/64 giving 399/256 gross requests < M's 2 from 4 enrollees. Separate novel and accepted new requests: both providers have finite reservoirs; gross requests need not be reachable or dispatched. This is a volume effect, not a fabricated satisfaction statistic.

### 5. H2 in competitive response

For each paired context/horizon compare P-minus-M discounted payoff differences conditioning on fixed rival P or M, for both labels. Divide by the common discount sum to report per-discounted-period units; same-horizon signs are unchanged. Compare min/max of mean acquisition share, total skill divided by horizon, and joint profit divided by common discount factor sum over **all** five-action pure profiles. Up/down means strictly separated ranges; identical ranges and overlapping/touching ranges separate. Empty correspondence reported as no_pure.

At H=8, off->quality raises all four P-minus-M advantages in all 256 matched pairs. Mean acquisition range is strictly down in 109, identical in 131, overlaps/touches in 16; none disjoint-up. Aggregate skill per period range is strictly up in 244, overlaps in 12. This is favorable H2 evidence in a bounded support, not universal; both P and M receive new referrals.

Volume->quality is a joint intervention, redistributing gross generation from unready to ready outcomes. At H=8, player i's advantage against rival P rises in 84, ties 64, falls 108; against rival M rises 162, ties 28, falls 66. All player-j reversals are also retained (rival P +76/0=84/-96; rival M +138/0=52/-66). Mean acquisition range down 11, up 8, same 232, overlap 5. Per-period skill range up 40, down 98, same 100, overlap 18. Why the distinction matters: stronger quality conditioning can decrease *total* referral contacts, alter generic crowd-out and change equilibrium response.

Increasing only the common ready rate (volume->ready_gain, nonready=1 unchanged) is not unconditionally helpful to the high-quality endpoint: i against rival M +108/0=42/-106. In the separate P-action-only ready-rate intervention at H=8 (32 matched cases) i against rival M +18/0=14/-0; against rival P +8/0=24/-0; j identical due zero seeds and otherwise symmetric primitives. This is an isolated policy-level improvement against M in this support, not a general theorem.

Finite reach open->12, all 512 pairs at H=8: i advantage against rival M falls 370, rises 14, ties 128. Acquisition range up 79, down 8, same 349, overlap 76. For demand shrink, i's P-minus-M differences against both rival endpoints fall in all 512 pairs; yet equilibrium acquisition range rises in 92, falls in 219, same 140, overlap 61. Different fixed-rival and equilibrium questions give different answers.

Negative events 0->1/2 at H=8: i against rival M +192/0=184/-136. Full equilibrium output range down 183, up 15, same 291, overlap 23. No claim that real complaints are harmful or beneficial; this is a specific deterrence stock coupled to unready learners. Additional versus fixed-total demand changes total feasible prospects, not demand-neutral treatment: skill range rises in 423, falls in 9, same 68, overlap 12. Paid visibility extension changes both attention and explicit cost: skill range rises in 142, falls in 0, same 88, overlap 26, whereas provider profit range declines in 132, rises 10, same 88, overlap 26. The price is stipulated and paid mechanism not an auction. Novelty/carry extensions and initial network contrasts all provide exact results and reversals in paired.tsv.

Across main configurations, full menu pure NE correspondences:

| Horizon | Unique | Multiple | Empty | At least one NE with both interior |
|---:|---:|---:|---:|---:|
| 1 | 1,024 | 0 | 0 | 896 |
| 4 | 928 | 94 | 2 | 656 |
| 8 | 929 | 95 | 0 | 660 |

H=4 cells 0680 and 0696 (rho=1/2, eta=0,e=24, volume, fixed, shrink, finite reach, j4 seed; only negative rate differs) lack pure NE in five-action game. Neither a pure equilibrium nor a mixed distribution is imputed. H=8 all main and extension/isolated contexts have pure NE; no general existence, uniqueness, dynamic policy, or continuous equilibrium claim. Under cost0 exploratory H=8: 962 unique, 62 multiple, 930 with any both-interior. Holding every trajectory fixed while equalizing fixed costs raises equilibrium mean acquisition range in 653 main pairs, lowers none (248 same, 123 overlap); per-period skill range lower in 653. This reflects the model's incentive structure and cannot estimate a real pricing policy.

All 4,896 same-horizon matched parameter pairs repeated at three horizons, 5,472 horizon comparisons across every bank (mean skill/profit per period), 3,072 separately flagged cost0 comparisons: 23,232 rows total. Canonical catch-up pair changes are separately retained in 4,896 rows. No no-pure context is dropped from analyses.

### 6. Literature placement and limits

Campbell (2020), *Word-of-mouth communication and search*, RAND Journal of Economics 51(3), 676–712, https://doi.org/10.1111/1756-2171.12337, studies network-dependent transmission of information about experience-good quality and equilibrium inefficiencies. M03 stipulates a novelty fraction and bounded stock, not social-network topology or inferred quality. Arbatskaya & Konishi (2016), *Consumer referrals*, IJIO 48, 34–58, https://doi.org/10.1016/j.ijindorg.2016.06.001, jointly model advertising and rewarded referrals in monopoly; M03's referrals are unpaid and it does not solve price/reward choice. Fishman & Jelnov (2025), *Market size, firm size and reputation for quality*, Economics Letters 248, 112204, https://doi.org/10.1016/j.econlet.2025.112204, model monitoring via word-of-mouth that depends on market share; higher-volume provider advantages are not novel in themselves. Van den Bulte (2010), *Bass Model*, Wiley International Encyclopedia of Marketing, https://doi.org/10.1002/9781444316568.wiem05030, summarizes established finite-potential diffusion and external/internal adoption forces. M03's lifetime bound is stock accounting, not an original diffusion theorem. Focused publisher/abstract check 2026-12-30, not exhaustive originality search. The contribution remains a specific reproducible mentoring competition construction with quality-conditioned referral flows, bounded finite audience, lead crowd-out, negative deterrence and opportunity costs; no unsupported priority claim.

### 7. Executable qualification

- Independent arbitrary-precision exact arithmetic (Ruby stdlib): complete 1,824 cells, 45,600 trajectories, 364,800 market-period rows, 136,800 horizon payoffs and both-label exact deviation classifications. 33,278,880 explicit domain, admission, mass and stock invariants checked. Independent expanded-polynomial and separate channel/state evaluator; exact raw field matches, not floating tolerances.
- The first independent replay rejected an actual bug in negative cancellation: eligibilities were reduced but the consumed cancellation amount was erroneously reset to zero before stock accounting. Fixed the state transition, reran the unchanged frozen roster, and verified every output; original mismatch recorded in qualification log. The uncounted_cancel executable regression mutant recreates it.
- Eleven challenge checks and nine real implemented mutants (negative ignored, cancellation reset, no fixed-total crowd-out, capacity omitted, paid charge omitted, raw contact generation, finite reach bypassed, requests recycled, reversed best response), all killed by exact mismatch, not nonzero compiler status.
- M01 full central two-period limit: 373,248 exact market-period rows and 746,496 player ledgers, all fields matched including proportional rationing, with dispatch unbounded, carry=0, no negative, no paid, no reach constraint, all recommendations proportional to admitted enrollment irrespective of quality. M02 full five-node slice: 14,400 ordered profiles across all 576 contexts and 40 direct effort primitives in eight main service contexts, all exact; 627,264 M02 rows inspected.
- Cost0 independent audit 76,800 adjusted payoff rows, 7,005 pure profiles over the two menus/horizons, 6,144 context summary rows and 2,048 PM/MP profit rows. Independent aggregate audits of 23,232 comparisons, 4,896 catch-up pairs, exact counts and four full trajectory witnesses. Deliberate adverse results, nulls and no-pure cases retained. Sealed data and replay hashes provided; no empirical validation or scientific referee review yet.

### 8. Next VI-M04 — Delegated mentoring and contract triggers

Introduce founder time, team teaching and supervision separately. Do not equate buddy/graduate status with incompetence: vary experience, pedagogical capability and transparency independently. Test when shifting delivery to a competent supervised team changes capacity, recommendation flows and quality versus when inadequate technical experience or supervision causes harm. Separate contract revenue triggered by enrollment, offer, paid start, retention or demonstrated durable skill; keep employment outcomes distinct from education and from recommendation rates. M03 is a bounded dynamic reference; preserve no-delegation/no-contract-change limits. Actual auction mechanisms, heterogeneous mentees, selected reviews, survival and publication remain later gates. No permission to classify named providers or publish these findings as actual 2R facts.
