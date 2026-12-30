#!/usr/bin/env ruby
# Independent mixed-radix ordinal decoder; no call into roster generator.
require 'json'
root=File.dirname(__FILE__); dir=ARGV.fetch(0)
grid=JSON.parse(File.read(File.join(root,'M00-DESIGN.json'))).fetch('grid')
ks=%w[visibility_weight_M generic_conversion_PM quality_PM fixed_cost_M_per_period capacity_PM referral_requests_per_enrollee_PM generic_demand_period1 period2_base_demand_ratio quality_signal_strength discount demand_regime]
axes=ks.map{|k|grid.fetch(k)}; lengths=axes.map(&:size)
raise 'count' unless lengths.inject(:*)==46656
c=File.open(File.join(dir,'cells.tsv')); i=File.open(File.join(dir,'isolated-cells.tsv')); header=c.gets; raise 'header' unless header==i.gets && header.split("\t").size==27
niso=0
46656.times do |ordinal|
 rem=ordinal; coord=lengths.reverse.map{|k|x=rem%k; rem/=k; x}.reverse
 vals=coord.each_with_index.flat_map{|j,a|[axes[a][j]].flatten}; id=format('%05d',ordinal+1)
 expected=[id,*coord,*vals].join("\t")+"\n"
 raise "central #{id}" unless c.gets==expected
 if coord[5]==2
  alt=vals.dup; alt[8]=0
  raise "isolated #{id}" unless i.gets==["I#{id}",*coord,*alt].join("\t")+"\n"
  niso+=1
 end
end
raise 'trailing rows' unless c.eof? && i.eof? && niso==11664
challenge=File.readlines(File.join(dir,'challenges.tsv')); raise 'challenge roster' unless challenge.size==16 && challenge.first==header && challenge.drop(1).map{|line|line.split("\t").first}.uniq.size==15
puts 'ROSTER_ORACLE_PASS 46656 central, 11664 isolated rP-only, 15 challenge cases; exact order and membership'
