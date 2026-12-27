# M9 — Relational integrity, asymmetric information and employer-side externalities

**2026-12-27 | exploratory finite synthetic structural experiment | not externally preregistered**

## 1. Research question and evidence boundary

Can commercial integrity between mentor and mentee coexist with employer-facing misrepresentation and negative externalities to an employment market? Can a market reward a commercially deceptive mentor even when both alternatives facilitate the same employer-facing practice? Can recruitment institutions reduce harm while preserving competent applicants' access?

The prior W/G/B labels are unchanged in M0–M8. M9 introduces a different taxonomy, not a relabeling of prior results.

| M9 class | Supports material employer-facing fabrication A | Commercial integrity to mentee C |
|---|---:|---:|
| W | 0 | 1 |
| G | 1 | 1 |
| X | 0 | 0 |
| B | 1 | 0 |

A=1 means knowingly supporting deliberate material false statements concerning employment/experience; it does not mean directly communicating with an employer. C=1 means transparent commercial representations. C=0 represents deliberate material deception of the mentee; nonfulfillment alone, low quality, expensive fees and poor outcomes are **not** evidence of deliberate deception. The model uses a hypothetical undisclosed surcharge/refund mechanism in C=0, with a zero-surcharge stress for other unmodeled commercial misrepresentations. Quality and fulfilled service are separate variables Q and L. No actual provider classification.

Nazarov's article explicitly advocates experience inflation in CVs; the published platform survey reports 66.2% of over 4,200 respondents (2,822 respondents reported inflation), other subgroup outcomes and perceptions. This establishes operator advocacy and stakeholder-reported observations, not a sampling frame, actual universal conduct or employer-verified outcomes. The platform describes mentor-specific contracts and one-off services. See individually qualified source URLs in data/m9-evidence.csv. No numerical adoption, competence, detection, retention or cost parameter is estimated from the survey. Spence's signaling framework motivates separating actual productive capability and perceived signals. The user's universal-facilitation and Day-0-knowledge hypothesis is the primary conditional scenario, not an asserted fact.

## 2. Exposure and latent cohort

Admit all 6,360 actual M5 seed-worlds by the unchanged M6 input-admission function; check additional salary anchors against frozen M5 public-source registers, completion/placement/capacity correspondence. Salary S = M5 anchor × M5 salary_scale, a hypothetical common monthly salary within that specialty/world, not an entry wage estimate. F = (upfront + recurring)/enrolled; D = delivery/enrolled; due = assessed_post/placed if placed>0; q = collected/assessed if assessed>0. These are M5 synthetic financial scenario terms, not observed mentor earnings. If no M5 placement, current input corresponds to zero synthetic offer cap, due is unavailable (NA); prohibit positive hires with missing due. 144 such worlds in the admitted input. Costs and wage proxies are RUB per normalized cohort; monetary effect sensitivity divides by S, not an aggregation across overlapping specialties.

Each wave introduces one normalized mentored enrollment, allocated as W=(1−a)c0, G=a c1, X=(1−a)(1−c0), B=a(1−c1), where a is enrollment exposure to fabrication support, c0/c1 are conditional commercial integrity fractions. The base a=1, c0=c1=.75, prior knowledge K=1 and adoption=1 are hypothetical. Other levels a=0, .5, .95, 1, independent conditional integrity and association/reverse-association stresses. G discloses the support at purchase; B may disclose it while misrepresenting other material terms. P(adopt|G)=adopt; P(adopt|B)=adopt×[kB+(1−kB)×.5]. If support absent, actual fabrication in this model is zero (outside comparator applicants also truthful). This is a scope restriction, not a claim that outsiders never fabricate or that mentees never fabricate without support. Knowledge of public advocacy is not proof every purchaser received complete risk disclosure.

Completed mentored candidate mass = type share × M5 completion rate × L. Outside truthful mass = M5 completion rate × outside ratio (2 or 6; .5 stress), independent of mentoring delivery. Profile-dependent true experience category E and baseline competence S*; Q increases probability of high competence from p0 to p0+(1−p0)Q for mentored applicants. Outside competence independent of Q. Actual false-claim adoption F* is a **separate latent binary state**, not identical to competence/experience. A material misrepresentation may occur even when the broad experience bin does not change; F*=1 maps the displayed experience bin to high in the actual side. This abstraction deliberately omits fabrication methods. 28 latent cells comprise O, W, X with true/false support absent and G/B with both F* states, each crossed by true experience and high/low competence. All states refer to anonymous cohort mass, not particular individuals.

