# Independent scalar event replay, no production code or recorded state-driven decisions.
require 'csv'
require 'matrix'
out=ARGV[0] || 'results-m10'
def rows(out,name)
  CSV.read(File.join(out,name+'.csv'),headers:true).map(&:to_h)
end
def num(h); h.transform_values { |v| v && Float(v) rescue v }; end
def ratio(a,b); b>0 ? a/b : 0.0; end
def logistic(x); 1.0/(1.0+Math.exp(-x)); end
def sum(a); a.inject(0.0,:+); end
def near(a,b,tol=2e-8); a.finite? && b.finite? && (a-b).abs<=tol*[1.0,a.abs,b.abs].max; end
$checks=0
def check(a,b,label,tol=2e-8)
  a=a.to_f;b=b.to_f
  raise "#{label}: #{a} != #{b}" unless near(a,b,tol)
  $checks+=1
end
# Class and experience construction deliberately independent of M9 latent arrays.
def prepare(w,p)
  fac=p['fac'];shares={'W'=>(1-fac)*p['c0'],'X'=>(1-fac)*(1-p['c0']),'G'=>fac*p['c1'],'B'=>fac*(1-p['c1'])}
  pool=[];net=delivery=0.0
  shares.each do |g,share|
    honest=['W','G'].include?(g);q=p[honest ? 'qC1' : 'qC0'];l=p[honest ? 'lC1' : 'lC0']
    amount=share*w['F']/w['salary'];hidden=honest ? 0.0 : amount*p['hidden']
    net+=amount+hidden-p['recover']*(amount*(1-l)+hidden)
    delivery+=share*w['D']/w['salary']*l*(p['cost_base']+q*p['cost_gain'])
    [0,1].each do |exp|
      base=exp==1 ? p['skill_m_hi'] : p['skill_m_lo'];skill=base+(1-base)*q
      [0,1].each do |sk|
        m=share*l*w['complete']*(exp==1 ? p['exp_m'] : 1-p['exp_m'])*(sk==1 ? skill : 1-skill)
        support=exp==0 ? (g=='G' ? 1.0 : (g=='B' ? p['kB']+(1-p['kB'])*0.5 : 0.0)) : 0.0
        pool<<[g,exp,sk,m,support]
      end
    end
  end
  [0,1].each do |exp|
    skill=exp==1 ? p['skill_o_hi'] : p['skill_o_lo']
    [0,1].each do |sk|
      m=w['complete']*p['out_ratio']*(exp==1 ? p['exp_o'] : 1-p['exp_o'])*(sk==1 ? skill : 1-skill)
      pool<<['O',exp,sk,m,0.0]
    end
  end
  [pool,net,delivery]
end
# Allocate capped opportunities by generic active-set water filling across individual latent cells.
def allocate(eligible,weights,capacity)
  target=[capacity,sum(eligible)].min
  done=Array.new(eligible.length,0.0)
  active=eligible.each_index.select{|i| eligible[i]>0}
  until active.empty? || target<=0
    denom=sum(active.map{|i|eligible[i]*weights[i]})
    break unless denom>0
    proposed=active.map{|i|target*eligible[i]*weights[i]/denom}
    fixed=active.each_with_index.select{|i,j|proposed[j]>=eligible[i]}
    if fixed.empty?
      active.each_with_index{|i,j|done[i]=proposed[j]}
      break
    end
    fixed.each{|i,j|done[i]=eligible[i];target-=eligible[i]}
    f=fixed.map(&:first);active-=f
  end
  done
end
STATE=%w[a o trust audit test vacancy]
def init(w,p,c,high)
  [high ? c['a_high'] : c['a_low'],c['o_init'],c['trust_init'],p['audit_floor'],p['test_floor'],w['vac']*p['vac_scale']]
