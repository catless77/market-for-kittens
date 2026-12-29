"""Finite discrete Bayesian decision problem; all quantities illustrative.
No empirical data or cognitive score input. Python standard library only."""
from dataclasses import dataclass,replace,asdict
from functools import lru_cache
import math
from collections import defaultdict

TOL=1e-10
TYPES=((0,0),(0,1),(1,0),(1,1))
STOP=('REDIRECT','DIRECT_TECH','DIRECT_ADJ')
CONT=('TRIAL','TRAIN','MENTOR','ADJ_TRAIN')
ACTIONS=STOP+CONT
# tokens, direct utility cost, outside opportunity share, skill increment, role index, discrimination
SPEC={
 'TRIAL':(1,.12,.10,(1,0),0,.50),
 'TRAIN':(2,.30,.35,(2,0),0,.30),
 'MENTOR':(3,.48,.40,(3,1),0,.60),
 'ADJ_TRAIN':(2,.26,.30,(0,2),1,.40)}
EMPTY=(0,)*8

@dataclass(frozen=True)
class Params:
    p_T:float=.35
    p_S:float=.45
    w:float=.2
    H:int=3
    B:int=5
    o:float=1.18
    cost_scale:float=1.
    market:float=0.
    reliability:float=1.
    mentor_info:float=1.
    beta:float=.97
    C:int=12

    def __post_init__(self):
        d=asdict(self)
        if any(not isinstance(x,(int,float)) or not math.isfinite(x) for x in d.values()):
            raise ValueError('nonfinite parameter')
        if not (0<=self.p_T<=1 and 0<=self.p_S<=1 and -1<=self.w<=1 and
                isinstance(self.H,int) and isinstance(self.B,int) and isinstance(self.C,int) and
                0<=self.H<self.C and self.B>=0 and self.o>=0 and self.cost_scale>=0 and
                0<=self.reliability<=2 and 0<=self.mentor_info<=1 and 0<self.beta<=1):
            raise ValueError('parameter outside domain')

def joint(p):
    u,v=p.p_T,p.p_S
    ind=u*v
    z=ind+p.w*(min(u,v)-ind) if p.w>=0 else ind+(-p.w)*(max(0,u+v-1)-ind)
    a=(1-u-v+z,v-z,u-z,z)
    if min(a)<-1e-12:raise AssertionError('invalid joint prior')
    a=tuple(max(0,x) for x in a)
    return tuple(x/sum(a) for x in a)
def annuity(p,t):
    return sum(p.beta**j for j in range(p.C-t))
def cost(p,a):
    _,d,s,_,_,_=SPEC[a];return p.cost_scale*(d+s*p.o)
def likelihood(p,a,no_info=False):
    if no_info:return (.5,)*4
    _,_,_,_,j,d=SPEC[a];d=min(1.,max(0.,d*p.reliability*(p.mentor_info if a=='MENTOR' else 1.)))
    return tuple(.5+d/2 if x[j] else .5-d/2 for x in TYPES)
def terminal(p,role,k,t):
    if role=='REDIRECT':return (0.,)*4
    if role=='DIRECT_TECH':
        j=0; base=(.18,.43);slope=.085;flow=(.92,1.82);search=.55;failure=.55
    elif role=='DIRECT_ADJ':
        j=1;base=(.30,.52);slope=.065;flow=(1.12,1.54);search=.40;failure=.35
    else:raise ValueError('invalid terminal role')
    a=annuity(p,t)
    ans=[]
    for x in TYPES:
        f=x[j];q=min(1.,max(0.,base[f]+slope*k[j]+p.market))
        ans.append(q*(flow[f]-p.o)*a-search-(1-q)*failure)
    return tuple(ans)
def dot(a,b):return math.fsum(x*y for x,y in zip(a,b))
def next_counts(c,j,y):
    # plus, minus counts per action (index 0 = success)
    out=list(c);out[2*j+(0 if y else 1)]+=1;return tuple(out)
def posterior(b,probs,y):
    weights=tuple(x*(q if y else 1-q) for x,q in zip(b,probs))
    z=math.fsum(weights)
    return z,tuple(x/z for x in weights) if z>0 else None

def one_shot(p,g,l,qh,ql,c,beta):
    if not (0<=p<=1 and g>0 and l>0 and 0<=ql<=qh<=1 and c>=0 and 0<beta<=1):raise ValueError('invalid one-shot')
    z=p*g-(1-p)*l
    m1=p*g*qh-(1-p)*l*ql;m0=p*g*(1-qh)-(1-p)*l*(1-ql)
    now=max(0,z);after=max(0,m1)+max(0,m0)
    return dict(p=p,g=g,l=l,q_high=qh,q_low=ql,cost=c,beta=beta,
                immediate=now,gross_evsi=after-now,trial_value=-c+beta*after,net_advantage=-c+beta*after-now,
                decision='TRY' if -c+beta*after>now+TOL else 'STOP' if -c+beta*after<now-TOL else 'TIE')

