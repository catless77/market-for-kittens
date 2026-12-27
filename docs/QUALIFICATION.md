# Qualification receipt — v0.1.0, 2026-12-26

Disposition: SOURCE_IMPLEMENTED_RUNTIME_PENDING. This is NOT a passed R-runtime or empirical qualification.

Observed host: Apple Silicon (arm64), macOS Sonoma Darwin 23.6.0; Git 2.54.0, Homebrew available. R and Rscript not found on PATH or usual framework/Homebrew locations. No system installation attempted. Tests/test.R is provided but was not executed in this environment. First operator actions are installation of a compatible R runtime and execution of tests and model as described in SETUP.md. CI configuration is a template and registry tag/runner compatibility unverified. Report failures as failures; do not promote on source review alone.

Independent arithmetic witnesses (expected results, not run receipts and not estimates):
- For the reported 2550-count anchor with hypothetical p=.20, q=.70, f=1, m=1, implied placements 3642.857142857; implied enrollments 18214.285714286.
- With dissatisfied fraction .20, complaint .30, settlement .95, negative verification 1, positive publication .70: negative publication .003/(.003+.56)=0.0053285968, i.e. approximately 0.533% of published reviews.
- Reported hypothetical pure tariffs 230000 vs 860000, c=1, d=1: break-even 0.2674418605. With c=.8 and d=.9: about 0.3714470.
- Critic's hypothetical 300000/30 leads and conversion .30: CAC 33333.3333 at admission 1, 66666.6667 at admission .5, 100000 at admission 1/3.
- Illustrative margin 70000+200000*.5*.8-100000=50000; alternative 70000+200000*.1*.8-20000=66000 (ignoring refunds/fees for this witness).
- Quality increment 200000*.4*.8-80000=-16000; adding 20000 assumed reputation PV gives +4000.
- Organic score 2:1, bid 1:2: pure organic share 2/3:1/3 and pure paid share 1/3:2/3. This linear allocation is stylized, not a reconstruction of actual ranking.
- A 95% SRS worst-case precision of 5 percentage points: n=ceiling(1.96^2*.25/.05^2)=385. No SRS assumption for convenience surveys.

Current gates: raw transcript bytes/hashes not included; public snapshots transcribed and cited but not independent audit; no raw enrollment, employer, payment, moderation, rank or complaint data; no sample frame, no Bayes fit, no empirical identification. Freeze requires owner review.

Observed static verification (2026-12-26): external Ruby CSV parse found 11 source, 33 observation, 9 claim, 50 scenario-axis, 2 synthetic-provider and 6 synthetic-policy rows, with complete fields and consistent column counts. All cross-referenced source IDs resolved; observation/source IDs and axis pairs were unique and the H01–H09 register was exact. Independent arithmetic reproduced the 18,214.2857 conditional-enrollment, 0.0053285968 negative-publication and 0.3714470284 tariff witnesses. The Cartesian products contain 2,276 expected M1 rows in total (504+128+9+3+1,620+12); these counts were checked independently, not produced by running the R model. R runtime and CI qualification remain pending.
