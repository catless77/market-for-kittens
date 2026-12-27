# M10 — Endogenous credential inflation and recruitment dynamics

**2026-12-27 | exploratory finite structural experiment | not externally preregistered**

## 1. Research question, evidence, scope

Can a noisy employment signal, aggregate candidate social pressure and employer adaptive screening sustain two different near-stationary outcomes under the same structural assumptions? Does that necessarily disadvantage truthful novice candidates? Can employer institutional responses reduce damage or remove history dependence, and at what cost?

Spence's signaling and screening work motivates feedback between beliefs and choices; OECD work on skills-first hiring discusses reliance on experience as an imperfect proxy and practical constraints on skills assessment. See `data/m10-evidence.csv`. These sources describe general mechanisms and other populations. They do **not** calibrate adoption, verification, actual Russian labor-market skill, employer costs or platform conduct. M9's G/W/B/X taxonomy is unchanged in M10; no named mentors classified. The user's hypothesis of universal support and knowledge remains a conditional scenario, not an observed prevalence.

M10 admits all 6,360 actual M5 worlds through M9's existing input gate. Salary, completion, contract costs, post exposure and normalized offer capacity are synthetic M5 anchors, not aggregate actual vacancies. M9's static-population physical and financial mechanics motivate this extension. M0–M9 are preserved. M10 keeps one normalized potential mentor enrollment per wave and its contractual composition fixed; it does not model new mentor entry, price competition, wage setting, aggregate labor supply or vacancy-market clearing. Fresh expected cohorts do not track individuals or repeat applications. No person-level stochastic simulation or equilibrium of the full labor market.

## 2. State, applicant flows, and information

State at the beginning of each wave x=(a,o,T,V,S,J):
- a ∈ [0,1] aggregate propensity for inexperienced mentored applicants in facilitation classes, not an empirical prevalence.
- o ∈ [0,1] participation of fixed potential inexperienced truthful outside candidates. Experienced outside applicants have fixed participation. All outside candidates are truthful by comparator construction.
- T ∈ [0,1] observable employer trust index in declared-high experience.
- V and S ∈ [0,1] verification and technical assessment intensities.
- J ≥ 0 normalized vacancy capacity.

Class shares (W,G,X,B) = ((1−fac)c0, fac c1, (1−fac)(1−c0), fac(1−c1)), as in M9. Completion = share × M5 completion × class delivery L; competence upgrade depends on class training quality Q, not conduct itself. G knowledge full; B prior knowledge kB and late-adoption multiplier .5 inherited. Inexperienced support-trained applicants' false-signal mass equals their eligible mass × a (for B, × [kB+(1−kB)×.5]). Actual experience-high applicants are truthful in this binary experience model; additional material exaggerations by already-experienced candidates are not represented. Outside experienced and inexperienced skill rates distinct. Hence even a=1 does not mean all mentees or all applicants possess false claims. No strategy-specific concealment or optimization.

All applicant mass is partitioned into declared-high and declared-low. Employer reviews only with J>0, verifies V fraction, rejects observed flags at synthetic sensitivity and false-positive rates, allocates interviews to available candidates with observed declared-high weight 1+credential_weight×T and declared-low weight 1. Interview mass capped at J×slots. Within each observed declaration category, latent mentor class, actual experience, truth status and competence do not affect interview weights. Noisy skills pass rates interpolate from .75/.50 at S=0 to .90/.15 at S=1 for higher/lower skill. Hires uniform across passing mass, capped at J. Retention and performance failure use M9 probabilities; discovery-related separation applies only after performance survival, and never to truthful claims. Firms observe aggregate flag and separation rates, not actual truth or simulator skill/class; bad outcomes are observed with no asserted ability to attribute cause.

Declare h = share of all current applicants with high declared experience; r = retained inexperienced truthful outside hires / participating inexperienced outside mass; f = observed flags among audited high declarations / audited high declarations (zero if unavailable). Candidate response assumes a public aggregate novice-opportunity signal equal to r, and public audited-high flag ratio f. This strong observability assumption does not claim that actual candidates can identify other candidates' truth status; it is a stylized proxy, not identified from public data. There is no individual optimization or guidance on passing screening. Candidate propensity feedback uses declared rather than actual-high or false-claim prevalence.

## 3. Transition law and policy

logistic(z)=1/(1+exp(−z)). Let b=-1.5, opportunity reference R=.25, deterrence D=4, entry intercept 1 and entry response beta=12. Synthetic values:

