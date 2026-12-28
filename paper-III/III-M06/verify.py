"""M06 independent editorial identity and bounded arithmetic checks (not a new model verification)."""
import argparse,csv,hashlib,math,re,tempfile,subprocess,sys
from collections import Counter
from fractions import Fraction
from pathlib import Path
ROOT=Path(__file__).resolve().parent
def read(n,name):
    with (ROOT/'evidence'/f'III-M{n:02d}'/'generated'/name).open() as f:return list(csv.DictReader(f))
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def pins(repo=None):
    rows=list(csv.DictReader((ROOT/'data/source-pins.csv').open()))
    assert len({r['repo_path'] for r in rows})==len(rows)
    copies=set()
    for r in rows:
        rel=r['repo_path'];p=Path(rel)
        assert not p.is_absolute() and '..' not in p.parts
        if r['local_copy']:
            q=ROOT/r['local_copy'];assert q.is_file() and not q.is_symlink() and sha(q)==r['sha256'],rel
            copies.add(q.relative_to(ROOT).as_posix())
        if repo:
            q=repo/rel;assert q.is_file() and not q.is_symlink() and sha(q)==r['sha256'],rel
    assert copies=={p.relative_to(ROOT).as_posix() for p in (ROOT/'evidence').rglob('*') if p.is_file()}
    if repo:
        for i in range(1,6):
            p=repo/'paper-III'/f'III-M{i:02d}'
            subprocess.run(['shasum','-a','256','-c','SHA256SUMS'],cwd=p,check=True,stdout=subprocess.DEVNULL)
    print(f'PASS {len(rows)} exact source pins, {len(copies)} local copies'+('; full III-M01–M05 manifests' if repo else ''))
def close(x,y): assert math.isclose(float(x),float(y),rel_tol=0,abs_tol=1e-12),(x,y)
def examples():
    # Independently enumerate omitted counts as integer additions to the four known cells.
    x=(40,20,10,30)
    def bound(cap,gr=None,rr=None):
        low,high=Fraction(1),Fraction(-1)
        for a in range(cap+1):
            for b in range(cap-a+1):
                for c in range(cap-a-b+1):
                    d=cap-a-b-c
                    A,B,C,D=[v+w for v,w in zip(x,(a,b,c,d))]
                    g=A+B;r=A+C
                    if gr and not gr[0]<=g<=gr[1]:continue
                    if rr and not rr[0]<=r<=rr[1]:continue
                    v=Fraction(A,g)-Fraction(C,C+D)
                    low=min(low,v);high=max(high,v)
        assert low<=high
        return low,high
    for r in read(3,'coverage-sensitivity.csv'):
        if r['unseen_cap']=='Inf':
            close(r['lower'],-1);close(r['upper'],1);continue
        n=int(r['unseen_cap'])
        if n>50:continue # bounded editorial oracle, not predecessor exhaustive replay
        l,u=bound(n);close(l,r['lower']);close(u,r['upper'])
    for n,key in [(32,'lower_before'),(33,'lower_at')]:
        l,_=bound(n);close(l,read(3,'constructed-cap-breakpoint.csv')[0][key])
        assert (l>Fraction(5,100))==(n==32)
    for r in read(3,'aggregate-margin-sensitivity.csv'):
        if r['status']=='INCONSISTENT':
            assert int(r['r_hi'])<x[0]+x[2];continue
        l,u=bound(int(r['N'])-sum(x),(int(r['g_lo']),int(r['g_hi'])),(int(r['r_lo']),int(r['r_hi'])))
        close(l,r['lower']);close(u,r['upper'])
    for r in read(3,'submission-mechanisms.csv'):
        v1,v0,n1,n0,s1,s0=[int(r[k]) for k in ('v1','v0','n1','n0','s1','s0')]
        assert v1<=s1<=n1 and v0<=s0<=n0
        close(Fraction(v1,n1)-Fraction(v0,n0),r['group_visibility_gap'])
        close(Fraction(v1,s1)-Fraction(v0,s0),r['submitter_visibility_gap'])
    w=read(1,'publication-witnesses.csv')
    assert len(w)==2
    for k in ('N','published','adverse_public','not_adverse_public','start_public','nonstart_public'):assert w[0][k]==w[1][k]
    for r in w:
        for key,num,den in [('public_adverse_fraction','adverse_public','published'),('cohort_adverse_fraction','adverse','N'),('cohort_start_fraction','starts','N')]:
            close(Fraction(int(r[num]),int(r[den])),r[key])
    print('PASS independent exact-rational synthetic witness, omitted-cap, margin and funnel arithmetic')
