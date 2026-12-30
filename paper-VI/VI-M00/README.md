# Game of Mentors — VI-M00

**Disposition:** `PROCEED_TO_VI_M01_SYNTHETIC_GAME; EMPIRICAL_CALIBRATION_NOT_ADMITTED` (2026-12-30).

This additive protocol milestone establishes an evidence/assumption boundary and a preregistered starter-game design, not empirical or simulated findings. The working title is *The Market for Kittens VI: Game of Mentors*.

- `RESEARCH-PROTOCOL.md`: research charter, source audit, literature, actors/strategies, prospective data contract, mathematical specification and VI-M01 admission/qualification gate.
- `sources.tsv`: six platform-policy/description observations and twelve literature entries, with version/locator and limits (tab-separated UTF-8).
- `hypotheses.tsv`: H1–H7, preregistered directions, counterconditions and outputs.
- `m01-design.json`: frozen synthetic design; 46,656 parameter cells, four profiles per cell. No parameter represents a measured 2R value and no payoff experiment has been run.
- `PREDECESSORS.sha256`: read-only reference pins (Paper I M20 and Paper III M12 in the project checkout); no predecessor modification.
- `verify.sh`, `SHA256SUMS`: check sealed document integrity, structural inventory, source and hypothesis coverage, and the M01 grid cardinality. Verification does not authenticate external facts or validate a not-yet-built game.

Run `bash verify.sh` from any current directory (requires Bash, awk, jq, shasum). From the repository root, additionally run `shasum -a 256 -c paper-VI/VI-M00/PREDECESSORS.sha256` to compare predecessor custody. In the distribution, the outer installer provides a no-write check and an explicit additive install. There is no Git staging, commit, tag, publication or push step.

The next milestone should build and qualify the limited game exactly as documented, preserve all grid cells/caveats, and report contrary or null results. A wider empirical program requires separate evidence admission and ethical/privacy review. No participant-level records or individual mentor classifications are included.
