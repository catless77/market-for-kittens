#!/usr/bin/env python3
from stress import *
from itertools import product
import sys
def write(dest,name,rows):
 rows=list(rows);assert rows
 with (dest/name).open("w",newline="") as f:
  w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator="\n");w.writeheader();w.writerows(rows)
def pub_rows():
 c=Contract("publication",12,2,0,2)
 for name,cc,ff in PUB_CASES:
  cfg=Config(**cc);fb=Feedback(name,**ff)
  yield name,c,cfg,fb,[(w,*highcash(w,c,cfg,fb)) for w in WORLDS]
def fee_cases():
 for fw,pc,rc in product(range(5),(.02,.04,.08,.12),(.01,.04,.08)):
  c=Contract("split",4,fw,4-fw,0)
  cfg=Config(pc=pc,rc=rc)
  yield c,cfg,Feedback("neutral",s0=0.,s1=0.)
def liquidity_cases():
 # Matched unconditional rebate entitlement, same fixed effort. Earlier
 # release occurs AFTER period 2; later after horizon. No conditional refund.
 for cash,deposit,full,fw in product((12,16,20),(4,6,8),(False,True),(2,4)):
  rebate=deposit if full else 2
  cfg=Config(cash=cash,reserve=4)
  a=Contract("rebate",deposit,fw,4-fw,0,rebate,2)
  yield cfg,a,replace(a,release=6)
def generate(dest):
 dest=Path(dest);dest.mkdir(parents=True,exist_ok=True)
 write(dest,"world-class-map.csv",(dict(label=l,regime=r,effective_class=w.key,screen=w.screen,retention=w.retention) for w in WORLDS for l,r in w.labels))
 sums=[];worldrows=[];breaks=[]
 for name,c,cfg,fb,rows in pub_rows():
  sums.append(dict(scenario=name,**scenario_summary(rows)))
  for w,metrics,pay,b in rows:
   worldrows.append(dict(scenario=name,effective_class=w.key,labels=len(w.labels),best_response="|".join(b),
    **{f"profit_{e}":pay[e] for e in CHOICES},
    **{f"J_{e}":metrics[e]["J"] for e in EFFORTS},
    **{f"E_{e}":metrics[e]["E"] for e in EFFORTS}))
   if name=="linked":
    # No extra quality term in M04 mapping, pairwise exact break point.
    j=metrics["placement"]["J"]-metrics["none"]["J"]
    p=metrics["placement"]["paid_work"]-metrics["none"]["paid_work"]
    den=feedback_visible(metrics["placement"],"placement",fb)-feedback_visible(metrics["none"],"none",fb)
    assert den>0
    breaks.append(dict(effective_class=w.key,delta_J=j,delta_trigger=p,delta_visible=den,reputation_loss_tie=(.5*p+.5*j-.04)/den))
 write(dest,"publication-summary.csv",sums);write(dest,"publication-worlds.csv",worldrows);write(dest,"publication-breakpoints.csv",breaks)
 fee=[]
 for c,cfg,fb in fee_cases():
  rows=[(w,*highcash(w,c,cfg,fb)) for w in WORLDS]
  fee.append(dict(fee_first_work=c.fw/4,fee_first_stay=c.fs/4,placement_cost=cfg.pc,retention_cost=cfg.rc,**scenario_summary(rows)))
 write(dest,"split-fee-summary.csv",fee)
 th=[]
 for w in WORLDS:
  for e,er in (("none","retention"),("placement","both")):
   a=analytic(w,e,.15,.5);b=analytic(w,er,.15,.5)
   ds=b["ever_stay"]-a["ever_stay"];assert ds>0
   th.append(dict(effective_class=w.key,placement_effort=int(e=="placement"),delta_stay=ds,first_stay_fee_tie=.04/ds))
 write(dest,"retention-fee-breakpoints.csv",th)
 # Full effective bank, fixed placement effort. Never classify these as BRs.
 liquidity=[];witness=[]
 for cfg,early,late in liquidity_cases():
  key=dict(initial_cash=cfg.cash/4,deposit=early.deposit/4,rebate=early.rebate/4,
   fee_work=early.fw/4,fee_stay=early.fs/4)
  pairs=[]
  for w in WORLDS:
   a=evaluate(w,"placement",early,cfg);b=evaluate(w,"placement",late,cfg)
   pairs.append((w,a,b))
  same={s.path for s,_ in tree(early,cfg,"ledger")}=={s.path for s,_ in tree(late,cfg,"ledger")}
  row=dict(**key,classes=len(pairs),same_structural_paths=int(same))
  for k in ("J","E","D","B","final_cash"):
   lo=min(pairs,key=lambda x:x[1][k]-x[2][k]);hi=max(pairs,key=lambda x:x[1][k]-x[2][k])
   row["min_delta_"+k]=lo[1][k]-lo[2][k];row["max_delta_"+k]=hi[1][k]-hi[2][k]
   row["positive_classes_"+k]=sum(a[k]-b[k]>TOL for _,a,b in pairs)
   row["negative_classes_"+k]=sum(a[k]-b[k]<-TOL for _,a,b in pairs)
   for label,x in (("min",lo),("max",hi)):
    w,a,b=x
    witness.append(dict(**key,metric=k,endpoint=label,effective_class=w.key,early=a[k],late=b[k],delta=a[k]-b[k]))
  liquidity.append(row)
 write(dest,"rebate-timing-summary.csv",liquidity);write(dest,"rebate-timing-witnesses.csv",witness)
 write(dest,"empirical-status.csv",(dict(question=q,status="EMPIRICAL_IDENTIFICATION_BLOCKED",admitted_empirical_tables=0) for q in ("H1","H2","contract_effects","effort_effects","feedback_resolution","provider_beliefs")))
if __name__=="__main__":
 generate(sys.argv[1] if len(sys.argv)>1 else ROOT/"generated")
