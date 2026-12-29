"""Generate exact interval certificates and finite-menu selections."""
from collections import defaultdict
import model9 as n
from model9 import Q,ZERO,ONE
import csv
R=n.HERE/"m09-results"
def write(name,rows,fields):
    with (R/name).open("w",newline="") as f:
        w=csv.DictWriter(f,fields,lineterminator="\n");w.writeheader();w.writerows(rows)
def enc(iv):return str(iv) if iv is not None else ""
def fmt(x):return "" if x is None else str(x)
def signature(rr):return ";".join(s+":"+"|".join("+".join(ab) for ab in r) for s,r in rr.items())
def witness(games,cs,p,tech,q,k):
    ll=[];ff=[];jj=[];err=[];coop=[]
    f=n.fee(tech,q)
    for iv,rr in cs:
        if iv.hi<q or iv.hi==q and not iv.hc:continue
        for s,rs in rr.items():
            assert rs
            for ab in rs:
                z=games[s][ab]
                for l in n.profile_lines(z,p):
                    ll.extend((n.val(l,max(q,iv.lo)),n.val(l,iv.hi)))
                ff.append(z.f[0]-p*z.d-z.ff-f*z.d-2*k)
                jj.append(z.j-2*z.uf-z.ff-f*z.d)
                err.append(z.error);coop.append(z.coop)
                assert z.prod and not z.harm
    return dict(worker_margin=k-max(ll),firm_margin=min(ff),joint_margin=min(jj),false_victims=max(err),all_cooperate=int(all(coop)))
def run():
    d=n.design();assert Q(d["base_floor"])==n.BASE and Q(d["knot"])==n.KNOT and Q(d["signing_cap"])==n.CAP
    data=n.m.load();groups={z["name"]:z for z in n.m.design()["groups"]}
    responses=[];regions=[];policies=[];selected=[];ties=[];best=defaultdict(list)
    for gn in d["groups"]:
      group=groups[gn]
      for schedule in d["schedules"]:
       for t in map(Q,d["team_rates"]):
        games=n.group_games(data,group,schedule,t)
        for p in map(Q,d["pools"]):
         basekey=dict(group=gn,schedule=schedule,team_rate=t,pool=p)
         cs=n.cells(games,p)
         suffix=n.suffix(games,cs,p,Q(group["false_cap"]))
         for i,(iv,rr) in enumerate(cs):
            responses.append(dict(**basekey,cell=i,quality=enc(iv),status=n.classify(rr,games,Q(group["false_cap"])),responses=signature(rr)))
         for tech in d["technologies"]:
          key=dict(**basekey,technology=tech["name"])
          family=[]
          for i,row in enumerate(suffix):
            iv,screen,coop,error,_,_=row
            status,adm,fo,jo,lower,lines=n.region(row,p,tech)
            rec=dict(**key,cell=i,floor_cell=enc(iv),status=status,all_cooperate=int(coop),false_victims=error,admitted=enc(adm))
            for label,opt in [("firm",fo),("joint",jo)]:
                rec[label+"_sup"]=fmt(opt[0]) if opt else ""
                rec[label+"_attaining"]=enc(opt[1]) if opt else ""
            regions.append(rec)
            if adm:
                family.append((i,adm,fo,jo))
                for screen_name in ("productive","cooperative") if coop else ("productive",):
                    for label,opt in [("firm",fo),("joint",jo)]:
                        entry=(opt[0],opt[1] is not None,key.copy(),i,adm,opt,lower,lines,tech)
                        bk=(gn,tech["name"],screen_name,label)
                        if not best[bk] or opt[0]>best[bk][0][0]:best[bk]=[entry]
                        elif opt[0]==best[bk][0][0]:best[bk].append(entry)
          for screen_name in ("productive","cooperative"):
            eligible=[(i,adm,fo,jo) for i,adm,fo,jo in family if screen_name=="productive" or suffix[i][2]]
            rec=dict(**key,screen=screen_name,admitted_cells=len(eligible))
            for label,j in (("firm",2),("joint",3)):
                opts=[v[j] for v in eligible];v=max((o[0] for o in opts),default=None)
                rec[label+"_sup"]=fmt(v)
                rec[label+"_attained"]=int(any(o[0]==v and o[1] is not None for o in opts))
            policies.append(rec)
      print("completed",gn,flush=True)
    for gn in d["groups"]:
      for tech in d["technologies"]:
       for screen in ("productive","cooperative"):
        for objective in ("firm","joint"):
            key=dict(group=gn,technology=tech["name"],screen=screen,objective=objective)
            entries=best[gn,tech["name"],screen,objective]
            sup=entries[0][0] if entries else None
            att=[e for e in entries if e[1]]
            rec=dict(**key,program_sup=fmt(sup),program_attained=int(bool(att)),supremum_cells=len(entries),attaining_cells=len(att),choice="OUTSIDE",schedule="",team_rate="",pool="",cell="",q0="",x="",fee="",signing="",worker_margin="",firm_margin="",joint_margin="",false_victims="",all_cooperate="")
            for e in entries:
                _,yes,pol,i,adm,opt,*_=e
                ties.append(dict(**key,schedule=pol["schedule"],team_rate=pol["team_rate"],pool=pol["pool"],cell=i,admitted=enc(adm),attaining=enc(opt[1]),program_sup=sup))
            if sup is not None and sup>0:
                e=(att or entries)[0];_,yes,pol,i,adm,opt,lower,lines,tech1=e
                if yes:q=opt[1].mid()
                else:
                    obj=n.prune([n.sub(f,n.scale(l,2)) for f in lines[0] for l in lower]) if objective=="firm" else lines[1]
                    q=n.near(adm,opt[2],obj,sup)
                k,ff,jj=n.margins(q,lower,lines)
                group=groups[gn];p=pol["pool"];t=pol["team_rate"];schedule=pol["schedule"]
                games=n.group_games(data,group,schedule,t);cs=n.cells(games,p)
                w=witness(games,cs,p,tech1,q,k)
                assert w["firm_margin"]==ff and w["joint_margin"]==jj and min(w["worker_margin"],ff)>=0
                assert w["false_victims"]<=Q(group["false_cap"]) and (screen=="productive" or w["all_cooperate"])
                rec.update(choice="MAXIMUM" if yes else "SUPREMUM_ONLY_NEAR_WITNESS",schedule=schedule,team_rate=t,pool=p,cell=i,q0=q,x=4*q-3,fee=n.fee(tech1,q),signing=k,**w)
            elif sup==0 and att:rec["choice"]="OUTSIDE_TIED_PROGRAM"
            selected.append(rec)
    for name,rows in [("response-cells.csv",responses),("investment-regions.csv",regions),("policy-summary.csv",policies),("selection.csv",selected),("maximizing-cells.csv",ties)]:
        write(name,rows,list(rows[0]))
        print(name,len(rows))
if __name__=="__main__":run()