def scope():
    world=read(5,'world-class-map.csv');assert len(world)==8656
    # Discover exact class column from pinned header; known label multiplicity is not probability.
    classcol='effective_class'
    assert len({tuple(r.values()) for r in world})==8656 and len({r[classcol] for r in world})==800
    pub={r['scenario']:r for r in read(5,'publication-summary.csv')}
    for k,r in pub.items():
        assert int(r['classes'])==800 and int(r['labels'])==8656
        assert sum(int(x.split(':')[1]) for x in r['vertex_choices'].split(';'))==800
    assert pub['neutral']['uniform_unique']=='placement' and pub['linked']['uniform_unique']=='none'
    assert pub['linked_L3']['uniform_unique']=='NONE' and pub['linked_L3']['vertex_choices']=='none:28;placement:772'
    assert pub['quality_retention']['uniform_unique']=='both' and pub['resolution_independent']['uniform_unique']=='placement'
    bp=read(5,'publication-breakpoints.csv')
    assert len(bp)==800 and {r['effective_class'] for r in bp}=={r[classcol] for r in world}
    for r in bp:
        dv=float(r['delta_visible']);assert dv>0
        close((.5*float(r['delta_trigger'])+.5*float(r['delta_J'])-.04)/dv,r['reputation_loss_tie'])
    v=[float(r['reputation_loss_tie']) for r in bp]
    assert 2.93828<min(v)<2.93830 and 3.31013<max(v)<3.31015
    s=[r for r in read(5,'split-fee-summary.csv') if float(r['placement_cost'])==float(r['retention_cost'])==.04]
    assert [int(dict(t.split(':') for t in r['vertex_choices'].split(';')).get('both',0)) for r in sorted(s,key=lambda r:float(r['fee_first_stay']))]==[0,0,92,468,718]
    reb={tuple(float(r[k]) for k in ('initial_cash','deposit','rebate','fee_work','fee_stay')):r for r in read(5,'rebate-timing-summary.csv')}
    assert float(reb[3,1,1,1,0]['max_delta_B'])<0
    close(reb[3,1.5,.5,1,0]['min_delta_B'],1)
    r=reb[5,1,1,.5,.5];assert r['same_structural_paths']=='1';close(r['min_delta_E'],0);close(r['max_delta_E'],0)
    assert float(r['max_delta_B'])<0
    assert read(2,'empirical-audit-status.csv')==[]
    for m in (3,4,5):
        for r in read(m,'empirical-status.csv'):
            assert r['status']=='EMPIRICAL_IDENTIFICATION_BLOCKED'
            key=next(k for k in r if k.startswith('admitted_'))
            assert int(r[key])==0
    print('PASS finite support counts, breakpoint identities, sensitivity and empty empirical gates')
def editorial():
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run([sys.executable,'-B',str(ROOT/'generate.py'),tmp],check=True)
        a,b=ROOT/'generated',Path(tmp)
        assert {p.name for p in a.iterdir()}=={p.name for p in b.iterdir()}
        for p in a.iterdir():assert p.read_bytes()==(b/p.name).read_bytes(),p.name
    s=(ROOT/'paper.tex').read_text()
    for term in ('2,609','8,656','800 exact','2,457,504','H1','H2','independent','No independently admissible empirical outcome tables','not an adjudication','\x5cminTie'):
        assert term.lower() in s.lower(),term
    assert s.count(r'\begin{document}')==s.count(r'\end{document}')==1
    assert (ROOT/'paper.pdf').read_bytes().startswith(b'%PDF-')
    print('PASS exact table replay and manuscript/PDF identity guards')
if __name__=='__main__':
    ap=argparse.ArgumentParser();ap.add_argument('--repo',type=Path);args=ap.parse_args()
    pins(args.repo.resolve() if args.repo else None)
    if not args.repo:examples();scope();editorial()
