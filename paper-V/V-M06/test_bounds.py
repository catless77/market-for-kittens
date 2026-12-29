import unittest
from bounds import *
class Tests(unittest.TestCase):
    def test_response(self):
        self.assertEqual(response_bounds(F(".204"),F(".611")),tuple(map(F,(".407",".611","0",".204"))))
        self.assertEqual(response_bounds(F(".8"),F(".3")),tuple(map(F,("0",".2",".5",".7"))))
    def test_x_bounds(self):
        self.assertEqual(xbounds(F(".204"),F(".611"),F(".5"),"unrestricted"),tuple(map(F,("-.093",".5"))))
        self.assertEqual(xbounds(F(".204"),F(".611"),F(".5"),"oriented"),tuple(map(F,(".2035",".5"))))
        self.assertEqual(xbounds(F(".204"),F(".611"),F(".5"),"monotone"),tuple(map(F,("0",".407"))))
        self.assertEqual(xbounds(F(".204"),F(".611"),F(".5"),"monotone_oriented"),tuple(map(F,(".2035",".407"))))
    def test_monotonicity_infeasible(self):
        with self.assertRaises(ValueError): xbounds(F(".8"),F(".3"),F(".5"),"monotone")
    def test_absolute_fee_and_threshold(self):
        a=analyze(F(".204"),F(".611"),F(".5"),F(".2"),F(".03"),"unrestricted")
        self.assertEqual(a["plus_threshold"],F(".337"))
        self.assertEqual(a["PLUS_best"],F(".37"))
        self.assertEqual(a["PLUS_worst"],F("-.223"))
        self.assertEqual(a["gross_hi"],F(".193"))
        self.assertEqual(a["net_hi"],F(".163"))
        self.assertEqual(a["net_lo"],F("-.03"))
        self.assertEqual(a["PLUS_max_regret"],F(".593"))
        self.assertEqual(a["maximin"],F(".207"))
        self.assertEqual(a["maximin_policy"],"ALWAYS")
    def test_no_information(self):
        for s in (ZERO,ONE):
            a=analyze(F(".204"),F(".611"),s,F(".2"),F(".03"),"unrestricted")
            self.assertEqual(a["gross_hi"],ZERO)
            self.assertEqual(a["net_hi"],F("-.03"))
            self.assertEqual(a["possible_strict_gain"],0)
    def test_boundary_tie(self):
        a=analyze(F(".204"),F(".611"),F(".5"),F(".2"),F(".193"),"unrestricted")
        self.assertEqual(a["possible_strict_gain"],0)
    def test_invalid(self):
        with self.assertRaises(ValueError): response_bounds(-1,1)
        with self.assertRaises(ValueError): analyze(0,1,1,-1,0,"unrestricted")
        with self.assertRaises(ValueError): xbounds(0,1,1,"made_up")
    def test_witness_grid(self):
        for p0,p1,s in product(map(F,("0",".2",".5",".8","1")),repeat=3):
            for mode in MODES:
                if mode.startswith("monotone") and p1<p0: continue
                for target in ("low","high","independent"):
                    rows=witness(p0,p1,s,mode,target)
                    if target=="independent":
                        for y0,y1 in product((0,1),repeat=2):
                            pos=sum(m for z,a,b,m in rows if z==1 and a==y0 and b==y1)
                            both=sum(m for z,a,b,m in rows if a==y0 and b==y1)
                            self.assertEqual(pos,s*both)
                    for sig,y0,y1,mass in rows:
                        self.assertGreaterEqual(mass,0)
                        if mode.startswith("monotone") and y0>y1: self.assertEqual(mass,0)
    def test_itt(self):
        rows=cases(Path(__file__).parent/"evidence.csv")
        self.assertEqual(rows[1][-2:],(F(".240"),F(".307")))
        self.assertEqual(len(rows),14)
    def test_symmetry(self):
        for p0,p1,s in product(map(F,("0",".2",".5",".8","1")),repeat=3):
            lo,hi=xbounds(p0,p1,s,"unrestricted")
            lo2,hi2=xbounds(p0,p1,1-s,"unrestricted")
            self.assertEqual((lo,hi),(p1-p0-hi2,p1-p0-lo2))
    def test_payoff_values(self):
        self.assertEqual(values(F(".4"),F(".5"),F(".2"),F(".03"),F(".5")),tuple(map(F,("0",".2",".37","-.23"))))
if __name__=="__main__": unittest.main()
