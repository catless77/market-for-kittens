# Sources

**No new empirical data.** M13 is the sole model/input predecessor; included earlier M12/M11/M10/M08 materials are unchanged. The prepared and installed M13 manifests matched at entry, and both complete payloads verified. M13 was installed but untracked at entry; the operator was responsible for commits. M14 makes no changes to the Git checkout.

Methodology:

- “A tutorial on multiobjective optimization: fundamentals and evolutionary methods,” *Natural Computing* (DOI 10.1007/s11047-018-9685-y; https://link.springer.com/article/10.1007/s11047-018-9685-y). Context for epsilon-constraint scalarization and weakly dominated ties. Bibliographic metadata and abstract/method excerpt retrieved; full article access not relied on.
- “Multiobjective Optimization of Mixed-Integer Linear Programming Problems: A Multiparametric Optimization Approach,” accessible at https://pmc.ncbi.nlm.nih.gov/articles/PMC8248908/ . Context for epsilon constraints and weighted sums. Our model is a convex lottery over finite policies, not that paper's mixed-integer algorithm.
- M13 SOURCES.md (included verbatim under baseline/m13/) gives prior POMDP, robust planning and minimax-regret methodological sources. M14's support-line bound follows directly from LP weak duality and the cap RHS change, proved in MODEL, and its attainability bound from the convexity of ex ante lotteries.

These sources are methodological motivation only; none calibrates the illustrative labour-market or career-entry parameters.
