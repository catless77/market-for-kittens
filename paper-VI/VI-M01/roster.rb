#!/usr/bin/env ruby
# Freeze enumeration before payoff execution. Ruby stdlib only.
require 'json'
require 'fileutils'
root=File.dirname(__FILE__); out=ARGV.fetch(0); FileUtils.mkdir_p(out)
d=JSON.parse(File.read(File.join(root,'M00-DESIGN.json')))
keys=%w[visibility_weight_M generic_conversion_PM quality_PM fixed_cost_M_per_period capacity_PM referral_requests_per_enrollee_PM generic_demand_period1 period2_base_demand_ratio quality_signal_strength discount demand_regime]
raise 'frozen design mismatch' unless d['grid'].keys.sort==keys.sort && d['profiles']==[%w[P P],%w[P M],%w[M P],%w[M M]] && d['fixed']=={'outside_weight'=>1,'visibility_weight_P'=>1,'fixed_cost_P_per_period'=>2,'net_contribution_per_enrollee'=>1,'referral_conversion'=>'3/4','period1_referral_requests'=>0}
g=d['grid']; axes=keys.map{|k|g.fetch(k)}
idx_names=%w[i_w i_c i_q i_k i_cap i_r i_d i_h i_eta i_delta i_regime]
param_names=%w[wM cP cM qP qM kM capP capM rP rM D1 h eta delta regime]
header=['cell']+idx_names+param_names
count=0; isolated=0
File.open(File.join(out,'cells.tsv'),'w') do |central|
 File.open(File.join(out,'isolated-cells.tsv'),'w') do |iso|
  [central,iso].each{|f|f.puts header.join("\t")}
  axes.map{|a|(0...a.length).to_a}.then{|a|a[0].product(*a[1..-1])}.each do |idx|
   vals=idx.each_with_index.map{|v,k|axes[k][v]}.flatten
   count+=1; id=format('%05d',count)
   central.puts ([id]+idx+vals).join("\t")
   # Preregistered isolated rP contrast: for every rP=1,rM=1/4 cell,
   # change only rP to zero. Retain central index identity for joins.
   if idx[5]==2
    alt=vals.dup; alt[8]=0
    iso.puts (["I#{id}"]+idx+alt).join("\t"); isolated+=1
   end
  end
 end
end
raise 'roster cardinality' unless count==46656 && isolated==11664
# Challenges frozen independently of results. Fields are same as central, indexes -1.
# Default deliberately asymmetric and capacity-active, with rM < rP.
base=[4,'1/2','3/4','3/4','1/4',4,8,16,1,'1/4',24,'1/2',0,'1/2','FIXED_TOTAL']
# keys map to flattened parameter names
cases=[]
add=lambda{|id,updates|a=base.dup; updates.each{|k,v|a[param_names.index(k.to_s) || raise(k.to_s)]=v}; cases<<[id,*Array.new(11,-1),*a]}
add.call('C01-zero-demand',D1:0)
add.call('C02-zero-capacity',capP:0,capM:0)
add.call('C03-zero-referrals',rP:0,rM:0)
add.call('C04-oversubscribed',wM:1,cP:'3/4',cM:'3/4',capP:16,capM:16,rP:3,rM:4)
add.call('C05-identical',wM:1,cP:'1/2',cM:'1/2',qP:'1/2',qM:'1/2',kM:2,capP:8,capM:8,rP:'1/2',rM:'1/2')
add.call('C06-base',{})
add.call('C07-cost-shift',kM:5)
add.call('C08-quality-zero',qP:'1/4',qM:'3/4')
add.call('C09-additional',wM:1,cP:'3/4',cM:'3/4',capP:16,capM:16,rP:3,rM:4,regime:'ADDITIONAL_REFERRAL')
tie={wM:1,cP:'1/2',cM:'3/4',qP:'1/2',qM:'1/2',kM:3,capP:16,capM:16,rP:0,rM:0,D1:12,h:1,eta:0,delta:'1/2'}
add.call('C10-boundary',tie)
add.call('C11-boundary-below',tie.merge(kM:'2999/1000'))
add.call('C12-boundary-above',tie.merge(kM:'3001/1000'))
add.call('C13-volume',{})
add.call('C14-rationing',wM:1,cP:'3/4',cM:'3/4',capP:3,capM:4,rP:2,rM:2,D1:24,h:1,regime:'ADDITIONAL_REFERRAL')
add.call('C15-zero-one-capacity',capP:0)
File.open(File.join(out,'challenges.tsv'),'w'){|f|f.puts header.join("\t"); cases.each{|r|f.puts r.join("\t")}}
puts "FROZEN ROSTERS central=#{count}, profiles=#{count*4}, isolated=#{isolated}, profiles=#{isolated*4}, challenges=#{cases.size}, profiles=#{cases.size*4}"
