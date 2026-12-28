"""Negative controls exercise actual standalone gate and parsed PDF checks."""
import shutil,subprocess,sys,tempfile,os
from pathlib import Path
if not __debug__:raise SystemExit("refuse optimized Python")
import verify
ROOT=Path(__file__).resolve().parent
def seal(p):
    (p/'SHA256SUMS').write_text(''.join(f'{verify.sha(p/n)}  {n}\n' for n in sorted(verify.payload(p,True))))
def expect_failure(args,marker,cwd=ROOT):
    r=subprocess.run(args,cwd=cwd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    if r.returncode==0 or marker not in r.stdout:raise RuntimeError((args,marker,r.returncode,r.stdout[-1800:]))
    print('PASS reject '+marker)
def run():
    with tempfile.TemporaryDirectory() as t:
        p=Path(t)/'copy'
        shutil.copytree(ROOT,p,ignore=shutil.ignore_patterns('build','__pycache__'))
        args=[sys.executable,'-B',str(p/'verify.py')]
        paper=p/'paper.pdf';tex=p/'paper.tex';old_pdf=paper.read_bytes();old_tex=tex.read_text()
        paper.write_bytes(b'%PDF-invalid')
        expect_failure(args,'manifest digest mismatch: paper.pdf',p)
        seal(p);expect_failure(args,'FAIL:',p)
        paper.write_bytes(old_pdf);seal(p)
        tex.write_text(old_tex.replace(r'\PublicationRows','Missing rows'))
        expect_failure(args,'manifest digest mismatch: paper.tex',p)
        seal(p);expect_failure(args,'missing/duplicate table invocation',p)
        tex.write_text(old_tex);seal(p)
        expect_failure([sys.executable,'-O','-B',str(p/'verify.py')],'optimized Python',p)
        # Rebuild a structurally valid but numerically falsified PDF, keeping the
        # sealed evidence and source macros intact for the parser's comparison.
        macro=p/'generated/table-macros.tex'
        orig=macro.read_text()
        assert 'placement:800' in orig
        macro.write_text(orig.replace('placement:800','placement:799',1))
        out=p/'build';out.mkdir()
        cmd=[os.environ.get('PDFLATEX','pdflatex'),'-halt-on-error','-interaction=nonstopmode','-output-directory='+str(out),'paper.tex']
        result=subprocess.run(cmd,cwd=p,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        if result.returncode:raise RuntimeError(result.stdout[-1500:])
        macro.write_text(orig);seal(p)
        expect_failure(args+['--rebuilt',str(out/'paper.pdf')],'extracted row mismatch: table 5',p)
        # Digit migration: flattened text remains identical, cell values do not.
        assert orig.count('3 & 784 & 16')==1
        macro.write_text(orig.replace('3 & 784 & 16','3 & 78 & 416'))
        result=subprocess.run(cmd,cwd=p,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        if result.returncode:raise RuntimeError(result.stdout[-1500:])
        macro.write_text(orig);seal(p)
        from pypdf import PdfReader
        assert any(line.split()==['3','78','416'] for page in PdfReader(out/'paper.pdf').pages for line in page.extract_text().splitlines())
        expect_failure(args+['--rebuilt',str(out/'paper.pdf')],'extracted row mismatch: table 7',p)
    print('PASS all seven PDF/verification negative controls')
if __name__=='__main__':run()
