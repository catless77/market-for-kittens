"""Boundary and semantic mutants using tiny synthetic fixtures, no person records."""
import copy, json, sys, tempfile, unittest, zipfile
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'source'))
import audit_metadata as a

class MetadataTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory();self.root=Path(self.tmp.name)
        self.archive=self.root/'fixture.zip'
        self.ref='C12345.00'
        self.cdb=('C12345.00 [READ] Survey Year: 2000\n   542 0 NO\n'
                  '   981 1 YES\nC54321.00 [JOBS] Survey Year: 2000\n   291 1000 COMPUTING\n')
    def tearDown(self): self.tmp.cleanup()
    def fixture(self, *, extra=None, cdb=None, duplicate=False):
        s=f'{self.ref:<11}{2000:<6}{"READS BOOKS FOR FUN":<183}READ\n'
        with zipfile.ZipFile(self.archive,'w') as z:
            z.writestr('metadata.sdf',s+s if duplicate else s)
            z.writestr('data.cdb',self.cdb if cdb is None else cdb)
            z.writestr('data.csv','"C1234500"\nSYNTHETIC_TAIL_NOT_CONSUMED\n')
            if extra: z.writestr(extra,'x')
        return {'archive':{'basename':self.archive.name,'size_bytes':self.archive.stat().st_size,
                'sha256':a.sha256(self.archive),'expected_metadata_columns':1},
                'scopes':[{'family':'read','role':'test','refs':[self.ref],'years':[2000],
                           'description_regex':'READS BOOKS FOR FUN','codes':{'0':'NO','1':'YES'}}],
                'explicit_invalid_nonnegative':{},'identifier_questions':[], 'baseline_years':[],
                'later_years':[],'outcome_families':[]}
    def test_selected_labels_never_include_outcome_or_frequency(self):
        self.fixture()
        with zipfile.ZipFile(self.archive) as z:
            h,v=a.parse_cdb(z,'data.cdb',{self.ref})
        self.assertEqual(v,{self.ref:{'0':'NO','1':'YES'}})
        self.assertEqual(h,{self.ref:{'year':'2000','question':'READ'}})
    def test_valid_fixture_header_only(self):
        c=self.fixture();d=self.root/'output'
        r=a.audit(self.archive,d,c)
        self.assertEqual(r['respondent_records_read'],0)
        self.assertEqual(r['childhood_value_labels_checked'],2)
        self.assertTrue(all(b'SYNTHETIC_TAIL_NOT_CONSUMED' not in p.read_bytes() for p in d.iterdir()))
    def test_reversed_mapping_rejected(self):
        c=self.fixture();c['scopes'][0]['codes']={'0':'YES','1':'NO'}
        self.reject(c,'value-label mismatch')
    def test_unknown_nonnegative_rejected(self):
        c=self.fixture(cdb=self.cdb.replace('   981 1 YES','   981 1 YES\n   253 6 MULTIPLE SELECTIONS'))
        self.reject(c,'value-label mismatch')
    def test_duplicate_ref_rejected(self): self.reject(self.fixture(duplicate=True),'duplicate SDF ref')
    def test_traversal_rejected(self): self.reject(self.fixture(extra='../bad.txt'),'unsafe member')
    def test_pin_mismatch_rejected(self):
        c=self.fixture();c['archive']['sha256']='0'*64
        self.reject(c,'archive hash mismatch')
    def test_missing_cdb_ref_rejected(self):
        c=self.fixture(cdb=self.cdb.replace('C12345.00','C12346.00'))
        self.reject(c,'CDB selected references missing')
    def reject(self,c,error):
        d=self.root/'rejected'
        with self.assertRaisesRegex(ValueError,error):a.audit(self.archive,d,c)
        self.assertFalse(d.exists())

if __name__=='__main__':unittest.main(verbosity=2)
