require 'json'
def rows(p);File.open(p){|f|h=f.gets.chomp.split("\t");f.map{|l|h.zip(l.chomp.split("\t",-1)).to_h}};end
def ck(v,s);raise "ANALYSIS_AUDIT_FAIL #{s}" unless v;end
def q(v);Rational(v);end
def ds(t);(1-q('9/10')**t.to_i)/q('1/10');end
def sign(x);{'-1'=>'-','0'=>'0','1'=>'+'}.fetch((x<=>0).to_s);end
def range(a,b,key)
 return 'no_pure' if [a,b].any?{|r|r['eq_count']=='0'}
 ar=[a[key+'_min'],a[key+'_max']].map{|x|q(x)};br=[b[key+'_min'],b[key+'_max']].map{|x|q(x)}
 return 'same' if ar==br
 return 'up' if ar.max<br.min
 return 'down' if ar.min>br.max
 'overlap_or_touch'
end
def stats(v)
 eq=v.map{|r|r['eq_count'].to_i}
 {'cases'=>v.size,'no_pure'=>eq.count(0),'unique'=>eq.count(1),'multiple'=>eq.count{|n|n>1},'eq_profiles'=>eq.sum,'any_both_interior'=>v.count{|r|r['both_interior'].to_i>0},'all_both_interior'=>v.count{|r|r['eq_count'].to_i>0&&r['both_interior']==r['eq_count']}}
end
roster,raw,cost,out=ARGV
cells=rows(roster);map=cells.to_h{|r|[r['cell'],r]};main=cells.select{|r|r['bank']=='main'}
contexts=rows("#{raw}/contexts.tsv");ctx=contexts.to_h{|r|[[r['cell'],r['horizon'],r['menu']],r]}
costctx=rows("#{cost}/cost0-contexts.tsv");cc=costctx.to_h{|r|[[r['cell'],r['horizon'],r['menu']],r]}
catch=rows("#{raw}/catchup.tsv").select{|r|r['orientation']=='PM'}.to_h{|r|[r['cell'],r]}
catch0=rows("#{cost}/cost0-catchup.tsv").select{|r|r['orientation']=='PM'}.to_h{|r|[r['cell'],r]}
s=JSON.parse(File.read("#{out}/summary.json"))
ck(s['counts']==cells.group_by{|r|r['bank']}.transform_values(&:size),'bank counts')
[['equilibria_main',contexts.select{|r|map[r['cell']]['bank']=='main'}],['equilibria_all',contexts],['equilibria_cost0',costctx]].each do |k,v|
 groups=v.group_by{|r|r['horizon']+'/'+r['menu']}.transform_values{|a|stats(a)}
 ck(groups==s[k],k)
