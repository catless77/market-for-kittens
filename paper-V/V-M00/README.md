# V-M00 — Paper V research protocol

**The Market for Kittens V: Cognitive Heterogeneity, Career Choice and Optimal Entry into the IT Labour Market**

Status: `PROTOCOL_DRAFT / DATA_ADMISSION_PENDING` (2026-12-29).

Read [RESEARCH-PROTOCOL.md](RESEARCH-PROTOCOL.md) for the frozen M00
proposal, research questions, hypotheses, mathematical specification,
source register, empirical identification limits, and V-M01 data gate.
The protocol is a draft written before analysis of the proposed microdata,
not an externally registered preregistration or an empirical result.

## Next step

V-M01 must acquire the documented, publicly available NLSCYA extract
(or full cohort archive), preserve release and checksum provenance, and
conduct a blind variable, record, event and sample-flow audit before
estimating a cognitive-outcome relationship. M00 does not contain
participant-level data and has no dependency on Papers I–IV. A local
DNS failure prevented archive acquisition during the M00 reconnaissance.

Keep raw microdata under a private, ignored path (e.g.
`paper-V/private/`); verify the ignore rule before acquiring data.
Commit only permitted code, extraction specifications, metadata, and
disclosure-reviewed aggregate results. No human-subject recruitment
or data acquisition is authorized by this milestone alone.

## Verify this milestone

From `paper-V/V-M00`:

```sh
shasum -a 256 -c SHA256SUMS
```

This verifies the exact two documentation files, not research findings,
data custody, statistical estimators, or an executable economic model.
