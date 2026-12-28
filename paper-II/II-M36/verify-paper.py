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
    for i in range(1,27):
        assert re.search(rf"Table\s+{i}\s*:",s),f"ABSENT_TABLE_{i}"
    for i in range(1,3):
        assert re.search(rf"Figure\s+{i}\s*:",s),f"ABSENT_FIGURE_{i}"
    for phrase in ["36,000","minimax regret","2,457,504","2,007","1,521","7,956","deterministic reference","rectangular","0.071222","common-transcript","82.3","83.0","d03","d13","d25"]:
        assert phrase.casefold() in s.casefold(),f"ABSENT_TEXT_{phrase}"
print("PASS PDF text extraction: title, twenty-six tables, two figures, essential scope and numerical residuals; no unresolved reference placeholders.")
