"""Explicit claim register revision from frozen M18. Superseded scalars
are removed rather than silently reinterpreted."""
from pathlib import Path
import json
H=Path(__file__).resolve().parent
def spec():
    s=json.loads((H/'inputs/m18-reference/claims.json').read_text())
    remove={'m13conf','m13leaves','m14survive','m14total','m14conf'}
    s['metrics']=[m for m in s['metrics'] if m['id'] not in remove]
    for m in s['metrics']:
        if 'source' in m:m['source']='inputs/m18-reference/inputs/frozen/'+m['source']
    s['claims']+=[
        {'id':'C19','title':'Physical feasibility versus privately dominated eligibility','scope':'M19 1260 original M17 decisions; new exact all-tier welfare-only exclusions at first physical price; monotonic higher expenses; six actual eligible adjusted reservation witnesses plus frozen tie-inclusive exclusion.'},
        {'id':'C20','title':'Necessary worker funding and individual guarantees','scope':'M19 594 frozen M17 strong witnesses and analytic same-terms legacy bound; 294 selected incumbent offers checked for absolute conditional utility minima. Not proven worker liquidity, real consent, realized-path protection, or all possible witnesses having binding floors.'}]
    scopes={'C01':'M01 fixed-rule constructed signs, horizon dependence; M19 terminal-base accounting perturbation using exported decimals, no path reoptimization.',
            'C02':'M02 27 deterministic settings, full factorial of four fixed policies, full starting cohort; entry difference partly imposed by hire kernel; M19 exact exported decimal reconstruction.',
            'C03':'M03 authorization comparator exogenously available without cost; 18 fixed world-horizon-institution contrasts; M19 compatible dual-work utility and joint comparisons.',
            'C13':'M13 continuous team-rate benchmarks; M19 fresh exact-delivery simultaneous necessary tests using both certified lower references and complete closed covers.',
            'C14':'M14 basic screen distinct from original absolute secondary objective floor. M19 independently recomputed all four radii; 60 cases use complete schedule/rate-piece closed covers; M14 archived simultaneous evidence only main radius.',
            'C17':'M17 original strong adoption and tie-inclusive exclusion; M19 distinguishes eligibility from selection in C19 and worker financing in C20. 1260 constructed decisions, not observations.'}
    for c in s['claims']:
        if c['id'] in scopes:c['scope']=scopes[c['id']]
    def add(id,claim,source,op='count',where=(),field=None,fmt='d',scale='1'):
        m=dict(id=id,claim=claim,source='m19-results/'+source+'.csv',op=op,where=list(where),format=fmt,scale=scale)
        if field:m['field']=field
        s['metrics'].append(m)
    def eq(k,v):return [k,'eq',str(v)]
    def val(id,cl,src,where,field,fmt='.5f',scale='1'):add(id,cl,src,'value',where,field,fmt,scale)
    def count(id,cl,src,where=()):add(id,cl,src,where=where)
    for name,p in [('fabrication','inaccurate_once'),('hidden','hidden_once')]:
        for f in ('E','J','high_skill','U','joint'):
            val('n19'+name+f,'C02','career-factorial',[eq('world','constructed_C'),eq('H','9'),eq('institution','private_free'),eq('policy',p)],f,'.2f' if f in ('E','J','high_skill') else '.5f','100' if f in ('E','J','high_skill') else '1')
    count('n19careerContexts','C02','career-contrasts')
    count('n19entryPositive','C02','career-contrasts',[['fabrication_entry','gt','0']])
    count('n19utilityPositive','C02','career-contrasts',[['fabrication_U','gt','0']])
    count('n19utilityNegative','C02','career-contrasts',[['fabrication_U','lt','0']])
    val('n19interaction','C02','career-contrasts',[eq('world','constructed_C'),eq('H','9'),eq('institution','private_free')],'interaction_U')
    for w in ('A','B','C'):
        for f in ('truthful_low_hire','inaccurate_low_hire','verified_discrepancy_mass'):
            val('n19hire'+w+f,'C02','initial-hire-inputs',[eq('world','constructed_'+w)],f,'.2f')
    for h in (3,6,9):
        val('n19zero'+str(h),'C01','terminal-sensitivity',[eq('horizon',h)],'zero_base_delta_U')
    val('n19lambda','C01','terminal-sensitivity',[eq('horizon',9)],'zero_crossing_terminal_base')
    count('n19dualTotal','C03','multiple-work')
    count('n19dualU','C03','multiple-work',[['delta_U','gt','0']])
    count('n19dualJ','C03','multiple-work',[['delta_joint4','gt','0']])
    for name,d in [('zero','0'),('fine','1/1000'),('medium','1/400'),('coarse','1/200')]:
        cl='C13' if d=='0' else 'C14'
        count('n19sim'+name,cl,'simultaneous99',[eq('radius',d),eq('verdict','EXCLUDED'),eq('open_leaves',0)])
        count('n19sim'+name+'Total',cl,'simultaneous99',[eq('radius',d)])
        count('n19sim'+name+'Leaves',cl,'simultaneous99-cover',[eq('radius',d)])
        if d=='0':continue
        ww=[eq('radius',d)]
        count('n19'+name+'total','C14','survival-by-contract',ww)
        count('n19'+name+'basic','C14','survival-by-contract',ww+[eq('basic_pass',1)])
        count('n19'+name+'both','C14','survival-by-contract',ww+[eq('floor_pass',1)])
        count('n19'+name+'pos','C14','survival-by-contract',ww+[eq('positive_floor',1)])
        count('n19'+name+'posboth','C14','survival-by-contract',ww+[eq('positive_floor',1),eq('floor_pass',1)])
        for short,cat in [('bench','BENCHMARK'),('firm','FIRM_WITH_JOINT_FLOOR'),('joint','JOINT_WITH_FIRM_FLOOR')]:
            w=ww+[eq('category',cat)]
            count('n19'+name+short+'total','C14','survival-by-contract',w)
            count('n19'+name+short+'fail','C14','survival-by-contract',w+[eq('basic_pass',0)])
            count('n19'+name+short+'miss','C14','survival-by-contract',w+[eq('basic_pass',1),eq('floor_pass',0)])
            count('n19'+name+short+'both','C14','survival-by-contract',w+[eq('floor_pass',1)])
    count('n19simTotal','C14','simultaneous99')
    count('n19simLeaves','C14','simultaneous99-cover')
    for nm,vs in [('0','0'),('05','1/2000'),('10','1/1000'),('15','3/2000'),('20','1/500'),('30','3/1000'),('50','1/200')]:
        for short,kind in [('physical','WELFARE_INFEASIBLE'),('inferior','ELIGIBLE_INFERIOR')]:
            count('n19v'+nm+short,'C19','exclusion-mechanisms',[eq('verification_cost',vs),eq('mechanism',kind)])
    for short,kind in [('adopt','ADOPT'),('physical','WELFARE_INFEASIBLE'),('inferior','ELIGIBLE_INFERIOR')]:
        count('n19'+short,'C19','exclusion-mechanisms',[eq('mechanism',kind)])
    count('n19physCases','C19','physical',[eq('verdict','EXCLUDED'),eq('open_leaves',0)])
    count('n19physLeaves','C19','physical-cover')
    ww=[eq('group','H3_all_cost_uncertain'),eq('technology','steep'),eq('price','1/2000'),eq('switch_cost','0'),eq('verification_cost','1/2000'),eq('worker_floor','incumbent')]
    for f in ('firm_net','legacy_lower','joint_net','gate'):
        val('n19example'+f,'C19','eligible-inferior',ww,f,'.6f')
    count('n19funded','C20','adoption-diagnostics',[['transfer','lt','0']])
    count('n19binding','C20','adoption-diagnostics',[eq('both_bind',1)])
    count('n19prefirmneg','C20','adoption-diagnostics',[eq('pre_firm_negative',1)])
    count('n19gatebind','C20','adoption-diagnostics',[eq('gate_bind',1)])
    add('n19paymentMin','C20','adoption-diagnostics','max',field='transfer',fmt='.6f',scale='-1')
    add('n19paymentMax','C20','adoption-diagnostics','min',field='transfer',fmt='.6f',scale='-1')
    add('n19minSlack','C20','adoption-diagnostics','min',field='firm_slack',fmt='.9f')
    count('n19incumbents','C20','incumbent-utility')
    count('n19incStrict','C20','incumbent-utility',[eq('strict_a',1),eq('strict_b',1)])
    return s
if __name__=='__main__':(H/'claims.json').write_text(json.dumps(spec(),indent=2)+'\n')
