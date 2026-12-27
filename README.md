# The Market for Mentors — research starter (v0.14.0)

**Status:** PREANALYSIS_DRAFT / M0-M14: final technical synthesis and public reproducibility candidate; empirical target quantities remain unidentified.
**Protocol date:** 2026-12-26.  
A neutral study of the Russian IT career-mentoring marketplace, with 2R.ru (Дверь) as the initial case. Neither the critics nor the operator are presumed correct. This repository does not establish fraud, causal effectiveness, industry-wide prevalence, or individual wrongdoing.

## Run now

Only base R is required. Recommended Mac runtime: CRAN R 4.6.2 arm64 (Sonoma+); R >= 4.3 is intended. From the repository root:

```sh
Rscript --version
Rscript --vanilla tests/test.R
Rscript --vanilla run.R
# equivalent: make check && make model
```

The runner writes `results/` (or a new directory passed as the sole positional argument). It refuses a nonempty output directory to avoid silently replacing a previous run. For another run: `Rscript --vanilla run.R results-02`. No network, external R package, database, or API credential is used. Generated results are deliberately not committed.

* [Preregistration draft](protocol/PREREGISTRATION-v0.1.0.md) — freeze before prospective collection and any confirmatory fitting.
* [Source and data dictionary](data/README.md) — input evidence, source IDs, audit and data boundaries.
* [Model contract](docs/MODEL.md) — equations, parameter meanings, outputs, limitations.
* [Mac and GitLab setup](docs/SETUP.md) — installation, optional later tooling, freeze and CI.
* `data/sources.csv`, `data/observations.csv`, `data/claims.csv` — public and stakeholder evidence, with locators and carefully restricted uses.
* `config/axes.csv`, `config/providers.csv`, `config/policies.csv` — exposed assumptions; **not fitted estimates**.
* `R/model.R`, `R/pipeline.R`, `run.R` — deterministic scenario calculations.
* `tests/test.R` — unit, boundary, semantic and repeatability checks.
* [Qualification status](docs/QUALIFICATION.md) — measured checks and still-required runtime receipts.

## What this version does

M0 preserves reported numbers without combining incompatible populations. M1 computes conditional enrollment implications, review selection equivalence, tariff break-even, marginal incentives for delivery investment, and a two-provider static visibility counterfactual. It is not a Bayesian fit, market equilibrium, or a fraud detector. All scenario outputs explicitly say CONDITIONAL_SCENARIO_NOT_ESTIMATE.

## Private evidence and ethics

Do not commit candidate names, handles, personal correspondence, HR records, raw CVs, non-public payment records, or raw video transcripts. Preserve source originals and SHA-256 hashes in a separately access-controlled evidence vault. The supplied transcripts are referenced by Library attachment ID and timestamp/line locators; not redistributed here. The contents of this private repository may later be split into a public, disclosure-reviewed version. No outreach, scraping, identity matching, or adjudication is performed by these scripts.

The protocol is a draft written **after** exploratory exposure to both transcripts and public pages, but **before** collecting a prospective confirmatory cohort. It is not a registered or externally timestamped protocol until the study owner takes that step. Freeze a commit and signed/annotated tag, disclose prior exposure and log all amendments.

## v0.2.0 — public-evidence-only M2 extension

The owner has moved away from mandatory questionnaires; see [Amendment 001](protocol/AMENDMENT-001-v0.2.0.md) (draft pending review/freeze). M0/M1 remain available. [M2 model contract](docs/M2-MODEL.md) documents the external benchmarks, parameter provenance, conditional compatibility tests, tipping points, and exact finite-design sensitivity analysis. No survey rates or benchmark ratios are treated as estimates of this marketplace.

```sh
make check-all           # M0/M1 and M2 tests
make model-m2            # writes results-m2/
Rscript --vanilla run-m2.R results-m2-02
```

[Current local qualification receipt](docs/QUALIFICATION-v0.2.0.md) records independent M1 and M2 runtime replay, including cross-locale artifact comparisons. CI and pinned-shell replay remain separate gates.

