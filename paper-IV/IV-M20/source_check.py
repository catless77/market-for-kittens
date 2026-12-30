from pathlib import Path
from hashlib import sha256
import re, json, os
H=Path(__file__).resolve().parent
M19=Path(os.environ.get('M19_REF',str(H.parent/'IV-M19'))).resolve()
D=json.loads((H/'design.json').read_text())
def digest(p):
    with open(p,'rb') as f:
        import hashlib
        return hashlib.file_digest(f,'sha256').hexdigest()
def manifest(p):
    out={}
    for line in p.read_text().splitlines():
        h,k=line.split('  ',1);k=k.removeprefix('./')
        assert re.fullmatch('[a-f0-9]{64}',h) and not Path(k).is_absolute() and '..' not in Path(k).parts and k not in out
        out[k]=h
    return out
def check(root,mf,expected_hash=None,expected_count=None):
    if expected_hash:assert digest(root/mf)==expected_hash,(root,'manifest hash')
    rows=manifest(root/mf)
    if expected_count:assert len(rows)==expected_count
    paths=list(root.rglob('*'));assert not any(p.is_symlink() for p in paths)
    assert {p.relative_to(root).as_posix() for p in paths if p.is_file()}==set(rows)|{mf},(root,'file roster')
    assert all(digest(root/p)==h for p,h in rows.items()),(root,'file hash')
    return len(rows)
def source():
    m19=check(M19,'SHA256SUMS',D['source_m19_manifest_sha256'],500)
    m191=check(H/'inputs/m19.1','SHA256SUMS',D['source_m191_manifest_sha256'])
    pins=manifest(M19/'SOURCE-PINS.sha256')
    spec=H/'inputs/specification';files=manifest(spec/'FILES.sha256')
    check(spec,'FILES.sha256')
    F=M19/'inputs/m18-reference/inputs/frozen'
    for k,h in files.items():
        name,rel=k.split('/',1);p=F/name/'SHA256SUMS'
        assert digest(p)==pins[f'paper-IV/{name}/SHA256SUMS']
        assert manifest(p)[rel]==h,(name,rel)
    print(f'PASS M19 exact manifest ({m19} files), confirmed M19.1 ({m191} files), {len(files)} source-pinned specification excerpts')
if __name__=='__main__':source()
