"""Fresh deterministic per-case processes, merge in frozen roster order."""
from pathlib import Path
import tempfile,sys,subprocess
from concurrent.futures import ThreadPoolExecutor
import experiment16 as e
def run():
    target=Path(sys.argv[1]).resolve();target.mkdir(parents=True,exist_ok=True)
    combos=[g+':'+t for g in e.m.n.design()['groups'] for t in e.TECH]
    with tempfile.TemporaryDirectory() as tmp:
        tmp=Path(tmp)
        def one(spec):
            i,c=spec;path=tmp/('case-%02d'%i);path.mkdir()
            with (path/'run.log').open('w') as f:
                p=subprocess.run([sys.executable,str(e.H/'experiment16.py'),'--out',str(path),c],stdout=f,stderr=subprocess.STDOUT)
            if p.returncode:raise RuntimeError(c+'\n'+(path/'run.log').read_text()[-5000:])
            print('REGENERATED',c,flush=True)
            return path
        with ThreadPoolExecutor(max_workers=5) as pool:
            paths=list(pool.map(one,enumerate(combos)))
        for name in ('reference.csv','alignment.csv','quality-cover.csv'):
            with (target/name).open('wb') as out:
                for i,path in enumerate(paths):
                    with (path/name).open('rb') as f:
                        if i:f.readline()
                        out.write(f.read())
if __name__=='__main__':run()