class Solver:
    def __init__(self,p=Params(),*,no_info=False,banned=()):
        if not set(banned)<=set(CONT):raise ValueError('banned action not a continuing action')
        self.p=p;self.no_info=no_info;self.banned=frozenset(banned);self.prior=joint(p)
        self.probs={a:likelihood(p,a,no_info) for a in CONT}
        self.belief=lru_cache(None)(self._belief)
        self.state=lru_cache(None)(self._state)
        self.q=lru_cache(None)(self._q)
    def _state(self,c):
        if len(c)!=8 or any(type(x)!=int or x<0 for x in c):raise ValueError('invalid count state')
        ns=[c[2*j]+c[2*j+1] for j in range(4)]
        t=sum(ns);B=self.p.B-sum(n*SPEC[a][0] for n,a in zip(ns,CONT))
        k=tuple(min(4,sum(n*SPEC[a][3][r] for n,a in zip(ns,CONT))) for r in range(2))
        if t>self.p.H or B<0:raise ValueError('infeasible history')
        if any(n and a in self.banned for n,a in zip(ns,CONT)):raise ValueError('banned history')
        return t,B,k
    def _belief(self,c):
        if self.no_info:return self.prior
        v=list(self.prior)
        for j,a in enumerate(CONT):
            for i,q in enumerate(self.probs[a]):
                v[i]*=q**c[2*j]*(1-q)**c[2*j+1]
        z=math.fsum(v)
        if z<=0:return None
        return tuple(x/z for x in v)
    def stopq(self,c):
        t,B,k=self.state(c);b=self.belief(c)
        if b is None:raise ValueError('zero-probability history')
        out={'REDIRECT':0.}
        if B>=1:
            for a in STOP[1:]:out[a]=dot(b,terminal(self.p,a,k,t))
        return out
    def _q(self,c):
        t,B,k=self.state(c);b=self.belief(c)
        if b is None:raise ValueError('zero-probability history')
        out=self.stopq(c)
        if t<self.p.H:
            for j,a in enumerate(CONT):
                if a in self.banned or B<SPEC[a][0]:continue
                if self.no_info:
                    # Since signals are ignored and skill/time/resource transitions deterministic,
                    # both successors have the same continuation value. Use canonical plus.
                    ev=self.value(next_counts(c,j,True))
                else:
                    ev=0.
                    for y in (True,False):
                        prob,b_y=posterior(b,self.probs[a],y)
                        if prob>0:ev+=prob*self.value(next_counts(c,j,y))
                out[a]=-cost(self.p,a)+self.p.beta*ev
        return out
    def value(self,c=EMPTY):return max(self.q(c).values())
    def action(self,c=EMPTY):return max(self.q(c),key=self.q(c).__getitem__)
    def stopaction(self,c=EMPTY):return max(self.stopq(c),key=self.stopq(c).__getitem__)
    def option_set(self,c=EMPTY):
        v=self.value(c);return tuple(a for a,s in self.q(c).items() if v-s<=TOL)
    def classification(self,c=EMPTY):
        a=set(self.option_set(c))
        if a<=set(CONT):return 'TRY'
        if a=={'REDIRECT'}:return 'REDIRECT'
        if a<=set(STOP[1:]):return 'COMMIT'
        return 'MIXED'
    def one_trial_then_stop(self):
        if 'TRIAL' not in self.q(EMPTY):return None
        ev=0.
        for y in (True,False):
            prob,_=posterior(self.prior,self.probs['TRIAL'],y)
            if prob>0:ev+=prob*max(self.stopq(next_counts(EMPTY,0,y)).values())
        return -cost(self.p,'TRIAL')+self.p.beta*ev
    def clear(self):
        for f in (self.q,self.state,self.belief):f.cache_clear()

def eval_policy(actual,policy,*,path_summary=False):
    """Policy maps observed count histories to actions. Belief/branch probabilities
    in the evaluator are generated by actual model, not the policy's model."""
    terminal_mass=defaultdict(float);time_mass=defaultdict(float);ever_mass=defaultdict(float)
    expected_cost=0.;expected_terminal=0.;mass_sum=0.
    # Recursion traverses histories rather than merging so ever-action and stop masses exact.
    def go(c,mass,ever):
        nonlocal expected_cost,expected_terminal,mass_sum
        t,B,k=actual.state(c);a=policy(c)
        if a in STOP:
            sq=actual.stopq(c)
            if a not in sq:raise ValueError('infeasible policy commitment')
            mass_sum+=mass;terminal_mass[a]+=mass;time_mass[t]+=mass
            for v in ever:ever_mass[v]+=mass
            expected_terminal+=mass*(actual.p.beta**t)*sq[a]
            return
        if a not in CONT or a in actual.banned or t>=actual.p.H or B<SPEC[a][0]:
            raise ValueError('infeasible continuing policy')
        expected_cost+=mass*(actual.p.beta**t)*cost(actual.p,a)
        j=CONT.index(a);b=actual.belief(c)
        for y in (True,False):
            pr,_=posterior(b,actual.probs[a],y)
            if pr>0:go(next_counts(c,j,y),mass*pr,ever|{a})
    go(EMPTY,1.,set())
    assert abs(mass_sum-1)<1e-9
    v=expected_terminal-expected_cost
    result=dict(value=v,terminal_mass=dict(terminal_mass),time_mass={str(k):v for k,v in sorted(time_mass.items())},
                ever_action_mass=dict(ever_mass),mean_decision_time=sum(k*v for k,v in time_mass.items()),
                discounted_action_cost=expected_cost,discounted_terminal_surplus=expected_terminal,mass_sum=mass_sum)
    return result if path_summary else v
def trial_stop_policy(assumed):
    def policy(c):
        return 'TRIAL' if c==EMPTY else assumed.stopaction(c)
    return policy
def constant_policy(a):
    if a not in STOP:raise ValueError('not terminal choice')
    return lambda c:a
