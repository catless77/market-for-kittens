# The Market for Kittens II — II-M19
Full-closure minimax regret with optimistic oracle pruning.

Base R, no packages or network required. Read MODEL.md, RESEARCH-NOTE.md,
SOURCES.md and VERIFICATION-RESULTS.txt.

All six previously unresolved minimax-regret cells close numerically.
J1 and J2 close through an independently checked optimistic
known-world oracle bound and a feasible stop policy; J3 closes by
complete fixed-trajectory separation and certified robust pricing.
The other 24 cells are inherited unchanged. No stage-game or empirical
model change. The full panel is constructed, not an empirical forecast.

## Run

    cd paper-II/II-M19
    shasum -a 256 -c SHA256SUMS
    make qualify
    make plot

Regenerate into a separate directory:

    LC_ALL=C LANG=C Rscript run.R results
    LC_ALL=C LANG=C Rscript report.R results
    LC_ALL=C LANG=C Rscript verify.R results
    LC_ALL=C LANG=C Rscript verify-report.R results

The default verifier checks all six contexts. The optional second
argument (a context ID) is only for scoped mutation tests, not full
qualification. `make reproduce` validates byte-identical result CSVs
without overwriting the shipped expected directory.

## Tables

- coverage.csv: full labelled endpoint sequence count by base/path.
- state_dag.csv: all-events tree vs sufficient oracle state counts.
- oracle_groups.csv: optimistic oracle upper and exact/sandwiched
  group oracle range, plus explicit production DP count.
- initial_oracle.csv: actual fixed-world oracle for every finite/panel world.
- rounds.csv: two J3 master bounds, full regret witness and numerical gaps.
- support.csv, rules.csv, first_actions.csv, dual.csv: history-policy
  lotteries and global regret master pricing certificates.
- group_regret.csv: full-J3 group utility/employment/distress and regret extrema.
- separation.csv: actual worst closure witnesses and admission results.
- refined.csv: six positive-regret intervals; incumbent sources.
- full_frontiers.csv: complete 30-cell report, retaining legacy
  negative-regret sign and independent M17/M18/M19 provenance.

Included predecessor sources and essential exact support tables
are sealed by the M18 manifest. We do not duplicate unneeded
stage-game outputs, rerun the graphs or launch a generic J2
exact separator; the observed four stop certificates cover
J1/J2 analytically. Production explicitly fails closed if that
specialized stop certificate ceases to apply. J3 has an exact
replay path and explicit finite row-generation termination policy.
