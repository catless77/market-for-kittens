"""End-to-end synthetic tar witness, no real student material."""
import gzip, io, json, os, subprocess, sys, tarfile, tempfile, unittest
from pathlib import Path
from test_codebench_rules import block,grade

def make_tar(path,sem,year,student,extra=(),target_grade=None):
    def meta(kind,start,end,n):
        return f'---- start: {year}-03-{start} 09:00\n---- end: {year}-03-{end} 11:00\n---- type: {kind}\n---- language: Python 3\n---- total_exercises: {n}\n'+''.join(f'---- exercise {i:02}: {i}\n' for i in range(1,n+1))
    root=f'cb/{sem}/1';user=f'{root}/users/{student}'
    entries={f'{root}/assessments/10.data':meta('homework','01','30',3),
        f'{root}/assessments/20.data':meta('exam','23','23',1),
        f'{user}/grades/20.log': grade(s=5,n=1,i=1,b=0) if target_grade is None else target_grade,
        f'{user}/grades/final_grade.data':'10', # never used
        f'{user}/executions/20_1.log':block('SUBMITION',f'{year}-03-23 09:17:00',50)}
    for i in range(1,4):
        entries[f'{user}/executions/10_{i}.log']=block('SUBMITION',f'{year}-03-02 09:00:00',0)+block('SUBMITION',f'{year}-03-03 09:00:00',50)+block('SUBMITION',f'{year}-03-17 09:00:00',100)
    with tarfile.open(path,'w:gz') as f:
        for name,value in list(entries.items())+list(extra):
            b=value.encode();t=tarfile.TarInfo(name);t.size=len(b);f.addfile(t,io.BytesIO(b))
class Archive(unittest.TestCase):
    def test_complete_branch_and_fail_closed_guards(self):
        with tempfile.TemporaryDirectory() as t:
            p=Path(t);d=p/'d.tar.gz';h=p/'h.tar.gz';o=p/'out'
            make_tar(d,'2018-1',2018,1);make_tar(h,'2019-1',2019,2)
            subprocess.run([sys.executable,str(Path(__file__).with_name('audit_codebench.py')),str(d),str(h),str(o)],check=True,capture_output=True)
            z=json.loads((o/'blind-support.json').read_text())
            self.assertFalse(z['support_guard_pass']);self.assertFalse(z['empirical_fit_admitted'])
            for sem in ('2018-1','2019-1'):
                self.assertEqual(z[sem]['counts']['model_ready'],1)
                self.assertEqual(z[sem]['counts']['early_qualified'],1)
                import csv
                with (o/(sem+'-PRIVATE-rows.csv')).open() as f:r=next(csv.DictReader(f))
                self.assertEqual(float(r['exam_score']),.5)
                self.assertEqual(float(r['mean_first']),0)
                self.assertEqual(float(r['mean_improvement']),.5) # future perfect submission excluded
            self.assertIn('catalog_count_mismatch',z['2018-1']['issues'])
    def test_cross_semester_overlap_excluded(self):
        with tempfile.TemporaryDirectory() as t:
            p=Path(t);d=p/'d.tar.gz';h=p/'h.tar.gz';o=p/'out'
            make_tar(d,'2018-1',2018,1);make_tar(h,'2019-1',2019,1)
            subprocess.run([sys.executable,str(Path(__file__).with_name('audit_codebench.py')),str(d),str(h),str(o)],check=True,capture_output=True)
            z=json.loads((o/'blind-support.json').read_text())
            self.assertEqual(z['2019-1']['counts']['raw_cross_semester_id_overlap'],1)
            self.assertEqual(z['2019-1']['counts'].get('model_ready',0),0)
    def test_unlinked_target_is_unresolved_despite_linked_attempt(self):
        with tempfile.TemporaryDirectory() as t:
            p=Path(t);d=p/'d.tar.gz';h=p/'h.tar.gz';o=p/'out'
            make_tar(d,'2018-1',2018,1)
            make_tar(h,'2019-1',2019,2,extra=[('cb/2019-1/1/users/2/executions/20_999.log',block('SUBMITION','2019-03-23 09:30:00',100))])
            subprocess.run([sys.executable,str(Path(__file__).with_name('audit_codebench.py')),str(d),str(h),str(o)],check=True,capture_output=True)
            z=json.loads((o/'blind-support.json').read_text())
            self.assertEqual(z['2019-1']['counts']['early_qualified_exam_unlinked_unresolved'],1)
            self.assertEqual(z['2019-1']['counts'].get('model_ready',0),0)
    def test_grade_block_count_mismatch_not_zero(self):
        with tempfile.TemporaryDirectory() as t:
            p=Path(t);d=p/'d.tar.gz';h=p/'h.tar.gz';o=p/'out'
            make_tar(d,'2018-1',2018,1);make_tar(h,'2019-1',2019,2,target_grade=grade(s=5,n=2,i=1,b=1))
            subprocess.run([sys.executable,str(Path(__file__).with_name('audit_codebench.py')),str(d),str(h),str(o)],check=True,capture_output=True)
            z=json.loads((o/'blind-support.json').read_text())
            self.assertEqual(z['2019-1']['counts']['early_qualified_exam_grade_unresolved'],1)
            self.assertEqual(z['2019-1']['counts'].get('model_ready',0),0)
    def test_path_traversal_refused(self):
        with tempfile.TemporaryDirectory() as t:
            p=Path(t);d=p/'d.tar.gz';h=p/'h.tar.gz';o=p/'out'
            make_tar(d,'2018-1',2018,1,extra=[('../evil','x')]);make_tar(h,'2019-1',2019,2)
            self.assertNotEqual(subprocess.run([sys.executable,str(Path(__file__).with_name('audit_codebench.py')),str(d),str(h),str(o)],capture_output=True).returncode,0)
    def test_duplicate_member_refused(self):
        with tempfile.TemporaryDirectory() as t:
            p=Path(t);d=p/'d.tar.gz';h=p/'h.tar.gz';o=p/'out'
            make_tar(d,'2018-1',2018,1,extra=[('cb/2018-1/1/users/1/grades/20.log','x')]);make_tar(h,'2019-1',2019,2)
            self.assertNotEqual(subprocess.run([sys.executable,str(Path(__file__).with_name('audit_codebench.py')),str(d),str(h),str(o)],capture_output=True).returncode,0)
if __name__=='__main__':unittest.main(verbosity=2)
