require 'json'
def t(path)
 a=File.readlines(path,chomp:true).map{|line|line.split("\t",-1)};h=a.shift;a.map{|v|h.zip(v).to_h}
end
def ck(x,msg);raise "AUDIT_FAIL #{msg}" unless x;end
def dir(v);v<=>0;end
def range(a,b,key)
 ar=[a[key+'_min'],a[key+'_max']].map{|x|Rational(x)}
 br=[b[key+'_min'],b[key+'_max']].map{|x|Rational(x)}
 return 'same' if ar==br
 return 'up' if ar.max<br.min
 return 'down' if ar.min>br.max
 'overlap_or_touch'
end
roster,raw,out=ARGV
cells=t(roster);map=cells.to_h{|r|[r['cell'],r]}
contexts=t("#{raw}/contexts.tsv").group_by{|r|r['mesh']};cs=contexts['32'].to_h{|r|[r['cell'],r]}
s=JSON.parse(File.read("#{out}/summary.json"));ck(s['contexts']==cells.size,'contexts')
contexts.each do |m,rows|
 c=s['mesh'][m];n=rows.map{|r|r['eq_count'].to_i}
 checks={'no_pure'=>n.count(0),'unique'=>n.count(1),'multiple'=>n.count{|v|v>1},'equilibrium_profiles'=>n.sum,'any_both_interior'=>rows.count{|r|r['both_interior'].to_i>0},'all_both_interior'=>rows.count{|r|r['eq_count'].to_i>0&&r['both_interior']==r['eq_count']},'some_strict_hybrid_rival'=>rows.count{|r|r['strict_hybrid_rivals'].to_i>0},'all_strict_hybrid_rivals'=>rows.count{|r|r['strict_hybrid_rivals']==r['rival_count']},'strict_hybrid_rivals'=>rows.sum{|r|r['strict_hybrid_rivals'].to_i},'rival_count'=>rows.sum{|r|r['rival_count'].to_i}}
 ck(checks.all?{|k,v|c.fetch(k,0)==v},"mesh #{m}")
end
ep=contexts['0'].to_h{|r|[r['cell'],r]}
joint=cs.values.select{|b|b['eq_count']=='1'&&b['both_interior']=='1'&&ep[b['cell']]['eq_count']=='1'}.group_by do |b|
 a=ep[b['cell']]
 %w[total_skill_min total_profit_min].map{|k|{'-1'=>'-','0'=>'0','1'=>'+'}.fetch(dir(Rational(b[k])-Rational(a[k])).to_s)}.join('/')
