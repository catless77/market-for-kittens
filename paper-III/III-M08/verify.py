"""M08 standalone exact identity, numeric provenance, rendered content, and optional predecessor check."""
import argparse,csv,hashlib,os,re,subprocess,sys,tempfile,unicodedata
from pathlib import Path
if not __debug__:
    raise SystemExit("FAIL: optimized Python disables assertions")
ROOT=Path(__file__).resolve().parent
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def fail(msg):raise ValueError(msg)
def manifest(base):
    entries={}
    for line in (base/'SHA256SUMS').read_text().splitlines():
        m=re.fullmatch(r'([0-9a-f]{64})  (.+)',line)
        if not m:fail("invalid manifest record")
        h,n=m.groups();p=Path(n)
        if p.is_absolute() or '..' in p.parts or n in entries or n=='SHA256SUMS':fail("unsafe manifest record")
        entries[n]=h
    return entries
def payload(base,ignore_build=False):
    found=set()
    for p in base.rglob('*'):
        rel=p.relative_to(base)
        if ignore_build and rel.parts[0]=='build':continue
        if p.is_symlink():fail(f"symlink: {rel}")
        if p.is_file() and str(rel)!='SHA256SUMS': found.add(str(rel))
    return found
def exact(base,ignore_build=False):
    entries=manifest(base)
    actual=payload(base,ignore_build)
    if actual!=set(entries):fail(f"manifest file-set mismatch: missing {set(entries)-actual}; extra {actual-set(entries)}")
    for n,h in entries.items():
        if sha(base/n)!=h:fail(f"manifest digest mismatch: {n}")
    return len(entries)
def source(repo=None):
    rows=list(csv.DictReader((ROOT/'data/source-pins.csv').open()))
    assert len({r['repo_path'] for r in rows})==len(rows)==64
    for r in rows:
        n,h,l=r['repo_path'],r['sha256'],r['local_copy']
        if l and sha(ROOT/l)!=h:fail(f"copied evidence mismatch: {l}")
        if repo is not None and sha(repo/n)!=h:fail(f"predecessor mismatch: {n}")
    for n in ('low-kernels.csv','regimes.csv'):
        if (ROOT/'models/evidence'/n).read_bytes()!=(ROOT/'evidence/III-M05'/n).read_bytes():fail(f"duplicate bank mismatch: {n}")
    if repo is not None:
        for i in range(1,8):
            base=repo/f'paper-III/III-M{i:02d}'
            # Historical manifests do not always cover every repo artifact; verify all named bytes.
            for n,h in manifest(base).items():
                if sha(base/n)!=h:fail(f"historical manifest mismatch: {base.name}/{n}")
        prior=repo/'paper-III/III-M07/generated'
        # Narrow correction: every previously generated field other than
        # exit_tie is frozen; numbers.tex only adds two exit macros.
        for f in prior.iterdir():
            if not f.is_file():continue
            corrected=ROOT/'generated'/f.name.replace('M07-','M08-')
            if f.name=='numbers.tex':
                if not corrected.read_bytes().startswith(f.read_bytes()):fail('historical macro drift')
                continue
            if f.read_bytes()==corrected.read_bytes():continue
            if f.name not in ('M07-benefit-and-thresholds.csv','M07-class-results.csv'):fail(f'historical output drift: {f.name}')
            with f.open() as a,corrected.open() as b:
                old=list(csv.DictReader(a));new=list(csv.DictReader(b))
            if len(old)!=len(new):fail('historical class count drift')
            for x,y in zip(old,new):
                if x.get('metric')=='exit_tie':
                    if y.get('metric')!='exit_tie':fail('metric drift')
                    continue
                if 'exit_tie' in x:
                    x.pop('exit_tie');y.pop('exit_tie')
                if x!=y:fail(f'unrelated generated value drift: {f.name}')
        print('PASS 64 exact original source pins and all seven historical manifest payloads; M07 results unchanged except exit thresholds and added macros')
def canonical_chars(s):
    return unicodedata.normalize('NFKC',s).replace('−','-').replace('’',"'").replace('–','-').replace('—','-')
def norm(s):
    # Captions may wrap inside words; this normalization is confined to captions.
    return re.sub(r'\s+','',canonical_chars(s))
def tokens(s):
    # Preserve token/cell boundaries. For this release each numeric table row
    # is extracted as one line with whitespace separating its cell text.
    return tuple(canonical_chars(s).split())