## 3. Matched counterfactual and observable employer information

Each scenario runs actual-claims and truth-counterfactual sides with identical potential candidate pools, training, contracts, experience/competence, policy, initial trust, and F* latent adoption group. Actual side sets false indicator F=F* and declared experience high when F=1; truth side sets F=0 and declared experience equal to true experience. Always-truthful mentored subgroup F*=0 remains fixed on both sides; outside truthful pool is fixed separately. No-fabrication identity is mandatory. This is a controlled representation intervention, **not** a policy ban counterfactual in which choices, training, entry, service contracts and equilibrium are allowed to change.

Per wave for positive vacancy mass:

1. All potential candidates enter modeled review; randomly assigned aggregate verification rate v (0/.5, perfect/universal and weak-accuracy stresses) flags with synthetic true-positive and false-positive probabilities. Flagged candidates removed from eligible mass. No particular verification method or evasion tactics modeled.
2. Capped interview budget = vacancies × interview_slots. Allocate to observed high versus low declared experience proportionally to eligible mass with high weight 1 + credential_weight × trust (low weight 1). Saturate each observed category at eligible mass. Within a category allocate proportional to eligible mass, **regardless of latent type, skill, F or outside origin**.
3. Noisy competence assessment yields positive result according to true skill's declared pass probability. Employer sees only result, not latent skill. Hires uniform across passing mass capped at vacancies; no separate acceptance or negotiation process. All vacancies share S.
4. Conditional retention p_high / p_low; performance failures first. Among otherwise surviving false-claim hires, discovery event probability times separation conditional on discovery causes additional separation. These failure categories disjoint. Retained and separated work periods (3/1 months, long 6/2 stress) are cohort accounting windows, not calendar employment stocks. Pay wages and skill-dependent output wage multiples. Report short-run churn, false positives and unfilled vacancies.
5. Next-wave trust = (1−learning)×trust + learning×(1−observed high-claim flagged/audited share), unchanged without observations. This is a simple observable reliability proxy, **not** estimated true posterior prevalence; flags may be mistaken. Initial trust .8. Vacancies next = base vacancies + reopen fraction×(performance failures + discovery separations). Base = 24×M5 monthly synthetic mentor-world offer cap / M5 enrolled × vacancy_scale. This is a pressure anchor, not employer-wide actual vacancies; unfilled vacancies do not carry. Fresh independent cohorts with fixed mass each wave, 6 waves, 12-wave stress. Final reopen queue not processed further. Endogenous trust and reopened vacancies can differ between paired worlds; this is intentional.
6. If vacancies zero, no screening, verification, hiring cost or learning. Potential applicant pools still exist; private training and fee accounting continues.

Cost proxies as fractions of S: review, verification, assessment, onboarding and separation; two profiles specified in level register, not estimates of actual Russian employers' costs. Productivity high/low = tenure wage × respective synthetic production factor. Employer surplus = production − wages − nonwage costs. No employer-side perception of private mentor classifications and no optimization of deceptive behavior.

## 4. Mentoring/worker financial accounting

Class fixed gross = share×F plus undisclosed surcharge for C=0. Refund recovery of fixed revenue associated with 1−L and modeled hidden surcharge, per recovery profile. Net fixed receipt = gross − refund. Delivery = share×D×L×(cost_base + cost_gain×Q), or flat cost multiplier in stress. Contingent fee assessed = actual hires×due, eventually collected = due×q×(retained + post_fail×separated), q a re-used synthetic collection anchor, not empirically conditional on retention. A separate independent-of-retention and retained-only stress. The base collection link is a new assumption and may overlap prior M5 collection uncertainty, not an empirical estimation. Royalty applied to net fixed plus collected postpayment, mentor contribution = receipts − royalty − delivery; mentee gross wage receipts minus paid mentoring fees = cash balance (not incremental return on mentoring). External truthful wage receipts separate.

Partial resource balance = production − employer nonwage costs − mentor delivery. Exactly equals employer surplus + mentee cash + outside wages + mentor contribution + platform royalty. Wages, mentoring fees and royalties cancel as transfers. This does **not** identify social welfare: other opportunity costs, unmodeled job-search effort, employee utility, real external costs, employer profit, equilibrium, platform costs and independent counterfactual productivity absent. M9 averages eventual cohort cash, not time-to-cash/mentor liquidity; M4/M7/M8 settlement dynamics remain separate. Fixed shares, no mentor class selection/entry feedback in M9.

