# The Market for Kittens — Paper VII (provisional), M00
## Before the first job: revealed interests, life trajectories and technology-career outcomes

**Disposition: METADATA_QUALIFIED_ONLY — seven research routes identified, zero hypotheses admitted.**

### Why this pivot

Paper V's conditional results did not establish a validated prospective qualification rule. Its subsequent MVIR and AI-assisted MVIR proposals were unvalidated assessments. Instead of asking a beginner to perform a short task and attaching consequences to a score, this separate research programme investigates evidence already present in people's lives. The question is whether naturally occurring, prior, voluntary patterns of behavior predict meaningful later outcomes, not whether a candidate passes a new gate. Preserve Paper V and its earlier findings; this is a provisional new paper number because Paper VI is already in progress.

The motivating "dinosaurs" story is a hypothesis generator, not a feature with an estimated coefficient. The object of interest could equally be biology, maps, music, languages, models, household repair or a later emerging interest. Potentially informative behaviors include sustained curiosity, constructing and modifying things, learning independently, diagnosing problems, understanding systems, and organizing cooperative projects. Distinguish the activity itself, recurrence, self-initiation, access, instruction and reported motivation. Avoid equating a hobby with an innate trait or lack of a hobby with inability.

### What existing research supports (and does not support)

- DeLoache et al. (2007), [Planes, trains, automobiles—and tea sets](https://pubmed.ncbi.nlm.nih.gov/18020834/), describes intense early interests from parent reports. It does NOT establish any later IT career relationship. Topic preferences may vary with culture, opportunity and gender; do not make a dinosaur marker a screening rule.
- Low et al. (2005), *The stability of vocational interests from early adolescence to middle adulthood: a quantitative review of longitudinal studies*, DOI 10.1037/0033-2909.131.5.713, supports investigating the developmental trajectory rather than a single recollection. It does not validate our proposed marker.
- Nye et al. (2012), [Vocational interests and performance](https://pubmed.ncbi.nlm.nih.gov/26168474/), examines links between vocational interests and performance/persistence across research. General interest–occupation fit literature is a basis for a question, not IT-specific childhood prediction or post-AGI validation.

A case series of thriving engineers remembering similar childhood hobbies would be interesting qualitative evidence but cannot establish predictive value. It omits people with the same backgrounds who entered other occupations or did not thrive, and people without such backgrounds who did. The denominator, life opportunity, selective memory and selection into IT matter. A credible prospective design must sample across career branches and use measures recorded before the outcome.

### Evidence and data reconnaissance

| Source | What makes it useful | Limitation / decision |
|---|---|---|
| NLSY79 Child & Young Adult | Historical public-use archive in local custody; repeated activity questions before adult occupational outcomes | First metadata-qualified route; outcome roster, age-window, attrition and sample support not yet qualified |
| 1970 British Cohort Study | The actual age-10 maternal questionnaire asks about construction toys (including Lego/Meccano), books, museums, libraries, sport and other activities at three frequencies | Strongly relevant language- and programming-independent replication route. Detailed occupational data require controlled access; neither linked data nor exact detailed outcome mapping acquired |
| ELS:2002 | Adolescent hobbies, leisure reading and computer use; follow-up occupations | Public two-digit occupational category combines computing and maths; detailed classification restricted. Separate broad-outcome study only |
| NELS:88 | Eighth-grade activities and adult follow-up | Exact public occupational granularity not checked |
| HSLS:09 | Early math/science interest and identity, school trajectories | No sufficiently mature career endpoint verified |
| Project Talent | Early interests with later careers in a historical cohort | Access not verified, very different economy |
| ASPIRES | Longitudinal youth STEM aspirations and opportunity | Useful for context and design, not mature IT outcomes |

See source/cohort-ledger.tsv for official documentation links, access and disposition. Particularly relevant sources: [BCS70 age-10 instrument](https://discovery.closer.ac.uk/item/uk.cls.bcs70/ef6d80b2-a79c-4530-a21c-16d7bb56b846/1), [BCS70 child sweep SN 3723](https://beta.ukdataservice.ac.uk/datacatalogue/studies/study?id=3723), [BCS70 history SN 6943](https://beta.ukdataservice.ac.uk/datacatalogue/studies/study?id=6943), [controlled occupation dataset SN 9115](https://beta.ukdataservice.ac.uk/datacatalogue/studies/study?id=9115), [NLS childhood activities](https://nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/attitudes/activities-pro-social-behaviors), [NLS occupation documentation](https://nlsinfo.org/content/cohorts/nlsy79-children/topical-guide/employment/occupation). Access status is a reconnaissance finding, not assurance that access will be granted. We have not identified a directly usable longitudinal dinosaur-interest item.

### Actual execution: NLSCYA archive dictionary

Historical 1979–2020 public-use snapshot, exact filename, bytes and SHA-256 pinned in source/metadata_contract.json. Previously used in Paper V; a newer release exists and is not interchangeable. The Python metadata audit verifies the CSV header against the SDF, extracts only requested SDF/CDB variable names, years and response labels, discarding frequencies, and enumerates candidate outcome roster definitions. Independent base R replay matches the output. We do not consume respondent rows or export outcome frequencies. During manual dictionary reconnaissance, some predictor-category marginal summaries were visible; no predictor/outcome pairing or outcome marginal inspection was performed.

- **86,938** exact header/SDF reference matches.
- **34** childhood item-wave references, **108** exact value labels and **52** additional metadata support fields.
- Nine occupation waves (2004–2020); 27 wave/family slot checks; five occupation slots versus seven to eleven roster slots per wave. Not proof of a link between slots or that all jobs were coded.
- Candidate primary language-independent observable: binary leisure reading in summer, 1992–2000. Reading in 2002/04 changes to ordinal frequency. After-school reading likewise changes format. Reading is a narrow proxy and not proof of persistent self-directed inquiry.
- Secondary variables: reported programming, gaming, who taught the child computer use, and home access; 1998/2000 coding verified, including invalid multiple-answer states. Early 1994/96 wording/coding differences are quarantined. Computer practice is already domain exposure; it does not identify ability in an unexposed person. Family support and resources are context rather than a behavioral proxy.

No occupation marginal counts, predictor/outcome cross-tabulations, fitted models or individual guidance outputs are part of the milestone. Historical Paper V data-coverage limitations motivate strict missingness handling, but are not counts for this new cohort or endpoint.

### Research sequence

1. **M01:** freeze the precise eligible cohort, observation/routing rules, independent occupation-code frame, family-separated split, support and precision thresholds before any new joint analyses; run marginal-only feasibility checks and publish missing/unknown states. Candidate D1 is a repeated binary leisure-activity exposure at ages 10–14, with a fixed adult anchor at 28–32. Do not select the anchor because a job code or desirable outcome appears. If coverage is inadequate, stop or pursue another source; do not expand occupational definitions to obtain positives.
2. **M02**, conditional on admission: test incremental prediction over cohort, opportunity and other prespecified baseline context; compare to other occupation groups, assess uncertainty, calibration, family clustering and missingness. No score, cutoff or gate for candidates.
3. **M03+:** examine persistence/multidimensional outcomes (participation, earnings, satisfaction, advancement) separately rather than collapsing them into an undefined "success". Seek independent British-cohort replication with lawful access, then prospective voluntary life-history studies. Study late entrants and those who left or chose other careers. Historical results cannot establish an AI-era effect.
4. **Later, separate questions:** in a post-AGI scenario, is prior history associated with independently assessed outcomes from real work using AI, or with a person's ability to choose goals, judge evidence, identify mistakes and improve solutions? Is any form of biographical guidance actually beneficial to prospects relative to neutral information and accessible exploration? Association does not answer this causal question.

See source/hypotheses.md for seven separate hypotheses (none admitted), explicit draft pre-count plan, guardrails and discovery interview design. No research participant recruitment or personal-data collection took place.

### What we can tell prospects today

We cannot say that childhood dinosaurs, Lego, reading, computer use or any other hobby predicts an individual's career success. One may reflect on repeated activities one enjoyed without external rewards, what resources made them possible, and how interests changed over time. Such reflection is exploratory, voluntary and non-diagnostic. No childhood profile is a necessary or sufficient condition for IT participation. Someone else's correlated biography cannot disqualify a person, nor prove that an expensive training course will pay off.

### Reproducibility boundary

M00 qualifies dictionary correspondence and an executable metadata audit only. It does not establish cohort linkage, causal effects, occupational success, a predictive model, sample adequacy, transport to the current or hypothetical AGI market, or a recommendation policy. Raw archive/person data are not redistributed. The source route list is documentation reconnaissance; only the pinned local archive was actually replayed. Scripts and generated metadata are bundled separately from the archive.
