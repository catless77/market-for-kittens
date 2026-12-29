"""Small targeted source mutants. Every mutant must compile and be rejected."""
import json, pathlib, shutil, subprocess, sys, tempfile
ROOT=pathlib.Path(__file__).resolve().parent
MUTANTS={
 "gate_any":('all(v == "PASS" for v in states)','any(v == "PASS" for v in states)'),
 "weaken_min_assigned":('n < 25 or m < 20','n < 20 or m < 20'),
 "fake_missing_as_zero":('hi += w*F(y+n-m,n)','hi += w*F(y,n)'),
 "respondent_denominator":('lo += w*F(y,n)','lo += w*F(y,m)'),
 "unweighted_strata":('w = F(sum(cells[b,s,t][0] for t in (0,1)), mass[s])','w = F(1,len(blocks))'),
 "omit_diagnostic_fee":('p*(d1-c)-d,(1-p)*(d0-c)-d','p*(d1-c),(1-p)*(d0-c)'),
 "non_strict_plus":('p*(hi[1]-c)-d > 0 and (1-p)*(c-lo[0])-d > 0','p*(hi[1]-c)-d >= 0 and (1-p)*(c-lo[0])-d >= 0'),
 "wrong_regret":('max(max(v.values())-v[k] for v in corners)','max(v[k]-min(v.values()) for v in corners)'),
 "ignore_retention":('return n, ceil(n/r)','return n, n'),
 "marginal_n":('Z**2/(p*(1-p)*h**2)','Z**2/(h**2)'),
}
def main():
    source=(ROOT/"synthetic.py").read_text()
    results=[]
    for name,(old,new) in MUTANTS.items():
        assert source.count(old)==1,name
        mutant=source.replace(old,new)
        compile(mutant,name,"exec")
        with tempfile.TemporaryDirectory() as d:
            p=pathlib.Path(d)
            shutil.copyfile(ROOT/"test_synthetic.py",p/"test_synthetic.py")
            (p/"synthetic.py").write_text(mutant)
            run=subprocess.run([sys.executable,"-B","-m","unittest","-v","test_synthetic"],
                               cwd=p,text=True,capture_output=True)
            failed=[line for line in run.stderr.splitlines() if line.endswith(("... FAIL","... ERROR"))]
            killed=bool(run.returncode and failed)
            results.append(dict(mutant=name,compiles=True,killed=killed,failed_tests=failed))
            print(name,"KILLED" if killed else "SURVIVED")
    (ROOT/"mutation-audit.json").write_text(json.dumps(results,indent=2)+"\n")
    assert all(r["killed"] for r in results)
    print(f"PASS: {len(results)}/{len(results)} compiling source mutants killed.")
if __name__=="__main__": main()
