import copy, json, sys, unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"source"))
import audit

F=json.loads((ROOT/"source/freeze.json").read_text())
W={k:True for k in F["required_witnesses"]}
P=dict(core=300,comparator=360,unresolved=100,core_clusters=290,comparator_clusters=350)
Q=dict(core=100,comparator=120,unresolved=40,core_clusters=95,comparator_clusters=110)

class Audit(unittest.TestCase):
    def test_public_primary(self):
        p=audit.make_audit()["childhood_margins"][0]
        self.assertEqual((p["valid"],p["unlisted_residual"],p["often_pct_of_valid"]),(13592,1001,33.59))
    def test_source_rows(self):
        self.assertEqual(audit.make_audit()["sweep_marginals"]["age30"],11261)
    def test_text_count(self):
        self.assertEqual([x["nonmissing_text_lines"] for x in audit.make_audit()["occupational_text_input"]],[9141,8008,7497])
    def test_minor_roster(self):
        self.assertEqual(audit.make_audit()["pure_core_minor_groups"],["213","313"])
    def test_no_response(self):
        self.assertEqual(audit.make_audit()["respondent_records_accessed"],0)
    def test_no_joint(self):
        self.assertEqual(audit.make_audit()["joint_counts_computed"],0)
    def test_marginal_mutant(self):
        r=audit.load("published-margins.tsv");r[0]["often"]="4567"
        with self.assertRaises(ValueError):audit.childhood(r)
    def test_bad_roster(self):
        r=audit.load("published-margins.tsv");r[0]["variable"]="M98"
        with self.assertRaises(ValueError):audit.childhood(r)
    def test_text_mutant(self):
        r=audit.load("occupational-input.tsv");r[0]["missing_text_lines"]="19085"
        with self.assertRaises(ValueError):audit.occupation(r)
    def test_wrong_semiauto(self):
        r=audit.load("occupational-input.tsv");r[0]["semi_code"]="B6ASOCC"
        with self.assertRaises(ValueError):audit.occupation(r)
    def test_bad_age(self):
        r=audit.load("occupational-input.tsv");r[0]["age"]="34"
        with self.assertRaises(ValueError):audit.occupation(r)
    def test_real_gate_closed(self):
        p=audit.make_audit()["readiness"]
        self.assertEqual(len(p["missing_witnesses"]),8)
    def test_missing_each_witness(self):
        for k in W:
            with self.subTest(k=k):
                self.assertEqual(audit.support_gate(F,dict(W,**{k:False}),P,Q)["disposition"],"EMPIRICAL_NOT_ADMITTED_WITNESSES_PENDING")
    def test_string_attestation_not_accepted(self):
        self.assertEqual(audit.support_gate(F,dict(W,authorized_access_and_linkage="yes"),P,Q)["disposition"],"EMPIRICAL_NOT_ADMITTED_WITNESSES_PENDING")
    def test_missing_counts(self):
        self.assertEqual(audit.support_gate(F,W)["disposition"],"EMPIRICAL_NOT_ADMITTED_COUNTS_PENDING")
    def test_synthetic_pass_only_design_pending(self):
        self.assertEqual(audit.support_gate(F,W,P,Q)["disposition"],"D4_FEASIBILITY_GUARDS_PASS_MODEL_DESIGN_PENDING")
    def test_25_not_enough(self):
        q=dict(Q,core=25,core_clusters=25,unresolved=0)
        self.assertIn("core_clusters_validation",audit.support_gate(F,W,P,q)["failed"])
    def test_missing_not_negative(self):
        q=dict(Q,unresolved=1000)
        self.assertIn("resolution_validation",audit.support_gate(F,W,P,q)["failed"])
    def test_invalid_clusters(self):
        with self.assertRaises(ValueError):audit.support_gate(F,W,P,dict(Q,core_clusters=101))
    def test_negative_counts(self):
        with self.assertRaises(ValueError):audit.support_gate(F,W,P,dict(Q,unresolved=-1))
    def test_zero_denominator(self):
        self.assertIn("resolution_validation",audit.support_gate(F,W,P,{k:0 for k in Q})["failed"])
    def test_boundary(self):
        q=dict(Q,unresolved=55) # 55/(100+120+55) = 20%
        self.assertNotIn("resolution_validation",audit.support_gate(F,W,P,q)["failed"])
        self.assertIn("resolution_validation",audit.support_gate(F,W,P,dict(q,unresolved=56))["failed"])

if __name__=="__main__":unittest.main(verbosity=2)
