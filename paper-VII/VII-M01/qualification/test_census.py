import sys,unittest,collections
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'source'))
import census as c
Y=2016

def row():return {f'interview_{Y}':1,f'yaage_{Y}':28,f'paid_{Y}':1,f'ncur_{Y}':1,f'mil_{Y}':0}
def job(r,j=1,code=1200,uid=201601,start=2014,cur=1):
 for k,v in {'occ':code,'uid':uid,'cur':cur,'direct':cur,'rsy':start,'rsm':1,'rey':2016,'rem':6,'osy':start,'osm':1}.items():r[f'{k}_{Y}_{j}']=v
 if cur==0:r[f'oey_{Y}_{j}']=2016;r[f'oem_{Y}_{j}']=6
 return r
class Rules(unittest.TestCase):
 def st(self,r):return c.classify(r,Y,range(1,8))[0]
 def test_no_later_pair_replacement(self):
  self.assertEqual(c.pair(1982),(1992,1994));r={'age_1992':-7,'age_1994':143,'age_1996':168,'read_1994':1,'read_1996':1};self.assertEqual(c.profile(r,'read',c.pair(1982)),'UNRESOLVED')
 def test_age_proof(self):self.assertEqual(c.profile({'age_1992':119,'age_1994':143,'read_1992':1,'read_1994':1},'read',(1992,1994)),'UNRESOLVED')
 def test_profile(self):self.assertEqual(c.profile({'age_1992':122,'age_1994':146,'read_1992':1,'read_1994':0},'read',(1992,1994)),'MIXED')
 def test_first_anchor_unknown_not_replaced(self):
  r=row();r.update({'interview_2018':1,'yaage_2018':30,'occ_2018_1':1020});self.assertEqual(c.anchor(r),2016);self.assertEqual(self.st(r),'UNKNOWN')
 def test_uninterviewed_core_not_anchor(self):self.assertIsNone(c.anchor({'interview_2016':0,'yaage_2016':28,'occ_2016_1':1020}))
 def test_positive_without_link(self):r=row();r['occ_2016_1']=1020;self.assertEqual(self.st(r),'CORE_DETECTED')
 def test_unrecognized_not_negative(self):self.assertEqual(self.st(job(row(),code=9999)),'UNKNOWN')
 def test_linked_noncore(self):self.assertEqual(self.st(job(row())),'LINKED_ALL_REPORTED_NONCORE')
 def test_extra_roster_slot(self):r=job(row());r['uid_2016_6']=201699;self.assertEqual(self.st(r),'UNKNOWN')
 def test_orphan_roster(self):r=job(row());r['cur_2016_6']=1;self.assertEqual(self.st(r),'UNKNOWN')
 def test_missing_occupation_not_negative(self):r=job(row());r['occ_2016_2']=-3;self.assertEqual(self.st(r),'UNKNOWN')
 def test_ambiguous_dates(self):r=job(job(row()),j=2,uid=201602);r['ncur_2016']=2;self.assertEqual(self.st(r),'UNKNOWN')
 def test_military_not_negative(self):r=job(row());r['mil_2016']=1;self.assertEqual(self.st(r),'UNKNOWN')
 def test_no_paid_requires_explicit(self):r=row();r['ncur_2016']=0;r['paid_2016']=0;self.assertEqual(self.st(r),'EXPLICIT_NO_PAID_WORK');r['paid_2016']=-7;self.assertEqual(self.st(r),'UNKNOWN')
 def test_direct_or_end_required(self):r=job(row());r['direct_2016_1']=-7;self.assertEqual(self.st(r),'UNKNOWN')
 def test_end_corroborates(self):r=job(row(),cur=0);r['ncur_2016']=0;r['direct_2016_1']=-7;self.assertEqual(self.st(r),'LINKED_ALL_REPORTED_NONCORE')
 def test_count_conflict(self):r=job(row());r['ncur_2016']=2;self.assertEqual(self.st(r),'UNKNOWN')
 def test_family_partition_stable(self):self.assertEqual(c.partition(1234),c.partition(1234));self.assertIsNone(c.partition(-7));self.assertEqual({c.partition(i) for i in range(1,100)},{'development','validation'})
 def test_guard_fail_closed(self):
  rows=collections.defaultdict(collections.Counter);self.assertEqual(c.guard(rows)['disposition'],'D1_NOT_ADMITTED')
 def test_guard_threshold_pass_and_mutants(self):
  d=collections.defaultdict(collections.Counter)
  for g,n,p,q,f in [('ready_development',400,150,250,100),('ready_validation',200,100,100,93),('ready_all',600,250,350,193)]:d[g].update({'n':n,'CORE_DETECTED':p,'LINKED_ALL_REPORTED_NONCORE':q,'positive_families':f,'comparator_families':f})
  self.assertEqual(c.guard(d)['disposition'],'D1_FEASIBILITY_GUARDS_PASS_MODEL_DESIGN_PENDING');d['ready_validation']['positive_families']=92;self.assertEqual(c.guard(d)['disposition'],'D1_NOT_ADMITTED');d['ready_validation']['positive_families']=93;d['ready_validation']['n']=260;d['ready_validation']['UNKNOWN']=60;self.assertEqual(c.guard(d)['disposition'],'D1_NOT_ADMITTED')
if __name__=='__main__':unittest.main(verbosity=2)
