#!/usr/bin/env python3
import unittest
from roster_rules import classify
C={1000:'IT_CORE',4200:'NONCORE_CODE'};K={1000}
P='CURRENT_CORE_DETECTED';N='CURRENT_ALL_REPORTED_NONCORE';Z='NO_CURRENT_RECORDED_ROSTER_JOB';U='UNKNOWN'
def f(slots,main=-4):return classify(slots,main,C,K)
class Tests(unittest.TestCase):
 def test_positive(self):self.assertEqual(f({1:(1,1,1000)},1)['state'],P)
 def test_positive_with_other_unresolved(self):self.assertEqual(f({1:(1,1,1000),2:(2,-3,-4)},1)['state'],P)
 def test_noncore(self):self.assertEqual(f({1:(1,1,4200)},1)['state'],N)
 def test_past_core_not_current(self):
  r=f({1:(1,0,1000)},1);self.assertEqual(r['state'],Z);self.assertTrue(r['historical'])
 def test_past_core_current_other(self):self.assertEqual(f({1:(1,0,1000),2:(2,1,4200)},2)['state'],N)
 def test_empty(self):self.assertEqual(f({1:(-4,-4,-4)})['state'],U)
 def test_noninterview(self):self.assertEqual(f({1:(-5,-5,-5)})['state'],U)
 def test_uid_missing_with_core(self):self.assertEqual(f({1:(-4,1,1000)},1)['state'],U)
 def test_missing_current(self):self.assertEqual(f({1:(1,-3,1000)},1)['state'],U)
 def test_missing_current_occupation(self):self.assertEqual(f({1:(1,1,-4)},1)['state'],U)
 def test_unlisted_current(self):self.assertEqual(f({1:(1,1,9990)},1)['state'],U)
 def test_duplicate_uid(self):self.assertEqual(f({1:(1,1,1000),2:(1,1,4200)},1)['state'],U)
 def test_duplicate_elsewhere_positive_still_evidence(self):self.assertEqual(f({1:(1,1,1000),2:(2,1,4200),3:(2,0,4200)},1)['state'],P)
 def test_orphan_blocks_negative(self):self.assertEqual(f({1:(1,1,4200),2:(-4,0,-4)},1)['state'],U)
 def test_main_missing_slot(self):self.assertEqual(f({1:(1,1,4200)},3)['state'],U)
 def test_main_conflicts_with_current(self):self.assertEqual(f({1:(1,0,4200),2:(2,1,4200)},1)['state'],U)
 def test_main_recent_not_current(self):self.assertEqual(f({1:(1,0,1000)},1)['mainstate'],'MAIN_NO_CURRENT')
 def test_main_noncore_secondary_other_core(self):self.assertEqual(f({1:(1,1,4200),2:(2,1,1000)},1)['mainstate'],'MAIN_CURRENT_NONCORE')
 def test_unknown_flag_blocks_no_current(self):self.assertEqual(f({1:(1,0,4200),2:(2,-3,4200)},1)['state'],U)
 def test_unknown_noncurrent_code_not_required(self):self.assertEqual(f({1:(1,0,-4),2:(2,1,4200)},2)['state'],N)
if __name__=='__main__':unittest.main(verbosity=2)
