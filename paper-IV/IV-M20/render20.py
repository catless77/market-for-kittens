"""Generate manuscript tables and additional scalar register from sealed CSVs."""
from pathlib import Path
from fractions import Fraction as Q
import csv,sys,os,statistics
H=Path(__file__).resolve().parent
M19=Path(os.environ.get('M19_REF',str(H.parent/'IV-M19'))).resolve()
M191=H/'inputs/m19.1'
def read(p):
    with open(p,newline='') as f:return list(csv.DictReader(f))
def gen(results,out):
    out.mkdir(exist_ok=True,parents=True)
    (out/'metrics.tex').write_bytes((M191/'generated/metrics.tex').read_bytes())
    records=[]
    def metric(name,value,source,selector,formatted=None):
        value=Q(value)
        if formatted is None: formatted=str(value) if value.denominator==1 else f'{float(value):.8f}'
        records.append(dict(metric=name,source=source,selector=selector,exact=str(value),display=formatted))
        return formatted
    a=read(M19/'m19-results/adoption-diagnostics.csv')
    dr=[r for r in read(results/'delivery-survival.csv') if r['radius']=='0' and r['objective']=='joint' and Q(r['floor'])>0]
    assert len(dr)==60 and all(r['status']=='PASS' for r in dr)
    bound=sum(Q(r['firm'])==Q(r['floor']) for r in dr)
    metric('nominalFirmBinding',bound,'delivery-survival.csv','radius=0; objective=joint; floor>0; firm=floor')

    gaps=[Q(r['firm_net'])-Q(r['legacy_upper']) for r in a]
    for name,val in [('minGap',min(gaps)),('medianGap',statistics.median(gaps)),('maxGap',max(gaps))]:
        metric(name,val,'M19/adoption-diagnostics.csv',name+' firm_net - legacy_upper',f'{float(val):.8f}')
    bounds=[r for r in read(results/'cost-bounds.csv') if r['alpha']=='99/100' and r['epsilon']=='1/1000000']
    metric('maxEnvelopeGap',max(Q(r['legacy_envelope_gap']) for r in bounds),'cost-bounds.csv','baseline max upper minus lower',f'{float(max(Q(r["legacy_envelope_gap"]) for r in bounds)):.10f}')
    for w in ('reservation','incumbent'):
        rr=[r for r in bounds if r['worker_floor']==w]
        for field in ('certified_lower_cost','certified_upper_cost'):
            for fn in (min,max):
                z=fn(Q(r[field]) for r in rr)
                metric(w+field.replace('_','')+fn.__name__,z,'cost-bounds.csv',f'baseline {w} {fn.__name__} {field}',f'{float(z):.7f}')
        z=max(Q(r['certified_upper_cost'])-Q(r['certified_lower_cost']) for r in rr)
        metric(w+'maxWidth',z,'cost-bounds.csv',f'baseline {w} max interval width',f'{float(z):.6f}')
    s=read(results/'gate-margin-summary.csv');d=read(results/'delivery-summary.csv');m=read(results/'same-witness-margin.csv')
    sg={ (r['alpha'],r['epsilon']):r for r in s}
    dif=[int(r['lower_comparator_witnessed'])-int(r['CERTIFIED_ADOPT']) for r in s]
    assert all(x>=0 for x in dif) and sum(x!=0 for x in dif)==2 and max(dif)==1
    metric('referenceDiffPairs',sum(x!=0 for x in dif),'gate-margin-summary.csv','count pairs lower_comparator_witnessed != CERTIFIED_ADOPT')
    metric('referenceDiffMax',max(dif),'gate-margin-summary.csv','max lower_comparator_witnessed minus CERTIFIED_ADOPT')

    def fmtq(a):return f'{float(Q(a)):.6f}'.rstrip('0').rstrip('.') or '0'
    def row(vals):return ' & '.join(map(str,vals))+r'\\'+'\n'
    def table(header,spec,caption,label,rows):
        def trim(t):return t
        return '\\begin{table}[htbp]\\centering\\small\n'+r'\caption{'+caption+'}\n'+r'\label{'+label+'}\n'+r'\begin{tabular}{'+spec+'}\\toprule\n'+row(header)+r'\midrule'+'\n'+''.join(row(r) for r in rows)+r'\bottomrule'+'\n'+r'\end{tabular}'+'\n'+r'\end{table}'+'\n'
    gate_rows=[]
    for i,r in enumerate(z for z in s if z['epsilon']=='1/1000000'):
        n=[]
        for f in ('CERTIFIED_ADOPT','WELFARE_EXCLUDED','EMPLOYER_EXCLUDED','OPEN','employer_excluded_with_eligible_offer'):
            n.append(metric('gate'+str(i)+f,r[f],'gate-margin-summary.csv',f'alpha={r["alpha"]}; epsilon={r["epsilon"]}; {f}'))
        gate_rows.append([f'{100*float(Q(r["alpha"])):g}'+r'\%',*n])
    t1=table(['Gate','Strong','Welfare','Legacy','Open','Eligible legacy'],'lrrrrr','Sensitivity to the welfare requirement at the original firm margin. Each row has 1,260 constructed decisions. The last column is a subset of the legacy exclusions.','tab:gate20',gate_rows)
    eps_rows=[]
    for i,r in enumerate(m):
        e=r['epsilon'];g=sg['99/100',e]
        n=[metric('eps'+str(i)+'fixed',r['witnesses_surviving'],'same-witness-margin.csv',f'epsilon={e}')]
        for f in ('CERTIFIED_ADOPT','OPEN','strong_certificate_excluded','lower_comparator_witnessed'):
            n.append(metric('eps'+str(i)+f,g[f],'gate-margin-summary.csv',f'alpha=.99; epsilon={e}; {f}'))
        eps_rows.append([fmtq(e),*n])
    t2=table([r'$\varepsilon$','Same 594','Repriced strong','Open','Strong excluded','Lower ref.'],'lrrrrr','Profitability separation at the 99 percent gate. Strong exclusion concerns the stated margin, not necessarily every positive gain. Lower reference compares only to the feasible legacy witness.','tab:eps20',eps_rows)
    dd=[]
    for i,r in enumerate(d):
        vals=[]
        for f in ('basic_pass','floor_pass','positive_floor_pass','joint_with_firm_floor_pass'):
            vals.append(metric('delivery'+str(i)+f,r[f],'delivery-summary.csv',f'radius={r["radius"]}; {f}'))
        dd.append([fmtq(r['radius']),*vals])
    t3=table([r'$\delta$','Basic (165)','All floors (165)','Positive (120)','Firm (60)'],'lrrrr','Fixed-contract stress at delivery radii approaching zero. The last column uses joint-objective contracts with a positive firm floor.','tab:delivery20',dd)
    # all named values plus the direct rendered table rows are in the register
    (out/'gate-table.tex').write_text(t1);(out/'margin-table.tex').write_text(t2);(out/'delivery-table.tex').write_text(t3)
    with (out/'claim-addendum20.csv').open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(records[0]),lineterminator='\n');w.writeheader();w.writerows(records)
    (out/'metrics20.tex').write_text('% Exact source selectors: claim-addendum20.csv\n'+''.join(r'\expandafter\def\csname m:'+z['metric']+r'\endcsname{'+z['display']+'}\n' for z in records))
    print('PASS generated',len(records),'additional metric records and three tables')
if __name__=='__main__':gen(Path(sys.argv[1]),Path(sys.argv[2]))