end
ck(joint.transform_values(&:size)==s['unique_hybrid_vs_unique_endpoint'],'joint outcome cells')
cert=t("#{raw}/continuous.tsv");reg=t("#{raw}/regrets.tsv")
v=s['continuous'];ck(v['targets']==cert.size&&v['complete']==cert.count{|r|r['complete']=='1'}&&v['partition_leaves']==cert.sum{|r|r['leaves'].split(',').size}&&Rational(v['max_gap'])==cert.map{|r|Rational(r['upper'])-Rational(r['lower'])}.max,'certificate stats')
ck(v['epsilon_profiles']==reg.count{|r|r['epsilon_pass']=='1'}&&v['epsilon_contexts']==reg.select{|r|r['epsilon_pass']=='1'}.map{|r|r['cell']}.uniq.size&&v['all_epsilon_contexts']==reg.group_by{|r|r['cell']}.count{|k,a|a.all?{|r|r['epsilon_pass']=='1'}}&&v['failures']==reg.reject{|r|r['epsilon_pass']=='1'},'regret stats')
pairs=t("#{out}/paired.tsv");ck(pairs.size==2880,'paired count')
groups=pairs.group_by{|r|r['axis']+':'+r['transition']}
axes={'eta'=>%w[0->1 1->4 0->4],'lambda'=>%w[0->1],'beta'=>%w[0->4],'rho'=>%w[0->1/2 1/2->1 0->1],'D'=>%w[12->24],'k'=>%w[0->2],'e'=>%w[8->24],'mix'=>%w[delivery->currency]}
ck(groups.keys.sort==axes.flat_map{|k,v|v.map{|p|k+':'+p}}.sort,'pair roster')
groups.each do |key,rs|
 axis,tr=key.split(':');lo,hi=tr.split('->');h=Hash.new(0)
 exp=cells.select{|r|r[axis]==lo}.map{|r|r['cell']}.sort
 ck(rs.map{|r|r['before']}.sort==exp,"pair membership #{key}")
 rs.each do |r|
  a,b=map.fetch(r['before']),map.fetch(r['after'])
  ck(a[axis]==lo&&b[axis]==hi&&a.reject{|k,v|['cell',axis].include?(k)}==b.reject{|k,v|['cell',axis].include?(k)},'isolated axis')
  x,y=cs[a['cell']],cs[b['cell']]
  %w[delta_P delta_M].each{|k|ck(Rational(r[k+'_change'])==Rational(y[k])-Rational(x[k]),"contrast #{k}")}
  %w[mean_x total_skill total_profit].each{|k|ck(r[k+'_range']==range(x,y,k),"range #{k}")}
  ck(r['strict_hybrid_rivals_change'].to_i==y['strict_hybrid_rivals'].to_i-x['strict_hybrid_rivals'].to_i,'hybrid count')
  h['pairs']+=1
  {'dP'=>r['delta_P_change'],'dM'=>r['delta_M_change'],'hybrid'=>r['strict_hybrid_rivals_change']}.each{|k,v|h[k+'_'+{'-1'=>'-','0'=>'0','1'=>'+'}.fetch(dir(Rational(v)).to_s)]+=1}
  {'x'=>'mean_x','Z'=>'total_skill','profit'=>'total_profit'}.each{|k,v|h[k+'_'+r[v+'_range']]+=1}
 end
 ck(s['matched_contrasts'][key]==h,"aggregate #{key}")
end
pr=t("#{raw}/primitives.tsv").group_by{|r|r['cell']}
ck(s['complementarity']['interior_q_above_P']==pr.values.count{|a|a[1...-1].any?{|r|Rational(r['q'])>Rational(a.first['q'])}},'complementarity')
cr=contexts['16'].to_h{|r|[r['cell'],r]}
a=cs.values
ck(s['mesh_refinement']=={'coarse_none_fine_some'=>a.count{|b|cr[b['cell']]['strict_hybrid_rivals']=='0'&&b['strict_hybrid_rivals'].to_i>0},'coarse_some_fine_none'=>a.count{|b|cr[b['cell']]['strict_hybrid_rivals'].to_i>0&&b['strict_hybrid_rivals']=='0'},'fine_both_interior_none_coarse_some'=>a.count{|b|cr[b['cell']]['both_interior'].to_i>0&&b['both_interior']=='0'}},'mesh sensitivity')
w=JSON.parse(File.read("#{out}/witnesses.json"));eq=t("#{raw}/equilibria.tsv").group_by{|r|[r['cell'],r['mesh']]};br=t("#{raw}/best-responses.tsv").group_by{|r|[r['cell'],r['mesh']]};rg=reg.group_by{|r|r['cell']}
joint.each do |key,rs|
 x=w.fetch("skill/profit #{key}");id=rs.map{|r|r['cell']}.min
 ck(x['cell']==map[id]&&x['endpoint']==eq[[id,'0']]&&x['fine']==eq[[id,'32']]&&x['fine_regret']==rg[id]&&x['endpoint_rival_BR']==br[[id,'32']].select{|r|%w[0 32].include?(r['rival'])},'joint witness')
end
x=w['interior_q_above_P'];id=pr.keys.find{|k|pr[k][1...-1].any?{|r|Rational(r['q'])>Rational(pr[k].first['q'])}}
ck(x['cell']==map[id]&&x['P']==pr[id].first&&x['best_quality_grid']==pr[id][1...-1].max_by{|r|Rational(r['q'])}&&x['fine_equilibria']==eq[[id,'32']],'quality witness')
puts 'ANALYSIS_AUDIT_PASS exact 2880 paired memberships, joins, direction categories, complete sums, mesh comparisons, and 5 source witnesses'
