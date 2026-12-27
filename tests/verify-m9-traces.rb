# Independent scalar event replay, reconstructed directly from M5 raw exposures and M9 registers.
require 'csv'
require 'digest'
OUT=ARGV.fetch(0,'results-m9'); M5=ARGV.fetch(1,'results-m5')
TYPES=%w[W G X B]
$count=0
def check(ok,msg); raise "M9 TRACE FAIL: #{msg}" unless ok; $count+=1 end
def csv(n,dir=OUT); CSV.read(File.join(dir,n),headers:true) end
def num(r,k); v=r.fetch(k); v.nil?||v=='' ? nil : Float(v) end
def close(a,b); return a.nil?&&b.nil? if a.nil?||b.nil?; (a-b).abs<=1e-8*[1,a.abs,b.abs].max end
def same(a,b,msg); check(close(a,b),"#{msg}: #{a} != #{b}") end
def fields(r,x,msg); x.each{|k,v|same(num(r,k),v,"#{msg} #{k}")} end
def key(r,ks);ks.map{|k|r[k]} end
csv('m5_input_receipt.csv').each{|r|f=File.join(M5,r['file']);check(File.size(f)==Integer(r['bytes'])&&Digest::MD5.file(f).hexdigest==r['md5'],'M5 input identity')}
const=csv('m9-constants.csv').to_h{|r|[r['parameter'],num(r,'value')]}
lev=csv('m9-levels.csv').group_by{|r|[r['factor'],r['level']]}
factors=csv('m9-defaults.csv').map{|r|r['factor']}
ctx=csv('contexts.csv').to_h{|r|[r['context_id'],r]}
params=csv('context_parameters.csv').to_h{|r|[r['context_id'],r]}
features={}
%w[main stress].each do |scope|
  stem=scope=='main' ? 'factorial' : 'stress'
  grid=csv("#{stem}_grid.csv",M5).to_h{|r|[r['cell'],r]}
  csv("#{stem}_raw.csv",M5).each do |r|
    n=num(r,'enrolled');g=grid.fetch(r['cell']);pl=num(r,'placed');a=num(r,'assessed_post')/n
    vals={'salary'=>num(r,'anchor')*num(g,'salary_scale'),'complete'=>num(r,'completed')/n,'vac'=>24*num(r,'monthly_offer_cap')/n,
      'F'=>(num(r,'upfront')+num(r,'recurring'))/n,'D'=>num(r,'delivery')/n,'royalty'=>num(g,'royalty'),'due'=>pl>0 ? num(r,'assessed_post')/pl : nil,'q'=>a>0 ? (num(r,'collected_post')/n)/a : 0}
    features[[scope,*key(r,%w[cell market seed])]]=vals
  end
end
worlds=csv('worlds.csv').to_h{|r|[r['world'],r]}
man=csv('trace_manifest.csv').to_h{|r|[r['scenario'],r]}
state=csv('trace_states.csv').group_by{|r|[r['scenario'],r['side']]}
wave=csv('trace_waves.csv').group_by{|r|[r['scenario'],r['side']]}
classrows=csv('trace_classes.csv').group_by{|r|[r['scenario'],r['side']]}
expected=man.keys.product(%w[actual truth]).sort
check(state.keys.sort==expected&&wave.keys.sort==expected&&classrows.keys.sort==expected,'both sides of every trace pair')
states=(['O']+TYPES).product([0,1],[0,1],[0,1]).select{|gr,f,ex,sk|f==0||%w[G B].include?(gr)}
check(states.size==28,'latent state coverage')
# Independent active-set capped allocation, using only eligible mass and observed categories.
def allocate(eligible,claims,budget,cred,trust)
  n=eligible.size;result=Array.new(n,0.0);remain=[budget,eligible.sum].min
  active=(0...n).select{|i|eligible[i]>0}
  while remain>1e-14&&!active.empty?
    weights=active.to_h{|i|[i,eligible[i]*(claims[i]==1 ? 1+cred*trust : 1.0)]}
    total=weights.values.sum
    break if total<=0
    sat=active.select{|i|remain*weights[i]/total>=eligible[i]}
    if sat.empty?
      active.each{|i|result[i]=remain*weights[i]/total};break
    else
      sat.each{|i|result[i]=eligible[i];remain-=eligible[i]};active-=sat
    end
  end
  result