## 5. Experimental design and mandatory sensitivity

- Core and response full factorial panels, 2,304 contexts each × M5 cells 1/48/96 at seed 270501 × ten specialties = 69,120 paired records per panel. Core crosses facilitation, commercial integrity, knowledge, adoption, Q, L, outside pressure, credential emphasis, verification, assessment. Response crosses facilitation, Q, outside pressure, credential emphasis, verification, assessment, learning, retention, recovery and employer cost. Each sensitivity block varies selected M5 cell as an additional factor. These are complementary complete finite tensors, not one full cross of all 25 model factors.
- Sweep all 6,360 M5 worlds × eight policy variants plus near-universal and zero support base-policy scenarios = 63,600 pairs. Each policy has same input-world set and universal exposure/knowledge/adoption; c1=.75, equal Q, full L, moderate outside pressure, other assumptions fixed. Eight policies cross weighted/neutral credential, no audit/aggregate audit, weak/strong technical assessment. Seed and six main M5 factorial axes independently measured in sweep sensitivity by policy and specialty. All ten M5 stress cells retained in sweep hulls but not mixed into balanced sensitivity.
- 33 structural contexts × six preselected M5 cells × six seeds × ten specialties = 11,880 pairs. Stress base and 32 declared OAT/joint challenges for remaining parameters, including association, no actual adoption under support, zero hidden surcharge, verification accuracy, varying skill pool, post collection/discovery, vacancy pressure/reopening, resource productivity, opportunity window and horizon. Compare changes relative to stress base at same world. No adaptive evasion optimization.
- 213,720 paired scenarios; 427,440 scenario sides. 8,280 first-order and total-order finite-design sensitivity rows across nine effect metrics. First order = variance of conditional means / finite design variance; total order = 1 − variance of complementary conditional means / variance. Equal finite design weighting is descriptive and is **not a probability law**. Constant metrics undefined. All counts/extrema/means refer to finite records, not independent draws or market totals. No confidence intervals or p-values.
- Robust comparison on same worlds for employer surplus (salary-month units), outside retained hires and mentored retained hires. Min performance and maximum regret vs best same-scenario tested policy, separate objectives and Pareto frontier. Explicit post-outcome extension pairs all eight policies in both core/response panels on every identical remaining factor tuple + world; pooled sweep+core+response extrema, no scalar weighting, not a prospective analysis. No policies optimized for fabricated claims.

## 6. Findings on the qualified admitted input

All results below are **conditional on the synthetic model**, not empirical estimates. Positive outside hire/retention loss means fewer fixed truthful outside hires/retained hires in actual-claims side than same-cohort truth side; negative means more. Positive employer surplus loss means lower employer surplus; positive nonwage cost excess higher costs; positive resource-balance gain means higher partial modeled balance.

### Universal baseline: p01 (weighted experience, no audit, weak technical assessment)

6,360 pairs, including 144 zero-vacancy records. Support, Day-0 knowledge, adoption all one; G=.75, B=.25. Neither class share is empirical.

| Paired effect | Min | Max | Design mean | Positive / negative / zero records |
|---|---:|---:|---:|---|
| Outside hire loss | −.009620 | .070901 | .023443 | 5106 / 1092 / 162 |
| Outside retained loss | −.007897 | .058513 | .018890 | 5052 / 1146 / 162 |
| Mentored retained gain | −.032888 | .048996 | .012263 | 4689 / 1527 / 144 |
| Employer surplus loss | −.014483 | .034942 | .005866 | 4900 / 1316 / 144 |
| Employer nonwage cost excess | 0 | .010950 | .003782 | 6216 / 0 / 144 |
| Partial resource balance gain | −.100719 | .003947 | −.014510 | 344 / 5872 / 144 |
| Mentor contribution gain | −.025859 | .088187 | .011322 | 4855 / 1361 / 144 |

Counts are normalized hire/retention mass per mentored enrollment per wave; financial differences normalized in monthly salary units per enrollment. No actual magnitude claim without market exposure, skill, employer behavior and cost data.