end
ck(s['horizon_no_pure']==contexts.select{|r|r['eq_count']=='0'}.map{|r|{'cell'=>map[r['cell']],'context'=>r}},'empty pure inventory')
pairs=rows("#{out}/paired.tsv");ck(pairs.size==23232,'paired size')
groups=pairs.group_by{|r|r['comparison']+'/'+r['horizon_before']+'->'+r['horizon_after']}
expected={'tech'=>%w[off->volume off->quality volume->quality volume->ready_gain ready_gain->quality off->ready_gain],'negative'=>%w[0->1/2],'regime'=>%w[fixed->additional],'demand'=>%w[constant->shrink],'reach'=>%w[open->12],'seed'=>%w[zero->j4]}
names=expected.flat_map{|k,v|v.map{|p|k+':'+p}}+%w[extension:novelty extension:carry extension:paid extension:isolated exploratory:cost0]
expg=names.flat_map{|k|%w[1 4 8].map{|h|k+'/'+h+'->'+h}}+%w[1->4 4->8 1->8].map{|v|'horizon:'+v+'/'+v}
ck(groups.keys.sort==expg.sort,'comparison keys')
basepairs={}
groups.each do |key,rs|
 name=rs.first['comparison'];axis,tr=name.split(':');lo,hi=tr.split('->')
 beginids=case axis
 when 'extension';cells.select{|r|r['bank']==tr}.map{|r|r['parent']}
 when 'horizon';cells.map{|r|r['cell']}
 when 'exploratory';main.map{|r|r['cell']}
 else;main.select{|r|r[axis]==lo}.map{|r|r['cell']}
 end
 ck(rs.map{|r|r['before']}.sort==beginids.sort,"membership #{key}")
 h=Hash.new(0)
 rs.each do |r|
  a,b=map.fetch(r['before']),map.fetch(r['after']);h1=r['horizon_before'];h2=r['horizon_after'];src=r['after_source']
  case axis
  when 'extension'
   field={'novelty'=>'novelty','carry'=>'carry','paid'=>'paid','isolated'=>'p_ready_increment'}.fetch(tr)
   ck(a['bank']=='main'&&b['bank']==tr&&b['parent']==a['cell']&&a.reject{|k,v|%W[cell bank parent #{field}].include?(k)}==b.reject{|k,v|%W[cell bank parent #{field}].include?(k)},"extension #{key}")
  when 'horizon';ck(a==b&&[h1,h2]==[lo,hi]&&src=='main',"horizon #{key}")
  when 'exploratory';ck(a==b&&a['bank']=='main'&&h1==h2&&src=='cost0',"cost0 #{key}")
  else;ck(a[axis]==lo&&b[axis]==hi&&a['bank']=='main'&&b['bank']=='main'&&a.reject{|k,v|%W[cell #{axis}].include?(k)}==b.reject{|k,v|%W[cell #{axis}].include?(k)},"axis #{key}")
  end
  ck(h1==h2&&src=='main','same horizon') unless %w[horizon exploratory].include?(axis)
  v1=ctx[[a['cell'],h1,'4']];v2=(src=='cost0' ? cc:ctx)[[b['cell'],h2,'4']]
  h['pairs']+=1
  %w[i_P i_M j_P j_M].each do |k|
   value=q(v2["delta_#{k}"])/ds(h2)-q(v1["delta_#{k}"])/ds(h1)
   ck(q(r["d_#{k}"])==value,"delta #{key} #{k}");h["d_#{k}_#{sign(value)}"]+=1
  end
  {'x'=>['x_range','all_pure_mean_x'],'Z'=>['skill_range','skill_per_period'],'profit'=>['profit_range','profit_per_discounted_period']}.each do |k,(field,metric)|
   v=range(v1,v2,metric);ck(r[field]==v,"range #{key} #{k}");h[k+'_'+v]+=1
  end
  basepairs[[name,a['cell'],b['cell']]]=true unless %w[horizon exploratory].include?(axis)
 end
 ck(h==s['matched'][key],"aggregate #{key}")
end
def feat(c,z)
 d=q(c['initial_P'])<q(c['initial_M']);cross=d&&c['first_cross'].to_i>0
 {'initial_deficit'=>d,'cross'=>cross,'sustained'=>cross&&c['last_three_P_strict']=='1','last_advantage'=>d&&q(c['last_P'])>q(c['last_M']),'cumulative_enroll_advantage'=>d&&q(c['cum_enrolled_P'])>q(c['cum_enrolled_M']),'main_discounted_profit_advantage'=>d&&q(c['cum_discounted_profit_P'])>q(c['cum_discounted_profit_M']),'equal_cost_discounted_profit_advantage'=>d&&z&&q(z['cum_profit_P'])>q(z['cum_profit_M']),'higher_rate_lower_gross'=>c['higher_rate_lower_gross_periods'].to_i>0}
end
summary={}
main.group_by{|r|r['tech']}.each do |tech,rs|
 strata={"tech:#{tech}"=>rs}
 %w[reach seed demand regime].each{|a|rs.group_by{|r|r[a]}.each{|v,l|strata["tech:#{tech}/#{a}:#{v}"]=l}}
 strata.each do |k,l|
  h=Hash.new(0);h['cases']=l.size
  l.each{|r|feat(catch[r['cell']],catch0[r['cell']]).each{|n,b|h[n]+=1 if b}}
  summary[k]=h
 end
end
ck(summary==s['catchup'],'catchup strata')
cp=rows("#{out}/catchup-pairs.tsv");ck(cp.size==4896&&cp.size==basepairs.size,'catchup pairs count')
seen={};hsh={}
cp.each do |r|
 k=r.values_at('comparison','before','after');ck(basepairs[k]&&!seen[k],'catchup pair membership');seen[k]=true
 a,b=k[1..2];x=feat(catch[a],catch0[a]);y=feat(catch[b],catch0[b]);h=(hsh[k[0]]||=Hash.new(0));h['pairs']+=1
 {'initial_deficit'=>'deficit','cross'=>'cross','sustained'=>'sustained','last_advantage'=>'last_advantage','cumulative_enroll_advantage'=>'cum_enroll'}.each do |n,f|
  i=x[n] ? '1':'0';j=y[n] ? '1':'0'
  ck(r[f+'_before']==i&&r[f+'_after']==j,'catchup exact state');h["#{n}:#{i}->#{j}"]+=1
 end
end
ck(hsh==s['catchup_pairs'],'catchup pair aggregates')
w=JSON.parse(File.read("#{out}/witnesses.json"));id=w['quality_catchup']['cell']['cell'];rate=w['higher_rate_lower_gross']['cell']['cell']
quality=main.select{|r|r['tech']=='quality'}
exp=quality.find{|r|v=feat(catch[r['cell']],catch0[r['cell']]);v['sustained']&&v['cumulative_enroll_advantage']&&v['equal_cost_discounted_profit_advantage']}
ck(id==exp['cell']&&rate==quality.find{|r|catch[r['cell']]['higher_rate_lower_gross_periods'].to_i>0}['cell'],'witness rule')
{'matched_no_new'=>['tech','off'],'matched_finite_reach'=>['reach','12']}.each do |k,(axis,val)|
 a=w[k]['cell'];b=w['quality_catchup']['cell'];ck(a[axis]==val&&a.reject{|k,v|%W[cell #{axis}].include?(k)}==b.reject{|k,v|%W[cell #{axis}].include?(k)},'witness contrast')
end
ws=w.values.to_h{|v|[v['cell']['cell'],v]}
ws.each{|id,v|ck(v['cell']==map[id]&&v['catchup']==catch[id]&&v['cost0']==catch0[id],'witness source')}
seenrows=Hash.new(0)
File.open("#{raw}/ledger.tsv") do |f|
 h=f.gets.chomp.split("\t");f.each_line do |l|
  v=l.chomp.split("\t",-1);id=v[0];next unless ws[id]&&v[1]=='0'&&v[2]=='4'
  r=h.zip(v).to_h;i=seenrows[id];x=ws[id]['trajectory'][i];ck(x&&x==r.select{|k,val|x.key?(k)},'witness trajectory');seenrows[id]+=1
 end
end
ck(ws.keys.all?{|k|seenrows[k]==8&&ws[k]['trajectory'].size==8},'witness full timeline')
puts "ANALYSIS_AUDIT_PASS #{pairs.size} matched equilibrium comparisons; #{cp.size} catchup pairs; all aggregates, negative and unresolved results, and 4 trajectory witnesses"