end
def sum_where(xs,indices);indices.sum{|i|xs[i]} end
expected.each do |id,side|
  row=man.fetch(id);z0=worlds.fetch(row['world']);z=features.fetch(key(z0,%w[scope cell market seed]));fields(z0,z,"raw M5 exposure")
  context=ctx.fetch(row['context_id']);p=factors.flat_map{|f|lev.fetch([f,context[f]])}.to_h{|x|[x['parameter'],num(x,'value')]}
  fields(params.fetch(row['context_id']),p,"registered parameters")
  truth=side=='truth';n=states.size;salary=z['salary']
  shares={'W'=>(1-p['fac'])*p['c0'],'G'=>p['fac']*p['c1'],'X'=>(1-p['fac'])*(1-p['c0']),'B'=>p['fac']*(1-p['c1'])}
  quality=TYPES.to_h{|g|[g,p[%w[W G].include?(g) ? 'qC1' : 'qC0']]}
  fulfill=TYPES.to_h{|g|[g,p[%w[W G].include?(g) ? 'lC1' : 'lC0']]}
  complete=TYPES.to_h{|g|[g,shares[g]*fulfill[g]*z['complete']]}
  known={'W'=>0,'G'=>shares['G'],'X'=>0,'B'=>shares['B']*p['kB']}
  adoption={'O'=>0,'W'=>0,'X'=>0,'G'=>p['adopt'],'B'=>p['adopt']*(p['kB']+(1-p['kB'])*const['late_adoption'])}
  pool=states.map do |g,f,ex,sk|
    outside=g=='O'
    x=outside ? z['complete']*p['out_ratio'] : complete.fetch(g)
    exp=p[outside ? 'exp_o' : 'exp_m']
    skill=p["skill_#{outside ? 'o' : 'm'}_#{ex==1 ? 'hi' : 'lo'}"]
    skill+= (1-skill)*quality.fetch(g) unless outside
    x*(ex==1 ? exp : 1-exp)*(sk==1 ? skill : 1-skill)*(f==1 ? adoption.fetch(g) : 1-adoption.fetch(g))
  end
  ff=states.map{|g,f,ex,sk|truth ? 0 : f};claims=states.each_with_index.map{|s,i|[s[2],ff[i]].max}
  ext=(0...n).select{|i|states[i][0]=='O'};ment=(0...n).to_a-ext
  always=ment.select{|i|states[i][1]==0};fstar=(0...n).select{|i|states[i][1]==1}
  fidx=(0...n).select{|i|ff[i]==1};tidx=(0...n).to_a-fidx
  low=(0...n).select{|i|states[i][3]==0};highclaim=(0...n).select{|i|claims[i]==1}
  groups=TYPES.to_h{|g|[g,(0...n).select{|i|states[i][0]==g}]}
  fixed=TYPES.to_h{|g|[g,shares[g]*z['F']]}
  hidden=TYPES.to_h{|g|[g,%w[X B].include?(g) ? fixed[g]*p['hidden'] : 0]}
  refund=TYPES.to_h{|g|[g,p['recover']*(fixed[g]*(1-fulfill[g])+hidden[g])]}
  net=TYPES.to_h{|g|[g,fixed[g]+hidden[g]-refund[g]]}
  delivery=TYPES.to_h{|g|[g,shares[g]*z['D']*fulfill[g]*(p['cost_base']+quality[g]*p['cost_gain'])]}
  trust=const['trust_initial'];vac0=z['vac']*p['vac_scale'];vac=vac0;waves=p['waves'].to_i
  rstates=state.fetch([id,side]).to_h{|r|[[Integer(r['wave']),Integer(r['state'])],r]}
  rwaves=wave.fetch([id,side]).to_h{|r|[Integer(r['wave']),r]}
  check(rstates.size==waves*n&&state.fetch([id,side]).size==waves*n&&rwaves.size==waves&&wave.fetch([id,side]).size==waves,'wave/state unique coverage')
  classes=TYPES.to_h{|g|[g,Hash.new(0.0)]}
  (1..waves).each do |t|
    # Scalar employer algorithm: all potential applicants in a zero-vacancy world remain unreviewed.
    screened=pool.map{|v|vac>0 ? v : 0.0}
    verified=screened.map{|v|v*p['verify']}
    flags=verified.each_with_index.map{|v,i|v*(ff[i]==1 ? p['verify_sens'] : p['verify_fp'])}
    eligible=screened.zip(flags).map{|x,y|x-y}
    interviews=allocate(eligible,claims,vac*p['interview_slots'],p['cred_weight'],trust)
    passed=interviews.each_with_index.map{|v,i|v*(states[i][3]==1 ? p['pass_hi'] : p['pass_lo'])}
    ratio=passed.sum>0 ? [1.0,vac/passed.sum].min : 0.0
    hires=passed.map{|v|v*ratio}
    fail=hires.each_with_index.map{|v,i|v*(1-p[states[i][3]==1 ? 'ret_hi' : 'ret_lo'])}
    detected=hires.each_with_index.map{|v,i|v*ff[i]*p['post_detect']}
    sep=hires.each_with_index.map{|h,i|(h-fail[i])*ff[i]*p['post_detect']*const['post_sep_given_detect']}
    ret=hires.each_index.map{|i|hires[i]-fail[i]-sep[i]}
    months=hires.each_index.map{|i|ret[i]*p['tenure_ret']+(fail[i]+sep[i])*p['tenure_sep']}
    wage=months.map{|v|v*salary};product=wage.each_with_index.map{|v,i|v*p[states[i][3]==1 ? 'prod_hi' : 'prod_lo']}
    costs={'screen_cost'=>screened.sum*salary*p['screen_c'],'verification_cost'=>verified.sum*salary*p['verify_c'],'assessment_cost'=>interviews.sum*salary*p['test_c'],'onboarding_cost'=>hires.sum*salary*p['hire_c'],'separation_cost'=>(fail.sum+sep.sum)*salary*p['separate_c']}
    nonwage=costs.values.sum;employer=product.sum-wage.sum-nonwage
    vhi=sum_where(verified,highclaim);fhi=sum_where(flags,highclaim)
    nexttrust=vhi>0 ? trust+p['learn']*((1-fhi/vhi)-trust) : trust
    nextvac=vac0+p['reopen']*(fail.sum+sep.sum)
    fees=Hash.new(0.0)
    TYPES.each do |g|
      indices=groups.fetch(g);h=sum_where(hires,indices);r=sum_where(ret,indices);ww=sum_where(wage,indices);fh=sum_where(hires,indices&fidx)
      check(!z['due'].nil?||h.abs<=1e-9,'zero placement cannot create contingent fee')
      due=z['due']||0.0;assessed=due*h;collected=due*z['q']*(r+(h-r)*p['post_fail'])
      royalty=z['royalty']*(net[g]+collected);contrib=net[g]+collected-royalty-delivery[g];cash=ww-net[g]-collected
      values={'enrolled'=>shares[g],'complete'=>complete[g],'known_support'=>known[g],'would_false'=>sum_where(pool,indices&fstar),'hires'=>h,'retained'=>r,'false_hires'=>fh,'wages'=>ww,
        'fixed_net'=>net[g],'hidden_charge'=>hidden[g],'refund'=>refund[g],'post_assessed'=>assessed,'post_collected'=>collected,'delivery'=>delivery[g],'royalty'=>royalty,'contribution'=>contrib,'learner_cash'=>cash}
      values.each{|k,v|classes[g][k]+=v;fees[k]+=v}
    end
    v={'applicants'=>pool.sum,'mentored_applicants'=>sum_where(pool,ment),'outside_applicants'=>sum_where(pool,ext),'support_enrolled'=>p['fac'],'known_support_enrolled'=>known.values.sum,
       'would_false_applicants'=>sum_where(pool,fstar),'false_applicants'=>sum_where(pool,fidx),'screened'=>screened.sum,'verified'=>verified.sum,'detected'=>sum_where(flags,fidx),'false_flags'=>sum_where(flags,tidx),
       'interviewed'=>interviews.sum,'passed'=>passed.sum,'vacancies'=>vac,'hires'=>hires.sum,'retained'=>ret.sum,'vacant'=>vac-hires.sum,'performance_fail'=>fail.sum,'discovery_sep'=>sep.sum,'post_detected'=>detected.sum,
       'low_skill_hires'=>sum_where(hires,low),'false_claim_hires'=>sum_where(hires,fidx),'outside_hires'=>sum_where(hires,ext),'outside_retained'=>sum_where(ret,ext),'always_mentored_hires'=>sum_where(hires,always),
       'always_mentored_retained'=>sum_where(ret,always),'mentored_hires'=>sum_where(hires,ment),'mentored_retained'=>sum_where(ret,ment),'trust_initial'=>trust,'trust_final'=>nexttrust,
       'wages'=>wage.sum,'outside_wages'=>sum_where(wage,ext),'always_mentored_wages'=>sum_where(wage,always),'mentored_wages'=>sum_where(wage,ment),'productivity'=>product.sum,'nonwage_cost'=>nonwage,'employer_surplus'=>employer,
       'fixed_net'=>fees['fixed_net'],'refund'=>fees['refund'],'post_assessed'=>fees['post_assessed'],'post_collected'=>fees['post_collected'],'delivery'=>fees['delivery'],'platform_royalty'=>fees['royalty'],
       'mentor_contribution'=>fees['contribution'],'mentee_cash'=>fees['learner_cash'],'resource_balance'=>product.sum-nonwage-fees['delivery'],'trust_open'=>trust,'trust_close'=>nexttrust,'vac_next'=>nextvac}.merge(costs)
    fields(rwaves.fetch(t),v,"#{id} #{side} wave #{t}")
    states.each_with_index do |s,i|
      g,f,ex,sk=s;r=rstates.fetch([t,i+1]);check(r['group']==g&&Integer(r['Fstar'])==f&&Integer(r['experience'])==ex&&Integer(r['skill'])==sk,'latent identity')
      fields(r,{'actual_false'=>ff[i],'declared'=>claims[i],'pool'=>pool[i],'screened'=>screened[i],'verified'=>verified[i],'flags'=>flags[i],'eligible'=>eligible[i],'interviewed'=>interviews[i],'passed'=>passed[i],'hires'=>hires[i],'performance_fail'=>fail[i],
        'post_detected'=>detected[i],'discovery_sep'=>sep[i],'retained'=>ret[i],'workmonths'=>months[i],'wages'=>wage[i],'productivity'=>product[i]},"#{id} #{side} wave #{t} state #{i+1}")
    end
    same(v['resource_balance'],v['employer_surplus']+v['mentee_cash']+v['outside_wages']+v['mentor_contribution']+v['platform_royalty'],'partial-resource transfer cancellation')
    trust=nexttrust;vac=nextvac
  end
  check(classrows.fetch([id,side]).map{|r|r['group']}.sort==TYPES.sort,'class key coverage')
  classrows.fetch([id,side]).each{|r|g=r['group'];fields(r,classes.fetch(g).transform_values{|v|v/waves},"#{id} #{side} class #{g}")}
end
puts "PASS: #{$count} independent M9 scalar parameter, financial, and event checks across #{expected.size} scenario sides"
