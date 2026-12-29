#!/usr/bin/env python3
from observation_rules import strict_link,wave_state
import unittest
C={1000:'IT_CORE',4200:'NONCORE_CODE'};K={1000}
S=(2008,1);E=(2009,3)
def r(slot=1,uid=200801,start=S,stop=E,current=0):
 return dict(slot=slot,uid=uid,start=start,stop=stop,current=current)
def state(occ,roster,links,no_paid=False):return wave_state(occ,roster,links,no_paid,C,K)
class Tests(unittest.TestCase):
 def test_positive_even_if_missing(self):self.assertEqual(state({1:1000,2:-7},[],{}),'CORE_DETECTED')
 def test_no_paid(self):self.assertEqual(state({},[],{},True),'EXPLICIT_NO_PAID_WORK')
 def test_zero_without_explicit(self):self.assertEqual(state({},[],{}),'UNKNOWN')
 def test_no_paid_conflicting_roster(self):self.assertEqual(state({},[r()],{},True),'UNKNOWN')
 def test_all_reported_noncore(self):self.assertEqual(state({1:4200},[r()],{1:1}),'LINKED_ALL_REPORTED_NONCORE')
 def test_unlisted(self):self.assertEqual(state({1:4201},[r()],{1:1}),'UNKNOWN')
 def test_missing(self):self.assertEqual(state({1:-3},[r()],{1:1}),'UNKNOWN')
 def test_extra_roster(self):self.assertEqual(state({1:4200},[r(),r(2,200802)],{1:1}),'UNKNOWN')
 def test_duplicate_uid(self):self.assertEqual(state({1:4200,2:4200},[r(),r(2)],{1:1,2:2}),'UNKNOWN')
 def test_invalid_link(self):self.assertEqual(state({1:4200},[r()],{1:2}),'UNKNOWN')
 def test_unique_dates(self):self.assertEqual(strict_link(1,S,E,0,[r()]),1)
 def test_ambiguous_dates(self):self.assertIsNone(strict_link(1,S,E,0,[r(),r(2,200802)]))
 def test_current_conflict(self):self.assertIsNone(strict_link(1,S,E,1,[r()]))
 def test_same_start_only(self):self.assertIsNone(strict_link(1,S,None,None,[r()]))
 def test_no_permutation(self):self.assertIsNone(strict_link(2,S,E,0,[r()]))
 def test_negative_duration(self):self.assertIsNone(strict_link(1,S,(2007,12),0,[r(stop=(2007,12))]))
 def test_roster_negative_duration(self):self.assertIsNone(strict_link(1,S,None,1,[r(stop=(2007,12),current=1)]))
 def test_current_support(self):self.assertEqual(strict_link(1,S,None,1,[r(current=1)]),1)
if __name__=='__main__':unittest.main(verbosity=2)