- A_target = logistic(b + peer×(h−.5) + pressure×(R−r) − D×f).
- O_target = logistic(1 + beta×(r−R)).
- a_next = a + a_rate×(A_target−a); o_next = o + entry_rate×(O_target−o).
- T_next = T + trust_rate×(1−f−T) if audited high claims exist; otherwise T.
- Let bad = all observed separations / hires (zero if none). Response = min(1, policy_response×(1−T_next+bad)).
- V_target = audit_floor+(audit_cap−audit_floor)×response; S_target similarly for test.
- V_next = V + policy_rate×(V_target−V); S_next similarly.
- J_next = M5 base capacity + reopen×separated hires. reopen<1. Vacancies unfilled not carried forward.
- With J=0, no review, hiring, fee contingent on hires, cost or feedback; all state held. Potential declarations are still represented in the applicant-pool register, not completed job applications. Frozen state is not an active economic equilibrium.

Default initial a=.02 or .98, o=.9, T=.8, V and S at the policy floors, J=base. Standard 80 waves (stress and policy pulse 120), final ten complete waves averaged. Adjustment rates, costs, and all response quantities in config; no optimistically selected probability law. Strong peer coefficient 24 and pressure 6 are deliberate illustrative stresses, not a real-world estimate; one level of zero peer and zero pressure tests dependence.

Three policies in `config/m10-policies.csv`: legacy credential-weighted low fixed audit weak assessment, adaptive credential-weighted variable audit/assessment, skills credential-neutral strong assessment and variable audit. All apply the same behavioral rules. Pulse sets the third policy only at waves 21–40, including immediate credential neutrality and lagged intensity adjustments; then returns to adaptive policy and its original targets. No permanent parameter shock.

## 4. Economic outcomes and matched comparisons

All wave counts are expected mass per normalized potential mentored enrollment; monetary values normalized in that world's synthetic salary-month units. Actual rubric from M9: retained/separated work-months, noisy productivity, wages, screening/verification/assessment/onboarding/separation costs, fixed fees, refund of incomplete service and hidden charges per class, eventual contingent receipts weighted by retention, royalty and delivery cost. Assessment intensity adds test-cost factor (1+S). Contributions are not actual reported profit. Resource balance = productivity − employer nonwage costs − mentor delivery cost, equivalently employer surplus + mentee net cash + outside wages + mentor contribution + royalty. Transfers cancel, but opportunity costs, disutility, wider labor equilibrium, taxes and other effects are omitted. It is not social welfare, legal damages or empirical excess wages.

For each setting-world execute four trajectories: actual claims with low/high initial a, matched no-material-false-claims intervention with low/high initial a. Both members use the same exogenous parameters/initial state, same educational/contract rules, and same potential cohorts. Suppress actual false signal mass only in the intervention; all feedback endogenously evolves in each side. Thus realized applicant pools, trust, screening, vacancy reopening and costs may differ after the first wave. This is a **total contrast within the structural model**, not empirical causal identification or M9's same-cohort fixed-composition contrast. Propensity is latent even in the forced-truth intervention; do not interpret it as behavior there.

Terminal high-initial actual outcomes minus or against terminal truth high-initial outcomes: novice loss = truth retained novice mass − actual; employer loss = truth surplus − actual; cost excess = actual nonwage cost − truth; resource gain = actual − truth. Novice access uses fixed potential novice denominator (distinct from conditional rate r). A positive novice loss indicates fewer retained truthful outside novices, negative means more. Positive employer loss means lower surplus, not necessarily more out-of-pocket screening cost. High vs low actual endpoint gaps measure path dependence. All finite record counts include dependence and overlapping M5 scenarios, not frequencies of real-world events.

## 5. Design, equilibrium criteria, sensitivity and qualification

