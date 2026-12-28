# M19 sources and scope

Primary project source: manifest-bound II-M17 and II-M18 model
specifications, executable sources, independent reference code, exact
layered support and M18 full frontier. See baseline/m17/SOURCES.md
and baseline/m18/SOURCES.md. No new empirical observations or
calibrated labour-market parameters enter M19.

Methodological context (metadata/abstracts consulted 2026-12-28):

- Marc Rigter, Bruno Lacerda, Nick Hawes (2021), “Minimax Regret
  Optimisation for Robust Planning in Uncertain Markov Decision
  Processes,” Proceedings of AAAI 35(13), 11930–11938.
  https://ora.ox.ac.uk/objects/uuid%3Ac285e93d-58c1-4939-b900-960e3dd15dff
  https://arxiv.org/abs/2012.04626
- Asrar Ahmed, Pradeep Varakantham, Yossiri Adulyasak, Patrick
  Jaillet (2013), “Regret based Robust Solutions for Uncertain
  Markov Decision Processes,” Advances in Neural Information
  Processing Systems 26.
  https://papers.nips.cc/paper_files/paper/2013/hash/e1e32e235eee1f970470a3a6658dfdd5-Abstract.html

These papers provide context for regret under uncertain transition
models and coupled versus independent uncertainty. We do not
claim to implement either article's particular algorithms. M19's
finite fixed-trajectory oracle, optimistic endpoint-kernel upper
bound, stop sandwich, policy lottery exact separation and
qualification are our own construction within the inherited model.
Neither cited work provides empirical support for our parameter
choices or career-strategy implications.