end
def advance(state,w,p,c,pol,prepared,t,truth)
  a,o,trust,audit,test,vac=state
  if p['pulse']==1 && t>=c['pulse_first'] && t<=c['pulse_last']
    p=p.merge(pol)
  end
  potential,net,delivery=prepared
  records=[];novpot=0.0
  potential.each do |g,exp,sk,m,support|
    novice=g=='O' && exp==0
    novpot+=m if novice
    m*=o if novice
    fake=truth ? 0.0 : a*support
    records<<[g,exp,sk,false,m*(1-fake),novice]
    records<<[g,exp,sk,true,m*fake,novice] if support>0
  end
  pop=records.map{|r|r[4]}
  is_high=records.map{|r|r[1]==1||r[3]}
  verified=pop.map{|m|vac>0 ? m*audit : 0.0}
  screened=pop.map{|m|vac>0 ? m : 0.0}
  flags=records.each_index.map{|i| verified[i]*(records[i][3] ? p['verify_sens'] : p['verify_fp'])}
  elig=screened.each_index.map{|i|screened[i]-flags[i]}
  iv=allocate(elig,is_high.map{|h|h ? 1+p['cred_weight']*trust : 1.0},vac*p['interview_slots'])
  pass=records.each_index.map{|i| iv[i]*(records[i][2]==1 ? 0.75+0.15*test : 0.5-0.35*test)}
  mult=[1.0,ratio(vac,sum(pass))].min
  hire=pass.map{|m|m*mult}
  fail=records.each_index.map{|i|hire[i]*(1-(records[i][2]==1 ? p['ret_hi'] : p['ret_lo']))}
  sep=records.each_index.map{|i|records[i][3] ? (hire[i]-fail[i])*p['post_detect']*0.5 : 0.0}
  ret=hire.each_index.map{|i|hire[i]-fail[i]-sep[i]}
  work=hire.each_index.map{|i|ret[i]*p['tenure_ret']+(fail[i]+sep[i])*p['tenure_sep']}
  product=records.each_index.map{|i|work[i]*(records[i][2]==1 ? p['prod_hi'] : p['prod_lo'])}
  inds=records.each_index.to_a
  sel=lambda{|arr,&f|sum(inds.select{|i|f.call(records[i])}.map{|i|arr[i]})}
  outs=lambda{|arr|sel.call(arr){|r|r[0]=='O'}}
  novices=lambda{|arr|sel.call(arr){|r|r[5]}}
  falsemass=lambda{|arr|sel.call(arr){|r|r[3]}}
  high=lambda{|arr|sum(inds.select{|i|is_high[i]}.map{|i|arr[i]})}
  pool=sum(pop);op=outs.call(pop);np=novices.call(pop);mp=pool-op
  dh=high.call(pop);fa=falsemass.call(pop);h=sum(hire);rt=sum(ret);bad=sum(fail)+sum(sep);mh=h-outs.call(hire);mr=rt-outs.call(ret)
  nr=novices.call(ret);rate=ratio(nr,np);access=ratio(nr,novpot)
  hv=high.call(verified);hf=high.call(flags);fr=ratio(hf,hv)
  review=sum(screened)*p['screen_c'];auditcost=sum(verified)*p['verify_c'];testcost=sum(iv)*p['test_c']*(1+c['test_multiplier']*test)
  hc=h*p['hire_c'];sc=bad*p['separate_c'];cost=review+auditcost+testcost+hc+sc
  wage=sum(work);prod=sum(product);ow=outs.call(work)
  post=(mr+(mh-mr)*p['post_fail'])*(w['due']||0).to_f/w['salary']*w['q']
  roy=(net+post)*w['royalty'];contrib=net+post-roy-delivery;cash=wage-ow-net-post
  target_a=logistic(c['bias']+p['peer']*(ratio(dh,pool)-0.5)+p['pressure']*(c['opp_ref']-rate)-c['deterrence']*fr)
  target_o=logistic(c['entry_bias']+c['entry_beta']*(rate-c['opp_ref']))
  nt=hv>0 ? trust+c['trust_rate']*(1-fr-trust) : trust
  response=[1.0,p['response']*(1-nt+ratio(bad,h))].min
  av=p['audit_floor']+(p['audit_cap']-p['audit_floor'])*response
  ts=p['test_floor']+(p['test_cap']-p['test_floor'])*response
  ns=vac>0 ? [a+p['a_rate']*(target_a-a),o+p['entry_rate']*(target_o-o),nt,audit+p['policy_rate']*(av-audit),test+p['policy_rate']*(ts-test),w['vac']*p['vac_scale']+p['reopen']*bad] : state.dup
  v={'applicants'=>pool,'novice_pool'=>np,'outside_pool'=>op,'mentored_pool'=>mp,'declared_high'=>dh,'false_applicants'=>fa,'inflation'=>ratio(fa,pool),'screened'=>sum(screened),'verified'=>sum(verified),'flags'=>sum(flags),'high_verified'=>hv,'high_flags'=>hf,'interviewed'=>sum(iv),'passed'=>sum(pass),'hires'=>h,'retained'=>rt,'fail'=>sum(fail),'discovery_sep'=>sum(sep),'false_hires'=>falsemass.call(hire),'outside_hires'=>outs.call(hire),'outside_retained'=>outs.call(ret),'novice_hires'=>novices.call(hire),'novice_retained'=>nr,'novice_rate'=>rate,'novice_access'=>access,'mentored_hires'=>mh,'mentored_retained'=>mr,'wages'=>wage,'product'=>prod,'review_cost'=>review,'audit_cost'=>auditcost,'test_cost'=>testcost,'hire_cost'=>hc,'separation_cost'=>sc,'nonwage_cost'=>cost,'employer_surplus'=>prod-wage-cost,'fixed_net'=>net,'post'=>post,'delivery'=>delivery,'royalty'=>roy,'mentor_contribution'=>contrib,'mentee_cash'=>cash,'outside_wages'=>ow,'resource_balance'=>prod-cost-delivery}
  [ns,v]
