# M18 exact-build receipt

2026-12-27 | v0.18.0-review | controlled review only.

Input: M17 controlled source archive, all 88 manifest entries verified before revision. The original research repository was not edited. Historical input receipts and manuscripts are not current source manifests; original M17 confidential reviewer-check files are omitted from this archive.

Executed:
- `make reproduce frontier-reproduce frontier-mutants review16-reproduce review16-mutants review17-reproduce review17-mutants review18-reproduce review18-mutants`
- `make paper` (R generators and validators, LuaLaTeX, Biber, LuaLaTeX twice)
- `LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 PATH=/Library/TeX/texbin:$PATH TEXMFVAR="$PWD/.texmf-var" TEXMFCONFIG="$PWD/.texmf-config" pandoc supplement.yaml SUPPLEMENT.md --pdf-engine=lualatex -o /tmp/M18-supplement.pdf`

The final paper pass produced no warning or overfull/underfull-box diagnostic. Ghostscript rendered all 13 main-paper pages and 12 supplement pages; all inspected for layout. The current review packet embeds the exact local PDF bytes. R CSV and TeX regeneration was byte-identical where specified by the respective reproducibility checks. PDF-byte identity on a different build host is not claimed.

No archival deposit, source-owner communication, human review, confirmation of author disclosures, or release authorization is implied. The renderer-returned P05 chart is author-controlled evidence only; it is excluded from the reviewer packet.

## SHA-256 (exact local build outputs and source bindings)
09024a92e9049c35374447054462e82814b7da777a6fa0bc3f9688dc2791a92b  exact-build/2r-research-M18-paper.pdf
ef0d82f25967649955e886bf2e181fdc26261f04b53f4fd49dd3dfb987dc6d59  exact-build/2r-research-M18-supplement.pdf
35d8206ff803cabfabeca4b4e64ef2ba2fe7600c7ffe54bfb8f207483673282f  paper.tex
b219d4c3af742395e1dfe891357363b5e2ca15e2155c5c3e6c8a9445906cdba5  references.bib
8bf49187ea74a044332d71864fa4d27c9f32e18e3f711dc752d49d8615ae90b3  generated/values.tex
090c07bc7f5508363486f334c557e7cef33e005fc7e14da0233d2da7837d436f  generated/frontier-values.tex
d2440cdd588e1d3bfa44d293195c5c1732b7a9210ad610b104fbdd3854618278  generated/review16-values.tex
34c724448784afc41e775a35f56d804cfb0d37efc4df078de6cb99feeb6ca119  generated/review17-values.tex
41a885322cb0bd0d48519f3b1d9574458e2dd2a489598ece8c928d56c3a08562  generated/review18-values.tex
1c635cbb562ca23812c836ffe4c9918328a022e0ce854c6b6b7d6aaf6f935058  generated/majority-frontier16.pdf
73fb90b7d9364dc1088c0ab9682eee43975d98158e1e1d3bbb7428bc84776736  SUPPLEMENT.md
fae872e48337c09bb30df15a7f776291e05f9f3ae0f83ea2610a069acaec51eb  supplement.yaml

## Tool versions

Rscript (R) version 4.5.3 (2026-03-11)
This is LuaHBTeX, Version 1.24.0 (TeX Live 2026)
perl: warning: Setting locale failed.
perl: warning: Please check that your locale settings:
	LC_ALL = "C.UTF-8",
	LC_CTYPE = "C.UTF-8",
	LANG = "C.UTF-8"
    are supported and installed on your system.
perl: warning: Falling back to the standard locale ("C").
biber version: 2.21
pandoc 3.9.0.2
10.06.0
