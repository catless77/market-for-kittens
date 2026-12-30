"""Verify the frozen M19 source, no mutation or reoptimization."""
from pathlib import Path
import hashlib, re
from release_checks import M19, H, require
def digest(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def read_manifest(p):
    rows={}
    for line in p.read_text().splitlines():
        h,n=line.split('  ',1);n=n.removeprefix('./')
        require(re.fullmatch('[a-f0-9]{64}',h) and not Path(n).is_absolute() and '..' not in Path(n).parts and n not in rows,'safe unique manifest paths')
        rows[n]=h
    return rows
def check(root,manifest,n=None):
    rows=read_manifest(root/manifest)
    require(n is None or len(rows)==n,'entry count')
    allpaths=list(root.rglob('*'));require(not any(p.is_symlink() for p in allpaths),'no source symlink')
    require({p.relative_to(root).as_posix() for p in allpaths if p.is_file()}==set(rows)|{manifest},'exact file roster')
    for f,h in rows.items():require(digest(root/f)==h,'file hash '+f)
    return len(rows)
if __name__=='__main__':
    pins=read_manifest(H/'SOURCE-PINS.sha256')
    require(len(pins)==1 and pins['paper-IV/IV-M19/SHA256SUMS']==digest(M19/'SHA256SUMS'),'frozen accepted M19 manifest')
    print('PASS unchanged accepted M19:',check(M19,'SHA256SUMS',500),'entries')
