"""M11 negative controls: inherited technical record plus new main article and claim links."""
import shutil,subprocess,sys,tempfile,os,csv
from pathlib import Path
if not __debug__:raise SystemExit('refuse optimized Python')
import verify
ROOT=Path(__file__).resolve().parent
def seal(p):
    (p/'SHA256SUMS').write_text(''.join(f'{verify.sha(p/n)}  {n}\n' for n in sorted(verify.payload(p,True))))
def expect_failure(args,marker,cwd=ROOT):
    r=subprocess.run(args,cwd=cwd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    if r.returncode==0 or marker not in r.stdout:raise RuntimeError((args,marker,r.returncode,r.stdout[-1800:]))
    print('PASS reject '+marker)
def build(p,out,tex):
    cmd=[os.environ.get('PDFLATEX','pdflatex'),'-halt-on-error','-interaction=nonstopmode','-output-directory='+str(out),tex]
    for _ in range(2):
        r=subprocess.run(cmd,cwd=p,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        if r.returncode:raise RuntimeError(r.stdout[-1500:])
def run():
    with tempfile.TemporaryDirectory() as t:
        p=Path(t)/'copy';shutil.copytree(ROOT,p,ignore=shutil.ignore_patterns('build','__pycache__'))
        args=[sys.executable,'-B',str(p/'verify.py')]
        paper=p/'paper.pdf';tex=p/'paper.tex';old_pdf=paper.read_bytes();old_tex=tex.read_text()
        paper.write_bytes(b'%PDF-invalid')
        expect_failure(args,'manifest digest mismatch: paper.pdf',p)
        seal(p);expect_failure(args,'FAIL:',p)
        paper.write_bytes(old_pdf);seal(p)
        tex.write_text(old_tex.replace(r'\MainQualityRows','Missing rows'))
        expect_failure(args,'manifest digest mismatch: paper.tex',p)
        seal(p);expect_failure(args,'M11 missing/duplicate table invocation',p)
        tex.write_text(old_tex);seal(p)
        expect_failure([sys.executable,'-O','-B',str(p/'verify.py')],'optimized Python',p)
        out=p/'build';out.mkdir()
        macro=p/'generated/table-macros.tex';orig=macro.read_text()
        # Original M09 PDF controls use the exact archival technical record.
        assert 'placement:800' in orig
        macro.write_text(orig.replace('placement:800','placement:799',1));build(p,out,'technical-record.tex');macro.write_text(orig);seal(p)
        expect_failure(args+['--rebuilt',str(out/'technical-record.pdf')],'extracted row mismatch: table 5',p)
        assert orig.count('3 & 784 & 16')==1
        macro.write_text(orig.replace('3 & 784 & 16','3 & 78 & 416'));build(p,out,'technical-record.tex');macro.write_text(orig);seal(p)
        from pypdf import PdfReader
        assert any(line.split()==['3','78','416'] for page in PdfReader(out/'technical-record.pdf').pages for line in page.extract_text().splitlines())
        expect_failure(args+['--rebuilt',str(out/'technical-record.pdf')],'extracted row mismatch: table 7',p)
        # Same digit migration, now in the new article with authentic macros restored.
        macro=p/'editorial/main-tables.tex';orig=macro.read_text();assert orig.count('3 & 784 & 16')==1
        macro.write_text(orig.replace('3 & 784 & 16','3 & 78 & 416'));build(p,out,'paper.tex');macro.write_text(orig);seal(p)
        assert any(line.split()==['3','78','416'] for page in PdfReader(out/'paper.pdf').pages for line in page.extract_text().splitlines())
        expect_failure(args+['--main-rebuilt',str(out/'paper.pdf')],'M11 extracted row mismatch: table 4',p)
        # Actual rendered-geometry controls, restoring authentic source before verification.
        for old,new in [(r'4*\Lambda',r'2*\Lambda'),(r'4*\LambdaHi',r'3*\LambdaHi'),('(.25,4)','(.25,3)')]:
            assert old in old_tex
            tex.write_text(old_tex.replace(old,new));build(p,out,'paper.tex');tex.write_text(old_tex);seal(p)
            expect_failure(args+['--main-rebuilt',str(out/'paper.pdf')],'figure geometry',p)
        # Claim register must actually resolve its anchors, even when re-sealed.
        reg=p/'data/claim-register.csv';orig=reg.read_bytes();reg.write_bytes(orig.replace(b'generated/M09-h2-matched-law.csv',b'generated/M08-h2-matched-law.csv'));seal(p)
        expect_failure(args,'unresolved local claim anchor',p);reg.write_bytes(orig);seal(p)
        # Re-sealing cannot silently overwrite the frozen bank.
        bank=p/'generated/M08-isolated-sensitivity.csv';orig=bank.read_bytes();bank.write_bytes(orig+b'\n');seal(p)
        expect_failure(args,'frozen M09 payload drift',p);bank.write_bytes(orig);seal(p)
        # Re-sealing cannot alter the preserved technical record source.
        legacy=p/'technical-record.tex';orig=legacy.read_bytes();legacy.write_bytes(orig+b'\n');seal(p)
        expect_failure(args,'copied evidence mismatch: technical-record.tex',p);legacy.write_bytes(orig);seal(p)
    print('PASS all fourteen M11 release negative controls (eleven inherited plus three figure controls)')
if __name__=='__main__':run()
