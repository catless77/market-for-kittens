"""Regenerate all six CSVs from sources, isolated per case, merge in frozen order.
Per-case solvers do not share an incumbent, so parallelism changes no data."""
from pathlib import Path
import tempfile,sys,subprocess,csv
from concurrent.futures import ThreadPoolExecutor
import model14 as x
import experiment as e
import derive,conflicts
def run():
    dest=Path(sys.argv[1]).resolve();dest.mkdir(parents=True,exist_ok=True)
    combos=[g+':'+t for g in x.n.design()['groups'] for t in x.techs()]
    def one(spec):
        i,c=spec;path=dest/('case-%02d'%i);path.mkdir()
        with (path/'run.log').open('w') as f:
            subprocess.run([sys.executable,str(x.HERE/'experiment.py'),'--out',str(path),c],check=True,stdout=f,stderr=subprocess.STDOUT)
        print('REGENERATED',c,flush=True)
        return path
    with ThreadPoolExecutor(max_workers=5) as pool:
        paths=list(pool.map(one,enumerate(combos)))
    r=dest/'m14-results';r.mkdir()
    for name in ('frontier.csv','quality-cover.csv','survival.csv'):
        with (r/name).open('wb') as out:
            for i,path in enumerate(paths):
                with (path/name).open('rb') as f:
                    if i:f.readline()
                    out.write(f.read())
    e.R=r;derive.run();conflicts.run()
if __name__=='__main__':run()
