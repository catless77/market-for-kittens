from pathlib import Path
import tempfile,subprocess,sys
from concurrent.futures import ThreadPoolExecutor
import experiment17 as e
def run(dest,chosen=None):
    combos=[g+':'+t for g in e.p.m.n.design()['groups'] for t in e.p.TECH]
    if chosen:combos=[x for x in combos if x in chosen]
    assert combos;dest.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        tmp=Path(tmp)
        def one(spec):
            i,c=spec;path=tmp/('case-%02d'%i);path.mkdir()
            with (path/'run.log').open('w') as f:
                proc=subprocess.run([sys.executable,str(e.H/'experiment17.py'),str(path),c],stdout=f,stderr=subprocess.STDOUT)
            if proc.returncode:raise RuntimeError(c+'\n'+(path/'run.log').read_text()[-5000:])
            print('POLICY',c,flush=True)
            return path
        with ThreadPoolExecutor(max_workers=5) as pool:paths=list(pool.map(one,enumerate(combos)))
        for name in ('policy.csv','attempts.csv','covers.csv'):
            with (dest/name).open('wb') as out:
                for i,path in enumerate(paths):
                    with (path/name).open('rb') as f:
                        if i:f.readline()
                        out.write(f.read())
if __name__=='__main__':run(Path(sys.argv[1]),sys.argv[2:])
