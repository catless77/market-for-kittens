"""Portable text-correspondence fallback when PDF binary identity differs."""
import os,re,shutil,subprocess,sys
from pathlib import Path
def extracted(p):
    candidates=[shutil.which('pdftotext'),str(Path.home()/'.cache/codex-runtimes/codex-primary-runtime/dependencies/native/poppler/poppler/bin/pdftotext')]
    for exe in candidates:
        if exe and Path(exe).is_file():
            return subprocess.check_output([exe,'-layout',str(p),'-'],text=True,encoding='utf-8')
    try:
        from pypdf import PdfReader
    except ImportError:
        raise SystemExit('PDF bytes differ: install Poppler pdftotext or pypdf to verify regenerated text')
    return '\n'.join(page.extract_text() for page in PdfReader(p).pages)
def norm(t):
    return re.sub(r'\s+',' ',t).strip()
a,b=map(Path,sys.argv[1:])
x,y=extracted(a),extracted(b)
if norm(x)!=norm(y):raise SystemExit('FAIL regenerated PDF extracted text differs from sealed manuscript')
print('PASS regenerated PDF extracted text identical (binary serialization differs)')