## v0.3.0 — M3 dynamic agent-based simulation

[Amendment 002](protocol/AMENDMENT-002-v0.3.0.md) records the public-data-only dynamic design and new mentor rebuttal (self-report, not calibration). [M3 model contract (ODD-style)](docs/M3-MODEL.md) specifies all state transitions, synthetic factors, replicated sensitivity, paired contrasts and limitations. No new R dependencies required.

```sh
make check-complete
make model-m3
# another run to a new directory
Rscript --vanilla run-m3.R results-m3-02
```

[Current M3 local qualification receipt](docs/QUALIFICATION-v0.3.0.md) records completed simulations, cross-locale replay and conserved M1/M2 results; it supersedes earlier local runtime status only for these tested bytes.

## v0.4.0 — M4 adaptive salary-linked marketplace

[Amendment 003](protocol/AMENDMENT-003-v0.4.0.md) (exploratory draft) and [M4 model contract](docs/M4-MODEL.md) define the exact advertised Go tariffs, delayed postpayments, cash constraints, adaptive acquisition, entry/exit and limits. [M4 qualification receipt](docs/QUALIFICATION-v0.4.0.md) distinguishes executable verification from empirical validation.

```sh
make check-complete
make model-m4
make model-m4-comparators
# alternative output directory
Rscript --vanilla run-m4.R results-m4-02
```

M4 uses only base R and writes results-m4/ (inputs, seed-level runs, stress, paired contrasts, sensitivity and two example traces). Separate results-m4-comparators/ contains a nominal-charge grid and evidence snapshots for the additional user-provided websites. Comparator tariffs do not calibrate the Go scenario; unavailable or ambiguous evidence is flagged, not imputed. Both runners refuse a nonempty destination.

## v0.4.1 — Second comparator evidence wave (no M4 core changes)

Fifteen further user-supplied websites are registered in the [wave 2 evidence contract](docs/M4-WAVE2-EVIDENCE.md).
The expanded schema preserves different currencies, salary bases, installment coefficients, salary increments, recurring training fees, payment pauses and incomplete or stale advertisements. It is an exploratory evidence collection, not a population survey or new dynamic experiment. The original eight comparator sites, all M0–M4 inputs, models and qualified outputs remain untouched.

```sh
make check-m4-wave2
make model-m4-wave2
# alternatively specify a fresh directory
Rscript --vanilla run-m4-wave2.R results-m4-wave2-02
```

The runner writes nominal_scenarios.csv, excluded_tariffs.csv, four exact input snapshots and SUMMARY.txt. No new R dependencies, network access or currency conversions are required. The extra qualification is local; CI remains unexecuted.

## v0.5.0 — M5 specialty-stratified tariff and missing-data experiment

[Amendment 004](protocol/AMENDMENT-004-v0.5.0.md) (exploratory draft) and [M5 model contract](docs/M5-MODEL.md) define the evidence taxonomy, public roster exposure denominators, specialty labour references, accounting, unknown-menu mechanisms and complete sensitivity design. [Qualification receipt](docs/QUALIFICATION-v0.5.0.md) records executed software gates and remaining empirical limitations.

```sh
make check-complete
make model-m5                 # results-m5/ must be new or empty
make mutate-m5
ruby tests/verify-m5-output.rb results-m5    # optional independent verifier
# another simulation to a new directory:
Rscript --vanilla run-m5.R results-m5-02
```

M5 reads every previous tariff, including excluded/incomplete rows, plus 16 recovered public profile tariffs. It reports 10 domestic specialty membership scenarios, with independently varied missing menus, salary bases, demand, payment world, evidence and activity; foreign terms remain separate nominal comparisons. No platform-wide headcount or financial total is computed. M4 retains adaptive bidding/entry/exit; M5 is a separate specialty and payment experiment with fixed synthetic exposures. No new R dependencies or network access required. All results are conditional synthetic quantities; not an estimate of actual outcomes.

