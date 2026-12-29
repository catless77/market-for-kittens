import unittest
from fractions import Fraction as F
from synthetic import admit, check_cells, fixtures, solve, required_n, mde, payoffs

class Tests(unittest.TestCase):
    def setUp(self): self.f=fixtures()
    def test_gate_requires_all(self):
        self.assertTrue(admit(["PASS"]*6))
        for i in range(6):
            for state in ("UNVERIFIED","FAIL","PLANNED","NOT_REACHED"):
                s=["PASS"]*6; s[i]=state
                self.assertFalse(admit(s))
        with self.assertRaises(ValueError): admit(["PASS"]*5)
    def test_same_marginals(self):
        a,b=[solve(self.f[k]) for k in ("heterogeneous","homogeneous")]
        for arm in (0,1):
            self.assertEqual(sum(r[0] for (s,t),r in a["arms"].items() if t==arm),
                             sum(r[0] for (s,t),r in b["arms"].items() if t==arm))
        self.assertEqual(a["delta_lo"],F(1,10))
        self.assertEqual(b["delta_hi"],F(1,10))
        self.assertTrue(a["PLUS_uniform"])
        self.assertFalse(b["PLUS_possible"])
        self.assertEqual(a["min"]["PLUS"],F(13,100))
        self.assertEqual(b["min"]["PLUS"],-F(1,50))
    def test_missing_not_zero_or_deleted(self):
        r=solve(self.f["missing"])
        self.assertEqual(r["lo"],{0:-F(44,100),1:-F(2,100)})
        self.assertEqual(r["hi"],{0:F(16,100),1:F(58,100)})
        self.assertFalse(r["PLUS_uniform"])
        self.assertTrue(r["PLUS_possible"])
    def test_strict_boundary(self):
        r=solve(self.f["tie"])
        self.assertEqual(r["min"]["PLUS"],0)
        self.assertFalse(r["PLUS_possible"])
        self.assertEqual(r["maximin"],"NEVER|ALWAYS|PLUS")
    def test_unknown_mutually_dependent_delta_x(self):
        r=solve(self.f["missing"])
        self.assertEqual(r["regret"]["PLUS"],max(0,-r["min"]["PLUS"],
                         F(1,2)*(r["hi"][0]-F(1,10))+F(1,50),
                         F(1,2)*(r["hi"][0]-r["lo"][1])))
    def test_strata(self):
        r=solve(self.f["stratified"])
        self.assertEqual(r["p"],F(220,400))
        self.assertEqual(r["weights"]["A",0],F(80,180))
        self.assertEqual(r["weights"]["A",1],F(120,220))
        self.assertEqual(r["arms"][0,0][0],F(80,180)*F(12,40)+F(100,180)*F(24,75))
    def test_arm_and_signal_symmetry(self):
        a=solve(self.f["missing"])
        b=solve([(b,1-s,t,n,m,y) for b,s,t,n,m,y in self.f["missing"]])
        self.assertEqual(a["min"]["PLUS"],b["min"]["MINUS"])
        self.assertEqual(a["regret"]["PLUS"],b["regret"]["MINUS"])
    def test_reject_bad_cells(self):
        f=self.f["heterogeneous"]
        for bad in [f[:-1],f+[f[0]],f[:-1]+[("B",1,1,24,24,10)],
                    f[:-1]+[("B",1,1,100,19,10)],f[:-1]+[("B",1,1,100,100,101)],
                    f[:-1]+[("B",1,1,100,101,20)],f[:-1]+[("B",True,1,100,100,60)],
                    f[:-1]+[("B",1,2,100,100,60)],[]]:
            with self.assertRaises(ValueError): check_cells(bad)
    def test_costs(self):
        self.assertEqual(payoffs(F(-2,10),F(4,10),F(1,2),F(1,10),F(1,50))["PLUS"],F(13,100))
        with self.assertRaises(ValueError): solve(self.f["tie"],d=F(-1))
    def test_planning(self):
        self.assertEqual(required_n(.5,.10,1),(3140,3140))
        self.assertEqual(required_n(.2,.15,.7),required_n(.8,.15,.7))
        self.assertGreater(required_n(.5,.10,.7)[1],3140)
        self.assertAlmostEqual(mde(1500,.5),.144677,places=5)
        with self.assertRaises(ValueError): required_n(0,.1,1)

if __name__=="__main__": unittest.main()
