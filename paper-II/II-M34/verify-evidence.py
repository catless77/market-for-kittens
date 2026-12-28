#!/usr/bin/env python3
"""Verify frozen report inputs, including original-milestone correspondence."""
from pathlib import Path
import hashlib
root=Path(__file__).resolve().parent
def manifest(path):
    out={}
    for line in path.read_text().splitlines():
        if not line.strip(): continue
        digest,name=line.split(maxsplit=1); name=name.removeprefix("./")
        assert len(digest)==64 and all(c in "0123456789abcdef" for c in digest)
        assert not name.startswith("/") and ".." not in Path(name).parts and name not in out
        out[name]=digest
    return out
def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()
sealed=manifest(root/"EVIDENCE-SHA256SUMS")
actual={p.relative_to(root).as_posix() for p in (root/"evidence").rglob("*") if p.is_file()}
assert set(sealed)==actual and len(sealed)==253, "EVIDENCE_INVENTORY"
assert not any(p.is_symlink() for p in (root/"evidence").rglob("*"))
orig={}
for n in range(1,34):
    m=f"II-M{n:02}"
    orig[m]=manifest(root/"evidence"/m/"SHA256SUMS.original")
for name,digest in sealed.items():
    assert sha(root/name)==digest, f"EVIDENCE_HASH: {name}"
    _,m,rel=name.split("/",2)
    if rel!="SHA256SUMS.original":
        assert orig[m].get(rel)==digest, f"ORIGINAL_MANIFEST: {name}"
assert len(orig)==33
print("PASS: exact evidence inventory; 220 selected files match 33 original milestone manifests; all 253 SHA-256 digests verified.")