## v0.6.0 — M6 comparative incentive bounds and partial identification

[Amendment 005](protocol/AMENDMENT-005-v0.6.0.md), the [M6 model contract](docs/M6-MODEL.md), and the [qualification receipt](docs/QUALIFICATION-v0.6.0.md) specify a conditional comparison of truthful, materially ambiguous and deliberately deceptive hypothetical practices. No individual mentor is labelled. M6 admits a complete M5 result directory and holds each world's enrolment and assessed contingent exposure fixed; 96 factorial and three supplementary assumption boxes explicitly vary collection, receipts, delivery and incremental accountability loss. Exact pairwise bounds, finite seed/world hulls, dominance, accountability-loss thresholds, and design sensitivity distinguish robust conditional implications from empirically unidentified effects.

```sh
make check-complete
# Only if results-m5/ is absent: make model-m5
make check-m6-admission
make model-m6                 # requires results-m5/, writes a fresh results-m6/
make mutate-m6
make verify-m6                # optional independent Ruby vertex/output replay
# alternative input and new output directories:
Rscript --vanilla run-m6.R results-m5 results-m6-02
```

Only base R for modeling; Ruby for independent verification. `results-m6/` contains 20 files, including all assumption/source snapshots, admitted input byte receipts and world features, 314,820 paired cell hulls, market and absolute contribution bounds, uniform preference, all-specialty preference, finite factorial sensitivity and explicit non-identification status. No actual conduct, profit, detection probability or prevalence is inferred. M4 bidding/entry/exit remain separate; this is not an equilibrium model. The observed tariffs and labour data are mediated by M5; M6 introduces no conduct-specific empirical calibration.

## v0.7.0 — M7 dynamic market selection under partially identified incentives

[Amendment 006](protocol/AMENDMENT-006-v0.7.0.md), [M7 model contract](docs/M7-MODEL.md), and [qualification receipt](docs/QUALIFICATION-v0.7.0.md) specify an exploratory deterministic dynamic capacity-pool experiment. It combines M4-inspired liquidity/bids/entry/exit with M5's specialty-specific conditional exposures and simultaneously feasible M6 conduct configurations. Four joint points per M6 box are finite scenarios **not sharp dynamic identification regions**. All 6,360 M5 seed-worlds and 99 M6 boxes cross the reference policy; a 16-policy factorial and three OATs cross three fixed M6 boxes. No person is classified and no empirical market share, equilibrium or policy effect is identified.

```sh
make check-complete
# If absent: make model-m5; make model-m6
make check-m7-admission
make model-m7                 # fresh results-m7/, complete results-m5/ and results-m6/ required
make mutate-m7
make verify-m7                # independent Ruby scalar trace and base-R output replay
# alternative output directory:
Rscript --vanilla run-m7.R results-m5 results-m6 results-m7-02
```

Only base R for modeling; Ruby for independent trace replay. Full output intentionally large (approximately 230 MB of CSVs, not committed): 3,968,640 dynamic trajectories summarized into 661,440 seed-cell rows; market hulls, all paired policy contrasts, sensitivity, actual selected monthly traces and exact inputs/receipts. Full run may take minutes and substantial RAM. No network, new packages or tools for execution. All earlier modules and evidence remain unchanged.

## v0.8.0 — M8 adversarial falsification and robust institutional comparison

[Amendment 007](protocol/AMENDMENT-007-v0.8.0.md), [M8 model contract and conditional findings](docs/M8-MODEL.md), and [qualification](docs/QUALIFICATION-v0.8.0.md) extend M7 without changing its dynamics, M6 bounds, M5 evidence or earlier outputs. M8 searches all admitted boxes and M5 seed-worlds for counterexamples, applies a common 16-policy factorial, and subjects every policy to the same pooled adversarial scenarios and structural stresses. Robustness is **within the tested finite design**, not a mathematical certificate over continuous parameter space or real-world policy efficacy.

