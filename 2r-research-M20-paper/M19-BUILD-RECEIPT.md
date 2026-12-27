# M19 exact-build receipt

2026-12-27 | v0.19.0-review | controlled review only.

Input: M18 controlled source archive, all 108 manifest entries verified before revision. Original repository untouched. Historical input receipts and manuscripts are not current source manifests. The independent M17 referee script was reconstructed from a Library text read and replayed against historical M17; the original attachment bytes were not verified and confidential inputs are excluded from this archive.

Executed:
- `make reproduce frontier-reproduce frontier-mutants review16-reproduce review16-mutants review17-reproduce review17-mutants review18-reproduce review18-mutants review19-reproduce review19-mutants`
- `make review19-pdf-mutants` (includes final paper build: R generators, validators, LuaLaTeX, Biber, repeated LuaLaTeX, Ghostscript extraction, named source and rendered-text role checks)
- `LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 Rscript --vanilla test-review19-mutants.R build/paper-text.txt` (final normalization-only harness revision)
- `LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 PATH=/Library/TeX/texbin:$PATH TEXMFVAR="$PWD/.texmf-var" TEXMFCONFIG="$PWD/.texmf-config" pandoc supplement.yaml SUPPLEMENT.md --pdf-engine=lualatex -o /tmp/M19-supplement.pdf`
- Ghostscript rendered 14 main and 15 supplement pages for visual inspection; supplement URL layout repaired and final affected pages re-inspected.

All specified R checks passed, including 24 historical mutation cases and 11 M19 cases. The final PDF text correspondence is limited to the two ordered abstract results and six named ATT table rows. The final simulated PDF drift case mutates extracted text, not the PDF binary. Initial PDF extraction had invalid UTF-8 bytes in other mathematical regions; normalization substitutes `?` for invalid bytes before matching specified numerical locations, with clean positive control and drift rejection. Ghostscript emitted cache-permission warnings but rendered the documents and passed extraction. Final main TeX log has no warning or overfull/underfull-box diagnostic. Exact PDF-byte identity on different hosts is not claimed.

The reviewer packet embeds these exact PDF bytes. Author-controlled private P05 rendering remains in the source archive only. No archival deposit, source-owner communication, human review, confirmation of author disclosures, or release authorization is implied.

## SHA-256 (exact local build outputs and source bindings)
e3699beea1bcf468c46cfe1b708a75ede43c660108d0770179954200c2495435  exact-build/2r-research-M19-paper.pdf
87a7f1e813cb590c4d5d1dd161ee1cc396d589aa89f2ebea5f710184b7cd766d  exact-build/2r-research-M19-supplement.pdf
ea1ae41f33f20cfdfb235c5dd085e2be680a1b1acb639d4e42691afb36011467  paper.tex
accfb0d8437e39bc36b99aa38c54367b5375e0f3f065de64a01bea8b60b05a30  references.bib
090c07bc7f5508363486f334c557e7cef33e005fc7e14da0233d2da7837d436f  generated/frontier-values.tex
d2440cdd588e1d3bfa44d293195c5c1732b7a9210ad610b104fbdd3854618278  generated/review16-values.tex
34c724448784afc41e775a35f56d804cfb0d37efc4df078de6cb99feeb6ca119  generated/review17-values.tex
41a885322cb0bd0d48519f3b1d9574458e2dd2a489598ece8c928d56c3a08562  generated/review18-values.tex
76ee4a340d4bbc1eeb86ddd0e3a76a98a14a52cdaabd6d038474a23e3c7da839  generated/review19-values.tex
8bf49187ea74a044332d71864fa4d27c9f32e18e3f711dc752d49d8615ae90b3  generated/values.tex
1821a4d573e71968e35ad79d00ea2412f6b293a7239fb85de7cc2bc773d1dda3  generated/majority-frontier19.pdf
16071ce24c08e52a2b4c944eea5813223b640629fb479d5c4037173fac6f36e3  SUPPLEMENT.md
6949ca118d5c319a0ecd203667341cadc792a1a118231159715f4f4fa04e2d4d  supplement.yaml
aa148e8780c278c599aeef105bb0d36ba12cadf8abeca5ccc81a9e8008b31298  verify-review17.R
0b79d4ec4771cbe8d2c06637d83ebe748072b96f6536bc80ddab7f65372f9b30  verify-review19.R
e4d9007c33678fbd5c0838c9c469f7a83f9ad14bee97ffc8080c4a7362a20124  verify-placement19.R
f38475586ce6d82ffb21257be6ed5dbb30bea590a78a16fe8888e36157654728  test-review19-mutants.R

## Tool versions

Rscript (R) version 4.5.3 (2026-03-11)
This is LuaHBTeX, Version 1.24.0 (TeX Live 2026)
biber version: 2.21
pandoc 3.9.0.2
10.06.0