- Core: 384 fully crossed settings (seven binary factors × three policy levels), 30 predetermined M5 worlds each, 11,520 setting-worlds.
- Sweep: two employer policies (adaptive and skills) under universal support and strong peer/pressure at all 6,360 admitted M5 worlds; 12,720 settings. This is not a representative sample of labor markets.
- Stress: 16 settings × 60 predetermined worlds, 960 setting-worlds. Pulse: 60 matched worlds. 120 waves each. Stress base matched by exact world, policy, horizon.
- Total 25,260 setting-worlds, 101,040 trajectory sides. No duplicated pair is treated as an independent observation.
- For every trajectory, record start/end state, whole-horizon mean and terminal-ten wave means, and maximum absolute one-step drift over final ten transitions (vacancy normalized by max(1,base)). Stationary candidate if drift ≤1e−5. Near-stationary distinct endpoints require both actual branches stationary, active capacity, positive propensity adjustment, absolute terminal propensity gap ≥.10 and inflation gap ≥.01. Inactive and fixed-response controls cannot certify endogenous multiplicity. Finite-horizon criterion, not proof of an exact fixed point or global stability.
- Pulse persistence requires high-start pulse and matched baseline stationary, active, endogenous, terminal propensity/realized inflation differences meeting same thresholds after removal. A failed criterion does not disprove possible hysteresis under different pulses/domains.
- Independently replay selected case trajectories. Local finite-difference Jacobian of six-state terminal transition using constrained one-sided derivatives at boundaries and spectral radius as local diagnostic. Perturbation 1e−5×max(1,abs(state)), no derivative proof or basin-volume estimate. Report residual and boundary flag. Near-boundary/non-smooth and nonstationary diagnostics are not sufficient for stability.
- Exact balanced finite tensor sensitivity for nine metrics across core factors, policy and selected M5 cell, and all six M5 main design factors and seeds separately by sweep policy/specialty. First order = conditional mean variance / finite design variance; total order = 1 − complementary conditional mean variance / finite design variance. Inherited constant range tolerance 1e−12×max(1,max abs). Includes interactions; no uniform population probability. Basin-gap sensitivity uses raw propensity gap, including frozen/inactive controls; not a sensitivity of eligible multiplicity alone. Near-constant metrics have undefined indices.
- Matched max regret of employer surplus, retained novice mass and all retained hires across actual high-start outcomes only; core (all 3 policies) and sweep (2 policies) kept separate. No optimization of candidate deception; no policy economic dominance beyond finite tested settings.

## 6. Qualified findings (conditional, not empirical)

### 6.1 Existence diagnostics, not universal equilibrium

Of 25,260 setting-worlds, 24,571 have active capacity and 689 are inactive. Among active, 75 have at least one actual branch not meeting the terminal drift threshold. **82** active settings meet the strict distinct-endpoint criterion: 32 of 6,216 active adaptive sweep worlds and 50 of 59 active small-outside stress worlds. No eligible distinct endpoints in the 11,136 active core settings, the 6,216 active skills sweep worlds, or the other stresses. Strong peer reinforcement and concentrated applicant pool are structural assumptions, not empirically demonstrated.

The 32 adaptive sweep witnesses have propensity gaps .680806–.691735 and inflation gaps .161812–.164425. Independently replayed world 17581 has local spectral radii .895573 and .876800 on the two actual branches; terminal transition residuals 1.10e−6 and 1.26e−7. This supports local numerical attraction in that specific model region, not global basin proof. In SA scenario 24800 (main 48, seed 270501, small-outside stress), both actual branches are stationary to displayed precision and independently replayed:

| Terminal outcome | Low-start actual | High-start actual | High-start suppressed claims |
|---|---:|---:|---:|
| Propensity (latent in intervention) | .008135 | .993209 | .007610 |
| False claims / applicant pool | .003823 | .468586 | 0 |
| Trust | .972667 | .561321 | .980000 |
| Audit intensity | .254974 | .714193 | .246872 |
| Assessment intensity | .363980 | .731354 | .357498 |
| Retained truthful novice mass | .057877 | .050556 | .058004 |
| All retained hires | .599800 | .433518 | .600512 |
| Employer surplus, salary-month units | .638663 | .530016 | .637836 |
| Nonwage cost | .185658 | .151824 | .185556 |
| Mentor contribution | .599653 | .412009 | .600391 |
| Local spectral radius (approx.) | .733891 | .721174 | .700000 |

The same model parameters produce a low-inflation and a high-inflation near-fixed state. In this example high inflation reduces employer surplus, novice retention, total retention and mentor contribution despite **lower** total employer nonwage cost (due to changed physical hiring volume). Contrast that with the broader sweep below.

No pulse persistence witness in 60 matched worlds (59 active). The maximum absolute high-start terminal propensity difference is 2.52e−12 and inflation difference 5.62e−12 over the tested bank. This falsifies *persistent effect of this particular pulse in these settings*, not all temporary institutional interventions. Pulse selection did not include targeted known distinct worlds; no claim that established basins would survive or switch under every intervention.

### 6.2 Employer externalities change under adaptation

Adaptive sweep, 6,216 active worlds, high initial propensity, universal support; actual vs matched truth with independently evolving policies. Sign threshold 1e−9. All financial units salary-months per normalized enrollment; counts expected mass.