A stakeholder assertion of universal résumé-fabrication instruction is **not corroborated as a universal fact**. Two explicit boundary contexts consider initial truthful-practice capacity of zero and a hypothetical 1% seed. Zero active capacity is absorbing under inherited M7 entry rules. Neither context is a prevalence estimate, and neither is pooled into preservation-domain policy comparison.

```sh
nix develop                    # or existing R 4.5.3 and Ruby
make check-complete
# Only generate missing input directories, in dependency order: model-m5, model-m6, model-m7.
make check-m8-admission
make mutate-m8
make model-m8                  # requires existing M5/M6/M7, new or empty results-m8/
make verify-m8                 # independent scalar Ruby and complete finite-output R verifier
# Optional repeat and locale comparison; use an installed UTF-8 locale:
LC_ALL=C LANG=C Rscript --vanilla run-m8.R results-m5 results-m6 results-m7 results-m8-C
LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 Rscript --vanilla run-m8.R results-m5 results-m6 results-m7 results-m8-UTF8
Rscript --vanilla tests/verify-m8-locales.R results-m8-C results-m8-UTF8
```

M8 requires base R, with Ruby for independent trace replay. On the qualified input there are 6,296,400 reference trajectories, 5,037,120 systematic policy records (reference subset reused), 56,448 selected local starts, 1,814,256 projected proposals, and 960,288 policy evaluations in the 60,018-scenario common bank. The 27 output files include compressed full finite-design arrays, exact coordinate/provenance tables, paired falsification witnesses, multi-objective minimax regret, sensitivity, and 155 selected monthly traces. Allow several minutes, substantial memory, and approximately 162 MiB of output per run in addition to earlier results. Private or generated data remain excluded from Git. No live platform contact, network/data collection or attribution of misconduct is required.

## v0.9.0 — M9 relational integrity, asymmetric information and employer-side externalities

[Amendment 008](protocol/AMENDMENT-008-v0.9.0.md), [M9 model contract and findings](docs/M9-MODEL.md), and [qualification receipt](docs/QUALIFICATION-v0.9.0.md) introduce a separate two-market expected-cohort flow experiment. Commercial integrity toward mentees and employer-facing fabrication support are independent latent behavioral dimensions (W/G/X/B). Training quality, contractual delivery, prior knowledge, actual claims, real competence and employer signals are explicitly distinct. Universal support/knowledge/adoption is a principal **scenario**, not an empirical prevalence estimate. Preserve M0–M8 definitions and results.

M9 admits the exact M5 outputs and its frozen public tariff, labor-market and roster evidence; M6–M8's previous conduct restrictions are not transplanted to changed definitions. The same candidate cohort, training, contracts and labor-market policy are compared with and without material false claims, including employer screening, assessments, posterior-like trust updating, performance failure, discovery-related separation and vacancy reopening. External effects on a fixed truthful outsider pool and always-truthful mentored pool, mentor/mentee/platform cash, employer costs and an incomplete resource balance remain separate. No aggregate actual-market welfare, damages, prevalence, individual wrongdoing or causal policy effect is identified.

```sh
nix develop
make check-complete
# Only if results-m5/ is absent: make model-m5
make check-m9-admission
make mutate-m9
make model-m9
make verify-m9
# Separate output directories for exact locale repeat:
LC_ALL=C LANG=C Rscript --vanilla run-m9.R results-m5 results-m9-C
LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 Rscript --vanilla run-m9.R results-m5 results-m9-UTF8
Rscript --vanilla tests/verify-m9-locales.R results-m9-C results-m9-UTF8
```

M9 uses base R and independent Ruby replay (already in Nix shell). Actual qualification includes 213,720 paired scenarios, 427,440 scenario sides, 8,280 finite sensitivity rows, 97 independently replayable trace pairs and two full locale runs. Around 117 MiB of generated output per run, excluded from Git. The eight institutional policies are compared on their identical scenario keys, with separate baseline and explicitly post-outcome wider panel regret checks. No external data access needed to execute the frozen experiment.

## v0.10.0 — M10 endogenous credential inflation and recruitment dynamics

