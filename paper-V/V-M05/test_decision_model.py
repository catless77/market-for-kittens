import unittest,math
from decision_model import *
from dataclasses import replace

class Decision(unittest.TestCase):
    def assertNear(self,a,b):self.assertAlmostEqual(a,b,places=10)
    def test_joint_marginals_and_frechet(self):
        for u in (0,.23,.7,1):
            for v in (0,.41,.8,1):
                for w in (-1,-.4,0,.7,1):
                    b=joint(Params(p_T=u,p_S=v,w=w));self.assertNear(sum(b),1);self.assertGreaterEqual(min(b),0)
                    self.assertNear(b[2]+b[3],u);self.assertNear(b[1]+b[3],v)
                    if w==1:self.assertNear(b[3],min(u,v))
                    if w==-1:self.assertNear(b[3],max(0,u+v-1))
    def test_bad_parameters(self):
        for kwargs in (dict(p_T=-.1),dict(p_S=1.1),dict(H=12),dict(B=-1),dict(beta=0),dict(w=1.1),dict(o=-1),dict(cost_scale=-1),dict(market=float('nan'))):
            with self.assertRaises(ValueError):Params(**kwargs)
    def test_free_signal_nonnegative(self):
        for i in range(101):
            z=one_shot(i/100,4,2,.8,.2,0,1);self.assertGreaterEqual(z['gross_evsi'],-TOL)
    def test_one_shot_at_indifference(self):
        z=one_shot(1/3,4,2,.8,.2,.1,.97);self.assertNear(z['gross_evsi'],.8);self.assertNear(z['net_advantage'],.676)
        self.assertEqual(z['decision'],'TRY')
        z=one_shot(1/3,4,2,.8,.2,1,.97);self.assertNear(z['net_advantage'],-.224);self.assertEqual(z['decision'],'STOP')
    def test_one_shot_uninformative(self):
        z=one_shot(.7,4,2,.5,.5,.2,.97)
        self.assertNear(z['gross_evsi'],0);self.assertNear(z['net_advantage'],-.2-(1-.97)*z['immediate'])
    def test_perfect_info_upper_bound(self):
        for i in range(21):
            p=i/20;z=one_shot(p,4,2,1,0,0,1);self.assertNear(z['gross_evsi'],p*4-max(0,p*4-(1-p)*2))
    def test_signal_direction_and_bayes(self):
        p=Params(p_T=.15,p_S=.05);b=joint(p);q=likelihood(p,'TRIAL')
        self.assertEqual(q,(.25,.25,.75,.75))
        z,plus=posterior(b,q,True);zz,minus=posterior(b,q,False)
        self.assertNear(z,.325);self.assertNear(zz,.675);self.assertNear(plus[2]+plus[3],.34615384615384615)
        self.assertNear(minus[2]+minus[3],.05555555555555555)
        for i in range(4):self.assertNear(z*plus[i]+zz*minus[i],b[i])
    def test_zero_probability_branch(self):
        s=Solver(Params(p_T=1,p_S=0,reliability=2))
        q=s.probs['TRIAL'];self.assertEqual(posterior(s.prior,q,False),(0.,None));self.assertIsNone(s.belief(next_counts(EMPTY,0,False)))
        self.assertTrue(math.isfinite(s.value()))
    def test_count_reconstruction_order(self):
        s=Solver();a=next_counts(next_counts(EMPTY,0,True),1,False);b=next_counts(next_counts(EMPTY,1,False),0,True)
        self.assertEqual(a,b);self.assertEqual(s.state(a),(2,2,(3,0)))
        self.assertEqual(s.belief(a),s.belief(b))
    def test_hard_resource_constraint(self):
        s=Solver(Params(H=3,B=0));self.assertEqual(s.q(EMPTY),{'REDIRECT':0.})
        s=Solver(Params(H=3,B=1));self.assertNotIn('TRAIN',s.q(EMPTY));self.assertNotIn('MENTOR',s.q(EMPTY));self.assertEqual(s.q(next_counts(EMPTY,0,True)),{'REDIRECT':0.})
    def test_horizon_and_calendar(self):
        p=Params(H=0);s=Solver(p);self.assertEqual(set(s.q(EMPTY)),set(STOP))
        self.assertNear(annuity(p,0)-annuity(p,1),p.beta**(p.C-1))
        self.assertNear(annuity(replace(p,beta=1),3),9)
    def test_search_payoff(self):
        p=Params(beta=1,o=1.18);v=terminal(p,'DIRECT_TECH',(0,0),0)
        self.assertNear(v[0],.18*(.92-1.18)*12-.55-.82*.55)
        self.assertNear(v[3],.43*(1.82-1.18)*12-.55-.57*.55)
        self.assertEqual(terminal(p,'REDIRECT',(0,0),0),(0.,)*4)
    def test_cost_and_skill_increment(self):
        p=Params();self.assertNear(cost(p,'MENTOR'),.48+.4*p.o)
        self.assertEqual(Solver(p).state(next_counts(EMPTY,2,True)),(1,2,(3,1)))
    def test_skill_cap(self):
        s=Solver(Params(H=3,B=7));c=next_counts(next_counts(EMPTY,2,True),2,True)
        self.assertEqual(s.state(c),(2,1,(4,2)))
    def test_invalid_state(self):
        with self.assertRaises(ValueError):Solver(Params(B=0)).state(next_counts(EMPTY,0,True))
        with self.assertRaises(ValueError):Solver().state((-1,)*8)
    def test_no_info_equals_zero_reliability(self):
        self.assertEqual(likelihood(Params(),'TRIAL',no_info=True),(.5,)*4)
        p=Params(p_T=.5,p_S=.2,o=.95)
        self.assertNear(Solver(p,no_info=True).value(),Solver(replace(p,reliability=0)).value())
    def test_option_and_resource_monotonicity(self):
        p=Params(p_T=.5,p_S=.2,o=.95);v=Solver(p).value()
        self.assertGreaterEqual(v+TOL,Solver(p,banned=('TRIAL',)).value())
        self.assertGreaterEqual(v+TOL,Solver(p,banned=('MENTOR',)).value())
        self.assertGreaterEqual(Solver(replace(p,B=p.B+1)).value()+TOL,v)
        self.assertGreaterEqual(Solver(replace(p,H=p.H+1)).value()+TOL,v)
    def test_more_information_cannot_hurt(self):
        p=Params(p_T=.15,p_S=.05,o=.95,market=-.15,cost_scale=.5)
        vv=[Solver(replace(p,reliability=r)).value() for r in (0,.5,1,2)]
        self.assertTrue(all(x<=y+TOL for x,y in zip(vv,vv[1:])))
    def test_outside_and_cost_monotonicity(self):
        p=Params(p_T=.5,p_S=.4)
        for k,levels in [('o',(.95,1.18,1.4)),('cost_scale',(.5,1,2))]:
            v=[Solver(replace(p,**{k:x})).value() for x in levels]
            self.assertTrue(all(x+TOL>=y for x,y in zip(v,v[1:])))
    def test_reference_value(self):
        p=Params();s=Solver(p)
        self.assertNear(s.value(),.1483086294533052);self.assertEqual(s.action(),'DIRECT_ADJ')
        self.assertNear(s.q(EMPTY)['TRIAL'],.12780842022181166)
        self.assertNear(s.one_trial_then_stop(),.1122567143069157)
    def test_multistage_strict_trial_witness(self):
        p=Params(p_T=.15,p_S=.05,o=.95,market=-.15,cost_scale=.5);s=Solver(p);n=Solver(p,no_info=True)
        self.assertEqual(s.action(),'TRIAL');self.assertNear(s.value(),.05272384493883554)
        self.assertEqual(s.action(next_counts(EMPTY,0,True)),'MENTOR')
        self.assertEqual(s.action(next_counts(EMPTY,0,False)),'REDIRECT')
        self.assertNear(n.value(),0);self.assertLess(s.one_trial_then_stop(),0)
        z=eval_policy(s,s.action,path_summary=True);self.assertNear(z['value'],s.value());self.assertNear(z['terminal_mass']['DIRECT_TECH'],.1325);self.assertNear(z['terminal_mass']['REDIRECT'],.8675)
        self.assertNear(z['discounted_terminal_surplus']-z['discounted_action_cost'],z['value'])
    def test_policy_misspecification_not_oracle(self):
        p=Params();assumed=Solver(p);actual=Solver(replace(p,o=1.4,cost_scale=1.5,market=-.15,reliability=.5))
        v=eval_policy(actual,assumed.action);self.assertLess(v,actual.value());self.assertLess(v,0)
    def test_policy_infeasible_rejected(self):
        with self.assertRaises(ValueError):eval_policy(Solver(Params(B=0)),lambda c:'TRIAL')
    def test_no_info_plan_executable(self):
        p=Params(p_T=.95,p_S=.85,o=.95,market=-.15,cost_scale=.5,reliability=.5)
        a=Solver(p);n=Solver(p,no_info=True);self.assertNear(eval_policy(a,n.action),n.value());self.assertGreaterEqual(a.value()+TOL,n.value())
if __name__=='__main__':unittest.main(verbosity=2)
