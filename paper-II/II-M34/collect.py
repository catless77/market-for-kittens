#!/usr/bin/env python3
"""Read-only extraction of exact admitted milestone evidence."""
import hashlib, pathlib, shutil, subprocess, sys
repo=pathlib.Path(sys.argv[1]).resolve(); d=pathlib.Path(__file__).resolve().parent
head=subprocess.check_output(['git','-C',str(repo),'rev-parse','HEAD'],text=True).strip()
assert not subprocess.check_output(['git','-C',str(repo),'status','--porcelain'],text=True).strip()
sel={
 1:'funnel decision_summary utility',10:'samples frontiers',22:'endpoints',23:'design queries transfer',
 25:'liquidity_summary best_pure liquidity_cutoffs feasibility',26:'horizon_summary liquidity_cutoffs recovery_comparison',
 27:'design career_maxima outcomes contrasts liquidity_cutoffs',28:'outcomes preference_expansion',
 29:'outcomes summary',30:'questions best_question best_summary summary posteriors anchors',
 31:'gains thresholds',32:'gains union_posteriors',33:'design gains anchors imprecision_posteriors solves summary net_uncertainty_brackets'
}
lines=[]
for i in range(1,34):
 n=f'II-M{i:02}'; root=repo/'paper-II'/n; target=d/'evidence'/n
 manifest=root/'SHA256SUMS'; mt=manifest.read_text()
 hashes={line.split(maxsplit=1)[1].strip().removeprefix('./'):line.split()[0] for line in mt.splitlines() if line.strip()}
 wanted=['README.md','MODEL.md','RESEARCH-NOTE.md','SOURCES.md','VERIFICATION-RESULTS.txt']
 wanted+=['expected/'+f+'.csv' for f in sel.get(i,'').split()]
 if i==9: wanted += ['config/'+f+'.csv' for f in 'actions markets payoff populations regimes retention screen types'.split()]
 if i==27: wanted += ['config/'+f+'.csv' for f in 'paths parameters contexts'.split()]+['baseline/m11/config/dynamics.csv','baseline/m11/config/slices.csv']
 for path in wanted:
  p=root/path
  if not p.exists() and path=='VERIFICATION-RESULTS.txt': continue
  digest=hashlib.sha256(p.read_bytes()).hexdigest()
  assert hashes.get(path)==digest,(n,path,digest,hashes.get(path))
  q=target/path;q.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,q)
  lines.append(f'{digest}  evidence/{n}/{path}')
 shutil.copyfile(manifest,target/'SHA256SUMS.original')
 lines.append(f'{hashlib.sha256(manifest.read_bytes()).hexdigest()}  evidence/{n}/SHA256SUMS.original')
(d/'EVIDENCE-SHA256SUMS').write_text('\n'.join(sorted(lines))+'\n')
(d/'verification'/'repository-head.txt').write_text(head+'\n')
print(f'PASS: {len(lines)-33} selected files correspond byte-for-byte to 33 original milestone manifests; original manifests retained. HEAD {head}')