| Paired effect | Min | Max | Design mean | Positive / negative records |
|---|---:|---:|---:|---:|
| Novice retained loss | −.022258 | .017368 | −.006433 | 122 / 6094 |
| Employer surplus loss | −.100401 | .029636 | −.023666 | 2759 / 3457 |
| Nonwage cost excess | −.016232 | .023487 | .013295 | 6182 / 34 |
| Partial resource balance gain | −.434322 | .101619 | .021334 | 3441 / 2775 |

All 144 inactive worlds per sweep policy have zero physical employment and cost contrasts. In this synthetic adaptive mechanism, actual high-start mean audit intensity is .518 vs .237 in the matched truth condition, mean assessment intensity .574 vs .349, and mean trust .733 vs .980. Conditional retention of participating novices rises on average, and more outside novices enter. Mean novice retained mass .05355 vs .04711; mean outside retained .27986 vs .26070; mean mentored retained .11879 vs .13887; mean total retention .39865 vs .39956. The model's employer response can protect truthful outsiders, including at a cost to mentored candidates. It does not show that deception is benign; gains are conditional on induced employer policy changes, not a direct causal benefit. Scenario 17591 is an adverse novice witness (.23798 actual vs .25535 truth retained); scenario 13363 has the contrary sign (.07228 vs .05002). The direction of employer surplus is also heterogeneous. M9 fixed-cohort and M10 endogenous comparisons answer different questions.

Skills sweep (6,216 active): novice retained loss positive 34, negative 6,182; cost excess positive 4,991, negative 1,225; employer surplus loss positive 3,590, negative 2,626. No distinct endpoints under this specific policy. This is not a recommendation to fabricate, not evidence that detection is useless, and not a causal policy estimate. Under the strong imposed social response, adaptive and skills high-start mean propensities .9929 and .9954; realized mean inflation among all applicant mass .2749 and .2742. Skills-first does not itself remove the assumed social pressure, even though it changes allocation and costs.

### 6.3 Sensitivity and policy tradeoffs

Core median total-order indices for terminal inflation: peer .626, facilitation .325, outside cohort size .233, participation .047, M5 selected cell .022. Novice loss: peer .481, outside .409, M5 cell .359, support .321, policy .302. Employer loss: policy .582, outside .518, M5 cell .373, peer .295. Cost excess: policy .549, peer .403, support .185. Indices include interactions and do not necessarily sum to one. In stress base (59 active) average high-start propensity .990 and inflation .260; zero-peer stress .197 and .054; zero-pressure stress .991 and .260. Thus the modeled social reinforcement is a much stronger determinant than the particular labor-pressure proxy; the user hypothesis that adverse hiring pressure itself drives fabrication is **not established**. Coefficient calibration and independent evidence about observed candidate beliefs are priority empirical gaps.

Matched maximum regret (actual high-start, no scalar weighting):

| Domain | Policy | Employer surplus max regret | Novice retained max regret | All retained max regret |
|---|---|---:|---:|---:|
| Core | legacy | .444890 | .117431 | .032578 |
| Core | adaptive | .249977 | .123689 | .016665 |
| Core | skills | .009249 | .044943 | 0 |
| Sweep | adaptive | .211471 | .035564 | .013451 |
| Sweep | skills | 0 | .032731 | .020624 |

Skills policy has lower maximal regret on surplus and novice retention in the stated banks; adaptive has lower maximal regret for total retention in the sweep. Domain and objectives matter. No policy is certified optimum over continuous uncertainty or outside these comparisons. Stress contexts do not have all policies matched and are not included in regret.

## 7. Files, reproducibility and remaining limitations

M10 produces 22 output files (~38 MiB on the admitted input), including input receipts, level/policy registers, design and world keys, arrays of full and terminal means, drift, signed effects, hulls, equilibrium criteria, 2,070 sensitivity rows, stress and pulse comparisons, matched policy regrets, 12 selected trace settings (48 sides, 4,640 complete wave records) and local diagnostics. No network required to execute the frozen experiment. See the executable qualification record.

Neither a prevalence of fabrication, a real-world equilibrium, actual employer loss, welfare nor causal policy effect is identified. The structural model of public signals, peer reinforcement, outside participation and employer responses remains synthetic. Accurate Russian specialty-specific applicant/vacancy matched cohorts, independently verified experience, technical skill, retention, actual screening cost, perceived norms and public reporting availability would be necessary to empirically constrain these mechanisms. Publication should retain contrary signs and explain the counterfactual and its limitations. The exploratory protocol was drafted before full runs; no external preregistration or peer review has occurred.
