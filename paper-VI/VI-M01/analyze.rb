#!/usr/bin/env ruby
# Exact analysis of qualified outputs, no frequency interpretation of the design.
require 'json'; require 'fileutils'
frozen,raw,out=ARGV; FileUtils.mkdir_p(out)
def read_tsv(path)
 File.open(path) do |f|
  h=f.gets.chomp.split("\t"); f.each_line{|line|yield h.zip(line.chomp.split("\t",-1)).to_h}
 end
end
def q(x); Rational(x); end
def fmt(x); x.is_a?(Rational) ? (x.denominator==1 ? x.numerator.to_s : "#{x.numerator}/#{x.denominator}") : x.to_s; end
def sign(x); x>0 ? '+' : x<0 ? '-' : '0'; end
def row(f,a); f.puts a.map{|v|fmt(v)}.join("\t"); end
coord_keys=%w[i_w i_c i_q i_k i_cap i_r i_d i_h i_eta i_delta i_regime]
cells={}; coords={}
read_tsv(File.join(frozen,'cells.tsv')){|r|id=r['cell']; idx=coord_keys.map{|k|r[k].to_i};cells[id]=r;coords[idx]=id}
mat={}; alt={}; profiles={}; alprofiles={}; mixed={}; almixed={}
read_tsv(File.join(raw,'central','matrix.tsv')){|r|mat[r['cell']]=r}
read_tsv(File.join(raw,'isolated','matrix.tsv')){|r|alt[r['cell']]=r}
read_tsv(File.join(raw,'central','profiles.tsv')){|r|profiles[[r['cell'],r['profile']]]=r.values_at('total_enrolled','total_quality','total_rate')}
read_tsv(File.join(raw,'isolated','profiles.tsv')){|r|alprofiles[[r['cell'],r['profile']]]=r.values_at('total_enrolled','total_quality','total_rate')}
channel=%w[generic_pool i_request j_request i_allocated_ref j_allocated_ref i_admitted_referral j_admitted_referral i_capacity_lost j_capacity_lost]
read_tsv(File.join(raw,'central','ledger.tsv')){|r|mixed[r['cell']]=r.values_at(*channel) if r['profile']=='PM' && r['period']=='2'}
read_tsv(File.join(raw,'isolated','ledger.tsv')){|r|almixed[r['cell']]=r.values_at(*channel) if r['profile']=='PM' && r['period']=='2'}
raise 'coverage' unless cells.size==46656 && mat.size==46656 && alt.size==11664 && profiles.size==186624 && alprofiles.size==46656 && mixed.size==46656 && almixed.size==11664
summary={'counts'=>{'central_cells'=>cells.size,'central_profiles'=>profiles.size,'isolated_cells'=>alt.size,'isolated_profiles'=>alprofiles.size},'equilibria'=>{},'dominance'=>{},'H1'=>{},'H2_family'=>{},'H2_isolated'=>{},'quality_profit'=>{},'contraction_exploratory'=>{}}
witness={}; bins=lambda{|where,key|where[key]||=Hash.new(0)}
qo=lambda{|c|sign(q(c['qP'])-q(c['qM']))}
getcoords=lambda{|c|coord_keys.map{|k|c[k].to_i}}
qual=lambda{|id,s|q(profiles.fetch([id,s])[1])}
# Complete equilibrium correspondence and quality-profit categories by actual q ordering.
minb=nil;maxb=nil
cells.each do |id,c|
 z=mat.fetch(id);ord=qo.call(c);dom=sign(q(z['dP_i']))+sign(q(z['dM_i']))
 ['ALL',"qP-qM=#{ord}",c['regime'],"#{c['regime']}|qP-qM=#{ord}"].each do |key|
  bins.call(summary['equilibria'],key)[z['equilibria']]+=1
  bins.call(summary['dominance'],key)[dom]+=1
 end
 %w[boundary_P_i boundary_M_i].each do |f|
  x=q(z[f]);minb=[x,id,f] if !minb || x<minb[0];maxb=[x,id,f] if !maxb || x>maxb[0]
 end
 # Counterfactual total durable-skill mass; no assumption of welfare.
 if ord=='+'
  a=qual.call(id,'PP');b=qual.call(id,'MM');zsign=sign(a-b)
  bq=bins.call(summary['quality_profit'],'qP>qM')
  bq['cells']+=1;bq["PP_totalZ_vs_MM=#{zsign}"]+=1
  if z['equilibria']=='MM'
   # Post-analysis descriptive witness rule: first positive-profit case with higher M visibility, no M cost advantage, and no M referral-rate advantage.
   if q(c['wM'])>1 && q(c['rP'])>=q(c['rM']) && q(c['kM'])>=2 && q(z['mm_i'])>0 && q(z['pp_i'])>0 && a>b
    bq['unique_MM_positive_both_with_visibility_and_no_cost_or_referral_rate_advantage']+=1
    witness['positive_profit_visibility_witness']||={'cell'=>id,'params'=>c,'matrix'=>z,'PP'=>profiles[[id,'PP']],'MM'=>profiles[[id,'MM']],'PM_period2'=>channel.zip(mixed[id]).to_h}
   end
   bq['unique_MM']+=1;bq["unique_MM_PP_totalZ_vs_MM=#{zsign}"]+=1
   witness["higher_qP_unique_MM_Z=#{zsign}"]||={'cell'=>id,'params'=>c,'matrix'=>z,'PP'=>profiles[[id,'PP']],'MM'=>profiles[[id,'MM']]}
  elsif z['equilibria']=='PP'; bq['unique_PP']+=1
  end
 end
 if c['i_r']=='2' && q(mixed[id][2])>q(mixed[id][1])
  bins.call(summary['quality_profit'],'higher_rP')["M_more_referral_requests_in_PM"]+=1
  witness['volume_beats_rate']||={'cell'=>id,'params'=>c,'PM_period2'=>channel.zip(mixed[id]).to_h,'matrix'=>z}
 end
 if c['i_r']=='2';bins.call(summary['quality_profit'],'higher_rP')['cells']+=1;end