TABLES={2:'opening',3:'witness',4:'coverage-margins',5:'publication',6:'new-gains',7:'new-quality',8:'split',9:'rebate'}
def expected_rows(name):
    lines=(ROOT/'generated'/f'{name}.tex').read_text().splitlines()
    return [tokens(' '.join(line.removesuffix(r'\\').split('&'))) for line in lines]
def pdf_pages(path):
    from pypdf import PdfReader
    reader=PdfReader(path,strict=True)
    if reader.is_encrypted or not 10<=len(reader.pages)<=20:fail('wrong PDF structure')
    pages=[page.extract_text() for page in reader.pages]
    if any(not t or len(t)<1000 for t in pages):fail('empty or orphan PDF page')
    return pages
def captions():
    tex=(ROOT/'paper.tex').read_text()
    cap=re.findall(r'\\caption\{([^{}]+)\}',tex)
    if len(cap)!=10:fail("unexpected table count")
    for name in TABLES.values():
        command='\\'+name.title().replace('-','')+'Rows'
        if tex.count(command)!=1:fail(f"missing/duplicate table invocation {command}")
    return cap
def pdf_check(path):
    pages=pdf_pages(path); cap=captions()
    table_map={}
    for t in pages:
        matches=list(re.finditer(r'Table\s+(\d+):',t))
        for k,m in enumerate(matches):
            n=int(m.group(1))
            if n in table_map:fail(f"duplicate PDF table {n}")
            table_map[n]=t[m.start():matches[k+1].start() if k+1<len(matches) else len(t)]
    if set(table_map)!=set(range(1,11)):fail("incorrect rendered table labels")
    count=0
    for i,c in enumerate(cap,1):
        actual=table_map[i]
        # caption equality (normalized whitespace, hyphens, escaped %)
        wanted=norm(f'Table {i}: '+c.replace(r'\%','%').replace('--','-'))
        if not norm(actual).startswith(wanted):fail(f"rendered caption mismatch: table {i}")
        if i not in TABLES:continue
        # The ordered rows must be contiguous, each on one extracted line.
        rows=expected_rows(TABLES[i])
        lines=[tokens(v) for v in actual.splitlines() if v.strip()]
        matches=[j for j in range(len(lines)-len(rows)+1) if lines[j:j+len(rows)]==rows]
        if len(matches)!=1:fail(f"extracted row mismatch: table {i}")
        # In addition to exact ordered tokens, explicitly enforce row mass.
        if i==7:
            for row in lines[matches[0]:matches[0]+len(rows)]:
                if len(row)!=3 or sum(map(int,row[1:]))!=800:fail("Table 7 choice mass is not 800")
        count+=len(rows)
    print(f'PASS parsed PDF: {len(pages)} pages; 10 exact normalized captions; {count} ordered token-preserving numeric rows')
    return [tokens(p) for p in pages]
def regen():
    with tempfile.TemporaryDirectory() as d:
        out=Path(d)
        for script in ('robustness.py','exact-revision.py','generate.py'):
            subprocess.run([sys.executable,'-B',str(ROOT/script),str(out)],cwd=ROOT,check=True)
        sealed=ROOT/'generated'
        if {p.name for p in out.iterdir()}!={p.name for p in sealed.iterdir()}:fail("generated file-set drift")
        for p in out.iterdir():
            if p.read_bytes()!=(sealed/p.name).read_bytes():fail(f"generated drift: {p.name}")
        print('PASS exact regeneration of all constructed CSVs and TeX fragments')
def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--repo',type=Path);parser.add_argument('--rebuilt',type=Path);parser.add_argument('--full',action='store_true')
    a=parser.parse_args()
    print(f'PASS exact sealed manifest: {exact(ROOT,True)} files')
    source(a.repo)
    original=pdf_check(ROOT/'paper.pdf')
    if a.rebuilt:
        if original!=pdf_check(a.rebuilt):fail('rebuilt PDF extracted page content differs')
        print('PASS rebuild text/page/table equivalence (not exact PDF byte identity)')
    if a.full:
        subprocess.run(['Rscript','models/check-counts.R'],cwd=ROOT,check=True)
        regen()
if __name__=='__main__':
    try:main()
    except Exception as e:raise SystemExit(f'FAIL: {e}')
