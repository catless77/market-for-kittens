# M17 exact delivered build receipt

Controlled review, version 0.17.0-review, 2026-12-27. The M16 input manifest was verified before modification; the preserved M16 manuscript SHA-256 agrees with the original paper.tex entry. The frozen M14 public companion was verified and reproduced. The current PDF was built from paper.tex via make paper (LuaLaTeX, Biber, LuaLaTeX twice) after all reproduction runs.

Toolchain: R 4.5.3 (base R); LuaHBTeX 1.24.0, TeX Live 2026; Biber in the installed TeX Live toolchain. The build concluded with 11 pages and no warnings/overfull boxes in final pass. All 11 pages rendered using Ghostscript at 100 dpi and matched the individually inspected earlier renders byte for byte. This receipt binds this exact delivered file, not byte-deterministic PDF serialization on a different run/system.

SHA-256 digests of the delivered PDF and exact principal typeset inputs:

    26d4c509cd7a6fb6045cd1c03cd988dea5eb5dcd14db3a03e04e47ff5692cdef  2r-research-M17-paper.pdf (separate deliverable)
    ad9a3280008e7c458d10e637d445020b43f91d6490f7d922322a9a82a9120707  paper.tex
    1248fd641ebf0f46d59a74f2d2dd408d35ef1bee16383cc73037c316454a9e78  references.bib
    8bf49187ea74a044332d71864fa4d27c9f32e18e3f711dc752d49d8615ae90b3  generated/values.tex
    090c07bc7f5508363486f334c557e7cef33e005fc7e14da0233d2da7837d436f  generated/frontier-values.tex
    d2440cdd588e1d3bfa44d293195c5c1732b7a9210ad610b104fbdd3854618278  generated/review16-values.tex
    34c724448784afc41e775a35f56d804cfb0d37efc4df078de6cb99feeb6ca119  generated/review17-values.tex
    5d3c7d1ff8cfd785426199d9c4649c7c4168f3f46db4fefb40fbbfd557a357ee  generated/majority-frontier16.pdf

Raw original page bytes, original questionnaire, historical source authentication, and human peer review are not attested by these hashes. The referee checker was reconstructed from a text read of the provided file; its original byte identity is not attested. No original repository files modified.