end
summary['cost_boundary_range']={'min'=>minb.map{|x|fmt(x)},'max'=>maxb.map{|x|fmt(x)}}
# Paired payoff contrasts. Store two rival-conditioned changes and equilibrium before/after.
# Full profile/ledger IDs remain joinable. H1 adds PP/MM total quality and rates;
# H2 adds actual mixed-profile period-2 channel stage quantities.
basehead=%w[before after comparison qP_minus_qM regime dP_before dP_after dP_change dM_before dM_after dM_change eq_before eq_after]
qualityhead=%w[PP_N PP_Z PP_rate PM_N PM_Z PM_rate MP_N MP_Z MP_rate MM_N MM_Z MM_rate].flat_map{|k|[k+'_before',k+'_after']}
qfields=lambda{|before,after,old,new| %w[PP PM MP MM].flat_map{|s|old.fetch([before,s]).zip(new.fetch([after,s])).flatten}}
contrast=lambda do |before,after,comp,c,m0,m1,section|
 dp=q(m1['dP_i'])-q(m0['dP_i']);dm=q(m1['dM_i'])-q(m0['dM_i']);ord=qo.call(c);reg=c['regime']
 ["#{comp}|ALL","#{comp}|qP-qM=#{ord}","#{comp}|#{reg}","#{comp}|#{reg}|qP-qM=#{ord}"].each do |key|
  b=bins.call(summary[section],key);b['pairs']+=1;b['dP_'+sign(dp)]+=1;b['dM_'+sign(dm)]+=1;b['joint_'+sign(dp)+sign(dm)]+=1;b['eq_changed']+=1 if m0['equilibria']!=m1['equilibria']
 end
 # First lexicographic encountered witness for each change sign by q order and regime.
 ['dP','dM'].zip([dp,dm]).each do |v,x|
  k="#{section}|#{comp}|qP-qM=#{ord}|#{reg}|#{v}=#{sign(x)}"
  witness[k]||={'before'=>before,'after'=>after,'change'=>fmt(x),'before_matrix'=>m0,'after_matrix'=>m1}
 end
 [before,after,comp,ord,reg,m0['dP_i'],m1['dP_i'],dp,m0['dM_i'],m1['dM_i'],dm,m0['equilibria'],m1['equilibria']]