[Amendment 009](protocol/AMENDMENT-009-v0.10.0.md), [M10 model contract and findings](docs/M10-MODEL.md), and [qualification receipt](docs/QUALIFICATION-v0.10.0.md) extend M9's relational taxonomy to a six-state deterministic dynamic expected-cohort model with aggregate claim propensity, truthful novice participation, employer trust, adaptive screening, technical assessment and replacement vacancies. M10 keeps mentorship enrollment and contractual composition fixed; it does not claim a calibrated labor-market equilibrium. Universal support/knowledge and strong social reinforcement are **scenario assumptions**. False claims are represented in the inexperienced support cohort, distinct from actual competence and genuine experience.

Every condition is evaluated with low/high initial propensity and a matched no-material-false-claims intervention on both. Both sides independently evolve; differences are conditional model total effects. Stationary candidates, strict active-market multiplicity, temporary institutional pulse, full factorial sensitivity and matched high-start employer-policy regret are computed; inactive and frozen response worlds are explicitly excluded from multiplicity. Numerical local Jacobian diagnostics are not exact equilibrium proof. Adverse and contrary effects are retained.

```sh
nix develop
make check-complete
# Only if results-m5/ is absent: make model-m5
make check-m10-admission
make mutate-m10
make model-m10
make verify-m10
# Reproducibility check in separate empty output directories:
LC_ALL=C LANG=C Rscript --vanilla run-m10.R results-m5 results-m10-C
LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 Rscript --vanilla run-m10.R results-m5 results-m10-UTF8
Rscript --vanilla tests/verify-m10-locales.R results-m10-C results-m10-UTF8
```

Actual qualification: 25,260 setting-worlds, 101,040 trajectories, 2,070 sensitivity rows, 48 selected independently replayed trajectories (including numerical Jacobian diagnostics on active traces), and two complete locale runs. Around 38 MiB per generated result directory (excluded from Git). Base R, Ruby standard library, no internet during execution. No new empirical numeric calibration, prevalence, causal impact or welfare established.

## v0.11.0 — empirical identification and research synthesis (M11)

[Amendment 010](protocol/AMENDMENT-010-v0.11.0.md) freezes the exploratory design; [research synthesis](docs/M11-RESEARCH-SYNTHESIS.md) separates empirical observations, conditional partial identification, and synthetic counterexamples from unresolved target claims. M11 consumes existing outputs of every predecessor (including both M4 tariff-comparator waves); run the earlier models first on a clean checkout. Existing output directories are never overwritten.

```sh
make check-m11
make mutate-m11
make check-m11-admission
make model-m11
make verify-m11
# Alternate fresh output directories for reproducibility:
LC_ALL=C LANG=C Rscript --vanilla run-m11.R . results-m11-C
LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 Rscript --vanilla run-m11.R . results-m11-UTF8
Rscript --vanilla tests/verify-m11-output.R results-m11-C .
Rscript --vanilla tests/verify-m11-output.R results-m11-UTF8 .
Rscript --vanilla tests/verify-m11-locales.R results-m11-C results-m11-UTF8
```

Only base R, offline. See [local qualification](docs/QUALIFICATION-v0.11.0.md). The actual marketplace's selection process, enrollment denominator, outcomes, mentor-type mixture, and employer-side causal effects remain unobserved, not estimated by simulation.

## v0.12.0 — claim-level adjudication and publication readiness (M12)

[Amendment 011](protocol/AMENDMENT-011-v0.12.0.md), [adjudication synthesis](docs/M12-ADJUDICATION.md), [qualification](docs/QUALIFICATION-v0.12.0.md).

M12 admits an existing complete M11 result set and its 90 predecessor receipt files. If M11 has not yet been executed locally, run `make model-m11` (which requires complete M0–M10 outputs) and `make verify-m11` first. M12 never overwrites existing results.