- Replayable scenario **138754** (DEV cell 9 seed 270504): .231219 false-claim hires, .070901 lower outside hires and .058417 lower retained outside hires in the modeled actual-claims side. Outside actual .337835 vs truth .408737 hires. False-claim hires are not one-for-one displacement. Same cohort and terms; actual retained total lower (.461963 vs .471487).
- Scenario **144311** (AQA stress cell 106 seed 270505) demonstrates contrary sign: outside hires 1.025400 vs 1.015780 (actual greater, by .009620), vacancies greater from reopening (1.547404 vs 1.532887) and total retained lower (1.243033 vs 1.263607). Employer costs higher and employer surplus lower. Extra hiring through churn is not a welfare improvement. Outside hires can also rise when verification changes selection; assess retained hires and unfilled posts alongside raw hiring.
- Near-universal base (a=.95) reveals externalities within the mentoring market: fixed always-truthful mentored hires fall in 5,469 records, rise in 729, unchanged in 162. Universal endpoint has no such subgroup by construction. Zero-support negative control exact equality across all 6,360.

### Commercial incentives

At equal Q/L, weak refund recovery and hidden surcharge, B−G modeled contribution per class enrollment is positive in all 6,360 p01 records (mean .062623 monthly salary units; range [.021317,.130676]). This is chiefly a consequence of the surcharge mechanism, not evidence that commercially deceptive mentors actually earn more. Core panel 46,080 eligible B/G comparisons: 40,864 positive, 5,216 negative; response 46,080: 35,266 positive, 10,814 negative. Quality, delivery, fees, recoveries and hiring dynamics matter. No unconditional economic dominance is established by the revised definitions.

### Employer institutions and tradeoffs

On p08 (neutral declared experience weight, aggregate audit and strong assessment), modeled outside hire loss is never positive in the fixed baseline bank (6,198 negative, 162 zero). Yet employer surplus is lower than that policy's same-cohort truth side in 6,216 records and equal in 144; vacancy fill/retention and resource effects matter. This is **not** proof that switching from p01 to p08 lowers employer surplus, since these are different paired truth comparisons; compare policy actual outcomes via matched regret. No verification mechanism is a panacea, including false-positive effects and the opportunity cost of excluding capable candidates.

Fixed universal sweep: P02 has zero max regret for employer surplus and mentored retained hires within that restricted bank; P07 for outside retained is minimax (max regret .023266 rather than zero). Broader, explicitly exploratory combined policy-domain comparison (23,640 shared setting/world records; duplicated settings not independent observations) does not preserve zero regret:

| Frontier policy | Employer surplus max regret | Outside retained max regret | Mentored retained max regret |
|---|---:|---:|---:|
| p02 | .003305 | .102731 | .044092 |
| p04 | .264309 | .028714 | .164594 |
| p06 | .078672 | .102731 | .028889 |

P02 minimizes tested employer-surplus max regret, P04 outside retained, P06 mentored retained. Objectives conflict; no best institutional prescription, no continuous certification. Each resolves to exact policies.csv-equivalent rows in contexts.csv. Combined includes core, response and sweep, not the targeted structural stresses (which do not all contain matched policies).

### Sensitivity

Median total-order design indices across specialties in core: outside hire loss — verification .504, fabrication support .349, outside pressure .319, selected M5 cell .291, credential emphasis .204. Employer surplus loss — fabrication support .491, M5 cell .343, credential emphasis .263, outside pressure .250, quality .217. Response panel employer surplus loss: fabrication support .494, M5 cell .348, verification .298, outside pressure .255, credential emphasis .222. These are interactions-inclusive sensitivity indices, not causal estimates. In p01 M5 sweep, demand and missing-tariff assumptions dominate outside hire loss (median total-order .683 and .455). Fine-grained real exposure, demand, competence, verification, service contractual outcomes and actual retention data would particularly improve empirical inference.

## 7. Reproduction and bounded qualification

28 outputs, approximately 117 MiB, include exact admission receipts, frozen level/design/evidence snapshots, all scenario/world/parameter IDs, paired metrics and class arrays, full hulls, type comparisons, stress contrasts, tensor sensitivity, baseline and exploratory matched regret, and 97 paired complete trace cases (194 sides; 1,176 waves; 32,928 state events). All output interpretation tags are conditional. See qualification receipt. No model fit or representativeness validation is possible with these inputs alone. No legal inference, conduct prevalence, actual harm, welfare, or causal effect is identified. Prospective public protocol freezing and independent peer review are pending.