end
File.open(File.join(out,'H1-signal.tsv'),'w') do |f|
 row(f,basehead+qualityhead)
 cells.each do |id,c|
  next unless c['i_eta']=='0'
  idx=getcoords.call(c)
  [[0,1,'eta0->1'],[1,2,'eta1->4'],[0,2,'eta0->4']].each do |a,b,comp|
   x=idx.dup;y=idx.dup;x[8]=a;y[8]=b;before=coords.fetch(x);after=coords.fetch(y)
   row(f,contrast.call(before,after,comp,c,mat[before],mat[after],'H1')+qfields.call(before,after,profiles,profiles))
  end
 end
end
chhead=channel.flat_map{|k|["PM_t2_#{k}_before","PM_t2_#{k}_after"]}
File.open(File.join(out,'H2-family.tsv'),'w') do |f|
 row(f,basehead+chhead)
 cells.each do |id,c|
  next unless c['i_r']=='2'
  idx=getcoords.call(c)
  [[0,'zero->P_high'],[1,'equal->P_high'],[3,'M_high->P_high']].each do |a,comp|
   x=idx.dup;x[5]=a;before=coords.fetch(x)
   row(f,contrast.call(before,id,comp,c,mat[before],mat[id],'H2_family')+mixed[before].zip(mixed[id]).flatten)
  end
 end
end
File.open(File.join(out,'H2-isolated.tsv'),'w') do |f|
 row(f,basehead+chhead)
 cells.each do |id,c|
  next unless c['i_r']=='2'
  before='I'+id
  row(f,contrast.call(before,id,'rP0->1_at_rM1/4',c,alt.fetch(before),mat[id],'H2_isolated')+almixed.fetch(before).zip(mixed.fetch(id)).flatten)
 end
end
# Exploratory: demand contraction only, not a labour-market hiring shock or survival model.
cells.each do |id,c|
 next unless c['i_h']=='1'
 idx=getcoords.call(c);idx[7]=0;after=coords.fetch(idx)
 dp=q(mat[after]['dP_i'])-q(mat[id]['dP_i']);dm=q(mat[after]['dM_i'])-q(mat[id]['dM_i'])
 ['ALL',c['regime']].each do |key|
  b=bins.call(summary['contraction_exploratory'],key);b['pairs']+=1;b['dP_'+sign(dp)]+=1;b['dM_'+sign(dm)]+=1;b['eq_changed']+=1 if mat[id]['equilibria']!=mat[after]['equilibria']
 end
end
# Independent counts; all pairs must be accounted for before reporting.
raise 'H1 roster' unless summary['H1'].select{|k,_|k.end_with?('|ALL')}.values.sum{|v|v['pairs']}==46656
raise 'H2 family roster' unless summary['H2_family'].select{|k,_|k.end_with?('|ALL')}.values.sum{|v|v['pairs']}==34992
raise 'H2 isolated roster' unless summary['H2_isolated']['rP0->1_at_rM1/4|ALL']['pairs']==11664
File.write(File.join(out,'summary.json'),JSON.pretty_generate(summary)+"\n")
File.write(File.join(out,'witnesses.json'),JSON.pretty_generate(witness)+"\n")
puts "ANALYSIS_PASS H1=46656 pairs H2-family=34992 pairs H2-isolated=11664 pairs; full deterministic comparisons"
