# IV-M02 sources and scope

## Frozen repository inputs

- II-M38 is the frozen final Paper II report; M27 is its inherited dynamic graph and saved-policy replay engine. Pin the complete SHA256SUMS manifests for II-M27, II-M38 and IV-M01 in the actual repository, and directly pin the original graph, its design, selected saved policy and support files and underlying materialization tables.
- capture-II.R invokes the original R graph read-only, on two actual named finite environment rows from the archived M17 materialization as admitted by M27; it obtains constants, per-date transformed kernels, selected saved witness columns and all reachable paths. The two environments remain fixed throughout. No full-world optimizer, closure expansion, selection of optimal policies or new Paper II results.
- inputs/m01-reference/model.py and its inputs/worlds.json are copied byte-for-byte from frozen IV-M01; the exact anchor kernel is called from that source. Their identities are pinned along with the entire M01 manifest.
- inputs/constructed-extension.json introduces new synthetic high/evidence application kernels, preliminary verification mass, duration factor, training probability and three explicitly defined shared-record institutions. No calibrated parameter values.

## Theoretical foundations (metadata and abstracts checked 2026-12-28)

- Jovanovic (1979), “Job Matching and the Theory of Turnover”, Journal of Political Economy 87(5), 972–990. DOI 10.1086/260808. Match quality and turnover under learning; motivates separating ordinary separation from verified misrepresentation.
- Holmström (1999), “Managerial Incentive Problems: A Dynamic Perspective”, Review of Economic Studies 66(1), 169–182. DOI 10.1111/1467-937X.00083. Career concerns and hidden action influencing future assessment; IV-M02's dated record is not a reproduction of Bayesian career-concerns equilibrium.
- Farber and Gibbons (1996), “Learning and Wage Dynamics”, Quarterly Journal of Economics 111(4), 1007–1047. DOI 10.2307/2946706. Employer learning through observed performance; motivates separating current actual skill from historical represented skill and avoiding unobservable employer oracle access. No wage-dynamics calibration.
- Kroft, Lange and Notowidigdo (2013), “Duration Dependence and Labor Market Conditions: Evidence from a Field Experiment”, QJE 128(3), 1123–1167. DOI 10.1093/qje/qjt015. The study distinguishes callbacks and unemployment duration; it does not identify our broad noncareer-spell effect or actual career hires. The inherited rho=.85 is a constructed scenario, not an estimate.

Retain the IV-M01 literature audit on signalling, moral hazard, multitask incentives, relative rewards and compatible multiple jobholding. This limited check motivates the theoretical constructs; a comprehensive literature synthesis, empirical identification, contractual evaluation, false-positive discipline, fairness and privacy review remain future obligations. No real data or laws are asserted.
