# M20 exact-build receipt

2026-12-27 | v0.20.0-review | controlled editorial candidate only.

Input: M19 local source archive, SHA-256 `11adf9baa7f1cc3a9d1aa99bf452b360657a64ec1ef7fab12172f06b62adec4a`, all 127 manifest entries verified prior to revision. Local M19 reviewer packet SHA-256 `65bb910d5dc67485c22f07c40e9223b745bbc27a372f04cfc7cda517f7983b87`. Historical inputs and original M19 remain unchanged. The reconstructed reviewer R text was inspected and replayed against unchanged M19; original attachment-byte identity is not attested. Reviewer attachments are not distributed.

Executed:
- `make reproduce frontier-reproduce frontier-mutants review16-reproduce review16-mutants review17-reproduce review17-mutants review18-reproduce review18-mutants review19-reproduce review19-mutants review20-reproduce review20-mutants`
- `make review20-pdf-mutants` (includes final R generators/validators, source role verification, LuaLaTeX, Biber, repeated LuaLaTeX, Ghostscript extraction, named final-text roles, and M19/M20 mutants). Final execution after reference layout adjustment.
- Rendered the supplement with Pandoc and LuaLaTeX, using supplement.yaml and SUPPLEMENT.md.
- Rendered final main PDF (14 pages) and supplement (18 pages) via Ghostscript for visual inspection. Final reference layout adjusted to avoid one orphaned reference page. Pages 1–11 of final main at the previous 85 dpi rendering resolution compare byte-for-byte identical; final pages 12–14 inspected directly.

All specified checks passed. There are 43 distinct rejected mutation cases, including eight M20 cases and the simulated extracted-text premise drift identified by Astra. The latter mutates extraction rather than the PDF binary. Verification is bounded to declared calculated values and selected source/rendered text positions. The original source note hashes bind author observations, not the underlying sites. Ghostscript emitted cache-permission warnings but generated extraction and page images. Exact PDF-byte identity on different hosts is not claimed.

The reviewer packet embeds these exact local PDF bytes. The separately delivered source archive includes a private author-controlled chart rendering, not authorized for redistribution. No human acceptance, empirical confirmation, source-owner communication, public archival deposit or release authorization is implied. See RELEASE-READINESS.md and SUPPLEMENT.md.

## SHA-256 (exact local build outputs and source bindings)
90448f3d82877032c498c327124e643de78c4eba1127de3450961f82c47ba13a  exact-build/2r-research-M20-paper.pdf
37e41eb984c7426e28f32c7a9308bf0b1879a28b2b7162e50ea8c8ef5f264180  exact-build/2r-research-M20-supplement.pdf
01514e3c9f16ac0a9284a8864d18957a5817e8e1a428e38ebf12fc0bc6c5f1b3  paper.tex
1385d1105acdd101dd825faaeeb8b12969fe8a093edc9a0ff79e6ecdf0b56b8a  references.bib
090c07bc7f5508363486f334c557e7cef33e005fc7e14da0233d2da7837d436f  generated/frontier-values.tex
d2440cdd588e1d3bfa44d293195c5c1732b7a9210ad610b104fbdd3854618278  generated/review16-values.tex
34c724448784afc41e775a35f56d804cfb0d37efc4df078de6cb99feeb6ca119  generated/review17-values.tex
41a885322cb0bd0d48519f3b1d9574458e2dd2a489598ece8c928d56c3a08562  generated/review18-values.tex
76ee4a340d4bbc1eeb86ddd0e3a76a98a14a52cdaabd6d038474a23e3c7da839  generated/review19-values.tex
e442a43434a77945a4aa07e03d10db12c88cb9ff54aea68e4043e3509626f208  generated/review20-values.tex
8bf49187ea74a044332d71864fa4d27c9f32e18e3f711dc752d49d8615ae90b3  generated/values.tex
14ee9ee8589a90624a0c2d602f9a68d5b3dc8194dfe64afcb4dec77d22de50bc  generated/majority-frontier19.pdf
bba0842d017b4f5052a0070c4cbde0efa067629a23efa94c0860eb4265160153  SUPPLEMENT.md
a923365679f72faace71cedc13089fbe54e55c740896184e8ff575b31fcab004  supplement.yaml
aa148e8780c278c599aeef105bb0d36ba12cadf8abeca5ccc81a9e8008b31298  verify-review17.R
0b79d4ec4771cbe8d2c06637d83ebe748072b96f6536bc80ddab7f65372f9b30  verify-review19.R
64c5af7feb7afd14ec460568e5da05788f4cfb48c4fc411e80c1e52126a94ad2  verify-review20.R
29f80c8b42ac40b3486e8763c1b3834cf743280fd9c8365b7781de9a3d8baa0c  verify-placement19.R
f38475586ce6d82ffb21257be6ed5dbb30bea590a78a16fe8888e36157654728  test-review19-mutants.R
e877394a39781c98e00a0315a0beb096a68cee6b617378455c617bdce8a0ee5d  test-review20-mutants.R
e409e2669c0e65740f71f17881eaf4611b29b20a0ea122bfb4834c78f6a649e0  review20.R
47eecd3f30ddbec8c495b2a8dd66f30c6fe32406652660e0c20bda3091b092d1  review20-anchors.csv

## Tool versions

Rscript (R) version 4.5.3 (2026-03-11)
This is LuaHBTeX, Version 1.24.0 (TeX Live 2026)
biber version: 2.21
pandoc 3.9.0.2
10.06.0