end
worlds=rows(out,'worlds').map{|r|num(r)}
contexts=rows(out,'parameters').map{|r|num(r)}
scenarios=rows(out,'scenarios').map{|r|num(r)}
pol=rows(out,'m10-policies').find{|r|r['policy']=='skills'}
pol=num(pol.select{|k,v|!['policy','meaning'].include?(k)})
c=rows(out,'m10-constants').map{|r|[r['parameter'],r['value'].to_f]}.to_h
diags=rows(out,'local_diagnostics').map{|r|num(r)}.map{|r|[[r['scenario'].to_i,r['side']],r]}.to_h
tr=rows(out,'trace').group_by{|r|[r['scenario'].to_i,r['side']]}
tr.each do |(id,side),rr|
  d=scenarios[id-1];w=worlds[d['world'].to_i-1];p=contexts[d['context_id'].to_i-1];truth=side.start_with?('truth');high=side.end_with?('high')
  prepared=prepare(w,p);state=init(w,p,c,high)
  rr.sort_by{|r|r['wave'].to_i}.each do |row|
    t=row['wave'].to_i;label="#{id}/#{side}/#{t}"
    STATE.each_with_index{|k,i|check(state[i],row[k],label+" "+k)}
    nx,v=advance(state,w,p,c,pol,prepared,t,truth)
    STATE.each_with_index{|k,i|check(nx[i],row['next_'+k],label+" next_"+k)}
    v.each{|k,val|check(val,row[k],label+" "+k)}
    state=nx
  end
  if w['vac']>0
    r=diags.fetch([id,side]);t=p['horizon']+1
    nx=advance(state,w,p,c,pol,prepared,t,truth).first
    dr=state.each_index.map{|i|(nx[i]-state[i]).abs/(i==5 ? [1.0,w['vac']*p['vac_scale']].max : 1.0)}.max
    check(dr,r['residual'],"#{id}/#{side} terminal map residual")
    # Independent finite difference columns and Ruby Matrix eigenvalues.
    cols=state.each_index.map do |i|
      h=1e-5*[1.0,state[i].abs].max;lo=state.dup;hi=state.dup
      lo[i]=[0.0,state[i]-h].max;hi[i]=i<5 ? [1.0,state[i]+h].min : state[i]+h
      f=advance(hi,w,p,c,pol,prepared,t,truth).first;g=advance(lo,w,p,c,pol,prepared,t,truth).first
      f.each_index.map{|j|(f[j]-g[j])/(hi[i]-lo[i])}
    end
    eig=Matrix.columns(cols).eigensystem.eigenvalues.map(&:abs).max
    check(eig,r['spectral_radius'],"#{id}/#{side} spectral radius",1e-5)
  end
end
puts "PASS: #{$checks} independent M10 scalar state, event, and local-diagnostic checks across #{tr.size} trajectory sides"
