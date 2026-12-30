#!/usr/bin/env ruby
# Independently audit all published pairs and aggregate signs against raw native outputs.
require 'json'; require 'set'
frozen,raw,out=ARGV
def scan(path)
 File.open(path){|f|h=f.gets.chomp.split("\t");f.each_line{|l|v=l.chomp.split("\t",-1);raise 'row width' unless h.size==v.size;yield h.zip(v).to_h}}
end
def ck(v,msg);raise msg unless v;end
def s(x);x<0 ? '-' : x>0 ? '+' : '0';end
def r(x);Rational(x);end
cells={}; iso={}; m={}; p={}; channel={}
scan(File.join(frozen,'cells.tsv')){|x|cells[x['cell']]=x}
scan(File.join(frozen,'isolated-cells.tsv')){|x|iso[x['cell']]=x}
%w[central isolated].each do |bank|
 scan(File.join(raw,bank,'matrix.tsv')){|x|m[x['cell']]=x}
 scan(File.join(raw,bank,'profiles.tsv')){|x|p[[x['cell'],x['profile']]]=x.values_at('total_enrolled','total_quality','total_rate')}
 scan(File.join(raw,bank,'ledger.tsv')){|x|channel[x['cell']]=x if x['profile']=='PM' && x['period']=='2'}
end
summary=JSON.parse(File.read(File.join(out,'summary.json')))
idx=%w[i_w i_c i_q i_k i_cap i_r i_d i_h i_eta i_delta i_regime]
expected={'H1-signal.tsv'=>['H1',46656], 'H2-family.tsv'=>['H2_family',34992], 'H2-isolated.tsv'=>['H2_isolated',11664]}
q_order=lambda{|c|s(r(c['qP'])-r(c['qM']))}
expected.each do |file,(section,nrows)|
 seen=Set.new;stats={}
 scan(File.join(out,file)) do |x|
  b,a=x.values_at('before','after');ck(seen.add?([b,a]),"duplicate #{file}")
  c0=cells[b]||iso.fetch(b);c1=cells.fetch(a)
  case section
  when 'H1'
   ck(idx.reject{|k|k=='i_eta'}.all?{|k|c0[k]==c1[k]},'H1 matching')
   ck([[0,1],[1,4],[0,4]].include?([c0['eta'].to_i,c1['eta'].to_i]) && x['comparison']=="eta#{c0['eta']}->#{c1['eta']}",'H1 pair')
   %w[PP PM MP MM].each do |s0|
    %w[N Z rate].each_with_index{|label,j|ck(x["#{s0}_#{label}_before"]==p.fetch([b,s0])[j] && x["#{s0}_#{label}_after"]==p.fetch([a,s0])[j],'H1 quality join')}
   end
  when 'H2_family'
   ck(idx.reject{|k|k=='i_r'}.all?{|k|c0[k]==c1[k]} && c1['i_r']=='2','H2 family matching')
   ck({'0'=>'zero->P_high','1'=>'equal->P_high','3'=>'M_high->P_high'}[c0['i_r']]==x['comparison'],'H2 family pair')
  when 'H2_isolated'
   ck(b=='I'+a && c0['rP']=='0' && c1['rP']=='1' && c0['rM']=='1/4' && c0.reject{|k,_|%w[cell rP].include?(k)}==c1.reject{|k,_|%w[cell rP].include?(k)},'H2 isolated matching')
   ck(x['comparison']=='rP0->1_at_rM1/4','isolated comparison label')
  end
  if section!='H1'
   %w[generic_pool i_request j_request i_allocated_ref j_allocated_ref i_admitted_referral j_admitted_referral i_capacity_lost j_capacity_lost].each{|k|ck(x["PM_t2_#{k}_before"]==channel.fetch(b)[k] && x["PM_t2_#{k}_after"]==channel.fetch(a)[k],'H2 channel join')}
  end
  ord=q_order.call(c1); reg=c1['regime'];before=m.fetch(b);after=m.fetch(a)
  ck(x['qP_minus_qM']==ord && x['regime']==reg && x['eq_before']==before['equilibria'] && x['eq_after']==after['equilibria'],'quality/regime/equilibrium join')
  signs=%w[dP dM].map do |k|
   u=before[k+'_i'];v=after[k+'_i'];ck(x[k+'_before']==u && x[k+'_after']==v && r(x[k+'_change'])==r(v)-r(u),'exact contrast');s(r(v)-r(u))
  end
  ["ALL","qP-qM=#{ord}",reg,"#{reg}|qP-qM=#{ord}"].each do |str|
   k=x['comparison']+'|'+str;z=stats[k]||=Hash.new(0);z['pairs']+=1;z['dP_'+signs[0]]+=1;z['dM_'+signs[1]]+=1;z['joint_'+signs.join]+=1;z['eq_changed']+=1 if before['equilibria']!=after['equilibria']
  end
 end
 ck(seen.size==nrows && stats==summary.fetch(section),"#{section} summary or coverage")
 puts "PAIRED_AUDIT_PASS #{section}: #{nrows} unique matched pairs, exact payoff/quality/channel joins and summary"