```sh
make check-m12
make mutate-m12
make check-m12-admission
make model-m12
make verify-m12
# Additional reproducibility qualification (fresh output paths):
LC_ALL=C LANG=C Rscript --vanilla run-m12.R . results-m12-C
LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 Rscript --vanilla run-m12.R . results-m12-UTF8
Rscript --vanilla tests/verify-m12-output.R results-m12-C .
Rscript --vanilla tests/verify-m12-output.R results-m12-UTF8 .
Rscript --vanilla tests/verify-m12-locales.R results-m12-C results-m12-UTF8
```

All calculations use base R, offline. `results-m12/PUBLIC-DRAFT.md` is a qualified-scope projection **for disclosure review, not authorized publication**. Claim, evidence and links registers contain private transcript locators and earlier self-reports; do not release the private repository wholesale. The disposition and release gates distinguish evidence gaps from unsupported allegations and candidate text for an independent reviewer. No empirical target is identified simply by repeating a claim or finding a conditional synthetic counterexample.

## v0.13.0 — adversarial review and report preparation (M13)

[Amendment 012](protocol/AMENDMENT-012-v0.13.0.md), [adversarial review](docs/M13-ADVERSARIAL-REVIEW.md), [independent reviewer packet](docs/M13-REVIEW-PACKET.md), [local qualification](docs/QUALIFICATION-v0.13.0.md).

This phase performs internal red-team review of all 50 prior claims, adds frame-coverage, dependence and causal-equivalence stress designs, and generates a standalone public-facing **candidate** from locked, separately reviewed public wording. It requires the complete M12 result set and its inherited receipt chain. Run M0–M12 first only if their outputs are absent. Do not copy the private research repository to a public location.

```sh
make check-m13
make mutate-m13
make check-m13-admission
make check-m13-firewall
make model-m13
make verify-m13
# Reproducibility (fresh output paths):
LC_ALL=C LANG=C Rscript --vanilla run-m13.R . results-m13-C
LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 Rscript --vanilla run-m13.R . results-m13-UTF8
Rscript --vanilla tests/verify-m13-output.R results-m13-C .
Rscript --vanilla tests/verify-m13-output.R results-m13-UTF8 .
Rscript --vanilla tests/verify-m13-locales.R results-m13-C results-m13-UTF8
```

`results-m13/PUBLIC-REPORT.md` is held for disclosure review. An independent executable checker and internal adversarial review are **not independent human peer review**. Eight release gates remain blocking, including independent methods/subject review, source archiving, truthful disclosure, factual correction opportunity and explicit release authority. All fifteen empirical estimands still remain unidentified. No publication or external contact is performed.

## v0.14.0 — final research synthesis and public-only reproducibility package (M14)

[Amendment 013](protocol/AMENDMENT-013-v0.14.0.md), [final private synthesis](docs/M14-FINAL-SYNTHESIS.md), [qualification](docs/QUALIFICATION-v0.14.0.md).

This phase requires the complete M13 result set and its receipt chain. It reconstructs the four public mathematical grids independently from re-inspected public aggregate anchors, adds unequal firm volumes, illustrative learner-facing incentive sensitivity and exhaustive public-source deletion. All actual empirical targets remain unidentified. The public report deliberately omits private model witness counts, private source locators and individual tariffs. No added R dependencies.

```sh
make check-m14
make mutate-m14
make model-m14
make verify-m14
make check-m14-export
# Reproducibility with separate fresh output directories:
LC_ALL=C LANG=C Rscript --vanilla run-m14.R . results-m14-C
LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 Rscript --vanilla run-m14.R . results-m14-UTF8
diff -rq results-m14-C/public-package results-m14-UTF8/public-package
```

Open `results-m14/public-package/expected/REPORT.md` for the final technical draft. Only the exact `public-package/` directory is the candidate for eventual public distribution. It has a manifest and complete public-only reproduction instructions.

**Release is held.** No independent human review, complete source archive, truthful funding/conflict disclosure, factual-response opportunity, disclosure review or release authority established. The public package has proposed reuse terms pending rights-holder approval. No private result receipt or repository history is included. Do not publish this private repository or send unreviewed materials to a public mailing list.
