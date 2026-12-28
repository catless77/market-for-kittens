#!/usr/bin/env python3
"""Text/render sanity gate, not a proof of manuscript-to-model correspondence."""
import pathlib, re, subprocess, sys, tempfile
p=pathlib.Path(sys.argv[1]).resolve()
assert p.is_file() and p.read_bytes()[:5]==b"%PDF-"
with tempfile.TemporaryDirectory() as d:
    t=pathlib.Path(d)/"paper.txt"
    subprocess.run(["gs","-q","-dBATCH","-dNOPAUSE","-sDEVICE=txtwrite",f"-sOutputFile={t}",str(p)],check=True)
    s=re.sub(r"\s+"," ",t.read_text(errors="replace"))
    assert "??" not in s
    assert "The Market for Kittens II" in s
    assert re.search(r"per.period cash and reward primitives are reproduced in Table\s+2\b",s,re.I), "WRONG_LEDGER_REFERENCE"
    assert re.search(r"P1\s+0\.01066\s+0\.02154\s+31\s+1",s), "DETERMINISTIC_P1_RENDER"
    for i in range(1,28):
        assert re.search(rf"Table\s+{i}\s*:",s),f"ABSENT_TABLE_{i}"
    for i in range(1,4):
        assert re.search(rf"Figure\s+{i}\s*:",s),f"ABSENT_FIGURE_{i}"
    for phrase in ["36,000","minimax regret","2,457,504","2,007","1,521","7,956","deterministic reference","rectangular","0.071222","common-transcript","82.3","83.0","3.13","0.000665","0.000000","203","226","half-token","vertex reduction","retention diagnostic","1.87","2.16","0.088498011","32 cells","bridge income"]:
        assert phrase.casefold() in s.casefold(),f"ABSENT_TEXT_{phrase}"
print("PASS PDF text extraction: title, twenty-seven tables, three figures, essential scope and numerical residuals; no unresolved reference placeholders.")