end
# Independently verify central equilibrium and dominance counts against every matrix;
# verify the descriptive higher-quality/positive-profit witness count and all endpoint comparisons.
eq={};dom={};qual=Hash.new(0);volume=Hash.new(0);contraction={};bounds=[]
by_idx=cells.values.to_h{|x|[idx.map{|k|x[k]},x['cell']]}
cells.each do |id,c|
 z=m.fetch(id);ord=q_order.call(c);rg=c['regime'];sg=s(r(z['dP_i']))+s(r(z['dM_i']))
 ['ALL',"qP-qM=#{ord}",rg,"#{rg}|qP-qM=#{ord}"].each{|k|(eq[k]||=Hash.new(0))[z['equilibria']]+=1;(dom[k]||=Hash.new(0))[sg]+=1}
 bounds<<[r(z['boundary_P_i']),id,'boundary_P_i']<<[r(z['boundary_M_i']),id,'boundary_M_i']
 if ord=='+'
  a=r(p.fetch([id,'PP'])[1]);b=r(p.fetch([id,'MM'])[1]);qual['cells']+=1;qual['PP_totalZ_vs_MM='+s(a-b)]+=1
  if z['equilibria']=='MM'
   qual['unique_MM']+=1;qual['unique_MM_PP_totalZ_vs_MM='+s(a-b)]+=1
   if r(c['wM'])>1 && r(c['rP'])>=r(c['rM']) && r(c['kM'])>=2 && r(z['mm_i'])>0 && r(z['pp_i'])>0 && a>b
    qual['unique_MM_positive_both_with_visibility_and_no_cost_or_referral_rate_advantage']+=1
   end
  elsif z['equilibria']=='PP';qual['unique_PP']+=1;end
 end
 if c['i_r']=='2'
  volume['cells']+=1;ch=channel.fetch(id);volume['M_more_referral_requests_in_PM']+=1 if r(ch['j_request'])>r(ch['i_request'])
 end
 if c['i_h']=='1'
  coord=idx.map{|k|c[k]};coord[7]='0';after=m.fetch(by_idx.fetch(coord))
  ['ALL',rg].each do |k|
   u=contraction[k]||=Hash.new(0);u['pairs']+=1;u['dP_'+s(r(after['dP_i'])-r(z['dP_i']))]+=1;u['dM_'+s(r(after['dM_i'])-r(z['dM_i']))]+=1;u['eq_changed']+=1 if z['equilibria']!=after['equilibria']
  end
 end
end
ck(eq==summary['equilibria'] && dom==summary['dominance'],'equilibrium summaries')
ck(qual==summary['quality_profit']['qP>qM'] && volume==summary['quality_profit']['higher_rP'],'quality/volume summary')
ck(contraction==summary['contraction_exploratory'],'demand contrast summary')
lo,hi=bounds.minmax_by(&:first); get=lambda{|x|r(x[0])}; ck(lo.first==get.call(summary['cost_boundary_range']['min']) && hi.first==get.call(summary['cost_boundary_range']['max']),'cost boundary range')
puts 'AGGREGATE_AUDIT_PASS full equilibrium, dominance, quality-profit, volume, demand and boundary summaries'
